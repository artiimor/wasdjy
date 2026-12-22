# ttf-monaco-nerd-font-git (the title bar font) joined the WASDJY list: from the wasdjy repo, or AUR without it.
if repo_setup && sudo pacman -Sy --needed --noconfirm ttf-monaco-nerd-font-git; then :; else
	aur_install ttf-monaco-nerd-font-git
fi
