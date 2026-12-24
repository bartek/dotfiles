# dotfiles

My dotfiles, largely a work in progress.

```
brew bundle

# copy/clean dotfiles to appropriate places
make

# open neovim: lazy.nvim bootstraps itself and installs the plugins
# pinned in nvim/lazy-lock.json. Or headless:
nvim --headless "+Lazy! restore" +qa
```

Download relevant nerdfont (JetBrains Mono SemiBold)

https://github.com/ryanoasis/nerd-fonts/tree/master/patched-fonts/JetBrainsMono/Ligatures/SemiBold
