#!/usr/bin/env bash
# Pushes a folder of README shots to an orphan branch of this repository (artifacts can't be
# downloaded from every place that picks the shots up). Usage: push-shots.sh <dir> <branch>
set -euo pipefail
dir=$1; branch=$2
work=$(mktemp -d)
cp -r "$dir"/. "$work"/
cd "$work"
git init -q -b "$branch"
git config user.name "github-actions[bot]"
git config user.email "41898282+github-actions[bot]@users.noreply.github.com"
git add -A
git commit -qm "README shots from run $GITHUB_RUN_ID"
git push -f "https://x-access-token:${GH_TOKEN}@github.com/${GITHUB_REPOSITORY}.git" "HEAD:refs/heads/$branch"
