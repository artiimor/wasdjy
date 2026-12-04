# lib/folders.py: the folder color picked for a theme and the generated icon theme.
import sys

from conftest import LIB, THEMES, load_theme

sys.path.insert(0, str(LIB))
import folders  # noqa: E402


def test_every_theme_gets_a_color():
    for name in THEMES:
        assert folders.closest(load_theme(name)["ui"]["accent"]) in folders.COLORS


def test_greys_and_hues():
    assert folders.closest("#d8d8d8") == "white"
    assert folders.closest("#c4a7e7") == "violet"
    assert folders.closest("#a7c080") == "green"


def test_build(tmp_path, monkeypatch):
    places = tmp_path / "icons/Papirus-Dark/48x48/places"
    places.mkdir(parents=True)
    (places.parents[1] / "index.theme").write_text(
        "[Icon Theme]\nName=x\n[48x48/places]\nSize=48\n")
    for f in ("folder-blue.svg", "folder-green.svg"):
        (places / f).write_text("")
    (places / "folder.svg").symlink_to("folder-blue.svg")
    monkeypatch.setattr(folders, "SYSTEM_ICONS", str(tmp_path / "icons"))
    monkeypatch.setattr(folders, "HOME", str(tmp_path))
    monkeypatch.setattr(folders, "load_theme", lambda: {"ui": {"accent": "#a7c080"}})
    name = folders.icon_theme("Papirus-Dark")
    assert name == "wasdjy-Papirus-Dark-green"
    link = tmp_path / ".local/share/icons" / name / "48x48/places/folder.svg"
    assert link.resolve().name == "folder-green.svg"


def test_build_mac(tmp_path, monkeypatch):
    places = tmp_path / ".local/share/icons/WhiteSur/places/scalable"
    places.mkdir(parents=True)
    (places.parents[1] / "index.theme").write_text(
        "[Icon Theme]\nName=x\n[places/scalable]\nSize=64\n")
    for f in ("folder.svg", "orange-folder.svg", "folder-red.svg"):
        (places / f).write_text("")
    (places / "default-folder.svg").symlink_to("folder.svg")
    monkeypatch.setattr(folders, "HOME", str(tmp_path))
    monkeypatch.setattr(folders, "load_theme", lambda: {"ui": {"accent": "#e68e0d"}})
    name = folders.icon_theme("Sur-Transparente")
    assert name == "wasdjy-Sur-Transparente-orange"
    new = tmp_path / ".local/share/icons" / name / "places/scalable"
    assert (new / "folder.svg").resolve().name == "orange-folder.svg"
    assert (new / "default-folder.svg").resolve().name == "orange-folder.svg"
    assert not (new / "folder-red.svg").exists()
    index = (new.parents[1] / "index.theme").read_text()
    assert "Inherits=Sur-Transparente,breeze,hicolor" in index
