#!/bin/sh
# Pushes an offline copy of the private technical docs to the emergency Pi whenever the docs repository
# changes. Runs next to the builder and reads the clone it keeps in /work/repo. A failure here only logs:
# the site itself is never affected. The Pi accepts one forced command that unpacks the archive and swaps
# a symlink (see the Emergency Pi page in the private documentation).
set -eu

PI_HOST="${PI_HOST:-pi.not.internal}"
PI_USER="${PI_USER:-wikisync}"
SRC=/work/repo
WORK=/tmp/offline
STATE=/tmp/pushed-rev

export HOME=/tmp
export PYTHONDONTWRITEBYTECODE=1
export NO_MKDOCS_2_WARNING=true

# ssh refuses a group-readable key, and the Secret mount is group-readable via fsGroup, so write a copy.
# 1Password can store a pasted key on one line with spaces for the line breaks, which ssh cannot read, so
# take the base64 body out and lay the key out again (this also works for a key stored correctly).
# (a subshell, so the strict umask covers only the key file and not the files the build creates)
(
    umask 077
    {
        echo "-----BEGIN OPENSSH PRIVATE KEY-----"
        sed 's/-----[A-Z ]*-----//g' /secrets/pi_sync_ed25519 | tr -d ' \r\n' | fold -w 70
        echo
        echo "-----END OPENSSH PRIVATE KEY-----"
    } > /tmp/pi_sync_ed25519
)
pi_ssh() {
    timeout 900 ssh -i /tmp/pi_sync_ed25519 -o IdentitiesOnly=yes -o BatchMode=yes -o ConnectTimeout=20 -o ServerAliveInterval=15 \
        -o UserKnownHostsFile=/secrets/pi_known_hosts -o StrictHostKeyChecking=yes "$@"
}

push() {
    rev=$(git -C "$SRC" rev-parse --short HEAD)
    if [ "$rev" = "$(cat "$STATE" 2>/dev/null || true)" ]; then
        return 0
    fi
    rm -rf "$WORK"
    mkdir -p "$WORK"
    # Build from a private copy so a refresh of the clone cannot change files mid-build. The Pi has no
    # internet, so the offline copy is built without web fonts.
    # push runs as `push || ...`, where `set -e` does not apply, so every step must fail the function itself
    git clone --quiet "$SRC" "$WORK/src" || return 1
    printf 'INHERIT: mkdocs.yml\ntheme:\n  font: false\n' > "$WORK/src/mkdocs.offline.yml" || return 1
    mkdocs build --quiet --config-file "$WORK/src/mkdocs.offline.yml" --site-dir "$WORK/site" || return 1
    test -f "$WORK/site/index.html" || return 1
    # archive to a file first, so a failed build of the archive is never sent as a half-stream
    tar -C "$WORK/site" -cf "$WORK/site.tar" . || return 1
    pi_ssh "$PI_USER@$PI_HOST" receive < "$WORK/site.tar" || return 1
    echo "$rev" > "$STATE"
    rm -rf "$WORK"
    echo "Pushed the offline docs at revision $rev to the Pi"
}

# The init container has already built the site and cloned the repository, so push straight away, then
# check every 5 minutes (the Pi may be off or unreachable for a while)
while true; do
    push || echo "Push to the Pi failed (offline? firewall?), will retry"
    sleep 300
done
