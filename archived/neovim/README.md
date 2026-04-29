# LazyVim Neovim Configuration

Modern, fast, and featureful Neovim distribution based on lazy.nvim with oil.nvim file explorer.

## 🚀 Installation

The LazyVim configuration is automatically installed by the dotfiles installer:

```bash
./scripts/install.sh
```

Or install manually:

```bash
# Backup existing config
mv ~/.config/nvim ~/.config/nvim.bak
mv ~/.local/share/nvim ~/.local/share/nvim.bak

# Clone LazyVim starter
git clone --depth 1 https://github.com/LazyVim/starter ~/.config/nvim
rm -rf ~/.config/nvim/.git

# Start Neovim
nvim
```

## 📁 File Structure

```
~/.config/nvim/
├── init.lua              # Main entry point (from LazyVim starter)
├── lua/
│   └── plugins/
│       ├── oil.lua       # oil.nvim file explorer configuration
│       ├── lazyvim.lua   # LazyVim core overrides
│       ├── ui.lua        # UI theme and appearance
│       └── autocmds.lua  # Custom autocmds for oil.nvim
└── .lazyvim.json         # LazyVim settings
```

## 🗂 oil.nvim File Explorer

oil.nvim replaces the default netrw file explorer with a modern, intuitive interface.

### Key Features

- **Edit directories like files** - Navigate and manipulate files using familiar vim motions
- **No separate panel** - Opens in the current window, maintaining context
- **Git integration** - See untracked and modified files at a glance
- **Hidden files toggle** - Press `g.` to show/hide hidden files

### Keybindings

| Key | Action |
|-----|--------|
| `<CR>` | Open file / Enter directory |
| `<C-s>` | Open in vertical split |
| `<C-h>` | Open in horizontal split |
| `<C-t>` | Open in new tab |
| `<C-p>` | Preview file |
| `<C-c>` | Close oil buffer |
| `<C-l>` | Refresh |
| `-` | Go to parent directory |
| `_` | Open current working directory |
| `` ` `` | Change directory (cd) |
| `~` | Change tab directory (tcd) |
| `gs` | Change sort method |
| `gx` | Open with external application |
| `g.` | Toggle hidden files |
| `g\` | Toggle trash view |
| `g?` | Show help |

### Usage Examples

```vim
" Open directory in oil
:Oil ~/projects

" Open current file's directory
:Oil %:h

" Open with specific explorer
:Oil --float
```

## 🎨 Theme

Default theme: **Tokyonight** (Dark)

Change theme in `lua/plugins/ui.lua`:

```lua
{
    "LazyVim/LazyVim",
    opts = {
        colorscheme = "tokyonight",  -- or "catppuccin", "kanagawa", etc.
    },
}
```

## ⌨️ Essential LazyVim Keybindings

### Leader Key
The leader key is `<Space>`

### File Operations
| Keybinding | Action |
|------------|--------|
| `<leader> + f + f` | Find files |
| `<leader> + f + g` | Find text (grep) |
| `<leader> + f + b` | Find buffers |
| `<leader> + b + b` | Switch buffers |
| `<leader> + b + n` | Next buffer |
| `<leader> + b + p` | Previous buffer |
| `<leader> + b + d` | Delete buffer |
| `<leader> + b + w` | Pick window |

### Code Navigation
| Keybinding | Action |
|------------|--------|
| `gd` | Go to definition |
| `gr` | Find references |
| `gy` | Go to type definition |
| `K` | Hover documentation |
| `<leader> + c + r` | Rename symbol |
| `<leader> + c + a` | Code actions |

### Window Management
| Keybinding | Action |
|------------|--------|
| `<C-h/j/k/l>` | Navigate windows |
| `<leader> + w + s` | Split horizontal |
| `<leader> + w + v` | Split vertical |
| `<leader> + w + c` | Close window |
| `<leader> + w + o` | Close other windows |

### Git (lazygit)
| Keybinding | Action |
|------------|--------|
| `<leader> + g + g` | Open lazygit |
| `<leader> + g + b` | Git blame |

### Terminal
| Keybinding | Action |
|------------|--------|
| `<leader> + f + t` | Toggle terminal |
| `<leader> + t + t` | New terminal (tab) |
| `<leader> + t + s` | New terminal (split) |

## 🔧 Customization

### Add New Plugins

Create a new file in `lua/plugins/`:

```lua
-- lua/plugins/my-plugin.lua
return {
    "author/plugin-name",
    opts = {
        -- plugin options
    },
}
```

### Override LazyVim Defaults

Edit `lua/plugins/lazyvim.lua`:

```lua
return {
    {
        "LazyVim/LazyVim",
        opts = {
            colorscheme = "catppuccin",
            news = {
                lazyvim = true,
                neovim = true,
            },
        },
    },
}
```

### Disable Built-in Plugins

```lua
return {
    {
        "nvim-tree/nvim-tree.lua",
        enabled = false,
    },
}
```

## 📦 First Run

On first launch, LazyVim will:
1. Install lazy.nvim package manager
2. Install all configured plugins
3. Run health checks

Wait for installation to complete before using.

## 🐛 Troubleshooting

### Check Plugin Status
```vim
:Lazy
```

### Run Health Check
```vim
:LazyHealth
```

### Update Plugins
```vim
:Lazy sync
```

### Clear Cache and Reinstall
```bash
rm -rf ~/.local/share/nvim/lazy
rm -rf ~/.cache/nvim
nvim
```

### View Logs
```vim
:messages
```

## 🔗 Resources

- [LazyVim Documentation](https://www.lazyvim.org/)
- [LazyVim GitHub](https://github.com/LazyVim/LazyVim)
- [oil.nvim GitHub](https://github.com/stevearc/oil.nvim)
- [LazyVim Plugins](https://www.lazyvim.org/plugins)

## 💡 Tips

1. **Use `<leader> + L`** to access the LazyVim menu
2. **Press `g?` in oil.nvim** for help with file explorer keybindings
3. **Use `:Oil --float`** for a floating file explorer window
4. **Combine with fzf** for powerful file searching (`<leader> + f + f`)
5. **Check `:checkhealth`** if you encounter issues
