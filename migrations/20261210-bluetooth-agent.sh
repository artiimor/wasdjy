# Bluetooth pairing agent (bt-agent, started in autostart.lua): the bar's pair() needs it
pacman -Q bluez-tools >/dev/null 2>&1 || sudo pacman -S --needed --noconfirm bluez-tools
