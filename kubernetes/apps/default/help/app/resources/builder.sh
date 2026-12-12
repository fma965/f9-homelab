#!/bin/sh
# Builds the housemate guides MkDocs site from this repository's docs/ folder and keeps it
# up to date. (The admin-only technical docs live in a private repo, see kubernetes/apps/default/techdocs.) Each build goes into its own
# directory and a symlink is swapped atomically, so nginx never serves a half-built site.
set -eu

REPO_URL="https://github.com/fma965/f9-homelab.git"
SRC=/work/repo
SITE=/site

export HOME=/tmp
export PYTHONDONTWRITEBYTECODE=1
export NO_MKDOCS_2_WARNING=true

build() {
    rev=$(git -C "$SRC" rev-parse --short HEAD)
    site=guides
    dest="$SITE/$site-$rev"
    if [ ! -d "$dest" ]; then
        mkdocs build --quiet --config-file "$SRC/docs/mkdocs.$site.yml" --site-dir "$dest"
    fi
    ln -sfn "$site-$rev" "$SITE/$site.tmp"
    mv -T "$SITE/$site.tmp" "$SITE/$site"
    # Drop builds from older revisions (including any left over from the old technical site)
    for dir in "$SITE"/guides-* "$SITE"/technical-*; do
        case "$dir" in *-"$rev") ;; *) rm -rf "$dir" ;; esac
    done
    echo "Built docs at revision $rev"
}

refresh() {
    git -C "$SRC" fetch --quiet --depth 1 origin main
    git -C "$SRC" reset --quiet --hard FETCH_HEAD
    build
}

case "$*" in
init)
    # Wait out an outage instead of crash-looping: a failed clone leaves a partial directory
    # on the emptyDir, so wipe it before every attempt and keep retrying until GitHub is reachable
    until rm -rf "$SRC" && {
        git clone --quiet --depth 1 --filter=blob:none --sparse --branch main "$REPO_URL" "$SRC"
        git -C "$SRC" sparse-checkout set docs
    }; do
        echo "Clone failed (no network?), retrying in 30s"
        sleep 30
    done
    build
    ;;
watch)
    while sleep 300; do
        refresh || echo "Refresh failed, keeping the current site"
    done
    ;;
*)
    echo "usage: $0 init|watch" >&2
    exit 1
    ;;
esac
