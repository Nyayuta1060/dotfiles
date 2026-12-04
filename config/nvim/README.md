# Neovim config

This configuration is managed from `~/workspace/dotfiles/config/nvim` and linked to `~/.config/nvim`.

## Plugin manager

- `lazy.nvim` is bootstrapped automatically on first launch.
- Plugin versions are locked in `lazy-lock.json`.
- `mason.nvim` is available for managing external LSP, linter, and formatter tools.

## Typst

- Open a `.typ` file and run `:TypstPreview` to start preview.
- `:TypstPreviewToggle` starts or stops preview.
- These commands are registered as lazy-load triggers, so command completion can find them before the plugin is loaded.
- `<leader>tp` toggles Typst preview.
- `<leader>tf` toggles preview cursor following.
- `typst-preview.nvim` uses local preview dependencies under Neovim's data directory.

## Completion and LSP

- Completion is provided by `nvim-cmp`.
- Buffer, path, command-line, snippet, and LSP completion sources are enabled.
- LSP configuration uses Neovim 0.12's `vim.lsp.config` / `vim.lsp.enable` APIs.
- Typst LSP completion uses `tinymist` from `PATH` or `~/.local/bin/tinymist`.

## Navigation and editing

- Telescope keymaps:
  - `<leader>ff`: find files
  - `<leader>fg`: live grep
  - `<leader>fb`: find buffers
  - `<leader>fh`: help tags
- Oil keymap:
  - `<leader>o`: open file manager
- Typst preview keymaps:
  - `<leader>tp`: toggle Typst preview
  - `<leader>tf`: toggle preview cursor following

## Runtime

- This config expects Neovim 0.12 or newer.
- On Ubuntu 26.04, `./bootstrap.sh` in the dotfiles repository installs Neovim, the Tree-sitter CLI, and Tinymist through mise.
