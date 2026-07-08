# Neovim config

This configuration is managed from `~/workspace/dotfiles/config/nvim` and linked to `~/.config/nvim`.

## Plugin manager

- `lazy.nvim` is bootstrapped automatically on first launch.
- Plugin versions are locked in `lazy-lock.json`.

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
- Typst LSP completion uses `tinymist` when the `tinymist` executable is available in `PATH`.
- This machine currently runs Neovim 0.9.5, so this config avoids plugins that require Neovim 0.10 or newer.
