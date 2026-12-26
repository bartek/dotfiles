-- Rex config, ported from my Ghostty config.
-- Docs: https://docs.superlogical.com/rex/docs/customize/config
--
-- Rex doesn't watch this file. After editing, press cmd+s>r (or run
-- `rex config reload`). Check it with `rex config check` / `rex keymap`.

--------------------------------------------------------------------------------
-- Appearance
--
-- Font, theme, etc. are app settings, not config-file settings (rex.set only
-- covers resume rules today), so they're applied by running the actions behind
-- the Settings window. Run "Apply Dotfiles Settings" from the command palette,
-- or press cmd+s>r, which reloads this file and applies them.
--------------------------------------------------------------------------------

local settings = {
  -- font-family / font-size (font: `brew install --cask font-ioskeley-mono`)
  { "client.setting.terminal.typography.font", { value = "Ioskeley Mono" } },
  { "client.setting.terminal.typography.size", { value = 12 } },
  -- theme = tokyonight (always dark, like Ghostty with a single theme)
  { "client.setting.interface.appearance.scheme", { value = "dark" } },
  { "client.theme.change", { name = "tokyonight" } },
  -- window-colorspace = display-p3
  { "client.setting.terminal.colors.display_p3", { value = true } },
  -- copy-on-select = clipboard
  { "client.setting.terminal.selection.copy_on_select", { value = true } },
  -- shell-integration-features = no-title: name tabs after the program
  { "client.setting.terminal.titles.prefer_generated", { value = true } },
}

rex.action{
  name     = "apply_settings",
  title    = "Apply Dotfiles Settings",
  category = "Dotfiles",
  run      = function(ctx, args)
    for _, s in ipairs(settings) do
      rex.client.queue(s[1], s[2])
    end
  end,
}

rex.action{
  name     = "reload_and_apply",
  title    = "Reload Config and Apply Dotfiles Settings",
  category = "Dotfiles",
  run      = function(ctx, args)
    rex.client.queue("client.config.reload")
    for _, s in ipairs(settings) do
      rex.client.queue(s[1], s[2])
    end
  end,
}

--------------------------------------------------------------------------------
-- Keys (cmd+s is the prefix, like Ghostty's cmd+s>...)
--------------------------------------------------------------------------------

rex.bind("cmd+s>r", "reload_and_apply")             -- reload_config
rex.bind("cmd+s>x", "client.close")                 -- close_surface
rex.bind("cmd+s>n", "client.window.new")            -- new_window

-- tabs
rex.bind("cmd+s>c", "client.tab.new")               -- new_tab
rex.bind("cmd+s>shift+l", "client.tab.next")        -- next_tab
rex.bind("cmd+s>shift+h", "client.tab.previous")    -- previous_tab
rex.bind("cmd+s>,", "client.tab.move.backward")     -- move_tab:-1
rex.bind("cmd+s>.", "client.tab.move.forward")      -- move_tab:1

-- splits
rex.bind("ctrl+shift+\\", "pane.split.right")       -- new_split:right
rex.bind("ctrl+shift+-", "pane.split.down")         -- new_split:down
rex.bind("ctrl+shift+]", "pane.focus_next")         -- goto_split:next
rex.bind("ctrl+shift+[", "pane.focus_previous")     -- goto_split:previous
rex.bind("cmd+s>z", "pane.zoom")                    -- toggle_split_zoom
rex.bind("cmd+s>e", "pane.balance")                 -- equalize_splits

-- quick terminal
rex.bind("cmd+s>`", "client.quick_terminal.toggle") -- toggle_quick_terminal

-- shift+enter types a literal newline (Ghostty: text:\n), for agent TUIs
rex.bind("shift+enter", function(ctx, ev)
  rex.block.call("com.superlogical.terminal", "write", {
    block_id = ctx.block_id,
    data     = "\n",
  })
  return true
end)
