# Symlink dotfiles into $HOME.
#
# Each entry is <path in repo>:<path relative to $HOME>. `make sync` creates
# missing links, leaves correct ones alone, and warns (without touching
# anything) when a real file is already in the way. Move it aside and re-run.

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

all: sync

sync:
	@for pair in $(LINKS); do \
		src="$(CURDIR)/$${pair%%:*}"; dst="$(HOME)/$${pair#*:}"; \
		if [ -L "$$dst" ] && [ "$$(readlink "$$dst")" = "$$src" ]; then \
			continue; \
		elif [ -e "$$dst" ] || [ -L "$$dst" ]; then \
			echo "skip  $$dst (exists, not linked to dotfiles)"; \
		else \
			mkdir -p "$$(dirname "$$dst")" && ln -s "$$src" "$$dst" && echo "link  $$dst -> $$src"; \
		fi; \
	done

# Remove only symlinks that point back into this repo.
clean:
	@for pair in $(LINKS); do \
		src="$(CURDIR)/$${pair%%:*}"; dst="$(HOME)/$${pair#*:}"; \
		if [ -L "$$dst" ] && [ "$$(readlink "$$dst")" = "$$src" ]; then \
			rm "$$dst" && echo "rm    $$dst"; \
		fi; \
	done

.PHONY: all clean sync
