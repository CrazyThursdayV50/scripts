#!/bin/bash
# 交互切换 Homebrew 镜像，并把配置写入当前 shell 的启动文件。
#
# Homebrew 4 起，安装走 JSON API 和 bottles。只改 git remote 不会让 brew install 变快，
# 而且 homebrew/core 默认已经不再克隆。中科大自 2026-06 起不再提供 homebrew-core.git。

set -euo pipefail

MARK_BEGIN="# >>> homebrew mirror >>>"
MARK_END="# <<< homebrew mirror <<<"

OFFICIAL_BREW_GIT="https://github.com/Homebrew/brew"
OFFICIAL_CORE_GIT="https://github.com/Homebrew/homebrew-core"

if ! command -v brew >/dev/null 2>&1; then
    echo "未找到 brew，请先安装 Homebrew。" >&2
    exit 1
fi

echo "1. 恢复官方源"
echo "2. 清华源"
echo "3. 阿里源"
echo "4. 腾讯源"
echo "5. 中科大源"
read -r -p "请输入要替换的源编号: " choice

name=""
brew_git=""
core_git=""
api_domain=""
bottle_domain=""

case "${choice}" in
    1)
        name="官方源"
        brew_git="${OFFICIAL_BREW_GIT}"
        core_git="${OFFICIAL_CORE_GIT}"
        ;;
    2)
        name="清华源"
        brew_git="https://mirrors.tuna.tsinghua.edu.cn/git/homebrew/brew.git"
        core_git="https://mirrors.tuna.tsinghua.edu.cn/git/homebrew/homebrew-core.git"
        api_domain="https://mirrors.tuna.tsinghua.edu.cn/homebrew-bottles/api"
        bottle_domain="https://mirrors.tuna.tsinghua.edu.cn/homebrew-bottles"
        ;;
    3)
        name="阿里源"
        brew_git="https://mirrors.aliyun.com/homebrew/brew.git"
        core_git="https://mirrors.aliyun.com/homebrew/homebrew-core.git"
        api_domain="https://mirrors.aliyun.com/homebrew/homebrew-bottles/api"
        bottle_domain="https://mirrors.aliyun.com/homebrew/homebrew-bottles"
        ;;
    4)
        name="腾讯源"
        brew_git="https://mirrors.cloud.tencent.com/homebrew/brew.git"
        core_git="https://mirrors.cloud.tencent.com/homebrew/homebrew-core.git"
        api_domain="https://mirrors.cloud.tencent.com/homebrew-bottles/api"
        bottle_domain="https://mirrors.cloud.tencent.com/homebrew-bottles"
        ;;
    5)
        name="中科大源"
        brew_git="https://mirrors.ustc.edu.cn/brew.git"
        # 中科大已下线 homebrew-core.git，本地若仍有这个 tap，改回官方仓库。
        core_git="${OFFICIAL_CORE_GIT}"
        api_domain="https://mirrors.ustc.edu.cn/homebrew-bottles/api"
        bottle_domain="https://mirrors.ustc.edu.cn/homebrew-bottles"
        ;;
    *)
        echo "无效编号: ${choice:-<空>}" >&2
        exit 1
        ;;
esac

shell_rc() {
    case "$(basename "${SHELL:-}")" in
        zsh) printf '%s\n' "${HOME}/.zshrc" ;;
        bash) printf '%s\n' "${HOME}/.bash_profile" ;;
        *) printf '%s\n' "${HOME}/.profile" ;;
    esac
}

# 用标记块覆盖上一次写入的镜像变量，避免重复追加。
write_profile() {
    local rc="$1"
    local tmp
    tmp="$(mktemp)"

    if [[ -f "${rc}" ]]; then
        awk -v begin="${MARK_BEGIN}" -v end="${MARK_END}" '
            $0 == begin { skip = 1; next }
            $0 == end { skip = 0; next }
            !skip { print }
        ' "${rc}" > "${tmp}"
    fi

    if [[ "${choice}" != "1" ]]; then
        {
            echo ""
            echo "${MARK_BEGIN}"
            echo "export HOMEBREW_BREW_GIT_REMOTE=\"${brew_git}\""
            # 中科大不再镜像 core，不写入 CORE_GIT_REMOTE，避免 brew update 去拉已下线的地址。
            if [[ "${choice}" != "5" ]]; then
                echo "export HOMEBREW_CORE_GIT_REMOTE=\"${core_git}\""
            fi
            echo "export HOMEBREW_API_DOMAIN=\"${api_domain}\""
            echo "export HOMEBREW_BOTTLE_DOMAIN=\"${bottle_domain}\""
            echo "${MARK_END}"
        } >> "${tmp}"
    fi

    mv "${tmp}" "${rc}"
}

set_remote() {
    local repo="$1"
    local url="$2"
    git -C "${repo}" remote set-url origin "${url}"
    echo "已更新 ${repo} -> ${url}"
}

rc="$(shell_rc)"
write_profile "${rc}"

if [[ "${choice}" == "1" ]]; then
    unset HOMEBREW_API_DOMAIN HOMEBREW_BOTTLE_DOMAIN HOMEBREW_BREW_GIT_REMOTE HOMEBREW_CORE_GIT_REMOTE || true
else
    export HOMEBREW_BREW_GIT_REMOTE="${brew_git}"
    export HOMEBREW_API_DOMAIN="${api_domain}"
    export HOMEBREW_BOTTLE_DOMAIN="${bottle_domain}"
    if [[ "${choice}" == "5" ]]; then
        unset HOMEBREW_CORE_GIT_REMOTE || true
    else
        export HOMEBREW_CORE_GIT_REMOTE="${core_git}"
    fi
fi

set_remote "$(brew --repo)" "${brew_git}"

if core_repo="$(brew --repo homebrew/core 2>/dev/null)" && git -C "${core_repo}" rev-parse --git-dir >/dev/null 2>&1; then
    set_remote "${core_repo}" "${core_git}"
    if [[ "${choice}" == "5" ]]; then
        echo "中科大已不再镜像 homebrew-core，本地 tap 改回官方仓库。"
    fi
else
    echo "未安装 homebrew/core tap，已跳过。当前 Homebrew 默认走 API，一般不需要这个仓库。"
fi

other_rc=""
case "${rc}" in
    */.zshrc) other_rc="${HOME}/.zprofile" ;;
    */.bash_profile) other_rc="${HOME}/.bashrc" ;;
esac
if [[ -n "${other_rc}" && -f "${other_rc}" ]] && grep -E 'HOMEBREW_(API_DOMAIN|BOTTLE_DOMAIN|BREW_GIT_REMOTE|CORE_GIT_REMOTE)=' "${other_rc}" >/dev/null; then
    echo "注意: ${other_rc} 里还有 Homebrew 镜像变量，可能会盖过刚写入 ${rc} 的配置。"
fi

echo "已切换到${name}。配置写在 ${rc}，新开终端后仍然生效。"
echo "正在执行 brew update ..."
brew update
