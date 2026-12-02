#!/bin/sh
# gotify-client-cli 一键安装脚本
#
#   curl -fsSL https://raw.githubusercontent.com/EzraX21/gotify-client-cli/main/install.sh | sh
#
# 可选参数：
#   --version v0.2.0   安装指定版本（默认 latest）
#   --dir ~/bin        安装目录（默认 ~/.local/bin）
#
# 也可以用环境变量 GOTIFY_CLI_VERSION / GOTIFY_CLI_INSTALL_DIR。
set -eu

REPO="EzraX21/gotify-client-cli"
BIN="gotify-client-cli"
VERSION="${GOTIFY_CLI_VERSION:-latest}"
INSTALL_DIR="${GOTIFY_CLI_INSTALL_DIR:-$HOME/.local/bin}"

usage() {
    cat <<'EOF'
用法: install.sh [选项]

  --version <v>   指定版本，例如 v0.2.0（默认 latest）
  --dir <目录>    安装目录（默认 ~/.local/bin）
  -h, --help      显示本帮助

也支持环境变量 GOTIFY_CLI_VERSION / GOTIFY_CLI_INSTALL_DIR。
EOF
}

while [ $# -gt 0 ]; do
    case "$1" in
        --version) VERSION="${2:?--version 需要参数}"; shift 2 ;;
        --dir) INSTALL_DIR="${2:?--dir 需要参数}"; shift 2 ;;
        -h|--help) usage; exit 0 ;;
        *) echo "未知参数: $1" >&2; usage; exit 1 ;;
    esac
done

os=$(uname -s 2>/dev/null || echo unknown)
arch=$(uname -m 2>/dev/null || echo unknown)

case "$os" in
    Linux) platform="linux" ;;
    Darwin) platform="macos" ;;
    *)
        echo "不支持的平台: $os（Windows 请用 install.ps1）" >&2
        exit 1
        ;;
esac

case "$arch" in
    x86_64|amd64) cpu="x64" ;;
    arm64|aarch64) cpu="arm64" ;;
    *)
        echo "不支持的 CPU 架构: $arch" >&2
        exit 1
        ;;
esac

# 没有对应预编译产物时退回源码安装（需要 Python 3.10+）
source_install_hint() {
    echo "暂未提供 $1 的可执行文件，可以改用源码安装（需要 Python 3.10+）：" >&2
    echo "  uv tool install git+https://github.com/$REPO" >&2
    echo "  或：pip install git+https://github.com/$REPO" >&2
    exit 1
}

if [ "$platform" = "linux" ] && [ "$cpu" = "arm64" ]; then
    source_install_hint "Linux arm64"
fi
if [ "$platform" = "macos" ] && [ "$cpu" = "x64" ]; then
    source_install_hint "macOS Intel"
fi

asset="$BIN-$platform-$cpu.tar.gz"
base="https://github.com/$REPO/releases"
if [ "$VERSION" = "latest" ]; then
    url="$base/latest/download/$asset"
else
    url="$base/download/$VERSION/$asset"
fi

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT INT TERM

fetch() {
    # $1 = 远程地址，$2 = 本地路径
    if command -v curl >/dev/null 2>&1; then
        curl -fsSL "$1" -o "$2"
    elif command -v wget >/dev/null 2>&1; then
        wget -q "$1" -O "$2"
    else
        echo "需要 curl 或 wget 才能下载" >&2
        exit 1
    fi
}

echo "→ 下载 $asset"
fetch "$url" "$tmp/$asset"

if fetch "$url.sha256" "$tmp/$asset.sha256" 2>/dev/null && [ -s "$tmp/$asset.sha256" ]; then
    ( cd "$tmp" && {
        if command -v sha256sum >/dev/null 2>&1; then
            sha256sum -c "$asset.sha256" >/dev/null
        elif command -v shasum >/dev/null 2>&1; then
            shasum -a 256 -c "$asset.sha256" >/dev/null
        fi
    } ) || { echo "SHA256 校验失败，已停止" >&2; exit 1; }
    echo "→ 校验通过"
fi

tar -xzf "$tmp/$asset" -C "$tmp"
mkdir -p "$INSTALL_DIR"
mv "$tmp/$BIN" "$INSTALL_DIR/$BIN"
chmod +x "$INSTALL_DIR/$BIN"

echo "→ 已安装: $INSTALL_DIR/$BIN"
"$INSTALL_DIR/$BIN" --version

case ":$PATH:" in
    *":$INSTALL_DIR:"*) ;;
    *)
        echo ""
        echo "提示：$INSTALL_DIR 不在 PATH 里，把下面一行加到 ~/.bashrc 或 ~/.zshrc："
        echo "  export PATH=\"$INSTALL_DIR:\$PATH\""
        ;;
esac
