# Symlink dotfiles into $HOME.
#
# Each entry is <path in repo>:<path relative to $HOME>. `make sync` creates
# missing links and leaves correct ones alone. If something else is already in
# the way (e.g. pi created its own settings.json before the first sync), it is
# left untouched and make fails, listing it. `make force` moves each one to
# <name>.bak.<timestamp> and links the dotfiles version instead.

LINKS := \
	zsh/zshrc:.zshrc \
	zsh/aliases:.zsh/aliases \
	zsh/functions:.zsh/functions \
	zsh/p10k.zsh:.p10k.zsh \
	gitconfig:.gitconfig \
	gitignore_global:.gitignore \
	nvim:.config/nvim \
	rex:.config/rex \
	pi/agent/settings.json:.pi/agent/settings.json \
	pi/agent/mcp.json:.pi/agent/mcp.json \
	$(foreach f,$(wildcard util/*),$(f):.bin/$(notdir $(f)))

FORCE ?=

all: sync

sync:
	@skipped=""; stamp=$$(date +%Y%m%d%H%M%S); \
	for pair in $(LINKS); do \
		src="$(CURDIR)/$${pair%%:*}"; dst="$(HOME)/$${pair#*:}"; \
		if [ -L "$$dst" ] && [ "$$(readlink "$$dst")" = "$$src" ]; then \
			continue; \
		elif [ -e "$$dst" ] || [ -L "$$dst" ]; then \
			if [ -n "$(FORCE)" ]; then \
				mv "$$dst" "$$dst.bak.$$stamp" && echo "bak   $$dst -> $$dst.bak.$$stamp"; \
			else \
				skipped="$$skipped\n  $$dst"; continue; \
			fi; \
		fi; \
		mkdir -p "$$(dirname "$$dst")" && ln -s "$$src" "$$dst" && echo "link  $$dst -> $$src"; \
	done; \
	if [ -n "$$skipped" ]; then \
		printf "\nNOT LINKED, something else is already there:$$skipped\n\nInspect them, then run 'make force' to back them up and link.\n" >&2; \
		exit 1; \
	fi

force:
	@$(MAKE) --no-print-directory sync FORCE=1

# Remove only symlinks that point back into this repo.
clean:
	@for pair in $(LINKS); do \
		src="$(CURDIR)/$${pair%%:*}"; dst="$(HOME)/$${pair#*:}"; \
		if [ -L "$$dst" ] && [ "$$(readlink "$$dst")" = "$$src" ]; then \
			rm "$$dst" && echo "rm    $$dst"; \
		fi; \
	done

.PHONY: all clean sync force
