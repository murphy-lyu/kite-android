#!/bin/sh
# Read-only preflight and inventory for Kite. Never switch or repair Git state.
set -eu

root=$(git rev-parse --show-toplevel)
git_dir=$(git rev-parse --absolute-git-dir)
common=$(git rev-parse --path-format=absolute --git-common-dir)
ref=$(git symbolic-ref -q HEAD) || ref=DETACHED
printf 'root=%s\nHEAD=%s\n' "$root" "$ref"
git for-each-ref --format='%(refname)' refs/heads/
git worktree list --porcelain

if [ "$git_dir" != "$common" ] || [ "$ref" != refs/heads/main ]; then
    echo '未处于主工作树的 main 分支，停止默认写入并核对用户授权。' >&2
    exit 1
fi
git rev-parse --verify --quiet 'HEAD^{commit}' >/dev/null
