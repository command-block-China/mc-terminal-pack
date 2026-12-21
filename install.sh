#!/bin/sh
# MC Terminal Pack installer for a-Shell.
#
# 两种用法：
#   1) 在线一条命令（不用下载 zip）
#        curl -L https://cdn.jsdelivr.net/gh/command-block-China/mc-terminal-pack@main/install.sh | sh
#   2) 解压后本地装
#        cd MC-Terminal-Pack && sh install.sh
#
# 环境变量：
#   MC_REF=<提交号>   锁定某个提交，避开 CDN 缓存
#   MC_MIRROR=<url>   只用指定镜像
set -eu

REPO="command-block-China/mc-terminal-pack"
REF="${MC_REF:-main}"

SOURCE_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" 2>/dev/null && pwd || echo ".")
HOME_DIR=${HOME:-"$SOURCE_DIR"}

# a-Shell 里 $HOME 就是「在 a-Shell 上/Documents」，所以不要再拼一层 Documents
INSTALL_DIR="$HOME_DIR/.mc-terminal-pack"
BIN_DIR="$HOME_DIR/bin"
PROFILE="$HOME_DIR/.profile"
# 旧版脚本写到了 $HOME/Documents/... ，这里顺手清掉
LEGACY_DIR="$HOME_DIR/Documents/.mc-terminal-pack"
LEGACY_PROFILE="$HOME_DIR/Documents/.profile"

MARKER_BEGIN="# >>> MC Terminal Pack >>>"
MARKER_END="# <<< MC Terminal Pack <<<"

if ! command -v python3 >/dev/null 2>&1; then
    echo "Error: python3 was not found. Install/enable Python 3 in a-Shell first." >&2
    exit 1
fi

# ---------- 镜像 ----------
case "$REF" in
    [0-9a-f][0-9a-f][0-9a-f][0-9a-f]*) _gh="https://github.com/$REPO/raw/$REF" ;;
    *)                                 _gh="https://github.com/$REPO/raw/refs/heads/$REF" ;;
esac
MIRRORS="
$_gh
https://cdn.jsdelivr.net/gh/$REPO@$REF
https://gh-proxy.com/https://raw.githubusercontent.com/$REPO/$REF
https://gcore.jsdelivr.net/gh/$REPO@$REF
https://raw.githubusercontent.com/$REPO/$REF
https://fastly.jsdelivr.net/gh/$REPO@$REF
"
[ -n "${MC_MIRROR:-}" ] && MIRRORS="$MC_MIRROR"

fetch() {
    _name="$1"
    _dest="$2"
    _r=0
    while [ "$_r" -lt 2 ]; do
        _r=$(( _r + 1 ))
        for _m in $MIRRORS; do
            rm -f "$_dest"
            curl -L --connect-timeout 5 --max-time 45 -o "$_dest" "$_m/$_name" 2>/dev/null || true
            if [ -s "$_dest" ] && ! grep -qiE '^ *(<!doctype|<html|404:|429:|500:|503:|error|Couldn.t find|Failed to resolve|rate limit)' "$_dest"; then
                return 0
            fi
        done
        sleep 1
    done
    rm -f "$_dest"
    return 1
}

mkdir -p "$INSTALL_DIR" "$BIN_DIR"

# curl|sh 时 $0 不是真实文件，必须走在线下载，否则会误用当前目录里的同名文件
if [ -f "$0" ] && [ -f "$SOURCE_DIR/mcapp.py" ]; then
    echo "本地安装：$SOURCE_DIR"
    cp "$SOURCE_DIR/mcapp.py" "$INSTALL_DIR/mcapp.py"
    cp "$SOURCE_DIR/mc" "$BIN_DIR/mc"
else
    echo "在线安装：$REPO@$REF"
    fetch "mcapp.py" "$INSTALL_DIR/mcapp.py" || { echo "下载 mcapp.py 失败，换个网络再试" >&2; exit 1; }
    fetch "mc"       "$BIN_DIR/mc"           || { echo "下载 mc 启动器失败" >&2; exit 1; }
fi
chmod 755 "$BIN_DIR/mc" 2>/dev/null || true

# PATH 只加一次，且不动用户 profile 的其它内容
touch "$PROFILE"
if ! grep -Fq "$MARKER_BEGIN" "$PROFILE"; then
    {
        printf '\n%s\n' "$MARKER_BEGIN"
        printf 'export PATH="$HOME/bin:$PATH"\n'
        printf '%s\n' "$MARKER_END"
    } >> "$PROFILE"
fi

# 清掉旧版留下的东西
if [ -d "$LEGACY_DIR" ]; then
    rm -rf "$LEGACY_DIR"
    echo "已清理旧路径：$LEGACY_DIR"
fi
if [ -f "$LEGACY_PROFILE" ]; then
    awk -v begin="$MARKER_BEGIN" -v end="$MARKER_END" '
        $0 == begin { skip=1; next }
        $0 == end { skip=0; next }
        !skip { print }
    ' "$LEGACY_PROFILE" > "$LEGACY_PROFILE.tmp" && mv "$LEGACY_PROFILE.tmp" "$LEGACY_PROFILE"
fi

export PATH="$BIN_DIR:$PATH"

echo "MC Terminal Pack 装好了：$INSTALL_DIR"
echo "试试：mc bugs"
echo "      mc crash 309686"
echo "如果当前窗口还说 mc 找不到，敲："
echo "  export PATH=\"$BIN_DIR:\$PATH\""
