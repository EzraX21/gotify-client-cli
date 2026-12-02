# gotify-client-cli

[![PyPI](https://img.shields.io/pypi/v/gotify-client-cli.svg)](https://pypi.org/project/gotify-client-cli/)
[![CI](https://github.com/EzraX21/gotify-client-cli/actions/workflows/ci.yml/badge.svg)](https://github.com/EzraX21/gotify-client-cli/actions/workflows/ci.yml)
[![License](https://img.shields.io/github/license/EzraX21/gotify-client-cli.svg)](https://github.com/EzraX21/gotify-client-cli/blob/main/LICENSE)

**gotify-client** 的命令行工具：Typer + Rich 做的彩色终端界面，支持 Markdown、点击跳转、
文件发送、多服务器 Profile、静默模式。

核心推送逻辑在独立项目 **[gotify-client](https://github.com/EzraX21/gotify-client)**（零第三方依赖）。

## 🎬 演示

![gotify-client-cli 终端演示](docs/demo.gif)

上面这 4 步都是真实运行：

1. `send`：发一条高优先级通知，卡片里能看到消息 ID、标题、优先级和正文。
2. 管道输入：`echo ... | gotify-client-cli send`，适合 cron / 监控脚本。
3. `send -f report.md -m`：把整个 Markdown 文件当正文发出去，按 Markdown 渲染。
4. `profiles`：列出配置好的多套服务器，只显示名字和地址，不显示 token。

## 📦 安装

```bash
# 推荐：作为独立命令行工具安装
uv tool install gotify-client-cli

# 或用 pip
pip install gotify-client-cli
```

> 只想在 Python 代码里发推送？装核心库 `pip install gotify-client` 就够了，不需要本包。

## ⚙️ 配置

```bash
# 交互式保存服务器地址与 App Token（token 输入时隐藏，存 ~/.gotify-client.json，权限 0600）
gotify-client config
```

也可以用环境变量：

```bash
export GOTIFY_URL="https://gotify.example.com"
export GOTIFY_TOKEN="A1b2C3d4E5f6G7h"
export GOTIFY_STYLE="rich"   # rich（默认卡片）或 plain（原生彩色）
```

## 🖥️ 常用命令

```bash
gotify-client --help
gotify-client --version

# 发送
gotify-client send "备份任务已顺利完成"
gotify-client send "**警告**：磁盘剩余空间不足 10%" -t "服务器监控" -p 9 -m -u "https://example.com"

# 从文件读正文（UTF-8；-f - 等价于管道）
gotify-client send -f report.md -t "每日报告" -m

# 管道 + 静默（适合 Crontab）
df -h | gotify-client send -t "磁盘空间报告" -p 4
0 2 * * * /usr/local/bin/backup.sh && gotify-client send "每日备份完成" -q

# 健康检查（/health 不需要 token）
gotify-client health

# 发一条测试通知
gotify-client test
```

## 🔀 多服务器 Profile

```bash
gotify-client config --profile prod
gotify-client config --profile home
gotify-client profiles                  # 只显示名字和服务器，不显示 token

gotify-client send "上线了" --profile prod
gotify-client health --profile home
export GOTIFY_PROFILE=prod              # 也可以固定默认 profile
```

优先级：命令行显式参数 > 环境变量 > 所选 profile > 顶层默认配置。

## 📋 `send` 参数

| 参数 | 简写 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| `message` | - | 必填（或管道/`-f`） | 消息正文 |
| `--file` | `-f` | - | 从 UTF-8 文件读取正文，与位置参数互斥；`-` 表示 stdin |
| `--title` | `-t` | 配置 / `"系统通知"` | 消息标题 |
| `--priority` | `-p` | 配置 / `5` | 优先级 `0`~`10` |
| `--markdown` | `-m` | `False` | 启用 Markdown 渲染 |
| `--url` | `-u` | - | 点击通知跳转的链接 |
| `--style` | `-s` | `"rich"` | `rich`（卡片）或 `plain`（原生彩色） |
| `--quiet` | `-q` | `False` | 成功时零输出，失败写 stderr |
| `--server` / `--token` | - | 环境变量 / 配置 | 临时覆盖 |
| `--profile` | - | `GOTIFY_PROFILE` | 使用命名 profile |

## 🔒 安全

- Token 存在 `~/.gotify-client.json`，权限强制 `0600`（写 600 临时文件 + 原子替换）。
- **不跟随 HTTP 重定向**：3xx 会直接报错，避免 `X-Gotify-Key` 被带到重定向目标。
- 终端输出对消息内容做了 rich markup 转义，消息里的 `[/]`、`[bold]` 不会被当成样式。

## 🧪 测试

```bash
uv sync --all-extras
uv run pytest -q
```

用 `http.server` 起本地假 Gotify，覆盖各子命令、渲染、重定向不泄漏 token、
文件输入、多 profile、GBK 终端等，不依赖外网。

## 📄 许可证

MIT，详见 [LICENSE](LICENSE)。
