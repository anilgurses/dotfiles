# Neovim Config

This config uses `lazy.nvim` and keeps plugin specs in `lua/user/*.lua`.
`<leader>` and `<localleader>` are `Space`.

## Plugin List

### UI and Navigation

- `ellisonleao/gruvbox.nvim`: main colorscheme.
- `goolord/alpha-nvim`: startup dashboard.
- `folke/which-key.nvim`: keymap hint popup for leader mappings.
- `nvim-lualine/lualine.nvim`: statusline.
- `akinsho/bufferline.nvim`: buffer tabs.
- `famiu/bufdelete.nvim`: buffer deletion without breaking window layout.
- `nvim-tree/nvim-tree.lua`: file explorer sidebar (lazy-loaded on `<leader>e`).
- `nvim-tree/nvim-web-devicons`: file icons.
- `nvim-telescope/telescope.nvim`: fuzzy finder and search UI.
- `nvim-telescope/telescope-fzf-native.nvim`: native sorter for Telescope.
- `nvim-lua/plenary.nvim`: utility dependency used by Telescope and other plugins.
- `ahmedkhalf/project.nvim`: project root detection and Telescope project picker.
- `lukas-reineke/indent-blankline.nvim`: indent guides.
- `rmagatti/auto-session`: session save/restore.
- `kevinhwang91/nvim-ufo` (+ `kevinhwang91/promise-async`): LSP/Treesitter/indent code folding.

### Editing and Completion

- `saghen/blink.cmp`: completion engine.
- `rafamadriz/friendly-snippets`: snippet collection for completion.
- `windwp/nvim-autopairs`: auto-insert matching brackets and quotes.
- `junegunn/vim-easy-align`: interactive alignment (`ga`).
- Native Neovim commenting (`gc`, `gcc`, mapped to `<leader>/`).

### Code Intelligence and Tooling

- `neovim/nvim-lspconfig`: LSP client configuration (uses native `vim.lsp.config` on Neovim 0.11+).
- `mason-org/mason.nvim`: external LSP/tool installer.
- `mason-org/mason-lspconfig.nvim`: Mason bridge for LSP servers.
- `WhoIsSethDaniel/mason-tool-installer.nvim`: auto-installs formatters and linters (`ruff`, `shfmt`, `shellcheck`, `clang-format`, `checkmake`, `prettier`, `markdownlint-cli2`, `stylua`).
- `stevearc/conform.nvim`: code formatting (`<leader>lf`).
- `mfussenegger/nvim-lint`: standalone linting (`checkmake` for Makefiles, `markdownlint-cli2` for Markdown; Python, Bash, and C/C++ are linted via `ruff`, `bashls`+`shellcheck`, and `clangd --clang-tidy`).
- `nvim-treesitter/nvim-treesitter`: syntax highlighting and indentation.
- `lewis6991/gitsigns.nvim`: git signs and blame.

### Language and Utility Plugins

- `lervag/vimtex`: LaTeX workflow (`latexmk` + `okular`).
- `akinsho/toggleterm.nvim`: floating terminal and Lazygit integration (lazy-loaded).
- `folke/todo-comments.nvim`: highlight TODO/FIXME/NOTE comments.
- `wakatime/vim-wakatime`: coding activity tracking (disabled by default; set `enabled = true` in `lua/user/time_tracker.lua` to enable).

## Important Keymaps

### Core

- `jk` in insert mode: leave insert mode.
- `<C-h>`, `<C-j>`, `<C-k>`, `<C-l>`: move between windows.
- `<C-Up>`, `<C-Down>`, `<C-Left>`, `<C-Right>`: resize splits.
- `<S-h>`, `<S-l>`: previous/next buffer.
- `<S-q>`: close current buffer.
- `<leader>q`: quit all after cleaning terminal buffers.
- `<leader>h`: clear search highlight.
- `<leader>v`: vertical split.

### Search and Project Navigation

- `<leader>ff`: Telescope file search.
- `<leader>ft`: Telescope live grep.
- `<leader>fp`: Telescope project picker.
- `<leader>fb` / `<leader>bb`: Telescope buffers.
- `<leader>fg`: Telescope git branches.
- `<leader>fc`: Telescope colorscheme picker.
- `<leader>fr`: Telescope recent files.
- `<leader>fl`: resume last Telescope picker.
- `<leader>fh`: Telescope help tags.
- Inside Telescope: `<C-j>` and `<C-k>` move selection, `<C-n>` and `<C-p>` cycle search history, `<Esc>` or `q` closes in normal mode.

### File Tree

- `<leader>e`: toggle NvimTree.
- Inside NvimTree: `l`/`o`/`<CR>` open, `h` close directory, `v` vertical split, `a` create, `d` delete, `r` rename, `H` dotfiles, `I` gitignored.

### LSP & Formatting

- `gd` / `<C-LeftMouse>` / `gD` / `gI` / `gr`: definition / declaration / implementation / references.
- `K`: hover documentation.
- `gl`: line diagnostics popup.
- `<leader>la`: code action.
- `<leader>lr`: rename symbol.
- `<leader>lf`: format buffer/selection via `conform.nvim`.
- `<leader>ls`: signature help.
- `<leader>lj`, `<leader>lk`: next/previous diagnostic.
- `<leader>lq`: push diagnostics to the location list.
- `<leader>li` / `<leader>lI`: `LspInfo` / `Mason`.

### Git and Terminal

- `<leader>gg`: toggle Lazygit terminal.
- `<leader>t` / `<C-\>`: toggle floating terminal.

### Editing Helpers & Folding

- `<leader>/`: toggle comments (native Neovim `gcc`/`gc`).
- `ga`: EasyAlign operator.
- `<M-e>`: autopairs fast wrap.
- `zR` / `zM` / `zp`: open all folds / close all folds / peek folded lines (`nvim-ufo`).

### Build and Run

- `<leader>fs`: write file.
- `<leader>fw`: start `:w ` with a custom path.
- `<leader>bd`: run `:BuildInContainer`.
- `<leader>br`: open build logs with `:BuildContainerLogs`.
- `<leader>bl`: set background to light.
- `<leader>rp` / `<leader>rpa`: save and run current Python file (with optional args).

## Notes

- Run `:Lazy clean` after pulling to remove previously installed plugins that were deleted from `lua/user/`.
- Mason automatically installs configured LSPs (`pyright`, `ruff`, `bashls`, `clangd`, `autotools_ls`, `marksman`, etc.) and tools (`ruff`, `shfmt`, `shellcheck`, `clang-format`, `checkmake`, `prettier`, `markdownlint-cli2`, `stylua`) in the background; you can also trigger them manually with `:MasonToolsInstall`.
