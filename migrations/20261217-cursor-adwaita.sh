# The cursor is Adwaita now (wasdjy-cursor is gone): the greeter still asks for macOS.
# The files of ~/.config, ~/.icons and gsettings are rewritten by install.sh when copying.
if [[ -f /etc/greetd/regreet.toml ]] && grep -q '^cursor_theme_name = "macOS"' /etc/greetd/regreet.toml; then
	sudo sed -i 's/^cursor_theme_name = "macOS"/cursor_theme_name = "Adwaita"/' /etc/greetd/regreet.toml
fi
