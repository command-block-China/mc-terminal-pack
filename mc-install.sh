#!/bin/sh
# MC Terminal Pack 一键安装器（自包含版）
#
# 用法：curl -L <本文件地址> | sh
# 特点：整个程序都内嵌在本脚本里，装的过程不再访问任何网站。
#
# 可选环境变量：
#   MC_NO_PROFILE=1   不动 ~/.profile（自己手动加 PATH）
set -eu

if ! command -v python3 >/dev/null 2>&1; then
    echo "Error: 没找到 python3。先在 a-Shell 里装/启用 Python 3 再跑。" >&2
    exit 1
fi

HOME_DIR=${HOME:-.}
INSTALL_DIR="$HOME_DIR/.mc-terminal-pack"   # a-Shell 的 $HOME 就是「在 a-Shell 上/Documents」，别再拼 Documents
BIN_DIR="$HOME_DIR/bin"
PROFILE="$HOME_DIR/.profile"

MARKER_BEGIN="# >>> MC Terminal Pack >>>"
MARKER_END="# <<< MC Terminal Pack <<<"

mkdir -p "$INSTALL_DIR" "$BIN_DIR"

cat > "$INSTALL_DIR/mcapp.py" <<'MCAPP_EOF'
#!/usr/bin/env python3
"""MC Terminal Pack: Minecraft-themed terminal extras and safe bug-report simulations."""
from __future__ import annotations
import argparse
import os
import shutil
import sys
import time
from datetime import datetime
from pathlib import Path

VERSION = "1.1.0"
RESET = "\033[0m"
RED = "\033[91m"
DARK_RED = "\033[31m"
YELLOW = "\033[93m"
GREEN = "\033[92m"
CYAN = "\033[96m"
WHITE = "\033[97m"
GRAY = "\033[90m"

BUGS = {
    "309686": {
        "title": "Projectile outside world height limits",
        "version": "26.3 Snapshot 2–3",
        "severity": "Game crash",
        "description": "A thrown projectile outside the world height limits could crash the game.",
        "context": "Projectile entity tick / height validation",
        "source": "https://bugs.mojang.com/browse/MC-309686",
    },
    "309394": {
        "title": "Map item entity rendering crash",
        "version": "26.3 Snapshot 2–3",
        "severity": "Game crash",
        "description": "Rendering a map item entity with Improved Transparency enabled could crash the game.",
        "context": "Map item entity rendering / transparency pipeline",
        "source": "https://bugs.mojang.com/browse/MC-309394",
    },
    "310382": {
        "title": "Resource pack shader include path crash",
        "version": "26.3 Snapshot 5–6",
        "severity": "Game crash",
        "description": "A resource-pack shader include-path issue was reported to crash the game.",
        "context": "Resource pack application / shader include resolution",
        "source": "https://bugs.mojang.com/browse/MC-310382",
    },
    "310917": {
        "title": "Chunk generation corruption on upgraded worlds",
        "version": "26.3 Snapshot 7–8",
        "severity": "World data issue",
        "description": "A chunk-generation issue was reported in worlds upgraded from previous versions.",
        "context": "World upgrade / chunk generation",
        "source": "https://bugs.mojang.com/browse/MC-310917",
    },
    "310540": {
        "title": "World load crash from noise definition",
        "version": "26.3 Snapshot 8",
        "severity": "World load crash",
        "description": "A noise-definition configuration issue was reported to crash the game during world loading.",
        "context": "World loading / noise definition parsing",
        "source": "https://bugs.mojang.com/browse/MC-310540",
    },
    "310590": {
        "title": "Entity outline post-effect crash",
        "version": "26.3 Snapshot 7",
        "severity": "Game crash",
        "description": "An entity-outline post-effect issue was reported to crash the game when re-entering a world.",
        "context": "World re-entry / entity outline post effect",
        "source": "https://bugs.mojang.com/browse/MC-310590",
    },
    "310315": {
        "title": "Self-referencing slot source crash",
        "version": "26.3 Snapshot 6",
        "severity": "Game crash",
        "description": "A self-referencing slot-source issue was reported to crash the game when invoked.",
        "context": "Slot source invocation / recursive reference",
        "source": "https://bugs.mojang.com/browse/MC-310315",
    },
    "310319": {
        "title": "Spider post-effect crash",
        "version": "26.3 Snapshot 6",
        "severity": "Game crash",
        "description": "A spider post-effect issue was reported to crash the game.",
        "context": "Post-processing effect application",
        "source": "https://bugs.mojang.com/browse/MC-310319",
    },
    "310543": {
        "title": "JVM access violation on a specific Boot Camp GPU setup",
        "version": "26.3 Snapshot 8",
        "severity": "Platform-specific JVM crash",
        "description": "A platform-specific JVM access-violation issue was reported on a Boot Camp / AMD graphics configuration.",
        "context": "Platform-specific graphics driver / JVM",
        "source": "https://bugs.mojang.com/browse/MC-310543",
    },
    "309872": {
        "title": "Exclusive fullscreen system freeze",
        "version": "26.3 Snapshot 3–9",
        "severity": "Platform-specific system freeze",
        "description": "A Windows exclusive-fullscreen issue was reported on some AMD graphics configurations.",
        "context": "Windows exclusive fullscreen / graphics driver",
        "source": "https://bugs.mojang.com/browse/MC-309872",
    },
}

