"""Python lit configuration for CoreDSL integration checks."""

from __future__ import annotations

import os
from pathlib import Path
import sys

import lit.formats


config.name = "CoreDSL integration"
config.test_format = lit.formats.ShTest(execute_external=True)
config.suffixes = [".test"]

repository_root = Path(__file__).resolve().parents[2]
workspace_root = repository_root.parent
pythonpath = [str(workspace_root), str(workspace_root / "OpenHLS")]
if existing := config.environment.get("PYTHONPATH"):
    pythonpath.append(existing)
config.environment["PYTHONPATH"] = os.pathsep.join(pythonpath)
config.substitutions.append(("%python", sys.executable))
