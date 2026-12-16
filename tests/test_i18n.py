# Languages: the i18n/*.json files are flat JSON English → translation, with the same
# %N placeholders, and every text translated in the code has its entry in es.json.
import ast
import json
import re

import pytest

from conftest import BIN, CONFIG, LIB, REPO

I18N_DIRS = [LIB / "i18n"]
JSONS = sorted(p for d in I18N_DIRS for p in d.glob("*.json"))

# Double-quoted literal, with escapes (\n, \")
STR = r'"((?:[^"\\\n]|\\.)*)"'


def rel(p):
    return str(p.relative_to(REPO))


def load(path):
    # Like json.load, but fails on duplicate keys (json keeps the last one)
    def pairs(items):
        keys = [k for k, _ in items]
        dup = {k for k in keys if keys.count(k) > 1}
        assert not dup, f"{rel(path)}: claves repetidas {sorted(dup)}"
        return dict(items)
    return json.loads(path.read_text(), object_pairs_hook=pairs)


def lines(path, comment):
    # The file without its comment lines (e.g. the user.lua examples)
    return "\n".join(l for l in path.read_text().splitlines() if not l.lstrip().startswith(comment))


# ── Texts translated in the code ──────────────────────

def is_python(path):
    return path.read_text().startswith("#!/usr/bin/env python3")


def python_texts():
    # tr("...") with a literal as first argument in the Python bin/ scripts and themelib.py
    out = set()
    for path in [*(p for p in sorted(BIN.glob("wasdjy-*")) if is_python(p)), LIB / "themelib.py"]:
        for node in ast.walk(ast.parse(path.read_text())):
            if (isinstance(node, ast.Call) and getattr(node.func, "id", None) == "tr"
                    and node.args and isinstance(node.args[0], ast.Constant)):
                out.add(node.args[0].value)
    return out


# The only text from the bash scripts that is still translated: install.sh (step 6) passes it to
# `themelib.py tr` to write the login clock format in the system language
CLOCK_FORMAT = "%A, %B %d  ·  %H:%M"


CASES = {
    "themes": (LIB / "i18n/es.json", python_texts() | {CLOCK_FORMAT}),
}


# ── Tests ────────────────────────────────────────────────────

@pytest.mark.parametrize("path", JSONS, ids=rel)
def test_json_plano(path):
    d = load(path)
    bad = [k for k, v in d.items() if not isinstance(k, str) or not isinstance(v, str)]
    assert not bad, f"{rel(path)}: valores que no son texto {bad}"
    empty = [k for k, v in d.items() if not v.strip()]
    assert not empty, f"{rel(path)}: traducciones vacías {empty}"


@pytest.mark.parametrize("path", JSONS, ids=rel)
def test_marcadores(path):
    marks = lambda s: sorted(set(re.findall(r"%\d+", s)))
    bad = [k for k, v in load(path).items() if marks(k) != marks(v)]
    assert not bad, f"{rel(path)}: los %N no coinciden en {bad}"


@pytest.mark.parametrize("case", CASES)
def test_textos_traducidos(case):
    path, texts = CASES[case]
    missing = sorted(texts - set(load(path)))
    assert not missing, f"{rel(path)}: faltan {missing}"


@pytest.mark.parametrize("case", CASES)
def test_sin_huerfanas(case):
    path, texts = CASES[case]
    orphans = sorted(set(load(path)) - texts)
    assert not orphans, f"{rel(path)}: entradas que no usa nadie {orphans}"
