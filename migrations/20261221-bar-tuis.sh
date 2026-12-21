# The bar's TUIs: spotatui-bin and wasdjy-qmltermwidget (qmltermwidget + the wasdjy color schemes)
# joined the WASDJY list: from the wasdjy repo, or AUR without it (the latter only has spotatui-bin).
pkgs=(wasdjy-qmltermwidget spotatui-bin)
if repo_setup && sudo pacman -Sy --needed --noconfirm "${pkgs[@]}"; then :; else
	sudo pacman -S --needed --noconfirm qmltermwidget
	aur_install spotatui-bin
fi
