"""
nex_fin.py - Thin RCTI v3.0 Orchestrator Shell (<= 150 LOC).
"""
from __future__ import annotations

import nex_fin_components as _comp

try:
    from nex_init.router import install_parent_proxy
    __getattr__, __dir__, __all__ = install_parent_proxy(globals(), __file__, __name__)
except ImportError:
    def __getattr__(name: str):
        return getattr(_comp, name)

    def __dir__():
        return sorted(set(globals().keys()) | set(getattr(_comp, "__all__", [])))

    __all__ = list(getattr(_comp, "__all__", []))

if __name__ == "__main__":
    _comp.main()
