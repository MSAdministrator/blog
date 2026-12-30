#!/bin/bash
set -euo pipefail

cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
source_branch=$(git symbolic-ref --short HEAD)

if [[ ! -e public/.git ]]; then
    printf '%s\n' 'Initialize the public submodule with git submodule update --init public.' >&2
    exit 1
fi

if [[ $# -eq 1 ]]; then
    message=$1
else
    message="rebuilding site $(date)"
fi

build_dir=$(mktemp -d "${TMPDIR:-/tmp}/letsautomate-deploy.XXXXXX")
trap 'rm -rf -- "$build_dir"' EXIT

printf '%s\n' 'Building the site with Hugo...'
hugo --destination "$build_dir" --noBuildLock

if [[ ! -s "$build_dir/index.xml" ]]; then
    printf '%s\n' 'Hugo did not generate an RSS feed (index.xml).' >&2
    exit 1
fi

printf '%s\n' 'Indexing the site with Pagefind...'
npx -y pagefind --site "$build_dir"

git -C public fetch origin master
git -C public switch master
git -C public merge --ff-only FETCH_HEAD

# Overlay the generated site to retain publisher files such as CNAME.
rsync -a "$build_dir/" public/

git -C public add -A
if ! git -C public diff --cached --quiet; then
    git -C public commit -m "$message"
fi

git add -A
if ! git diff --cached --quiet; then
    git commit -m "$message"
fi

printf '%s\n' 'Pushing the built site and its source...'
git -C public push origin master
git push origin "HEAD:refs/heads/$source_branch"
