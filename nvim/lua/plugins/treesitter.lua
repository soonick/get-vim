return {
  'nvim-treesitter/nvim-treesitter',
  -- The frozen master branch doesn't support Neovim 0.12, which is what
  -- do.sh builds. main needs tree-sitter-cli, which do.sh installs.
  branch = 'main',
  lazy = false,
  build = ':TSUpdate',
  config = function()
    require('nvim-treesitter').install({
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
    })

    -- main doesn't enable highlighting by itself. Start it for every buffer
    -- whose language has a parser (pcall skips the ones that don't).
    vim.api.nvim_create_autocmd('FileType', {
      callback = function(args)
        pcall(vim.treesitter.start, args.buf)
      end,
    })
  end,
}
