#!/bin/sh
# mc — MC 终端扩展包（Minecraft 主题），中文版，单文件。
#
# 用法：放进 a-Shell 的 ~/bin，chmod +x，然后直接敲 mc
#   mkdir -p ~/bin && mv mc ~/bin/mc && chmod +x ~/bin/mc
exec python3 - "$@" <<'MC_PY_EOF'
#!/usr/bin/env python3
"""MC Terminal Pack: Minecraft 主题终端扩展（中文版）。

保留英文的只有：Bug 编号（MC-xxxxxx）、版本号、方块/群系 ID、堆栈与类名、官方链接。
"""
from __future__ import annotations
import argparse
import os
import shutil
import sys
import time
from datetime import datetime

VERSION = "1.2.0"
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
        "title": "抛射物越过世界高度上限导致崩溃",
        "version": "26.3 Snapshot 2–3",
        "severity": "游戏崩溃",
        "description": "被抛出的抛射物如果位于世界高度上限之外，可能让游戏直接崩溃。",
        "context": "抛射物实体更新 / 高度校验",
        "source": "https://bugs.mojang.com/browse/MC-309686",
    },
    "309394": {
        "title": "地图物品实体渲染崩溃",
        "version": "26.3 Snapshot 2–3",
        "severity": "游戏崩溃",
        "description": "开启「改进透明度」后渲染地图物品实体，可能让游戏崩溃。",
        "context": "地图物品实体渲染 / 透明管线",
        "source": "https://bugs.mojang.com/browse/MC-309394",
    },
    "310382": {
        "title": "资源包着色器 include 路径崩溃",
        "version": "26.3 Snapshot 5–6",
        "severity": "游戏崩溃",
        "description": "资源包里着色器的 include 路径有问题时，会让游戏崩溃。",
        "context": "资源包加载 / 着色器 include 解析",
        "source": "https://bugs.mojang.com/browse/MC-310382",
    },
    "310917": {
        "title": "旧存档升级后区块生成错乱",
        "version": "26.3 Snapshot 7–8",
        "severity": "世界数据问题",
        "description": "从旧版本升级上来的世界，可能出现区块生成异常。",
        "context": "世界升级 / 区块生成",
        "source": "https://bugs.mojang.com/browse/MC-310917",
    },
    "310540": {
        "title": "噪声定义导致世界加载崩溃",
        "version": "26.3 Snapshot 8",
        "severity": "世界加载崩溃",
        "description": "噪声（noise）定义配置出错时，加载世界的过程中会让游戏崩溃。",
        "context": "世界加载 / 噪声定义解析",
        "source": "https://bugs.mojang.com/browse/MC-310540",
    },
    "310590": {
        "title": "实体描边后处理崩溃",
        "version": "26.3 Snapshot 7",
        "severity": "游戏崩溃",
        "description": "重新进入世界时，实体描边后处理效果可能让游戏崩溃。",
        "context": "重新进入世界 / 实体描边后处理",
        "source": "https://bugs.mojang.com/browse/MC-310590",
    },
    "310315": {
        "title": "槽位来源自我引用崩溃",
        "version": "26.3 Snapshot 6",
        "severity": "游戏崩溃",
        "description": "槽位来源（slot source）引用自身时，一旦触发就会让游戏崩溃。",
        "context": "槽位来源调用 / 递归引用",
        "source": "https://bugs.mojang.com/browse/MC-310315",
    },
    "310319": {
        "title": "蜘蛛后处理效果崩溃",
        "version": "26.3 Snapshot 6",
        "severity": "游戏崩溃",
        "description": "蜘蛛相关的后处理效果被报告会导致游戏崩溃。",
        "context": "后处理效果应用",
        "source": "https://bugs.mojang.com/browse/MC-310319",
    },
    "310543": {
        "title": "特定 Boot Camp 显卡环境下 JVM 访问违例",
        "version": "26.3 Snapshot 8",
        "severity": "平台相关的 JVM 崩溃",
        "description": "在 Boot Camp / AMD 显卡的特定配置下，出现过 JVM 内存访问违例。",
        "context": "平台相关显卡驱动 / JVM",
        "source": "https://bugs.mojang.com/browse/MC-310543",
    },
    "309872": {
        "title": "独占全屏导致系统卡死",
        "version": "26.3 Snapshot 3–9",
        "severity": "平台相关的系统冻结",
        "description": "部分 AMD 显卡配置下，Windows 独占全屏出现过系统卡死。",
        "context": "Windows 独占全屏 / 显卡驱动",
        "source": "https://bugs.mojang.com/browse/MC-309872",
    },
}


