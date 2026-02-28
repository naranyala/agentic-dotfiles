# Niri + Quickshell Dotfiles

> A modern, Windows-like desktop experience for Fedora Linux using the Niri tiling window manager and Quickshell taskbar.

[![License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Fedora](https://img.shields.io/badge/Fedora-38%2B-3669C4?logo=fedora)](https://getfedora.org/)
[![Wayland](https://img.shields.io/badge/Wayland-Yes-green)](https://wayland.freedesktop.org/)
[![Niri](https://img.shields.io/badge/Niri-Scrollable%20Tiling-FF6B6B)](https://github.com/YaLTeR/niri)

---

## 📖 Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Screenshots](#screenshots)
- [Quick Start](#quick-start)
- [Installation](#installation)
- [Directory Structure](#directory-structure)
- [Keybindings](#keybindings)
- [Customization](#customization)
- [Troubleshooting](#troubleshooting)
- [FAQ](#faq)
- [Contributing](#contributing)
- [License](#license)

---

## 🌟 Overview

This dotfiles collection provides a complete desktop environment setup for Fedora Linux, combining:

- **Niri** - A scrollable tiling window manager that automatically arranges windows in columns
- **Quickshell** - A QtQuick-based shell for creating a polished, Windows-style taskbar
- **Supporting tools** - Dunst (notifications), Bemenu (launcher), Hyprlock (screen lock), and more

The result is a productive tiling WM setup with the familiarity of a Windows-style interface.

---

## ✨ Features

| Feature | Description |
|---------|-------------|
| 🪟 **Windows-like Taskbar** | Bottom panel with Start menu, task list, system tray, and clock |
| 📱 **Start Menu** | Application launcher with search and pinned apps |
| 🎨 **Dark Theme** | Windows 11-inspired color scheme with smooth animations |
| ⚡ **Tiling WM** | Automatic window management with Niri's column-based layout |
| 🔔 **Notifications** | Dunst daemon with styled popups |
| 📸 **Screenshots** | Utility script with area selection and editing |
| 🔒 **Screen Lock** | Hyprlock with blurred background and time display |
| ⌨️ **Intuitive Keys** | Vim-style navigation + Windows-like shortcuts |
| 🚀 **Easy Setup** | One-command installation script for Fedora |

---

## 📸 Screenshots

> *Add your screenshots here*

```
TODO: Add screenshots of:
- Desktop with taskbar
- Start menu open
- Notification display
- Screen lock
- Power menu
```

---

## 🚀 Quick Start

### Prerequisites

- **Fedora Linux 38+** (or other Wayland-compatible distribution)
- **Git** for cloning the repository
- **Internet connection** for downloading dependencies

### Installation

#### Option A: Interactive Installer (Recommended)

```bash
# 1. Clone the repository
git clone https://github.com/yourusername/naravisuals-agentic-dotfiles.git
cd naravisuals-agentic-dotfiles

# 2. Run the interactive installer
./scripts/install.sh

# 3. Logout and select "Niri" at the login screen
```

The installer provides:
- ✅ Interactive prompts for installation type
- ✅ Automatic backup of existing configurations
- ✅ Progress indicators and colored output
- ✅ Detailed logging to `/tmp/dotfiles-install-*.log`
- ✅ Post-installation summary with next steps

#### Option B: Unattended Installation

```bash
# Full installation (default)
./scripts/install.sh

# Minimal installation (core dependencies only)
./scripts/install.sh --minimal

# Configuration only (skip package installation)
./scripts/install.sh --config-only

# Skip backup of existing configs
./scripts/install.sh --no-backup
```

#### Option C: Legacy Script

```bash
# The original setup script is still available
./scripts/setup-fedora.sh
```

### Post-Installation

After logging into Niri:

1. **Test the taskbar** - Quickshell should start automatically
2. **Open a terminal** - Press `Super + Return`
3. **Launch apps** - Press `Super + D` for the application menu
4. **Reload config** - Press `Super + R` to reload Quickshell

---

## 📁 Directory Structure

```
naravisuals-agentic-dotfiles/
│
├── niri/
│   └── config.kdl              # Niri window manager configuration
│
├── quickshell/
│   ├── shell.qml               # Entry point (loaded by quickshell)
│   ├── main.qml                # ShellRoot with global config
│   ├── BarContainer.qml        # Main taskbar layout
│   ├── StartSection.qml        # Start button & pinned apps (with AppButton)
│   ├── TaskList.qml            # Open windows task list (auto-tracking)
│   ├── SystemTraySection.qml   # System tray, volume, clock
│   ├── qmldir                  # Module definition
│   └── README.md               # Quickshell configuration guide
│
├── dunst/
│   └── dunstrc                 # Notification daemon settings
│
├── bemenu/
│   └── config                  # Application launcher theme
│
├── wlogout/
│   └── style.css               # Power menu styling
│
├── hypr/
│   └── hyprlock.conf           # Screen lock configuration
│
├── bin/
│   ├── launch.sh               # Enhanced app launcher (bemenu-based)
│   └── screenshot.sh           # Screenshot utility script
│
├── scripts/
│   ├── install.sh              # Interactive installer (recommended)
│   ├── uninstall.sh            # Uninstaller script
│   └── setup-fedora.sh         # Legacy setup script
│
├── gtk/
│   └── settings.ini            # GTK theme configuration
│
├── .gitignore                  # Git ignore rules
├── LICENSE                     # MIT License
└── README.md                   # This file
```

---

## ⌨️ Keybindings

### Essential Shortcuts

| Keys | Action |
|------|--------|
| `Super + Return` | Open terminal (kitty) |
| `Super + D` | Open application launcher (bemenu) |
| `Super + Q` | Close focused window |
| `Super + Space` | Toggle floating mode |
| `Super + F` | Toggle fullscreen |
| `Super + R` | Reload Quickshell |

### Window Navigation (Vim-style)

| Keys | Action |
|------|--------|
| `Super + H` | Focus left column |
| `Super + L` | Focus right column |
| `Super + K` | Focus window up |
| `Super + J` | Focus window down |

### Window Management

| Keys | Action |
|------|--------|
| `Super + Shift + H` | Move column left |
| `Super + Shift + L` | Move column right |
| `Super + Shift + K` | Move column up |
| `Super + Shift + J` | Move column down |
| `Super + C` | Center window |

### Workspaces

| Keys | Action |
|------|--------|
| `Super + 1-9` | Switch to workspace 1-9 |
| `Super + 0` | Switch to workspace 10 |
| `Super + Tab` | Next workspace |
| `Super + Shift + Tab` | Previous workspace |
| `Super + Shift + 1-9` | Move window to workspace |

### System Controls

| Keys | Action |
|------|--------|
| `Super + B` | Bluetooth manager |
| `Super + M` | Volume control (pavucontrol) |
| `Super + L` | Lock screen |
| `Super + X` | Power menu |
| `Super + E` | File manager (Nautilus) |
| `Super + W` | Web browser (Firefox) |

### Screenshots

| Keys | Action |
|------|--------|
| `Super + Print` | Full screen screenshot |
| `Super + Alt + Print` | Area screenshot |

### Media Keys

| Key | Action |
|-----|--------|
| `XF86AudioRaiseVolume` | Volume up |
| `XF86AudioLowerVolume` | Volume down |
| `XF86AudioMute` | Toggle mute |
| `XF86MonBrightnessUp` | Brightness up |
| `XF86MonBrightnessDown` | Brightness down |

---

## 🎨 Customization

### Niri Configuration

Edit `~/.config/niri/config.kdl`:

```kdl
// Adjust gaps between windows
layout {
    gaps 8
    outer-gaps 8
}

// Change focus ring color
focus-ring {
    width 2
    color "#4a9eff"  // Change to your preferred color
}

// Add custom keybindings
binds {
    Mod {
        // Your custom binding
        T spawn "thunderbird"
    }
}
```

### Quickshell Taskbar

Edit files in `~/.config/quickshell/`:

```qml
// bar.qml - Change bar height and position
readonly property int barHeight: 48  // Adjust height
anchor: ShellSurface.Anchor.Bottom   // or .Top

// StartSection.qml - Modify pinned apps
property var apps: [
    {name: "Firefox", icon: "firefox", command: "firefox"},
    {name: "Your App", icon: "your-icon", command: "your-app"},
]

// SystemTraySection.qml - Change clock format
text: Qt.formatTime(now, "h:mm AP")  // 12-hour
text: Qt.formatTime(now, "HH:mm")    // 24-hour
```

### Color Scheme

The default Windows 11-inspired theme:

```qml
// In quickshell/bar.qml
readonly property color bgColor:     "#202020"  // Main background
readonly property color bgHover:     "#3a3a3a"  // Hover state
readonly property color bgActive:    "#4a4a4a"  // Active/focused
readonly property color accentColor: "#4a9eff"  // Accent blue
readonly property color textColor:   "#ffffff"  // Primary text
readonly property color textMuted:   "#aaaaaa"  // Secondary text
```

### Dunst Notifications

Edit `~/.config/dunst/dunstrc`:

```ini
[global]
    width = 350
    height = 100
    origin = bottom-right
    transparency = 10
    font = Segoe UI 11

[urgency_critical]
    background = "#202020"
    foreground = "#ffffff"
    frame_color = "#ff4444"
```

---

## 🛠️ Troubleshooting

### Common Issues

#### Niri Won't Start

```bash
# Check if running Wayland
echo $XDG_SESSION_TYPE

# Try software rendering
WLR_RENDERER=pixman niri

# Check GPU drivers
dmesg | grep -i drm
```

#### Quickshell Not Visible

```bash
# Check if running
pgrep quickshell

# View logs
journalctl --user -u quickshell

# Manual reload
quickshell reload

# Restart completely
killall quickshell && quickshell &
```

#### No Notifications Appearing

```bash
# Ensure dunst is running
pgrep dunst

# Start manually if needed
dunst &

# Check notification portal
systemctl --user status xdg-desktop-portal
```

#### Screen Tearing

Add to `~/.config/niri/config.kdl`:

```kdl
environment {
    WLR_NO_HARDWARE_CURSORS "1"
    WLR_DRM_NO_ATOMIC "1"
}
```

#### Icons Not Showing

```bash
# Install icon theme
sudo dnf install papirus-icon-theme adwaita-icon-theme

# Refresh icon cache
gtk-update-icon-cache
```

#### Audio Not Working

```bash
# Check PipeWire status
systemctl --user status pipewire

# Restart audio services
systemctl --user restart pipewire pipewire-pulse wireplumber
```

---

## ❓ FAQ

### Q: Can I use this on distributions other than Fedora?

**A:** Yes, but you'll need to adapt the installation script for your package manager (apt, pacman, zypper, etc.). The configuration files themselves are distribution-agnostic.

### Q: Does this work with NVIDIA GPUs?

**A:** Niri works with NVIDIA on Wayland, but you may need additional configuration:

```kdl
environment {
    WLR_NO_HARDWARE_CURSORS "1"
    __GLX_VENDOR_LIBRARY_NAME "nvidia"
}
```

### Q: How do I add more applications to the Start menu?

**A:** Edit `StartSection.qml` and add entries to the `apps` array:

```qml
{name: "App Name", icon: "app-icon-name", command: "app-command"}
```

### Q: Can I move the taskbar to the top?

**A:** Yes, in `bar.qml` change:
```qml
anchor: ShellSurface.Anchor.Top
```

### Q: How do I disable animations?

**A:** In `config.kdl`:
```kdl
animations {
    off
}
```

### Q: Where are screenshots saved?

**A:** By default, `~/Pictures/Screenshots/` with timestamps in filenames.

---

## 📦 Recommended Applications

| Category | Applications |
|----------|--------------|
| **Terminal** | kitty, alacritty, foot, wezterm |
| **Browser** | Firefox, Chrome, Brave, Librewolf |
| **File Manager** | Nautilus, Dolphin, Thunar, PCManFM |
| **Editor** | VS Code, Neovim, Sublime Text, GNOME Text Editor |
| **Media** | VLC, MPV, Celluloid |
| **Image** | GIMP, Krita, gThumb |
| **Office** | LibreOffice, OnlyOffice |

---

## 🗑️ Uninstallation

If you need to remove the dotfiles:

```bash
# Run the uninstaller
./scripts/uninstall.sh
```

The uninstaller offers:
- **Option 1**: Remove configurations only (keep packages)
- **Option 2**: Remove everything (configs + packages)
- **Option 3**: Restore defaults (reset to system defaults)

---

## 🔗 Resources

### Documentation

- [Niri Wiki](https://github.com/YaLTeR/niri/wiki)
- [Quickshell Documentation](https://github.com/quickshell/quickshell)
- [Wayland Architecture](https://wayland.freedesktop.org/docs/html/)
- [Dunst Configuration](https://github.com/dunst-project/dunst/wiki/Configuration)

### Communities

- [r/unixporn](https://www.reddit.com/r/unixporn/) - Desktop showcase
- [r/linux_gaming](https://www.reddit.com/r/linux_gaming/) - Gaming on Linux
- [Fedora Discussion](https://discussion.fedoraproject.org/)

### Related Projects

- [Hyprland](https://hyprland.org/) - Dynamic tiling WM
- [Sway](https://swaywm.org/) - i3-compatible Wayland WM
- [Waybar](https://github.com/Alexays/Waybar) - Alternative Wayland bar

---

## 🤝 Contributing

Contributions are welcome! Here's how you can help:

### Ways to Contribute

1. **Report bugs** - Open an issue with detailed steps to reproduce
2. **Suggest features** - Share ideas for improvements
3. **Submit PRs** - Fix bugs or add new features
4. **Improve docs** - Clarify instructions or add examples
5. **Share screenshots** - Help build the screenshots section

### Development Workflow

```bash
# Fork the repository
git clone https://github.com/yourusername/naravisuals-agentic-dotfiles.git
cd naravisuals-agentic-dotfiles

# Create a feature branch
git checkout -b feature/your-feature-name

# Make changes and test
# ...

# Commit with clear messages
git commit -m "feat: add new feature description"

# Push and create PR
git push origin feature/your-feature-name
```

### Code Style

- Use consistent indentation (4 spaces for KDL, 4 spaces for QML)
- Add comments for complex configurations
- Test changes before submitting

---

## 📝 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

```
MIT License

Copyright (c) 2026 naravisuals-agentic-dotfiles

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT.
```

---

## 🙏 Acknowledgments

- **[Niri](https://github.com/YaLTeR/niri)** - The innovative scrollable tiling window manager
- **[Quickshell](https://github.com/quickshell/quickshell)** - Beautiful Wayland shell components
- **[Dunst](https://github.com/dunst-project/dunst)** - Lightweight notification daemon
- **[Hyprlock](https://github.com/hyprwm/hyprlock)** - Modern screen locker
- **[Bemenu](https://github.com/Cloudef/bemenu)** - Dynamic menu library

---

<div align="center">

**Made with ❤️ for Fedora Linux**

[⬆ Back to Top](#niri--quickshell-dotfiles)

</div>
