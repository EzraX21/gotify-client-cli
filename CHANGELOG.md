# Changelog

本项目遵循 [语义化版本](https://semver.org/lang/zh-CN/)，格式参考 [Keep a Changelog](https://keepachangelog.com/zh-CN/1.1.0/)。

## [0.2.2] - 2026-12-02

### 变更

- Release 只提供 Linux x64、Windows x64、macOS Apple Silicon 三个平台的产物，
  不再构建 macOS Intel。`install.sh` 在 Intel Mac 上会提示改用源码安装。

## [0.2.1] - 2026-12-02

### 修复

- Release 的 macOS Intel 产物改用 `macos-15-intel` runner。原来的 `macos-13`
  已从 GitHub runner 列表移除，任务会一直排队不执行。
- Release notes 自动生成。

## [0.2.0] - 2026-12-02

从 `gotify-client` 0.1.x 中拆出命令行工具，成为独立项目。
命令行功能（`send` / `config` / `health` / `test` / `profiles`、rich/plain 渲染、
管道输入、静默模式）与之前一致，另有两项新功能。

### 变更

- 独立成项目 `gotify-client-cli`，依赖核心库 `gotify-client>=0.2.0`。
- 提供两个控制台命令：`gotify-client`（兼容老名字）与 `gotify-client-cli`。
- **不发布到 PyPI**：Release 直接提供 Linux / Windows / macOS（x64 与 arm64）
  的单文件可执行程序，下载即用，不需要装 Python。
- 提供一键安装脚本：Linux/macOS `curl -fsSL .../install.sh | sh`，
  Windows `irm .../install.ps1 | iex`，自动识别平台、校验 SHA256、装进 PATH。

### 新增

- `send -f/--file`：直接从 UTF-8 文件读取消息正文（`-f -` 等价于管道输入）。
- 多服务器 profile：`config --profile` 保存命名配置，`send/test/health --profile`
  或环境变量 `GOTIFY_PROFILE` 选用，`profiles` 子命令列出（不显示 token）。
