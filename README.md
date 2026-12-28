# dotfiles

My dotfiles, largely a work in progress.

```
brew bundle

# symlink dotfiles into $HOME (safe to re-run; `make clean` removes the links).
# Run this BEFORE starting pi, nvim, etc. for the first time: if an app has
# already created its own config file, make fails and lists it. Check it, then
# `make force` moves it to <name>.bak.<timestamp> and links the dotfiles one.
# Also installs a LaunchAgent that applies util/keyboard-remap at login and
# whenever a keyboard attaches (hidutil key mappings, e.g. Caps Lock -> Escape).
# Its helper is compiled, so this needs the Xcode Command Line Tools.
make

# open neovim: lazy.nvim bootstraps itself and installs the plugins
# pinned in nvim/lazy-lock.json. Or headless:
nvim --headless "+Lazy! restore" +qa

# fzf zsh plugin (sourced by zshrc if present)
git clone https://github.com/unixorn/fzf-zsh-plugin ~/bin/fzf-zsh-plugin

# pi: settings.json (model, theme, packages) and mcp.json are linked into
# ~/.pi/agent. Packages listed in settings.json install on first start.
nvm install --lts
npm install -g @earendil-works/pi-coding-agent
pi   # then /login, and authorize MCP servers as prompted
```

Rex: `rex/init.lua` is linked to `~/.config/rex`. Font, theme and other app
settings can't live in the config file yet, so after the first launch press
`cmd+s` then `r` (or run "Apply Dotfiles Settings" from the command palette).

Not tracked (machine-local / secrets): `~/.zshrc.local`, `~/.pi/agent/auth.json`,
`~/.pi/agent/mcp-auth.json`, `~/.pi/agent/trust.json`, `~/.pi/agent/sessions`.

