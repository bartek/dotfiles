-- gopls only loads files that match its build flags, so a file behind a custom
-- tag (//go:build debug) belongs to no package and every request on it fails
-- with "no package metadata". When such a file is entered, switch gopls' -tags
-- so the file is included; gopls reloads the workspace with the new flags.
--
-- :GoTags shows the current tags, :GoTags a,b sets them, :GoTags! clears them.

-- Constraint terms that come from the toolchain rather than -tags.
local implicit = {
    ignore = true, cgo = true, unix = true, gc = true, gccgo = true,
    aix = true, android = true, darwin = true, dragonfly = true, freebsd = true,
    hurd = true, illumos = true, ios = true, js = true, linux = true,
    netbsd = true, openbsd = true, plan9 = true, solaris = true, wasip1 = true,
    windows = true,
    ['386'] = true, amd64 = true, arm = true, arm64 = true, loong64 = true,
    mips = true, mipsle = true, mips64 = true, mips64le = true, ppc64 = true,
    ppc64le = true, riscv64 = true, s390x = true, wasm = true,
}

local tags = {}

local function gopls_clients()
    return vim.lsp.get_clients({ name = 'gopls' })
end

local function tag_list()
    local list = vim.tbl_keys(tags)
    table.sort(list)
    return list
end

local function apply()
    local list = tag_list()
    local flags = #list > 0 and { '-tags=' .. table.concat(list, ',') } or {}
    for _, client in ipairs(gopls_clients()) do
        client.settings = vim.tbl_deep_extend('force', client.settings or {}, {
            gopls = { buildFlags = flags },
        })
        client:notify('workspace/didChangeConfiguration', { settings = client.settings })
    end
    vim.notify('gopls build tags: ' .. (#list > 0 and table.concat(list, ',') or '(none)'))
end

-- Returns the //go:build expression of buf, or nil. The constraint must come
-- before the package clause.
local function build_constraint(buf)
    for _, line in ipairs(vim.api.nvim_buf_get_lines(buf, 0, 50, false)) do
        local expr = line:match('^//go:build%s+(.+)$')
        if expr then
            return expr
        end
        if line:match('^package%s') then
            return nil
        end
    end
end

-- Adds the tags the constraint asks for and drops the ones it negates. Exact
-- for the usual "tag" / "!tag" forms; for anything with || it may enable more
-- than strictly needed, which still includes the file.
local function satisfy(expr)
    local changed = false
    for neg, name in expr:gmatch('(!?)%s*([%w_.]+)') do
        if not implicit[name] and not name:match('^go1%.%d+$') then
            local want = neg == ''
            if (tags[name] == true) ~= want then
                tags[name] = want or nil
                changed = true
            end
        end
    end
    return changed
end

vim.api.nvim_create_autocmd({ 'BufEnter', 'LspAttach' }, {
    group = vim.api.nvim_create_augroup('GoBuildTags', { clear = true }),
    pattern = '*.go',
    callback = function(args)
        if #gopls_clients() == 0 then
            return
        end
        local expr = build_constraint(args.buf)
        if expr and satisfy(expr) then
            apply()
        end
    end,
})

vim.api.nvim_create_user_command('GoTags', function(opts)
    if opts.bang then
        tags = {}
    elseif opts.args == '' then
        vim.notify('gopls build tags: ' .. (next(tags) and table.concat(tag_list(), ',') or '(none)'))
        return
    else
        tags = {}
        for name in opts.args:gmatch('[^,%s]+') do
            tags[name] = true
        end
    end
    apply()
end, { nargs = '?', bang = true, desc = 'Show or set gopls build tags' })
