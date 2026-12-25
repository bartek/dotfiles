-- Visual-only git diff markers in the sign column (added / changed / deleted).
-- All mappings disabled: this is purely for display.
local diff = require('mini.diff')

diff.setup({
  view = {
    style = 'sign',
    signs = { add = '▒', change = '▒', delete = '▁' },
  },
  mappings = {
    apply = '',
    reset = '',
    textobject = '',
    goto_first = '',
    goto_prev = '',
    goto_next = '',
    goto_last = '',
  },
})

-- Show untracked (new, not ignored) files as fully "added".
-- The git source sets a nil reference when the file isn't in the index, which
-- hides all hunks. Swap that for an empty reference so every line is an add.
-- Once the file is `git add`ed the index version exists and this no-ops.
local set_ref_text = diff.set_ref_text
diff.set_ref_text = function(buf_id, text)
  if text == nil and vim.api.nvim_buf_is_valid(buf_id) then
    local path = vim.uv.fs_realpath(vim.api.nvim_buf_get_name(buf_id))
    if path then
      local res = vim.system(
        { 'git', 'check-ignore', '-q', '--', path },
        { cwd = vim.fs.dirname(path) }
      ):wait()
      -- exit 1 = in a repo and not ignored (0 = ignored, 128 = not a repo / .git internals)
      if res.code == 1 then text = '' end
    end
  end
  return set_ref_text(buf_id, text)
end

-- A brand-new buffer has no file on disk yet, so the git source can't attach.
-- Retry once it's been written.
vim.api.nvim_create_autocmd('BufWritePost', {
  group = vim.api.nvim_create_augroup('bartek_minidiff_new_file', { clear = true }),
  callback = function(ev)
    if vim.bo[ev.buf].buftype == '' and diff.get_buf_data(ev.buf) == nil then
      diff.enable(ev.buf)
    end
  end,
})
