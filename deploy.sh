#!/usr/bin/env bash
# deploy.sh
# Deploy the specification to strandz.it/jig-spec/, following Jiggy's
# docs/deployment.md ("Update the specification").
#
#   ./deploy.sh
#
# GitHub Pages is published by the Publish specification workflow when main is
# pushed, so this checks that main is pushed and then mirrors the same revision.
# The installer and nginx snippet live in the sibling Jiggy checkout.
# It never commits or pushes.
set -euo pipefail

host=hyperdata

cd "$(dirname "$(realpath "$0")")"
jiggy=$(realpath ../jiggy)
test -f "$jiggy/deploy/install-mirrors.sh" || { echo "deploy: no Jiggy checkout at $jiggy" >&2; exit 1; }

step() { printf '\n== %s\n' "$*"; }
fail() { echo "deploy: $*" >&2; exit 1; }

step "Check the working tree is committed and pushed"
test "$(git branch --show-current)" = main || fail "jig-spec is not on main"
test -z "$(git status --porcelain)" || { git status --short; fail "uncommitted changes: commit and push, then rerun"; }
git fetch --quiet origin main
test "$(git rev-parse HEAD)" = "$(git rev-parse origin/main)" || fail "main differs from origin/main: push (or pull) first"

step "Validate and build"
npm ci
npm run validate -- examples/reference-profile.ttl
npm run build:docs
test -z "$(git status --porcelain)" || { git status --short; echo "Note: the build changed tracked files (above)."; }

step "Stage the release"
stage=$(mktemp -d /tmp/jig-mirrors.XXXXXXXX)
trap 'rm -rf "$stage"' EXIT
cp -R docs-site "$stage/"
cp "$jiggy/deploy/nginx/jig-mirrors.conf" "$jiggy/deploy/install-mirrors.sh" "$stage/"
(
    cd "$stage"
    find docs-site -type f -print0 | sort -z | xargs -0 sha256sum > SHA256SUMS
    sha256sum jig-mirrors.conf install-mirrors.sh >> SHA256SUMS
)
release=${stage##*/}

step "Upload and install on $host"
rsync -a "$stage/" "$host:$release/"
ssh -t "$host" "sudo bash './$release/install-mirrors.sh' './$release'"

step "Check the live site"
curl -fsS https://strandz.it/jig-spec/host-plugin-contract.html |
    cmp - docs-site/host-plugin-contract.html
echo "strandz.it/jig-spec/ matches the local build"

if ! cmp -s vocabs/jigdaw.ttl "$jiggy/deploy/vocab/jigdaw.ttl"; then
    echo
    echo "The vocabulary differs from Jiggy's copy. To publish it, update"
    echo "$jiggy/deploy/vocab/jigdaw.ttl and run ../jiggy/deploy.sh --server --nginx"
fi