def c(text, code, enabled=True):
    return f"{code}{text}{RESET}" if enabled else text

def clear():
    sys.stdout.write("\033[2J\033[H")
    sys.stdout.flush()

def list_bugs(no_color=False):
    print(c("Minecraft Java Edition — Critical Bug Museum", CYAN, not no_color))
    print(c(f"MC Terminal Pack {VERSION}", GRAY, not no_color))
    print()
    for bug_id, bug in BUGS.items():
        print(f"MC-{bug_id}  [{bug['severity']}]")
        print(f"  {bug['title']} — {bug['version']}")
    print("\nAll crash effects are visual simulations; no fault is triggered.")

def show_report(bug_id, delay=0.45, lang="en", no_color=False):
    bug = BUGS.get(str(bug_id))
    if not bug:
        print(f"Unknown bug ID: MC-{bug_id}")
        print("Run `mc bugs` to list included entries.")
        return 2

    delay = max(0.0, min(float(delay), 3.0))
    use_color = not no_color
    clear()
    sys.stdout.write("\033[?25l")
    sys.stdout.flush()
    try:
        time.sleep(delay)
        clear()
        width = max(44, min(shutil.get_terminal_size((80, 24)).columns, 96))
        rule = "=" * width
        zh = lang == "zh"
        rows = [
            ("---- Minecraft 崩溃报告 ----" if zh else "---- Minecraft Crash Report ----", WHITE),
            ("", GRAY),
            (("时间: " if zh else "Time: ") + datetime.now().astimezone().strftime("%Y-%m-%d %H:%M:%S %Z"), GRAY),
            (("问题编号: " if zh else "Issue: ") + "MC-" + str(bug_id), WHITE),
            (("版本: " if zh else "Version: ") + bug["version"], GRAY),
            (("严重程度: " if zh else "Severity: ") + bug["severity"], YELLOW),
            ("", GRAY),
            ("--- 问题描述 ---" if zh else "--- Description ---", WHITE),
            (bug["description"], GRAY),
            ("", GRAY),
            ("--- 模拟故障上下文 ---" if zh else "--- Simulated failure context ---", WHITE),
            (bug["context"], GRAY),
            ("", GRAY),
            ("--- Stack trace (illustrative, not original game output) ---", WHITE),
            ("java.lang.IllegalStateException: simulated failure", RED),
            ("    at net.minecraft.client.Minecraft.runTick(Minecraft.java: [illustrative])", GRAY),
            ("    at net.minecraft.client.main.Main.main(Main.java: [illustrative])", GRAY),
            ("", GRAY),
            (("官方问题页面: " if zh else "Issue reference: ") + bug["source"], CYAN),
            ("", GRAY),
            ("这是安全的终端视觉模拟；没有启动或崩溃任何 Minecraft 进程。" if zh
             else "SAFE SIMULATION: no Minecraft process, terminal app, or operating system was crashed.", GREEN),
            ("部分堆栈文字为演示内容，并非 Mojang 原始日志。" if zh
             else "Some stack-trace text is illustrative, not Mojang's original log.", GRAY),
        ]
        print(c(rule, DARK_RED, use_color))
        for text, shade in rows:
            print(c(text, shade, use_color))
        print(c(rule, DARK_RED, use_color))
    finally:
        sys.stdout.write("\033[?25h" + RESET)
        sys.stdout.flush()
    return 0

def info(bug_id):
    bug = BUGS.get(str(bug_id))
    if not bug:
        print(f"Unknown bug ID: MC-{bug_id}")
        return 2
    print(f"MC-{bug_id}: {bug['title']}")
    for key in ("version", "severity", "description", "context", "source"):
        print(f"{key}: {bug[key]}")
    return 0

def pause_screen(title, lines):
    clear()
    print(c(title, CYAN))
    print("-" * min(72, shutil.get_terminal_size((80, 24)).columns))
    for line in lines:
        print(line)
    print("\n[Simulation only — press Enter to return]")
    try:
        input()
    except (KeyboardInterrupt, EOFError):
        pass
    return 0

def build_parser():
    p = argparse.ArgumentParser(prog="mc", description="Minecraft-themed a-Shell terminal extension")
    p.add_argument("--version", action="version", version=f"MC Terminal Pack {VERSION}")
    sub = p.add_subparsers(dest="command")

    sub.add_parser("bugs", help="list included Minecraft bug simulations")

    crash = sub.add_parser("crash", help="show a simulated Minecraft crash report")
    crash.add_argument("bug_id")
    crash.add_argument("--delay", type=float, default=0.45)
    crash.add_argument("--lang", choices=("en", "zh"), default="en")
    crash.add_argument("--no-color", action="store_true")

    inf = sub.add_parser("info", help="show details and reference for a bug")
    inf.add_argument("bug_id")

    sub.add_parser("debug", help="show an F3-style debug screen")
    sub.add_parser("achievement", help="show an advancement toast")
    sub.add_parser("profiler", help="show a profiler-style summary")
    sub.add_parser("debugworld", help="show a block-state test grid")
    sub.add_parser("loading", help="show a world-loading simulation")
    sub.add_parser("death", help="show a death-screen simulation")
    return p

