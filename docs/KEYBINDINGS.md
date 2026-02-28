# Keybindings Reference

Complete reference for all keyboard shortcuts in the Niri + Quickshell dotfiles.

## Table of Contents

- [Essential Shortcuts](#essential-shortcuts)
- [Window Navigation](#window-navigation)
- [Window Management](#window-management)
- [Workspace Management](#workspace-management)
- [System Controls](#system-controls)
- [Media Controls](#media-controls)
- [Screenshots](#screenshots)
- [Quickshell](#quickshell)
- [LazyVim](#lazyvim)

---

## Essential Shortcuts

These are the most commonly used shortcuts for daily tasks.

| Keys | Action |
|------|--------|
| `Super + Return` | Open terminal (Konsole) |
| `Super + D` | Open application launcher (bemenu) |
| `Super + Q` | Close focused window |
| `Super + Space` | Toggle floating mode for window |
| `Super + F` | Toggle fullscreen |
| `Super + R` | Reload Quickshell taskbar |

---

## Window Navigation

Vim-style navigation for moving focus between windows and columns.

### Column Navigation

| Keys | Action |
|------|--------|
| `Super + H` | Focus left column |
| `Super + L` | Focus right column |

### Window Navigation

| Keys | Action |
|------|--------|
| `Super + K` | Focus window up (in column) |
| `Super + J` | Focus window down (in column) |

### Move Windows

| Keys | Action |
|------|--------|
| `Super + Shift + H` | Move column left |
| `Super + Shift + L` | Move column right |
| `Super + Shift + K` | Move column up |
| `Super + Shift + J` | Move column down |

### Column Width

| Keys | Action |
|------|--------|
| `Super + O` | Consume/expel window left |
| `Super + P` | Consume/expel window right |
| `Super + Shift + O` | Move column left |
| `Super + Shift + P` | Move column right |

---

## Window Management

Shortcuts for managing window state and layout.

### Window State

| Keys | Action |
|------|--------|
| `Super + Q` | Close focused window |
| `Super + Space` | Toggle floating mode |
| `Super + F` | Toggle fullscreen |
| `Super + C` | Center window |
| `Super + N` | Toggle window columnar mode |

### Fullscreen and Maximize

| Keys | Action |
|------|--------|
| `Super + F` | Toggle fullscreen |
| `Super + Shift + F` | Toggle fullscreen (alternative) |

---

## Workspace Management

Niri supports multiple workspaces for organizing windows.

### Switch Workspaces

| Keys | Action |
|------|--------|
| `Super + 1` | Switch to workspace 1 |
| `Super + 2` | Switch to workspace 2 |
| `Super + 3` | Switch to workspace 3 |
| `Super + 4` | Switch to workspace 4 |
| `Super + 5` | Switch to workspace 5 |
| `Super + 6` | Switch to workspace 6 |
| `Super + 7` | Switch to workspace 7 |
| `Super + 8` | Switch to workspace 8 |
| `Super + 9` | Switch to workspace 9 |
| `Super + 0` | Switch to workspace 10 |

### Navigate Workspaces

| Keys | Action |
|------|--------|
| `Super + Tab` | Next workspace |
| `Super + Shift + Tab` | Previous workspace |
| `Super + Home` | First workspace |
| `Super + End` | Last workspace (10) |

### Move Window to Workspace

| Keys | Action |
|------|--------|
| `Super + Shift + 1` | Move window to workspace 1 |
| `Super + Shift + 2` | Move window to workspace 2 |
| `Super + Shift + 3` | Move window to workspace 3 |
| `Super + Shift + 4` | Move window to workspace 4 |
| `Super + Shift + 5` | Move window to workspace 5 |
| `Super + Shift + 6` | Move window to workspace 6 |
| `Super + Shift + 7` | Move window to workspace 7 |
| `Super + Shift + 8` | Move window to workspace 8 |
| `Super + Shift + 9` | Move window to workspace 9 |
| `Super + Shift + 0` | Move window to workspace 10 |

---

## System Controls

Shortcuts for system applications and controls.

### Applications

| Keys | Action |
|------|--------|
| `Super + E` | Open file manager (Dolphin) |
| `Super + W` | Open web browser (Firefox) |
| `Super + B` | Open Bluetooth manager |
| `Super + M` | Open volume control (pavucontrol) |

### Power and Session

| Keys | Action |
|------|--------|
| `Super + L` | Lock screen (hyprlock) |
| `Super + X` | Open power menu (wlogout) |

### Reload and Debug

| Keys | Action |
|------|--------|
| `Super + R` | Reload Quickshell |
| `Super + Shift + R` | Reload Niri configuration |

---

## Media Controls

Media keys for controlling audio and display brightness.

### Audio

| Key | Action |
|-----|--------|
| `XF86AudioRaiseVolume` | Volume up (5%) |
| `XF86AudioLowerVolume` | Volume down (5%) |
| `XF86AudioMute` | Toggle mute |
| `XF86AudioMicMute` | Toggle microphone mute |

### Fine Volume Control

| Keys | Action |
|------|--------|
| `Super + XF86AudioRaiseVolume` | Volume up (1%) |
| `Super + XF86AudioLowerVolume` | Volume down (1%) |

### Brightness

| Key | Action |
|-----|--------|
| `XF86MonBrightnessUp` | Brightness up (10%) |
| `XF86MonBrightnessDown` | Brightness down (10%) |

### Fine Brightness Control

| Keys | Action |
|------|--------|
| `Super + XF86MonBrightnessUp` | Brightness up (5%) |
| `Super + XF86MonBrightnessDown` | Brightness down (5%) |

### Media Playback

| Keys | Action |
|------|--------|
| `Alt + F1` | Previous track |
| `Alt + F2` | Play/pause |
| `Alt + F3` | Next track |

---

## Screenshots

Screenshot utilities with various capture modes.

| Keys | Action |
|------|--------|
| `Super + Print` | Full screen screenshot |
| `Super + Alt + Print` | Area screenshot (select region) |

Screenshots are saved to `~/Pictures/Screenshots/` with timestamps.

---

## Quickshell

Shortcuts specific to the Quickshell taskbar.

| Keys | Action |
|------|--------|
| `Super + D` | Open application launcher |
| `Super + R` | Reload Quickshell |

### Taskbar Navigation

Use mouse or keyboard to interact with taskbar:

- Click on pinned app to launch
- Click on task list item to focus window
- Click on system tray icons for menus
- Click on clock to see calendar (if implemented)

---

## LazyVim

Essential keybindings for LazyVim Neovim configuration.

### Leader Key

The leader key is `Space`. Press space, then the next key(s).

### File Operations

| Keys | Action |
|------|--------|
| `<leader> + f + f` | Find files |
| `<leader> + f + g` | Find text (grep) |
| `<leader> + f + b` | Find buffers |
| `<leader> + b + b` | Switch buffers |
| `<leader> + b + n` | Next buffer |
| `<leader> + b + p` | Previous buffer |
| `<leader> + b + d` | Delete buffer |
| `<leader> + b + w` | Pick window |

### Code Navigation

| Keys | Action |
|------|--------|
| `gd` | Go to definition |
| `gr` | Find references |
| `gy` | Go to type definition |
| `K` | Hover documentation |
| `<leader> + c + r` | Rename symbol |
| `<leader> + c + a` | Code actions |

### Window Management

| Keys | Action |
|------|--------|
| `<C-h>` | Navigate to left window |
| `<C-j>` | Navigate to bottom window |
| `<C-k>` | Navigate to top window |
| `<C-l>` | Navigate to right window |
| `<leader> + w + s` | Split horizontal |
| `<leader> + w + v` | Split vertical |
| `<leader> + w + c` | Close window |
| `<leader> + w + o` | Close other windows |

### Git

| Keys | Action |
|------|--------|
| `<leader> + g + g` | Open lazygit |
| `<leader> + g + b` | Git blame |

### Terminal

| Keys | Action |
|------|--------|
| `<leader> + f + t` | Toggle terminal |
| `<leader> + t + t` | New terminal (tab) |
| `<leader> + t + s` | New terminal (split) |

### LazyVim Menu

| Keys | Action |
|------|--------|
| `<leader> + L` | Open LazyVim menu |

### oil.nvim File Explorer

| Keys | Action |
|------|--------|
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
| `g?` | Show help |

---

## Custom Keybindings

To add custom keybindings, edit `~/.config/niri/config.kdl`:

```kdl
binds {
    Mod {
        // Your custom binding
        T spawn "thunderbird"
        A spawn "alsa-mixer"
    }
}
```

Then reload Niri with `Super + Shift + R` or restart the session.

---

## Modifier Keys

| Key | Also Known As |
|-----|---------------|
| `Super` | Windows key, Command key |
| `Shift` | Shift |
| `Alt` | Option, Meta |
| `Ctrl` | Control |
| `Tab` | Tab |

---

## Tips

1. **Memorize essentials first**: Start with `Super + Return`, `Super + D`, and `Super + Q`
2. **Use Vim navigation**: `H/J/K/L` becomes natural quickly
3. **Workspace numbers**: Use `1-9` for quick workspace switching
4. **Media keys**: Work without pressing Super
5. **Customize**: Add your own keybindings for frequently used apps

---

## Resources

- [Niri Configuration](https://github.com/YaLTeR/niri/wiki/Configuring-niri)
- [LazyVim Keybindings](https://www.lazyvim.org/keybindings)
- [oil.nvim Documentation](https://github.com/stevearc/oil.nvim)
