"""入口测试：`python -m gotify_client_cli` 和 --version 都要能跑。"""

from __future__ import annotations

import subprocess
import sys


class TestEntryPoint:
    def test_module_runs_and_reports_version(self):
        result = subprocess.run(
            [sys.executable, "-m", "gotify_client_cli", "--version"],
            capture_output=True,
            text=True,
            timeout=60,
        )
        assert result.returncode == 0, result.stderr
        assert "gotify-client-cli" in result.stdout
