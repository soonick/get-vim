-- Set leader key to ;
vim.g.mapleader = ';'

-- Don't use swap files
vim.opt.swapfile = false

--- No incremental search (only show search results after clicking enter)
vim.opt.incsearch = false

-- Don't open an empty buffer when triggering autocomplete
vim.opt.completeopt = 'menu'

-- zx centers the cursor 30 lines below the top. I use this sometimes on vertical monitors
vim.api.nvim_set_keymap('n', 'zx', 'zt30k', {})

-- " <Ctrl-j> Pretty formats curent buffer as JSON "
vim.keymap.set('n', '<C-j>', function()
  local py = vim.fn.executable('python3') == 1 and 'python3'
    or vim.fn.executable('python') == 1 and 'python'
  if not py then
    vim.notify('No python/python3 executable found', vim.log.levels.ERROR)
    return
  end
  vim.cmd('%!' .. py .. ' -m json.tool')
end, { desc = 'Format buffer as JSON' })

-- Show tabs and trailing spaces
vim.opt.listchars = {
  trail = '·',
  tab = '→ ',
}
vim.opt.list = true

-- Spell checking
vim.opt.spell = false
vim.opt.spelllang = {'en_us'}
vim.api.nvim_create_autocmd(
  {
    'BufEnter',
    'BufWinEnter'
  },
  {
    pattern = {
      '*.md',
    },
    command = [[:setlocal spell]]
  }
)

-- Highlight current line
vim.opt.cursorline = true

-- Treat long lines as break lines (useful when moving around in them)
vim.api.nvim_set_keymap('n', 'j', 'gj', {})
vim.api.nvim_set_keymap('n', 'k', 'gk', {})

-- Disallow use of arrow keys to move. Use hjkl instead
vim.api.nvim_set_keymap('n', '<up>', '<nop>', {})
vim.api.nvim_set_keymap('n', '<down>', '<nop>', {})
vim.api.nvim_set_keymap('n', '<left>', '<nop>', {})
vim.api.nvim_set_keymap('n', '<right>', '<nop>', {})

-- Make y(y) and paste(p) operations use the system clipboard
vim.opt.clipboard = 'unnamedplus'

-- Shift+Tab unindents a line
vim.api.nvim_set_keymap('i', '<S-Tab>', '<Esc><<i', {})
vim.api.nvim_set_keymap('n', '<S-Tab>', '<<', {})

-- Visual mode tab/untab identation
vim.api.nvim_set_keymap('v', '<S-Tab>', '<gv', {})
vim.api.nvim_set_keymap('v', '<Tab>', '>gv', {})

-- Show all diagnostics for current line in pop up
vim.api.nvim_set_keymap( 'n', '<Leader>do', ':lua vim.diagnostic.open_float()<CR>', {})

-- Go to next/previous diagnostic and show it in a pop up
local function jump_to_diagnostic(count)
  vim.diagnostic.jump({
    count = count,
    on_jump = function(_, bufnr)
      vim.diagnostic.open_float({ bufnr = bufnr, scope = 'cursor', focus = false })
    end,
  })
end
vim.keymap.set('n', '<Leader>dn', function() jump_to_diagnostic(1) end, {})
vim.keymap.set('n', '<Leader>dp', function() jump_to_diagnostic(-1) end, {})

-- Replace tabs with spaces
vim.opt.expandtab = true
vim.opt.smarttab = true

-- Set tab size to 2
local TAB_WIDTH = 2
vim.opt.tabstop = TAB_WIDTH
vim.opt.shiftwidth = TAB_WIDTH

-- Set tab size to 4 spaces for Python
vim.api.nvim_create_autocmd("FileType", {
  pattern = "py",
  callback = function()
    local PY_TAB_WIDTH = 4
    vim.opt_local.shiftwidth = PY_TAB_WIDTH
    vim.opt_local.tabstop = PY_TAB_WIDTH
  end
})

-- " For Golang use tabs "
vim.api.nvim_create_autocmd("FileType", {
  pattern = "go",
  callback = function()
    vim.opt_local.expandtab = false
  end
})

-- Show line numbers
vim.opt.number = true

-- Highlight column 81
vim.opt.colorcolumn = '81'

-- Loading a colorscheme resets all highlights, so ours are set after it
vim.api.nvim_create_autocmd('ColorScheme', {
  callback = function()
    vim.api.nvim_set_hl(
      0,
      'CursorLine',
      {
        bold = true,
        bg = '#333333',
        ctermbg = 235,
      }
    )

    -- Change spellcheck highlight to be easier to read
    vim.api.nvim_set_hl(0, "SpellBad", {underdotted=true, bold=true, fg="#ff0000", ctermfg="red"})
    vim.api.nvim_set_hl(0, "SpellCap", {underdotted=true, bold=true, fg="#ff0000", ctermfg="red"})
    vim.api.nvim_set_hl(0, "SpellRare", {underdotted=true, bold=true, fg="#ff0000", ctermfg="red"})
    vim.api.nvim_set_hl(0, "SpellLocal", {underdotted=true, bold=true, fg="#ff0000", ctermfg="red"})
  end
})

-- Search case insensitive if term is all lowercase
vim.opt.ignorecase = true
vim.opt.smartcase = true

-- Setup lazy plugin manager
local lazypath = vim.fn.stdpath('data') .. '/lazy/lazy.nvim'
if not vim.uv.fs_stat(lazypath) then
  vim.fn.system({
    'git',
    'clone',
    '--filter=blob:none',
    'https://github.com/folke/lazy.nvim.git',
    '--branch=stable', -- latest stable release
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

require('lazy').setup('plugins')
