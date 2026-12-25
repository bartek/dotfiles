-- Visual-only git diff markers in the sign column (added / changed / deleted).
-- All mappings disabled: this is purely for display.
require('mini.diff').setup({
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
