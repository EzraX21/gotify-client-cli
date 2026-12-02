"""控制台入口：`gotify-client-cli` / `python -m gotify_client_cli` 都从这里进。"""

from __future__ import annotations

from .cli import app


def main() -> None:
    app()
