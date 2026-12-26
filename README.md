# dotfiles

My dotfiles, largely a work in progress.

```
brew bundle

# symlink dotfiles into $HOME (safe to re-run; `make clean` removes the links).
# Anything already in the way is reported as "skip" and left alone:
# move it aside and run `make` again.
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

Not tracked (machine-local / secrets): `~/.zshrc.local`, `~/.pi/agent/auth.json`,
`~/.pi/agent/mcp-auth.json`, `~/.pi/agent/trust.json`, `~/.pi/agent/sessions`.

Download relevant nerdfont (JetBrains Mono SemiBold)

https://github.com/ryanoasis/nerd-fonts/tree/master/patched-fonts/JetBrainsMono/Ligatures/SemiBold