def c(text, code, enabled=True):
    return f"{code}{text}{RESET}" if enabled else text


def clear():
    sys.stdout.write("\033[2J\033[H")
    sys.stdout.flush()


def list_bugs(no_color=False):
    print(c("Minecraft Java Edition · 严重 Bug 陈列馆", CYAN, not no_color))
    print(c(f"MC 终端扩展包 {VERSION}", GRAY, not no_color))
    print()
    for bug_id, bug in BUGS.items():
        print(f"MC-{bug_id}  [{bug['severity']}]")
        print(f"  {bug['title']} — {bug['version']}")
    print("\n所有崩溃画面都是终端里的视觉模拟，不会真的触发任何故障。")


def show_report(bug_id, delay=0.45, no_color=False):
    bug = BUGS.get(str(bug_id))
    if not bug:
        print(f"没有这个缺陷编号：MC-{bug_id}")
        print("敲 mc bugs 可以看内置的条目。")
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
        rows = [
            ("---- Minecraft 崩溃报告 ----", WHITE),
            ("", GRAY),
            ("时间: " + datetime.now().astimezone().strftime("%Y-%m-%d %H:%M:%S %Z"), GRAY),
            ("问题编号: MC-" + str(bug_id), WHITE),
            ("版本: " + bug["version"], GRAY),
            ("严重程度: " + bug["severity"], YELLOW),
            ("", GRAY),
            ("--- 问题描述 ---", WHITE),
            (bug["description"], GRAY),
            ("", GRAY),
            ("--- 模拟故障位置 ---", WHITE),
            (bug["context"], GRAY),
            ("", GRAY),
            ("--- 堆栈信息（演示用，非游戏原始日志）---", WHITE),
            ("java.lang.IllegalStateException: simulated failure", RED),
            ("    at net.minecraft.client.Minecraft.runTick(Minecraft.java: [演示行号])", GRAY),
            ("    at net.minecraft.client.main.Main.main(Main.java: [演示行号])", GRAY),
            ("", GRAY),
            ("官方问题页面: " + bug["source"], CYAN),
            ("", GRAY),
            ("安全提示：这是终端里的视觉模拟，没有启动或崩溃任何 Minecraft 进程。", GREEN),
            ("部分堆栈文字为演示内容，并非 Mojang 原始日志。", GRAY),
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
        print(f"没有这个缺陷编号：MC-{bug_id}")
        return 2
    print(f"MC-{bug_id}：{bug['title']}")
    for label, key in (("版本", "version"), ("严重程度", "severity"),
                       ("问题描述", "description"), ("故障位置", "context"),
                       ("官方页面", "source")):
        print(f"{label}: {bug[key]}")
    return 0


def pause_screen(title, lines):
    clear()
    print(c(title, CYAN))
    print("-" * min(72, shutil.get_terminal_size((80, 24)).columns))
    for line in lines:
        print(line)
    print("\n[仅为模拟 · 按回车返回]")
    try:
        input()
    except (KeyboardInterrupt, EOFError):
        pass
    return 0


HELP_TEXT = f"""mc — MC 终端扩展包 {VERSION}（Minecraft 主题）

用法：
  mc <命令> [参数]

命令：
  bugs                 列出内置的缺陷条目
  crash <编号> [选项]   显示一份模拟的崩溃报告
  info <编号>           查看某个缺陷的详情与官方链接
  debug                 F3 风格调试屏
  achievement           进度达成提示条
  profiler              性能分析摘要
  debugworld            方块状态测试网格
  loading               世界加载过程
  death                 死亡画面

crash 的选项：
  --delay <秒>    出画面前的等待时间，0 到 3，默认 0.45
  --no-color      关闭彩色
  --lang zh|en    已废弃，现在统一输出中文（仅为兼容旧命令保留）

其它：
  -h, --help      显示这条帮助
  --version       显示版本号

例子：
  mc bugs
  mc crash 309686
  mc crash 309872 --delay 2 --no-color
"""

HELP_BY_CMD = {
    "bugs": "用法：mc bugs\n\n列出 10 条内置的 Minecraft 缺陷模拟，显示编号、类型和影响版本。\n",
    "crash": """用法：mc crash <编号> [选项]

显示一份模拟的 Minecraft 崩溃报告。

参数：
  <编号>          缺陷编号，去掉 MC- 前缀，如 309686

选项：
  --delay <秒>    出画面前的等待时间，0 到 3，默认 0.45
  --no-color      关闭彩色
  --lang zh|en    已废弃，现在统一输出中文

例子：
  mc crash 309686
  mc crash 309872 --delay 2
""",
    "info": "用法：mc info <编号>\n\n查看某条缺陷的标题、版本、严重程度、描述和官方链接。\n",
    "debug": "用法：mc debug\n\n显示 F3 风格调试屏（坐标、区块、朝向、群系、帧率）。按回车返回。\n",
    "achievement": "用法：mc achievement\n\n显示一个「达成进度」提示条。按回车返回。\n",
    "profiler": "用法：mc profiler\n\n显示性能分析摘要（游戏刻 / 实体 / 渲染占比）。按回车返回。\n",
    "debugworld": "用法：mc debugworld\n\n显示方块状态测试网格（方块 ID 保留英文原名）。按回车返回。\n",
    "loading": "用法：mc loading\n\n显示世界加载过程的日志。按回车返回。\n",
    "death": "用法：mc death\n\n显示死亡画面。按回车返回。\n",
}


class Parser(argparse.ArgumentParser):
    """把参数错误提示也换成中文。"""

    def error(self, message):
        sys.stderr.write("参数有误。敲 mc --help 看用法。\n")
        raise SystemExit(2)


def build_parser():
    p = Parser(prog="mc", add_help=False)
    sub = p.add_subparsers(dest="command")

    sub.add_parser("bugs", add_help=False)

    inf = sub.add_parser("info", add_help=False)
    inf.add_argument("bug_id")

    crash = sub.add_parser("crash", add_help=False)
    crash.add_argument("bug_id")
    crash.add_argument("--delay", type=float, default=0.45)
    crash.add_argument("--lang", default="zh")
    crash.add_argument("--no-color", action="store_true")

    for name in ("debug", "achievement", "profiler", "debugworld", "loading", "death"):
        sub.add_parser(name, add_help=False)
    return p


def main(argv=None):
    argv = list(sys.argv[1:] if argv is None else argv)

    # 帮助与版本自己处理，这样提示文字能保持全中文
    if "-h" in argv or "--help" in argv:
        cmd = next((a for a in argv if a in HELP_BY_CMD), None)
        print(HELP_TEXT if cmd is None else HELP_BY_CMD[cmd])
        return 0
    if "--version" in argv:
        print(f"MC 终端扩展包 {VERSION}")
        return 0

    args = build_parser().parse_args(argv)
    cmd = args.command
    if cmd is None:
        print(HELP_TEXT)
        return 0
    if cmd == "bugs":
        list_bugs()
        return 0
    if cmd == "crash":
        return show_report(args.bug_id, args.delay, args.no_color)
    if cmd == "info":
        return info(args.bug_id)
    if cmd == "debug":
        return pause_screen("Minecraft F3 调试屏（模拟）", [
            "Minecraft Java Edition 26.3（模拟）",
            "坐标 XYZ: 128.500 / 72.000 / -43.250",
            "所在区块: 8 4 -3（区域坐标 8 4 13）",
            "朝向: 北（面向 Z 轴负方向）",
            "生物群系: minecraft:plains（平原）",
            "帧率: 120（模拟） | 内存占用: 42%（模拟）",
        ])
    if cmd == "achievement":
        return pause_screen("达成进度！", [
            "[石器时代]", "用你的新镐子挖一块石头",
            "", "进度提示条模拟。",
        ])
    if cmd == "profiler":
        return pause_screen("Minecraft 性能分析器（模拟）", [
            "总计 100.00%", "  游戏刻  62.40%", "    实体  24.10%",
            "    方块实体  8.30%", "  渲染  31.20%", "  其他  6.40%",
        ])
    if cmd == "debugworld":
        return pause_screen("调试世界 · 方块状态网格", [
            "[stone] [dirt] [grass_block] [sand]",
            "[glass] [water] [oak_log] [oak_leaves]",
            "[redstone_wire] [observer] [piston] [barrier]",
            "", "（方括号内为方块 ID，保留英文原名）",
            "静态预览；不会修改任何世界或文件。",
        ])
    if cmd == "loading":
        return pause_screen("正在加载世界（模拟）", [
            "[通过] 读取 level.dat", "[通过] 检查数据包",
            "[通过] 准备维度: minecraft:overworld（主世界）",
            "[通过] 加载区块元数据", "[通过] 初始化渲染器",
            "完成（100%）",
        ])
    if cmd == "death":
        return pause_screen("你死了！（模拟）", [
            "玩家从高处摔了下来。", "",
            "[重生]    [标题画面]", "", "没有改变任何游戏状态。",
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

MC_PY_EOF
