require('lint').linters_by_ft = { --installed by mason (see plugins/lsp.lua) or brew
  -- lua & python are covered by lua_ls / ruff lsp
  sh = {'bash'},
  c = {'cppcheck'},
  rust = {'clippy'},
  css = {'stylelint'},
  html = {'htmlhint'},
}

-- Some linters require a file to be saved to disk, others support linting stdin input.
-- For such linters you could also define a more aggressive autocmd,
-- for example on the InsertLeave or TextChanged events.
-- To get the filetype of a buffer you can run := vim.bo.filetype.

-- lints on close, see autocmd
