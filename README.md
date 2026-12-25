# Ransomsec's AstroNvim Config

Personal Neovim setup built on **AstroNvim v7**, with a few focused customizations.
The config is organized so plugin updates and major AstroNvim/Neovim migrations can be tested and rolled back safely.

## Preview

![AstroNvim][img2]

---

![MySetup][img1]

## Requirements

- [Neovim 0.12+](https://github.com/neovim/neovim/releases) (AstroNvim v7 requirement; currently tested with **Neovim 0.13.0**)
- [Nerd Font](https://www.nerdfonts.com/font-downloads) for icons (optional if you customize icons)
- [Tree-sitter CLI](https://github.com/tree-sitter/tree-sitter/blob/master/crates/cli/README.md) — Mason installs `tree-sitter-cli` for this config
- A clipboard tool if you want system clipboard integration (see `:help clipboard-tool`)
- A terminal with true-color support
- `git` (and optionally `rg`/`fd` for faster searching)

## Installation

```shell
git clone https://github.com/ransomsec/AstroConf ~/.config/nvim
cd ~/.config/nvim
nvim
```

On first launch, `lazy.nvim` installs plugins and uses `lazy-lock.json` to restore the locked versions.
Mason installs the configured tools (`lua-language-server`, `stylua`, `debugpy`, `tree-sitter-cli`).

After the first launch (or after any update), run the smoke tests:

```shell
./scripts/check.sh
```

## Features and Customizations

- **AstroNvim v7** core with AstroCommunity imports (`lua/community.lua`)
- **NvChad-style statusline** with mode, file, git branch/diff, LSP, diagnostics, working directory, cursor position, and a live `HH:MM` clock (`lua/plugins/nvchad_statusline.lua`)
- **Markdown rendering** via `render-markdown.nvim`, lazy-loaded only for `markdown` files and using standalone `mini.icons` instead of full `mini.nvim` (`lua/plugins/renderer-markdown.lua`)
- **Neo-tree** file explorer with AstroNvim defaults; toggle with `<Leader>e`, focus with `<Leader>o`
- **Gitsigns** with inline blame (`lua/plugins/gitsigns.lua`)
- **TrueZen** modes for distraction-free editing (`lua/plugins/true-zen.lua`)
- **LSP and formatting** through AstroLSP; format-on-save is enabled. `none-ls` is present as an extension point but currently has no sources configured
- **Extra buffer mappings**: `[b` / `]b` to navigate buffers and `<Leader>bd` to pick/close a buffer
- **Disabled plugins**: `better-escape.nvim` is intentionally disabled in `lua/plugins/user.lua`

## Configuration Map

| Path | Purpose |
| --- | --- |
| `init.lua` | Bootstraps `lazy.nvim` and loads `lazy_setup` / `polish`; also contains Neovide font and behavior settings |
| `lua/lazy_setup.lua` | Lazy setup, AstroNvim version pin (`^7`), leader keys, and imports |
| `lua/community.lua` | AstroCommunity imports (Lua pack, colorschemes, TrueZen, Yanky) |
| `lua/plugins/astrocore.lua` | Core AstroNvim features, Vim options, diagnostics, and mappings |
| `lua/plugins/astrolsp.lua` | LSP features, formatting, mappings, and `on_attach` hook |
| `lua/plugins/astroui.lua` | Colorscheme (`tokyonight-night`) and icon overrides |
| `lua/plugins/nvchad_statusline.lua` | Custom AstroUI + Heirline NvChad-style statusline and clock timer |
| `lua/plugins/renderer-markdown.lua` | Lazy-loaded `render-markdown.nvim` configuration |
| `lua/plugins/neotree.lua` | Neo-tree workaround for Neovim 0.13 mapping normalization |
| `lua/plugins/gitsigns.lua` | Git signs and inline blame |
| `lua/plugins/mason.lua` | Tools automatically installed by Mason |
| `lua/plugins/none-ls.lua` | Placeholder for additional formatters/linters/diagnostics |
| `lua/plugins/true-zen.lua` | TrueZen mode settings |
| `lua/plugins/treesitter.lua` | Disabled template placeholder; Treesitter is handled by AstroCore |
| `lua/plugins/user.lua` | Dashboard override, `better-escape` disable, LuaSnip/autopairs overrides |
| `lua/polish.lua` | Disabled by default; late-stage custom config belongs here |
| `scripts/check.sh` | Headless smoke tests for startup, statusline, markdown laziness, and Neo-tree workaround |
| `lazy-lock.json` | Tracked plugin lockfile for reproducible installs, updates, and rollbacks |

## Updating Plugins

Use this for normal updates within AstroNvim v7.

1. Start from a clean/committed tree so changes are easy to review and revert.
2. Update plugins in Neovim:
   - `:Lazy update` to update installed plugins
   - `:Lazy sync` after adding/removing plugin specs
3. Restart Neovim and run the smoke tests:

   ```shell
   ./scripts/check.sh
   ```

4. Manually check the main custom areas:
   - Statusline renders and the clock updates
   - Opening a Markdown file loads `render-markdown.nvim`
   - `<Leader>e` opens Neo-tree and `<Space>` is not mapped inside it
5. Commit the config changes together with `lazy-lock.json`.

### Rollback

If an update causes a problem:

```shell
git restore lazy-lock.json
nvim "+Lazy! restore" +qa
```

Or revert the update commit entirely.

## Migrating AstroNvim or Neovim

### Major AstroNvim migration (for example v7 -> v8)

1. Upgrade Neovim first and make sure the current config still passes `./scripts/check.sh`.
2. Read the AstroNvim release notes/breaking changes before editing config.
3. Work on a branch or make sure the current config is committed.
4. Update the AstroNvim major version pin in `lua/lazy_setup.lua`:

   ```lua
   version = "^8",
   ```

5. Start Neovim and run `:Lazy sync`, then restart.
6. Re-check the custom files listed in the configuration map above. Pay special attention to:
   - `lua/plugins/nvchad_statusline.lua` (AstroUI/Heirline internals)
   - `lua/plugins/renderer-markdown.lua` (plugin dependencies and options)
   - `lua/plugins/neotree.lua` (workaround may become unnecessary)
   - `lua/plugins/user.lua` (continued need for `better-escape` disable)
7. Run `./scripts/check.sh` and test Neovim interactively.
8. Commit the migration and the updated `lazy-lock.json`.

### Major Neovim migration

1. Install the new Neovim version and check its requirements against AstroNvim/plugins.
2. Run `./scripts/check.sh` before changing plugin versions to catch runtime breakage early.
3. Update plugins with `:Lazy update` if needed, then run `./scripts/check.sh` again.
4. Update this README's tested Neovim version if appropriate.

## Workarounds and Upgrade-Sensitive Notes

These are intentional and may be removable after upstream fixes:

- **Neo-tree Space mapping (`lua/plugins/neotree.lua`)**
  Neo-tree 3.42.0 calls `vim.tbl_get(source_config, { "window", "mappings" })`, which returns `nil` on Neovim 0.13, so its mapping normalization is skipped. AstroNvim's `["<Space>"] = false` therefore does not override the default lowercase `["<space>"] = "toggle_node"`, which can error while the tree is still loading. The override explicitly sets lowercase `["<space>"] = false`. Remove it only after verifying Space is no longer mapped in Neo-tree.

- **Markdown E31 notice**
  Neovim 0.13's bundled Markdown ftplugin can leave `E31: No such mapping` in `v:errmsg` while cleaning up mappings with `silent!`. This is harmless; the smoke test allows this specific notice while still catching other startup errors.

- **`better-escape.nvim` disabled (`lua/plugins/user.lua`)**
  Keep `{ "max397574/better-escape.nvim", enabled = false }` unless you want to re-enable AstroNvim's default plugin; removing it previously caused startup/plugin errors.

- **`lazy-lock.json`**
  This file is intentionally tracked. Do not add it back to `.gitignore`; it is what makes updates and migrations reproducible and reversible.

## Smoke Tests

`scripts/check.sh` runs headless Neovim checks for:

- Clean startup and statusline evaluation (including a visible `HH:MM` clock)
- `better-escape.nvim` staying disabled
- Markdown files lazy-loading `render-markdown.nvim` and standalone `mini.icons` without loading full `mini.nvim`
- Non-Markdown files not loading the Markdown renderer
- Neo-tree not mapping `<Space>`

Use a specific Neovim binary with:

```shell
NVIM_BIN=/path/to/nvim ./scripts/check.sh
```

## Troubleshooting

- `:Lazy` — inspect/install/update/restore plugins
- `:Lazy health` and `:checkhealth` — diagnose plugin/runtime issues
- `:Mason` — inspect installed LSP servers, formatters, and DAP adapters
- `:messages` — review startup or runtime errors
- If a plugin checkout is missing after changes, run `:Lazy restore` or `:Lazy sync`

AstroNvim repository: [AstroNvim/AstroNvim](https://github.com/AstroNvim/AstroNvim)

[img1]: ./images/code.png
[img2]: ./images/default.png
