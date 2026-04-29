# Configuration Reference

This document provides a comprehensive reference for configuring all components of the Niri + Quickshell dotfiles.

## Table of Contents

- [Niri Configuration](#niri-configuration)
- [Quickshell Configuration](#quickshell-configuration)
- [Dunst Configuration](#dunst-configuration)
- [Bemenu Configuration](#bemenu-configuration)
- [Hyprlock Configuration](#hyprlock-configuration)
- [GTK Configuration](#gtk-configuration)
- [LazyVim Configuration](#lazyvim-configuration)

---

## Niri Configuration

Location: `~/.config/niri/config.kdl`

### Environment Variables

```kdl
environment {
    // Disable hardware cursors (fixes some GPU issues)
    WLR_NO_HARDWARE_CURSORS "1"
    
    // Disable atomic DRM (fixes some GPU issues)
    WLR_DRM_NO_ATOMIC "1"
    
    // Enable fractional scaling
    WLR_SCALE_BUFFER_HANDOVER "1"
}
```

### Input Configuration

```kdl
input {
    keyboard {
        xkb {
            // Keyboard layout
            layout "us"
            
            // Optional: Enable caps lock as escape
            options "caps:escape"
        }
        
        // Key repeat settings
        repeat-delay 300
        repeat-rate 50
    }

    touchpad {
        // Enable natural scrolling
        natural-scroll
        
        // Enable tap-to-click
        tap
        
        // Disable while typing
        disable-while-typing
    }

    mouse {
        // Mouse acceleration profile
        accel-profile "flat"
    }
}
```

### Layout Configuration

```kdl
layout {
    // Gap between windows (pixels)
    gaps 8

    // Outer gaps (margin from screen edges)
    outer-gaps 8

    // Background color (visible in gaps)
    background-color "#1a1a2e"

    // Focus ring configuration
    focus-ring {
        width 2
        color "#4a9eff"
    }

    // Border configuration
    border {
        width 1
        color "#333333"
    }

    // Shadow configuration
    shadow {
        on
        draw-behind-window true
        softness 20
        spread 5
        offset 0 10
        color "#00000080"
    }
}
```

### Animation Configuration

```kdl
animations {
    // Enable/disable all animations
    on

    // Window open/close animation
    window-open-close {
        spring 200 1.5 0.0
    }

    // Window move/resize animation
    window-move-resize {
        spring 250 1.2 0.0
    }

    // Workspace switch animation
    workspace-switch {
        spring 300 1.0 0.0
    }
}
```

### Keybindings

```kdl
binds {
    Mod {
        // Application launching
        Return spawn "konsole"
        D spawn "launch.sh"
        E spawn "dolphin"
        W spawn "firefox"

        // Window management
        Q close-window
        F fullscreen-window
        Space toggle-floating-window
        C center-window

        // Navigation (Vim-style)
        H focus-column-left
        J focus-window-down
        K focus-window-up
        L focus-column-right

        // Workspace switching
        1 focus-workspace 1
        2 focus-workspace 2
        3 focus-workspace 3
        4 focus-workspace 4
        5 focus-workspace 5
        6 focus-workspace 6
        7 focus-workspace 7
        8 focus-workspace 8
        9 focus-workspace 9
        0 focus-workspace 10

        // Move window to workspace
        S-1 move-window-to-workspace 1
        S-2 move-window-to-workspace 2
        S-3 move-window-to-workspace 3

        // System controls
        L spawn "hyprlock"
        X spawn "wlogout"
        R spawn "quickshell" "reload"
    }
}
```

### Startup Applications

```kdl
spawn-at-startup "quickshell"
spawn-at-startup "dunst"
spawn-at-startup "hyprpolkitagent"
spawn-at-startup "nm-applet" "--indicator"
```

---

## Quickshell Configuration

Location: `~/.config/quickshell/`

### Main Configuration (main.qml)

```qml
// Bar height in pixels
readonly property int barHeight: 48

// Icon size in pixels
readonly property int iconSize: 24

// Corner radius for rounded corners
readonly property int cornerRadius: 8

// Padding around elements
readonly property int padding: 8

// Bar position (Top or Bottom)
anchor: ShellSurface.Anchor.Bottom
```

### Color Scheme (Config.qml)

```qml
// Main background
readonly property color bgColor: "#202020"

// Hover state
readonly property color bgHover: "#3a3a3a"

// Active/focused state
readonly property color bgActive: "#4a4a4a"

// Accent color (blue)
readonly property color accentColor: "#4a9eff"

// Primary text
readonly property color textColor: "#ffffff"

// Secondary/muted text
readonly property color textMuted: "#aaaaaa"

// Border color
readonly property color borderColor: "#404040"
```

### Pinned Applications (StartSection.qml)

```qml
ListModel {
    id: pinnedAppsModel

    // Format: {name, icon, command}
    ListElement {
        name: "Files"
        icon: "org.kde.dolphin"
        command: "dolphin"
    }

    ListElement {
        name: "Terminal"
        icon: "org.kde.konsole"
        command: "konsole"
    }

    ListElement {
        name: "Editor"
        icon: "org.kde.kate"
        command: "kate"
    }

    ListElement {
        name: "Firefox"
        icon: "firefox"
        command: "firefox"
    }
}
```

### Clock Format (SystemTraySection.qml)

```qml
// 12-hour format
text: Qt.formatTime(now, "h:mm AP")

// 24-hour format
text: Qt.formatTime(now, "HH:mm")

// With seconds
text: Qt.formatTime(now, "HH:mm:ss")
```

---

## Dunst Configuration

Location: `~/.config/dunst/dunstrc`

### Global Settings

```ini
[global]
    # Display
    width = 350
    height = 100
    origin = bottom-right
    offset = 10x10
    
    # Appearance
    transparency = 10
    frame_width = 2
    frame_color = "#4a9eff"
    separator_color = frame
    
    # Text
    font = Noto Sans 11
    format = "<b>%s</b>\n%b"
    
    # Behavior
    show_age_threshold = 60
    stack_duplicates = true
    hide_duplicate_count = false
    
    # Icons
    icon_position = left
    min_icon_size = 32
    max_icon_size = 64
```

### Urgency Levels

```ini
[urgency_low]
    background = "#202020"
    foreground = "#ffffff"
    frame_color = "#4a9eff"

[urgency_normal]
    background = "#202020"
    foreground = "#ffffff"
    frame_color = "#4a9eff"

[urgency_critical]
    background = "#202020"
    foreground = "#ffffff"
    frame_color = "#ff4444"
```

---

## Bemenu Configuration

Location: `~/.config/bemenu/config`

```
# Font
--font Noto Sans 12

# Colors (dark theme)
--tb #202020
--nb #202020
--fb #202020
--hb #3a3a3a
--sb #202020

# Text colors
--tf #ffffff
--nf #aaaaaa
--ff #ffffff
--hf #ffffff
--sf #ffffff

# Highlight color
--hfb #4a9eff
--hff #ffffff

# Border
--border 2
--border-color #4a9eff

# Other options
--line-height 24
--horizontal-padding 20
--vertical-padding 20
--prompt ">"
```

---

## Hyprlock Configuration

Location: `~/.config/hypr/hyprlock.conf`

### General Settings

```ini
general {
    disable_loading_bar = true
    hide_cursor = true
    no_fade_in = false
}
```

### Background

```ini
background {
    monitor = 
    path = screenshot
    blur_passes = 3
    blur_size = 8
    noise = 0.0117
    contrast = 0.8916
    brightness = 0.8172
    vibrancy = 0.1696
    vibrancy_darkness = 0.0
}
```

### Time Display

```ini
label {
    monitor = 
    text = cmd[update:1000] echo "<b>$(date +'%H:%M')</b>"
    color = rgba(255, 255, 255, 1.0)
    font_size = 110
    font_family = Noto Sans Bold
    position = 0, -100
    halign = center
    valign = center
}
```

### Date Display

```ini
label {
    monitor = 
    text = cmd[update:1000] echo "<b>$(date +'%A, %B %d')</b>"
    color = rgba(255, 255, 255, 0.8)
    font_size = 24
    font_family = Noto Sans
    position = 0, 20
    halign = center
    valign = center
}
```

---

## GTK Configuration

Location: `~/.config/gtk-3.0/settings.ini` and `~/.config/gtk-4.0/settings.ini`

```ini
[Settings]
# Theme
gtk-theme-name=Breeze-Dark
gtk-icon-theme-name=breeze-dark
gtk-fallback-icon-theme=Adwaita

# Font
gtk-font-name=Noto Sans 11

# Cursor
gtk-cursor-theme-name=breeze_cursors
gtk-cursor-theme-size=24

# Toolbar
gtk-toolbar-style=GTK_TOOLBAR_ICONS
gtk-toolbar-icon-size=GTK_ICON_SIZE_LARGE_TOOLBAR

# Deprecated options
gtk-button-images=0
gtk-menu-images=0

# Sounds
gtk-enable-event-sounds=0
gtk-enable-input-feedback-sounds=0

# Font rendering
gtk-xft-antialias=1
gtk-xft-hinting=1
gtk-xft-hintstyle=hintslight
gtk-xft-rgba=rgb

# Dark theme preference
gtk-application-prefer-dark-theme=1

# Window decoration (KDE style)
gtk-decoration-layout=icon,minimize,maximize,close:
```

---

## LazyVim Configuration

Location: `~/.config/nvim/`

### Plugin Configuration

Plugins are configured in `~/.config/nvim/lua/plugins/`:

```lua
-- oil.nvim configuration (lua/plugins/oil.lua)
return {
    "stevearc/oil.nvim",
    opts = {
        default_file_explorer = true,
        skip_confirm_for_simple_edits = true,
        view_options = {
            show_hidden = true,
        },
        keymaps = {
            ["g?"] = "actions.show_help",
            ["<CR>"] = "actions.select",
            ["<C-s>"] = { "actions.select", opts = { vertical = true } },
            ["<C-h>"] = { "actions.select", opts = { horizontal = true } },
            ["<C-t>"] = { "actions.select", opts = { tab = true } },
            ["<C-p>"] = "actions.preview",
            ["<C-c>"] = "actions.close",
            ["<C-l>"] = "actions.refresh",
            ["-"] = "actions.parent",
            ["_"] = "actions.open_cwd",
            ["`"] = "actions.cd",
            ["~"] = { "actions.cd", opts = { scope = "tab" } },
            ["gs"] = "actions.change_sort",
            ["gx"] = "actions.open_external",
            ["g."] = "actions.toggle_hidden",
        },
    },
    dependencies = { "nvim-tree/nvim-web-devicons" },
}
```

### Theme Configuration

```lua
-- lua/plugins/ui.lua
return {
    {
        "folke/tokyonight.nvim",
        lazy = false,
        priority = 1000,
        opts = {},
    },
    {
        "LazyVim/LazyVim",
        opts = {
            colorscheme = "tokyonight",
        },
    },
}
```

### LazyVim Settings

Location: `~/.config/nvim/.lazyvim.json`

```json
{
  "extras": [
    "lazyvim.plugins.extras.coding.mini-surround",
    "lazyvim.plugins.extras.editor.harpoon2",
    "lazyvim.plugins.extras.editor.telescope",
    "lazyvim.plugins.extras.formatting.prettier",
    "lazyvim.plugins.extras.lang.docker",
    "lazyvim.plugins.extras.lang.json",
    "lazyvim.plugins.extras.lang.markdown",
    "lazyvim.plugins.extras.lang.typescript",
    "lazyvim.plugins.extras.lang.yaml"
  ],
  "news": {
    "NEWS.md": "6520"
  },
  "version": 6
}
```

---

## Additional Resources

- [Niri Configuration Wiki](https://github.com/YaLTeR/niri/wiki/Configuring-niri)
- [Quickshell Documentation](https://github.com/quickshell/quickshell)
- [Dunst Configuration Wiki](https://github.com/dunst-project/dunst/wiki/Configuration)
- [LazyVim Documentation](https://www.lazyvim.org/)
