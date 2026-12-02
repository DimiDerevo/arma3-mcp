"""Reading arma3_mcp.ini, the file the extension reads too, so both sides share one token."""

from __future__ import annotations

import secrets
from pathlib import Path

KEYS = ("host", "port", "token", "enabled", "allow_client")


def read_ini(path: Path) -> dict[str, str]:
    """key = value lines, # starts a comment; the same rules as load_config in src/bridge.cpp."""
    values: dict[str, str] = {}
    for line in path.read_text(encoding="utf-8", errors="replace").splitlines():
        line = line.split("#", 1)[0]
        if "=" not in line:
            continue
        key, value = (part.strip() for part in line.split("=", 1))
        if key in KEYS:
            values[key] = value
    return values


def write_new_token(path: Path) -> str:
    """Sets token = <random> in the ini (adds the line when there is none) and returns the token."""
    token = secrets.token_urlsafe(24)
    lines = path.read_text(encoding="utf-8").splitlines() if path.exists() else []
    out, done = [], False
    for line in lines:
        if not done and line.split("#", 1)[0].split("=", 1)[0].strip() == "token" and "=" in line.split("#", 1)[0]:
            out.append(f"token = {token}")
            done = True
        else:
            out.append(line)
    if not done:
        out.append(f"token = {token}")
    path.write_text("\n".join(out) + "\n", encoding="utf-8")
    return token
