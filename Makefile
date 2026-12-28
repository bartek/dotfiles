# Symlink dotfiles into $HOME.
#
# Each entry is <path in repo>:<path relative to $HOME>. `make sync` creates
# missing links and leaves correct ones alone. If something else is already in
# the way (e.g. pi created its own settings.json before the first sync), it is
# left untouched and make fails, listing it. `make force` moves each one to
# <name>.bak.<timestamp> and links the dotfiles version instead.
#
# `make` also installs the keyboard-remap LaunchAgent and applies the key
# mapping (see util/keyboard-remap).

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

# Copied rather than linked: launchd can refuse symlinked agent plists.
AGENT     := com.bartek.keyboard-remap
AGENT_SRC := $(CURDIR)/launchd/$(AGENT).plist
AGENT_DST := $(HOME)/Library/LaunchAgents/$(AGENT).plist
GUI       := gui/$(shell id -u)
# Compiled helper the agent runs, see launchd/keyboard-remap-agent.c.
HELPER_SRC := $(CURDIR)/launchd/keyboard-remap-agent.c
HELPER     := $(HOME)/.bin/keyboard-remap-agent

all: sync keyboard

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
	@$(MAKE) --no-print-directory all FORCE=1

# Needs the Xcode Command Line Tools (xcode-select --install).
$(HELPER): $(HELPER_SRC)
	@mkdir -p "$(dir $@)"
	cc -O2 -Wall -o "$@" "$<"

# Install/refresh the LaunchAgent (only when the plist changed), then apply the
# mapping now. Needs sync first for ~/.bin/keyboard-remap.
keyboard: sync $(HELPER)
	@if ! cmp -s "$(AGENT_SRC)" "$(AGENT_DST)"; then \
		mkdir -p "$(dir $(AGENT_DST))"; \
		launchctl bootout $(GUI)/$(AGENT) 2>/dev/null || true; \
		cp "$(AGENT_SRC)" "$(AGENT_DST)" && echo "copy  $(AGENT_DST)"; \
		launchctl bootstrap $(GUI) "$(AGENT_DST)"; \
	fi
	@"$(HOME)/.bin/keyboard-remap"

# Remove only symlinks that point back into this repo, and the LaunchAgent.
# Active key mappings stay until reboot.
clean:
	@if [ -e "$(AGENT_DST)" ]; then \
		launchctl bootout $(GUI)/$(AGENT) 2>/dev/null || true; \
		rm "$(AGENT_DST)" && echo "rm    $(AGENT_DST)"; \
	fi
	@if [ -e "$(HELPER)" ]; then rm "$(HELPER)" && echo "rm    $(HELPER)"; fi
	@for pair in $(LINKS); do \
		src="$(CURDIR)/$${pair%%:*}"; dst="$(HOME)/$${pair#*:}"; \
		if [ -L "$$dst" ] && [ "$$(readlink "$$dst")" = "$$src" ]; then \
			rm "$$dst" && echo "rm    $$dst"; \
		fi; \
	done

.PHONY: all clean sync force keyboard
