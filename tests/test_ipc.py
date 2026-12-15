# Quickshell IPC: every `qs ipc call <target> <function>` in the repo has its
# `IpcHandler { target: "<target>" ... function <function>(` in the config it goes to.
#
# Which calls are found (regex, no real parsing; comment lines are skipped):
#   - Text: `qs ipc call <target> <function>` (Lua, hypr conf, bash, QML).
#   - Lists: ["qs", "ipc", "call", ...] (QML and Python): their literals are joined
#     with spaces and checked as text.
#   - binds.lua: `shellCmd("<target> <function>", "<own command>")` (the own command is
#     found by the text case).
# Calls whose function is a variable are skipped (e.g. `"launcher", mode`).
import re
from pathlib import Path

import pytest

from conftest import CONFIG, REPO

# The handlers live in wasdjy-bar (its own repo, cloned by bin/wasdjy-bar-sync)
BAR = Path.home() / ".local/share/wasdjy-bar"

FILES = sorted({*CONFIG.glob("hypr/**/*.lua"), *CONFIG.glob("hypr/*.conf"),
                *(p for p in (CONFIG / "themes").iterdir() if p.is_file() and p.suffix != ".md"),
                REPO / "lib/themelib.py"})

CALL = re.compile(r"\bqs ipc call (\w+) (\w+)")
LIST = re.compile(r'\[\s*"qs"\s*,[^\]]*\]')
LUA_CALL = re.compile(r'shellCmd\("(\w+) (\w+)')


def calls():
    # (file, target, function) of each call
    out = []
    for path in FILES:
        text = "\n".join(l for l in path.read_text().splitlines()
                         if not l.lstrip().startswith(("//", "#", "--")))
        cmds = [text] + [" ".join(re.findall(r'"([^"]*)"', m)) for m in LIST.findall(text)]
        for cmd in cmds:
            out += [(path, t, f) for t, f in CALL.findall(cmd)]
        out += [(path, t, f) for t, f in LUA_CALL.findall(text)]
    return out


def handlers(qmls):
    # target -> functions of the IpcHandlers in those QML files (block by brace counting)
    out = {}
    for path in qmls:
        text = path.read_text()
        for m in re.finditer(r"\bIpcHandler\s*\{", text):
            depth, i = 0, m.end() - 1
            for i in range(i, len(text)):
                depth += {"{": 1, "}": -1}.get(text[i], 0)
                if depth == 0:
                    break
            block = text[m.end():i]
            target = re.search(r'target:\s*"(\w+)"', block).group(1)
            out.setdefault(target, set()).update(re.findall(r"\bfunction (\w+)\s*\(", block))
    return out


def test_ipc_calls():
    if not BAR.is_dir():
        pytest.skip("wasdjy-bar is not cloned (run bin/wasdjy-bar-sync)")
    root = handlers(BAR.glob("**/*.qml"))
    found = calls()
    # If the regex breaks, don't pass without checking anything
    assert found, found
    bad = [f"{p.relative_to(REPO)}: {t} {f}"
           for p, t, f in found if f not in root.get(t, ())]
    assert not bad, "llamadas IPC sin IpcHandler:\n" + "\n".join(bad)
