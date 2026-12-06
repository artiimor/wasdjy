# First-run welcome and languages

A short wizard greets you on the first login after a fresh install: color theme and mode, language and keyboard, network, and the basic shortcuts. Separately, the whole desktop is translated at runtime from your system language.

- [First-run welcome](#first-run-welcome)
- [Languages](#languages)
- [Add a language](#add-a-language)
- [Related](#related)
- [If something doesn't work](#if-something-doesnt-work)

## First-run welcome

### Open it

It opens by itself while `~/.local/state/wasdjy/welcome` doesn't exist, once the desktop is ready. To open it again: *Welcome* in the system menu (**Super+M**; in Mac mode, the System popup in the bar), or:

```sh
qs ipc call welcome open
```

### Walk-through

Four pages. **Next**, **Back** and **Skip** are at the bottom, with a dot for each page.

1. **Welcome to wasdjy**: pick a color theme and a mode (Mac or Normal). The theme applies at once, and the wizard recolors itself as a preview. The mode applies only when you press **Finish**, because switching mode restarts Quickshell.

   ![Welcome page 1: color theme and mode](../screenshots/welcome-1.png)

2. **Language and keyboard**: pick a language and a keyboard layout, with a field to try typing. The layout applies at once. The language applies the next time you log in.

3. **Network**: shows whether you are online and opens the Wi-Fi and Bluetooth menus.

4. **Basic shortcuts**: the keys to remember.

   | Keys | Action |
   |---|---|
   | Super+Space | App launcher (Search in Mac mode) |
   | Super+Enter | Terminal |
   | Super+T | Color theme |
   | Super+Shift+T | Config (Mac mode / Normal mode) |
   | Super+M | System menu (Appearance in Mac mode) |
   | Super+/ | Shortcut cheat sheet |
   | Super+Esc | Power menu |

**Finish**, **Skip** and **Esc** all close the wizard and create the marker, so it doesn't show again. Only **Finish** applies the chosen mode.

### From a terminal

The wizard uses `wasdjy-welcome`:

```sh
wasdjy-welcome langs                      # LANG, name, 1 if current
wasdjy-welcome layouts                    # layout, variant, name, 1 if current
wasdjy-welcome layout es                  # or: wasdjy-welcome layout us altgr-intl
wasdjy-welcome lang es_ES.UTF-8           # applies from the next login
wasdjy-welcome done                       # create the marker: no more auto-open
```

The language list is the UTF-8 locales generated on your system (`locale -a`), with their native names. The layouts are: US (international AltGr), US, Spanish, Latin American, UK, French, German, Italian, Portuguese and Brazilian.

### What it writes

- Layout: `kb_layout` and `kb_variant` in `~/.config/hypr/config/inputs.lua`, then Hyprland reloads.
- Language: `~/.config/uwsm/env.d/locale` (`export LANG=...`), read by uwsm and Hyprland at login.
- Marker: `~/.local/state/wasdjy/welcome`. Existing installs get it from the update migration `20261129-welcome`, so they never see the wizard unless they ask for it.

## Languages

Everything is written in English and translated at runtime: the Quickshell bar, launcher and menus, macshell (Mac mode), the `wasdjy-*` scripts, `webapp`, and `install.sh`. Included for now: English and Spanish (`es`).

How the language is chosen:

- It is the first non-empty of `LC_ALL`, `LC_MESSAGES` and `LANG`, cut at the first `_`, `.` or `@` (`es_ES.UTF-8` gives `es`).
- Empty, `en`, `C` or `POSIX` means English.
- With no file for that language, or a string missing from it, the English text is shown.
- Dates follow your system locale (`LC_TIME`).

To change it, use the welcome wizard (page 2) or `wasdjy-welcome lang <LANG>`, then log out and in.

## Add a language

Copy the three `es.json` files to `<language>.json` (for example `fr.json`) and translate the values. Keep the keys (the English text) and the `%1`, `%2`... placeholders unchanged.

| Folder | Covers |
|---|---|
| `.config/quickshell/i18n/` | Bar, launcher, menus, notifications, lock screen |
| `.config/quickshell/macshell/i18n/` | Mac mode |
| `lib/i18n/` | `wasdjy-*` scripts, `webapp`, night light tooltip, `install.sh`, login screen clock format |

Then make sure the locale exists (`locale -a`), run `wasdjy-update`, and select it with `wasdjy-welcome lang fr_FR.UTF-8`. For the welcome wizard to show a native name for a new locale, add it to `LANG_NAMES` in `bin/wasdjy-welcome` (otherwise the raw locale code is shown). The repo has tests for the translations in `tests/test_i18n.py` (see [development](development.md)).

## Related

- [Themes, fonts and backgrounds](themes.md)
- [Modes](modes.md)
- [Customizing](customizing.md)
- [Keybindings](keybindings.md)
- [Install](install.md)

## If something doesn't work

- **The wizard doesn't open**: run `qs ipc call welcome open`.
- **My language isn't in the list**: only generated locales appear. Enable it in `/etc/locale.gen`, run `locale-gen`, and open the wizard again.
- **The language didn't change**: it applies from the next login. Check `~/.config/uwsm/env.d/locale`.
- **Part of the UI is still English**: that string has no translation in the `<language>.json` files; it falls back to English.
