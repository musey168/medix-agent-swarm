"""
Locate workspace config.py for LLM / Mem0 settings.

Search order:
1. Parent of medix-agent-swarm (monorepo layout: 医疗助手/config.py)
2. medix-agent-swarm itself (standalone GitHub repo layout)
"""
from __future__ import annotations

import sys
from pathlib import Path
from typing import Optional


def package_root() -> Path:
    """medix-agent-swarm directory (this file lives at package root)."""
    return Path(__file__).resolve().parent


def resolve_config_dir() -> Path:
    """Return the directory that should contain config.py."""
    pkg = package_root()
    for candidate in (pkg.parent, pkg):
        if (candidate / "config.py").exists():
            return candidate
    # Prefer parent in monorepo, else package root for standalone clones
    if (pkg.parent / "config.example.py").exists():
        return pkg.parent
    return pkg


def ensure_config_on_path() -> Path:
    """Insert config directory into sys.path and return it."""
    cfg_dir = resolve_config_dir()
    cfg_dir_str = str(cfg_dir)
    if cfg_dir_str not in sys.path:
        sys.path.insert(0, cfg_dir_str)
    return cfg_dir


def config_hint() -> str:
    cfg_dir = resolve_config_dir()
    example = cfg_dir / "config.example.py"
    target = cfg_dir / "config.py"
    if example.exists():
        return f"Copy {example} to {target} and fill in your API keys."
    return f"Create {target} (see config.example.py) or set environment variables."
