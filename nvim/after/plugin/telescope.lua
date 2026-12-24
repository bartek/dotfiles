local builtin = require('telescope.builtin')
vim.keymap.set('n', '<leader>ff', builtin.find_files, {})
vim.keymap.set('n', '<leader>fv', builtin.git_files, {})
vim.keymap.set('n', '<leader>fg', builtin.live_grep, {})
vim.keymap.set('n', '<leader>fG', function()
    local dir = vim.fn.expand('%:p:h')
    builtin.live_grep({
        cwd = dir ~= '' and dir or nil,
        prompt_title = 'Live Grep (' .. vim.fn.fnamemodify(dir, ':~:.') .. ')',
    })
end, { desc = 'Live grep in file dir' })
vim.keymap.set('n', '<leader>fb', builtin.buffers, {})
vim.keymap.set('n', '<leader>fh', builtin.help_tags, {})
vim.keymap.set('n', '<leader>/', builtin.current_buffer_fuzzy_find, {})
vim.keymap.set('n', 'gi', builtin.lsp_implementations, {})
vim.keymap.set('n', '<leader>ds', builtin.lsp_document_symbols, {})
vim.keymap.set('n', '<leader>ws', builtin.lsp_workspace_symbols, {})
vim.keymap.set('n', '<leader>xx', function()
    builtin.diagnostics { wrap_results = true, bufnr = 0 }
end)
