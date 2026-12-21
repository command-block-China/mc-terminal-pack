# MC Terminal Pack

**A-Shell / iPadOS Minecraft 主题终端扩展包。**

跑一条 `curl | sh` 就能装，命令见下。

This repository contains an installable command-line extension for a-Shell. It provides Minecraft-style terminal interfaces and a museum of **visual-only** recreations of reported Minecraft Java Edition 26.3 snapshot bugs.

> Safety: the crash screens are theatrical terminal output only. This package does not launch Minecraft, trigger the actual bugs, modify worlds, exhaust memory, freeze the device, or crash a-Shell/iPadOS.

## 安装（a-Shell，一条命令）

不用下载 zip，直接：

```sh
curl -L https://command-block-china.github.io/mc-terminal-pack/install.sh | sh
```

装完敲 `mc bugs` 试试。

这条走不通（GitHub Pages 连不上）就换 jsDelivr：

```sh
curl -L https://cdn.jsdelivr.net/gh/command-block-China/mc-terminal-pack@main/install.sh | sh
```

当前窗口如果提示 `mc: not found`：

```sh
export PATH="$HOME/bin:$PATH"
```

新开的窗口会自动带上 PATH。

**离线装**：下载 zip 解压，`cd` 进去 `sh install.sh`。
**锁版本装**（CDN 缓存没刷新的情况）：

```sh
curl -L https://cdn.jsdelivr.net/gh/command-block-China/mc-terminal-pack@<提交号>/install.sh | MC_REF=<提交号> sh
```

安装做了什么：把程序放到 `~/.mc-terminal-pack/mcapp.py`，启动器放到 `~/bin/mc`，
在 `~/.profile` 里加一段带标记的 PATH（不动你原来 profile 的其它内容）。

## 命令

```sh
mc --help
mc --version
mc bugs
mc info 309686
mc crash 309686
mc crash 309394
mc crash 310382
mc crash 310917
mc crash 310540
mc crash 310590
mc crash 310315
mc crash 310319
mc crash 310543
mc crash 309872
```

Other terminal experiences:

```sh
mc debug
mc achievement
mc profiler
mc debugworld
mc loading
mc death
```

Crash report options:

```sh
mc crash 309686 --lang zh
mc crash 309686 --lang en
mc crash 309686 --delay 0.8
mc crash 309686 --no-color
```

`--delay` controls only the short visual pause and is clamped to 0–3 seconds.

## Uninstall

From the extracted repository folder, run:

```sh
sh uninstall.sh
```

The uninstaller removes only `~/Documents/.mc-terminal-pack`, `~/Documents/bin/mc`, and the marked PATH block inserted by the installer. It leaves unrelated files and profile content untouched.

## Included issue references

The pack currently includes these issue IDs from the previous project scope:

- MC-309686 — projectile outside world height limits
- MC-309394 — map item entity rendering
- MC-310382 — resource-pack shader include path
- MC-310917 — chunk generation / upgraded worlds
- MC-310540 — world-load noise definition
- MC-310590 — entity outline post effect
- MC-310315 — self-referencing slot source
- MC-310319 — spider post effect
- MC-310543 — platform-specific JVM access violation
- MC-309872 — platform-specific exclusive-fullscreen freeze

Each entry links to its Mojang issue page. Descriptions and affected snapshot ranges should be checked against the live issue tracker before making release claims. Some stack traces printed by this project are explicitly illustrative, not original Mojang logs.

**MC-313113 is intentionally omitted** because the earlier claim about it was not sufficiently verified.

## Repository layout

```text
mc-terminal-pack/
├── mc              # 启动器（装到 ~/bin/mc）
├── mcapp.py        # 全部命令的实现（装到 ~/.mc-terminal-pack/）
├── install.sh      # 本地装 / 在线装 两用
├── uninstall.sh
├── DEVELOPMENT.md
├── MODULES.md
├── LICENSE
└── README.md
```

> 说明：原包是 `lib/mcpack/app.py` 的目录结构，这里压成平铺（`mcapp.py`），
> 为的是能一键 `curl | sh` 安装、也能在网页上整包上传。功能与命令完全一致。

## 卸载

```sh
curl -L https://command-block-china.github.io/mc-terminal-pack/uninstall.sh | sh
```

只删 `~/.mc-terminal-pack`、`~/bin/mc` 和那段带标记的 PATH，别的东西不动。

## Development

See [DEVELOPMENT.md](DEVELOPMENT.md).

## License and trademarks

The project code is released under the MIT License. Minecraft, Minecraft Java Edition, Mojang, and Microsoft are trademarks of their respective owners. This is an unofficial fan-made project and is not affiliated with or endorsed by Mojang or Microsoft.