def main(argv=None):
    args = build_parser().parse_args(argv)
    cmd = args.command
    if cmd == "bugs":
        list_bugs()
        return 0
    if cmd == "crash":
        return show_report(args.bug_id, args.delay, args.lang, args.no_color)
    if cmd == "info":
        return info(args.bug_id)
    if cmd == "debug":
        return pause_screen("Minecraft F3 Debug Screen (simulation)", [
            "Minecraft Java Edition 26.3 (simulated)",
            "XYZ: 128.500 / 72.000 / -43.250",
            "Chunk: 8 4 -3 [8 4 13 in region]",
            "Facing: north (Towards negative Z)",
            "Biome: minecraft:plains",
            "FPS: 120 (simulated) | Memory: 42% (simulated)",
        ])
    if cmd == "achievement":
        return pause_screen("Advancement Made!", [
            "[Stone Age]", "Mine stone with your new pickaxe",
            "", "Advancement toast simulation.",
        ])
    if cmd == "profiler":
        return pause_screen("Minecraft Profiler (simulation)", [
            "root 100.00%", "  tick  62.40%", "    entities  24.10%",
            "    blockEntities  8.30%", "  render  31.20%", "  other  6.40%",
        ])
    if cmd == "debugworld":
        return pause_screen("Debug World — Block State Grid", [
            "[stone] [dirt] [grass_block] [sand]",
            "[glass] [water] [oak_log] [oak_leaves]",
            "[redstone_wire] [observer] [piston] [barrier]",
            "", "Static preview; no world or files are modified.",
        ])
    if cmd == "loading":
        return pause_screen("Loading world (simulation)", [
            "[OK] Reading level.dat", "[OK] Checking data packs",
            "[OK] Preparing dimension: minecraft:overworld",
            "[OK] Loading chunk metadata", "[OK] Initializing renderer",
            "Done (100%)",
        ])
    if cmd == "death":
        return pause_screen("You Died! (simulation)", [
            "The player fell from a high place.", "",
            "[Respawn]    [Title Screen]", "", "No game state is changed.",
        ])
    build_parser().print_help()
    return 0

if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except KeyboardInterrupt:
        try:
            sys.stdout.write("\033[?25h" + RESET + "\n")
            sys.stdout.flush()
        except Exception:
            pass
        raise SystemExit(130)
    except BrokenPipeError:
        # 被 head / less 截断时安静退出，别甩堆栈（顺手把光标放回来）
        try:
            sys.stdout = open(os.devnull, "w")
        except Exception:
            pass
        raise SystemExit(0)
MCAPP_EOF

cat > "$BIN_DIR/mc" <<'MC_LAUNCHER_EOF'
#!/bin/sh
# MC Terminal Pack launcher
MC_PACK_HOME="${MC_PACK_HOME:-$HOME/.mc-terminal-pack}"
exec python3 "$MC_PACK_HOME/mcapp.py" "$@"
MC_LAUNCHER_EOF

chmod 755 "$BIN_DIR/mc" 2>/dev/null || true
chmod 644 "$INSTALL_DIR/mcapp.py" 2>/dev/null || true

# 旧版把东西装到了 $HOME/Documents/... ，顺手清掉
if [ -d "$HOME_DIR/Documents/.mc-terminal-pack" ]; then
    rm -rf "$HOME_DIR/Documents/.mc-terminal-pack"
    echo "已清理旧路径：$HOME_DIR/Documents/.mc-terminal-pack"
fi
if [ -f "$HOME_DIR/Documents/.profile" ]; then
    awk -v begin="$MARKER_BEGIN" -v end="$MARKER_END" '
        $0 == begin { skip=1; next }
        $0 == end { skip=0; next }
        !skip { print }
    ' "$HOME_DIR/Documents/.profile" > "$HOME_DIR/Documents/.profile.tmp" \
        && mv "$HOME_DIR/Documents/.profile.tmp" "$HOME_DIR/Documents/.profile"
fi

if [ "${MC_NO_PROFILE:-0}" != "1" ]; then
    touch "$PROFILE"
    if ! grep -Fq "$MARKER_BEGIN" "$PROFILE"; then
        {
            printf '\n%s\n' "$MARKER_BEGIN"
            printf 'export PATH="$HOME/bin:$PATH"\n'
            printf '%s\n' "$MARKER_END"
        } >> "$PROFILE"
    fi
fi

echo "MC Terminal Pack 装好了：$INSTALL_DIR"
echo "现在这条命令就能用："
echo "  $BIN_DIR/mc bugs"
echo "新开一个 a-Shell 窗口，直接敲 mc 就行。"
