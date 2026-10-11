return {
  'nvim-treesitter/nvim-treesitter',
  -- The default (main) branch is a full rewrite that requires
  -- tree-sitter-cli; the locked master branch only needs a C compiler.
  branch = 'master',
  lazy = false,
  build = ':TSUpdate',
  config = function()
    require('nvim-treesitter.configs').setup({
      ensure_installed = {
        'bash',
        'c',
        'cpp',
        'css',
        'diff',
        'gitcommit',
        'go',
        'graphql',
        'html',
        'java',
        'javascript',
        'json',
        'lua',
        'luadoc',
        'markdown',
        'markdown_inline',
        'python',
        'query',
        'regex',
        'rust',
        'svelte',
        'toml',
        'tsx',
        'typescript',
        'vim',
        'vimdoc',
        'yaml',
      },
      highlight = { enable = true },
    })
  end,
}
