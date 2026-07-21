"""Compatibility shim for source-tree imports during the src-layout migration."""

from pathlib import Path

_SRC_PACKAGE = Path(__file__).parent / "src" / "coredsl"
if _SRC_PACKAGE.is_dir():
    __path__.append(str(_SRC_PACKAGE))

from .api import *
from .api import __all__
