-- Agentica language server for Neovim 0.11+.
-- Put agc-lsp on your PATH (see the README), then source this file from your
-- config, for example: dofile(vim.fn.expand("~/path/to/agc-lsp/editors/nvim/agentica.lua"))
-- On Windows, put the bin folder of agc-lsp on PATH, or use its full path in cmd:
-- cmd = { "C:\\path\\to\\agc-lsp\\bin\\agc-lsp.bat" } (Neovim runs the .bat through cmd.exe).

vim.filetype.add({ extension = { agc = "agentica" } })

vim.lsp.config("agc-lsp", {
  cmd = { "agc-lsp" },
  -- To pin the Agentica binary: cmd = { "agc-lsp", "--agentica", "/path/to/agentica" }
  -- (the builtin catalog), and cmd_env = { AGENTICA = "/path/to/agentica" } (checks and queries).
  -- With nvim-cmp, skip the LspAttach block below and add:
  -- capabilities = require("cmp_nvim_lsp").default_capabilities(),
  -- and in cmp.setup: performance = { fetching_timeout = 2000 } (the 500 ms default can drop
  -- the first answer while the server asks the compiler about a line that does not parse yet).
  filetypes = { "agentica" },
  root_markers = { "agentica.toml", ".git" },
  init_options = {
    logLevel = "warning",
    clientLogLevel = "error",
  },
})

vim.lsp.enable("agc-lsp")

vim.api.nvim_create_autocmd("FileType", {
  pattern = "agentica",
  callback = function()
    vim.bo.commentstring = "# %s"
    vim.bo.comments = ":##,:#"
  end,
})

-- Native completion (Neovim 0.11+, no plugin). With nvim-cmp, skip this block.
-- Tip: vim.o.completeopt = "menu,menuone,noselect" keeps the first item from being inserted.
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    if client and client.name == "agc-lsp" then
      vim.lsp.completion.enable(true, client.id, args.buf, { autotrigger = true })
    end
  end,
})

-- Neovim 0.10 has no vim.lsp.config. Replace the two calls above with:
--
-- vim.api.nvim_create_autocmd("FileType", {
--   pattern = "agentica",
--   callback = function(args)
--     vim.lsp.start({
--       name = "agc-lsp",
--       cmd = { "agc-lsp" },
--       root_dir = vim.fs.root(args.buf, { "agentica.toml", ".git" }),
--       init_options = { logLevel = "warning", clientLogLevel = "error" },
--     })
--   end,
-- })
