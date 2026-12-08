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

# Replaces %%NAME%% in the guides with the file /private/NAME (from 1Password), so
# private details are never in the repository. Anything left over reads "ask Scott".
fill() {
    python3 - "$SRC/docs/guides" <<'PY'
import pathlib, re, sys

def value(match):
    file = pathlib.Path("/private") / match.group(1)
    return file.read_text().strip() if file.is_file() else "ask Scott"

for page in pathlib.Path(sys.argv[1]).rglob("*.md"):
    text = page.read_text()
    filled = re.sub(r"%%([A-Z_]+)%%", value, text)
    if filled != text:
        page.write_text(filled)
PY
}

build() {
    rev=$(git -C "$SRC" rev-parse --short HEAD)
    site=guides
    dest="$SITE/$site-$rev"
    if [ ! -d "$dest" ]; then
        fill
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
    git clone --quiet --depth 1 --filter=blob:none --sparse --branch main "$REPO_URL" "$SRC"
    git -C "$SRC" sparse-checkout set docs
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
