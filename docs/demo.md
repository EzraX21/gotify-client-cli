# 演示 GIF 是怎么做的

GIF 里是**真机输出**（本地假 Gotify 只做占位）：asciinema 录终端，agg 转 GIF，
等宽字体用 [Maple Mono NF CN](https://github.com/subframe7536/maple-font)。

```bash
# 0) 下载字体（MapleMono-NF-CN.zip），解压到 ./fonts
# 1) 录一遍 README 里那 4 条命令
asciinema rec --cols 84 --rows 26 -c "bash demo.sh" demo.cast

# 2) 转 GIF
agg --font-dir fonts \
    --text-font-family "Maple Mono NF CN" \
    --emoji-font-family "Noto Color Emoji" \
    --fps-cap 12 --speed 1.15 \
    demo.cast docs/demo.gif
```

要点：

- 录之前先起本地假 Gotify（`tests/conftest.py` 里的 FakeGotify），否则会录到 Connection refused。
- `--fps-cap 12` 把 GIF 压在 300 KB 左右（pre-commit 上限 500 KB）。
- 演示只演成功路径，报错画面不要放进 GIF。
