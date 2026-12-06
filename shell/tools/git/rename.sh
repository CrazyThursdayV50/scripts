#!/bin/bash
# 改写本地分支上的作者和提交者。
# 使用前填写下面的模板。名字和邮箱都填写时，必须同时命中才会改写；只填一项时，按那一项匹配。
# 会改写提交哈希。远程要跟上的话，需要强制推送。

set -euo pipefail

OLD_NAME=""
OLD_EMAIL=""
NEW_NAME=""
NEW_EMAIL=""

if [[ -z "${OLD_NAME}" && -z "${OLD_EMAIL}" ]]; then
    echo "请先填写 OLD_NAME 或 OLD_EMAIL。" >&2
    exit 1
fi

if [[ -z "${NEW_NAME}" || -z "${NEW_EMAIL}" ]]; then
    echo "请先填写 NEW_NAME 和 NEW_EMAIL。" >&2
    exit 1
fi

export OLD_NAME OLD_EMAIL NEW_NAME NEW_EMAIL
export FILTER_BRANCH_SQUELCH_WARNING=1

git filter-branch -f --env-filter '
matches() {
    name="$1"
    email="$2"
    if [ -n "$OLD_NAME" ] && [ "$name" != "$OLD_NAME" ]; then
        return 1
    fi
    if [ -n "$OLD_EMAIL" ] && [ "$email" != "$OLD_EMAIL" ]; then
        return 1
    fi
    return 0
}

if matches "$GIT_AUTHOR_NAME" "$GIT_AUTHOR_EMAIL"; then
    export GIT_AUTHOR_NAME="$NEW_NAME"
    export GIT_AUTHOR_EMAIL="$NEW_EMAIL"
fi
if matches "$GIT_COMMITTER_NAME" "$GIT_COMMITTER_EMAIL"; then
    export GIT_COMMITTER_NAME="$NEW_NAME"
    export GIT_COMMITTER_EMAIL="$NEW_EMAIL"
fi
' -- --branches
