"""PyInstaller 打包入口。

`python -m gotify_client_cli` 也能跑，但 PyInstaller 需要一个具体的脚本文件当入口，
所以单独放一个极薄的 launcher，避免把包里的模块当成主脚本。
"""

from gotify_client_cli._entry import main

if __name__ == "__main__":
    main()
