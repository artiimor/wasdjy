BAR := .config/quickshell/wasdjy-bar

.PHONY: bar-pull

# Pull the bar subtree; stashes local changes first (subtree refuses a dirty tree)
# and copies it to the live system (Quickshell reloads on save)
bar-pull:
	@dirty=$$(git status --porcelain --untracked-files=no); \
	[ -z "$$dirty" ] || git stash; \
	git subtree pull --prefix=$(BAR) wasdjy-bar main --squash; \
	rc=$$?; \
	[ -z "$$dirty" ] || git stash pop; \
	[ $$rc -ne 0 ] || rsync -a --delete $(BAR)/ $(HOME)/.config/quickshell/wasdjy-bar/; \
	exit $$rc
