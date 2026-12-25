
# Neovim Configuration

A personal, modular Neovim configuration for Linux development, maintained as part of the [gwagner/dotfiles](https://github.com/gwagner/dotfiles) repository.

The setup uses native Neovim LSP, fast completion, project-aware navigation, automatic formatting, Git integration, and a Tokyo Night interface. It is designed primarily for Arch Linux and supports languages and workflows including Go, Zig, C/C++, Python, JavaScript/TypeScript, Lua, PHP, SQL, shell scripting, Ansible, and Markdown. Language tooling is provided by the configured servers, parsers, and external tools; not every language has the same level of support.

> This is a standalone Neovim configuration managed by lazy.nvim, not a LazyVim distribution.

## Requirements

- **Neovim 0.12.0 or later** — required by the pinned main-branch version of nvim-treesitter.
- **tree-sitter-cli 0.26.1 or later** — install it through the system package manager, not npm.
- Git, curl, tar, unzip, a C compiler, and build tools.
- ripgrep and, preferably, fd for Telescope searches.
- LazyGit for the Git interface.
- SQLite for persistent Yanky history.
- A Nerd Font configured in your terminal for file and completion icons.
- Python with pynvim, plus Node.js and npm for language servers and formatters.
- A clipboard provider for system clipboard integration (wl-clipboard on Wayland, xclip or xsel on X11).
- Any language-specific toolchains required by your projects, such as Go or Zig.

### Arch Linux

On a fully updated Arch system, install the baseline dependencies:

```bash
sudo pacman -S --needed \
  neovim git curl tar unzip base-devel tree-sitter-cli \
  ripgrep fd lazygit sqlite python python-pynvim \
  nodejs npm wl-clipboard
```

Check that the versions available on your system meet the requirements:

```bash
nvim --version | head -n 1
tree-sitter --version
```

Install a Nerd Font of your choice and select it in your terminal settings. Additional tools may be necessary for individual languages or optional media previews.

## Installation

This configuration is intended to live inside the dotfiles repository and be linked to the Neovim configuration directory. The repository's Dotbot configuration can manage this link along with the other dotfiles.

To install **only Neovim** manually, clone the repository if you do not already have it:

```bash
mkdir -p "$HOME/code/github.com/gwagner"
git clone https://github.com/gwagner/dotfiles.git \
  "$HOME/code/github.com/gwagner/dotfiles"
```

If the repository is already cloned, skip the clone command. Set the path to your existing checkout if it differs:

```bash
repo="$HOME/code/github.com/gwagner/dotfiles"
config="${XDG_CONFIG_HOME:-$HOME/.config}/nvim"

mkdir -p "$(dirname "$config")"

if [ -e "$config" ] || [ -L "$config" ]; then
  printf 'Existing configuration: %s\nBack up or move it before linking.\n' "$config"
else
  ln -s "$repo/config/nvim" "$config"
fi
```

The resulting layout is:

```text
~/.config/nvim -> ~/code/github.com/gwagner/dotfiles/config/nvim
```

Start Neovim:

```bash
nvim
```

On the first launch, lazy.nvim bootstraps itself and installs the configured plugins. Mason and the Treesitter configuration install their configured tools and parsers. This requires network access and may take a few minutes.

After installation, run:

```vim
:Lazy restore
:checkhealth
:Mason
```

Restart Neovim when installation is complete.

## Architecture

| Responsibility | Implementation |
| --- | --- |
| Plugin management | [lazy.nvim](https://github.com/folke/lazy.nvim) |
| Language servers | Native Neovim LSP and [nvim-lspconfig](https://github.com/neovim/nvim-lspconfig) |
| Tool installation | Mason, mason-lspconfig, mason-tool-installer |
| Completion and snippets | [blink.cmp](https://github.com/saghen/blink.cmp), friendly-snippets, lazydev.nvim |
| Syntax and language parsing | [nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter) |
| Formatting | [conform.nvim](https://github.com/stevearc/conform.nvim); Go-specific tooling is configured separately |
| Project roots | [project.nvim](https://github.com/DrKJeff16/project.nvim) |
| File navigation and search | [Telescope](https://github.com/nvim-telescope/telescope.nvim), Neo-tree, Harpoon |
| Git | LazyGit and Diffview |
| Debugging | nvim-dap, nvim-dap-ui, go.nvim |
| Diagnostics and inlay hints | Trouble, nvim-lsp-endhints, native LSP |
| Clipboard history | [Yanky](https://github.com/gbprod/yanky.nvim) with SQLite |
| Markdown and notes | Markview and Obsidian.nvim |
| Appearance | Tokyo Night, Lualine, Bufferline, Nerd Font icons |

## Configuration layout

```text
config/nvim/
├── init.lua                        # Bootstrap, options, mappings, and autocmds
├── lazy-lock.json                  # Pinned plugin revisions
├── lua/
│   └── plugins/                    # Individual plugin specifications
│       ├── blink.lua               # Completion
│       ├── lspconfig.lua           # Mason and native LSP
│       ├── conform.lua             # Formatting
│       ├── golang.lua              # Go development tools
│       ├── rooter.lua              # Project detection
│       ├── telescope.lua           # File discovery and startup
│       ├── lazygit.lua             # Git integration
│       ├── treesitter.lua          # Parsers and highlighting
│       └── yanky.lua               # Clipboard history and paste mappings
├── after/
│   ├── ftplugin/                   # Filetype-local settings
│   └── queries/                    # Treesitter query overrides
└── queries/                        # Custom language queries
```

Each active plugin has a spec under `lua/plugins/` where possible. Keep global Neovim settings in `init.lua` and language- or plugin-specific behavior in its corresponding file.

## Language tooling

Language server settings and installation lists live in `lua/plugins/lspconfig.lua`. LSP configurations are registered before Mason automatically enables the installed servers.

- Go: gopls, Go tooling, import organization, and formatting.
- Zig: zls, Treesitter highlighting, and non-wrapping Zig/ZON buffers.
- C/C++: clangd and clangd extensions.
- JavaScript/TypeScript: ts_ls, ESLint, Prettier, Tailwind CSS, and Emmet.
- Python: pylsp.
- Lua: lua_ls and lazydev.nvim.
- PHP and templates: Intelephense, HTML and Twig tooling.
- Other configured servers: Ansible, Bash, Docker, JSON, YAML, and Markdown.

Mason installs the configured language servers and additional tools, including ansible-lint, Prettier, and sqlfmt. A tool being installed does not automatically mean a lint-on-save workflow is configured for it.

Use `lua/plugins/conform.lua` to change formatter selection, LSP fallback rules, and format-on-save behavior. See `lua/plugins/golang.lua` for any Go-specific save hooks; avoid running competing formatting hooks for the same filetype.

Saving a SQL file or sqlc configuration can trigger `sqlc generate` when the executable and an enclosing configuration are present. This is intentional and may update generated project files.

The Python provider is configured as `/usr/bin/python3` in `init.lua`. The Obsidian workspace path is configured in `lua/plugins/obsidian.lua`. Adjust these values on machines with a different layout. Dictionary completion expects `/usr/share/dict/words`; make that file available or adjust the dictionary provider in `blink.lua`.

## Working with projects

Launch Neovim from a project directory or pass a directory:

```bash
cd /path/to/project
nvim
nvim /path/to/project
```

The startup Telescope picker opens at the detected project root. Opening a specific file directly skips the startup picker. Project.nvim uses filesystem markers such as `.git`, `go.mod`, `package.json`, and `Makefile` to adjust Neovim's working directory as files are opened.

LazyGit resolves the active file's physical path and verifies its Git repository before launching. Git detection and general project detection are intentionally separate: a project may contain nested language modules, but Git operations should target the repository that owns the file.

To verify roots while working on the dotfiles:

```vim
:pwd
:lua print(vim.uv.fs_realpath(vim.api.nvim_buf_get_name(0)))
```

From the shell:

```bash
git -C "${XDG_CONFIG_HOME:-$HOME/.config}/nvim" rev-parse --show-toplevel
git -C "${XDG_CONFIG_HOME:-$HOME/.config}/nvim" status --short
```

Git should report the top-level **dotfiles** repository. Do not initialize another repository inside `config/nvim` unless you intentionally want it to be independent. When working through a directory symlink, launch from the resolved directory if startup root detection differs from expectations.

## Keybindings

The leader and local leader keys are both **Space**.

### Files and navigation

| Mapping | Action |
| --- | --- |
| `<leader>ff` | Find files |
| `<leader>fg` | Live grep |
| `<leader>fo` | Telescope file browser |
| `<leader>ob` | Open buffers |
| `<leader>fb` | Search the current buffer |
| `<leader>fd` | Compare two files |
| `<leader>nt` | Toggle Neo-tree |
| `<leader>ha` | Add a file to Harpoon |
| `<leader>ho` | Open the Harpoon list |
| `<leader>?` | Show buffer-local mappings |

### Language tools

| Mapping | Action |
| --- | --- |
| `gd`, `Ctrl-j` (normal) | Go to definition |
| `Ctrl-k` (normal) | LSP signature help |
| `<leader>fr` | Find references |
| `<leader>fi` | Find implementations |
| `<leader>fc` | Format the current buffer |
| `<leader>e` | Show diagnostic details |
| `<leader>tt` | Toggle Trouble diagnostics |

### Completion and editing

| Mapping | Action |
| --- | --- |
| `Tab` / `Shift-Tab` | Select next/previous completion; navigate snippets or fall back |
| `Enter` | Select and accept a completion, or insert a newline |
| `Ctrl-Space` | Show completions or toggle documentation |
| `Ctrl-e` | Cancel completion |
| `Ctrl-h/j/k/l` (insert) | Cursor navigation |
| `Ctrl-w/b` (insert) | Navigate by word |

Completion uses language-server, path, snippet, and buffer sources, with additional sources selected for Lua, Markdown, Obsidian, and code comments.

Blink command-line completion is disabled so Neovim's native command-line completion remains available. Use `:edit path<Tab>` to complete a file path. Use `:enew` for an unnamed empty buffer.

### Git, debugging, and clipboard

| Mapping | Action |
| --- | --- |
| `<leader>gg` | Open LazyGit for the active file's repository |
| `<leader>dvo` | Open Diffview |
| `<leader>dvc` | Close Diffview |
| `<leader>dbp` | Toggle breakpoint |
| `<leader>dbc` | Continue debugging |
| `<leader>dbi` | Step into |
| `<leader>dui` | Toggle debugger UI |
| `<leader>yb` | Browse yank history |
| `p` / `P` (visual) | Replace selected text without adding it to yank history |
| `dd` (normal) | Delete a line without overwriting the yank register |

The system clipboard is the default register. Yanky preserves the text you copied when pasting repeatedly over selected text, and saves its persistent history under Neovim's data directory.

## Maintenance and troubleshooting

| Command | Purpose |
| --- | --- |
| `:Lazy` | Inspect loaded plugins |
| `:Lazy restore` | Restore the revisions in the lockfile |
| `:Lazy update` | Intentionally update plugins |
| `:Lazy clean` | Remove unused installed plugins |
| `:Mason` | Inspect installed servers and tools |
| `:checkhealth` | Check the overall environment |
| `:checkhealth vim.lsp` | Inspect LSP clients and configuration |
| `:ConformInfo` | Check formatter availability |
| `:TSUpdate` | Update Treesitter parsers for the installed plugin |
| `:verbose nmap <leader>gg` | Find where a mapping was defined |

Commit `lazy-lock.json` together with intentional plugin updates so other machines can restore the same plugin revisions. The lockfile does not pin every external binary installed by Mason or the operating system. Keep a compatible Neovim version and system dependencies on each machine.

To investigate slow startup:

```bash
nvim --startuptime /tmp/nvim-startup.log
```

Use `:Lazy profile` to inspect plugin-loading costs. Do not delete the entire Neovim data directory as routine maintenance: it can contain installed tools, plugin state, and persistent yank history.

## License

See the [LICENSE](LICENSE) file for the license and existing attribution.
