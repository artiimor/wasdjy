# Languages

The whole desktop is translated at runtime from your system language.

- [How it works](#languages)
- [Add a language](#add-a-language)
- [Related](#related)
- [If something doesn't work](#if-something-doesnt-work)

## Languages

Everything is written in English and translated at runtime: the lock screen, polkit dialog and battery warnings, and the Python `wasdjy-*` scripts (`wasdjy-theme`, `wasdjy-background`, `wasdjy-gaps`). The Bash scripts (`install.sh`, `wasdjy-update`, `wasdjy-doctor`…) are in English only, except the login clock format, which `install.sh` writes in the system language. The bar itself (wasdjy-bar) is in English only. Included for now: English and Spanish (`es`).

How the language is chosen:

- It is the first non-empty of `LC_ALL`, `LC_MESSAGES` and `LANG`, cut at the first `_`, `.` or `@` (`es_ES.UTF-8` gives `es`).
- Empty, `en`, `C` or `POSIX` means English.
- With no file for that language, or a string missing from it, the English text is shown.
- Dates follow your system locale (`LC_TIME`).

To change the language of the session only, write `export LANG=es_ES.UTF-8` in `~/.config/uwsm/env.d/locale`, then log out and in.
The keyboard layout is `kb_layout` in `~/.config/hypr/config/inputs.lua`.

## Add a language

Copy the two `es.json` files to `<language>.json` (for example `fr.json`) and translate the values. Keep the keys (the English text) and the `%1`, `%2`... placeholders unchanged.

| Folder | Covers |
|---|---|
| `lib/i18n/` | `wasdjy-*` scripts, `install.sh`, login screen clock format |

Then make sure the locale exists (`locale -a`), run `wasdjy-update`, and select it as above. The repo has tests for the translations in `tests/test_i18n.py` (see [development](development.md)).

## Related

- [Themes, fonts and backgrounds](themes.md)
- [Modes](modes.md)
- [Customizing](customizing.md)
- [Keybindings](keybindings.md)
- [Install](install.md)

## If something doesn't work

- **My locale is missing**: enable it in `/etc/locale.gen` and run `locale-gen`.
- **The language didn't change**: it applies from the next login. Check `~/.config/uwsm/env.d/locale`.
- **Part of the UI is still English**: that string has no translation in the `<language>.json` files; it falls back to English.
