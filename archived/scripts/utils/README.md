# Utility Scripts Collection

General-purpose bash utilities for daily system management and productivity.

## 📁 Available Scripts

| Script | Description | Usage |
|--------|-------------|-------|
| `sysinfo.sh` | Display system information | `sysinfo` |
| `health-check.sh` | System and configuration health check | `health-check` |
| `backup-config.sh` | Backup configuration files | `backup-config [name]` |
| `reload-config.sh` | Reload configuration files | `reload-config [component]` |
| `clean-cache.sh` | Clean system and application caches | `clean-cache [target]` |
| `quick-launch.sh` | Application launcher with search | `quick-launch [search]` |
| `netinfo.sh` | Network information display | `netinfo` |
| `procmon.sh` | Process and resource monitoring | `procmon [option]` |

## 🚀 Installation

Add the scripts directory to your PATH:

```bash
# Add to ~/.bashrc
echo 'export PATH="$HOME/dotfiles/scripts/utils:$PATH"' >> ~/.bashrc
source ~/.bashrc
```

Or create symlinks in `~/.local/bin`:

```bash
mkdir -p ~/.local/bin
for script in scripts/utils/*.sh; do
    ln -s "$(pwd)/$script" ~/.local/bin/
done
```

## 📋 Script Details

### sysinfo.sh

Display comprehensive system information.

```bash
sysinfo
```

**Output includes:**
- OS and kernel version
- CPU and memory info
- Disk usage
- GPU information
- Display server (Wayland/X11)
- Installed packages count

### health-check.sh

Run system and configuration health checks.

```bash
health-check
```

**Checks:**
- Disk and memory usage
- Wayland session status
- Niri window manager
- Quickshell status
- Utility applications
- Neovim/LazyVim
- Configuration symlinks

### backup-config.sh

Backup and restore configuration files.

```bash
# Create backup
backup-config
backup-config niri        # Named backup

# List backups
backup-config --list

# Restore from backup
backup-config --restore
```

**Backs up:**
- `~/.config/niri`
- `~/.config/quickshell`
- `~/.config/dunst`
- `~/.config/bemenu`
- `~/.config/hypr`
- `~/.config/nvim`
- `~/.config/gtk-3.0`
- `~/.config/gtk-4.0`

### reload-config.sh

Reload configuration files without restarting.

```bash
reload-config             # Reload all
reload-config niri        # Reload only Niri
reload-config quickshell  # Reload only Quickshell
reload-config dunst       # Reload only Dunst
reload-config gtk         # Reload GTK settings
reload-config shell       # Reload shell configuration
```

### clean-cache.sh

Clean system and application caches.

```bash
clean-cache               # Clean all
clean-cache system        # Package cache
clean-cache neovim        # Neovim cache
clean-cache thumbnails    # Thumbnail cache
clean-cache tmp           # Temporary files
clean-cache logs          # Old log files

# Preview without cleaning
clean-cache --dry-run
```

### quick-launch.sh

Quick application launcher with search.

```bash
quick-launch firefox      # Launch Firefox
quick-launch term         # Search terminal apps
quick-launch --list       # List all applications
quick-launch --favorite   # Show favorites
```

### netinfo.sh

Display network information.

```bash
netinfo
```

**Shows:**
- External IP address
- Network interfaces
- DNS configuration
- Gateway information
- Connection status
- Listening ports

### procmon.sh

Process and resource monitoring.

```bash
procmon top               # Top CPU consumers
procmon mem               # Top memory consumers
procmon tree              # Process tree
procmon search nvim       # Search for process
procmon kill              # Interactive killer
```

## 🔧 Examples

### Daily Workflow

```bash
# Morning check
health-check

# Check system info
sysinfo

# Check network
netinfo
```

### Maintenance

```bash
# Backup before changes
backup-config pre-update

# Clean caches
clean-cache

# Reload after config changes
reload-config all
```

### Troubleshooting

```bash
# Check what's slow
procmon top

# Find process
procmon search firefox

# Check memory hogs
procmon mem
```

## 🎨 Customization

### Add Custom Favorites (quick-launch.sh)

Edit the `FAVORITES` array in `quick-launch.sh`:

```bash
declare -a FAVORITES=(
    "firefox:Firefox Browser"
    "kitty:Terminal"
    "your-app:Your App Name"
)
```

### Add Configs to Backup (backup-config.sh)

Edit the `configs` array in `backup-config.sh`:

```bash
local configs=(
    "niri"
    "quickshell"
    "your-config"
)
```

## 📊 Output Examples

### health-check

```
╔══════════════════════════════════════════════════════╗
║          System & Configuration Health Check         ║
╚══════════════════════════════════════════════════════╝

System
  ✓ Disk usage: 45%
  ✓ Memory usage: 62%
  ⚠ 12 updates available

Wayland Session
  ✓ Running on Wayland (wayland-0)
  ✓ XDG Desktop Portal running

Niri Window Manager
  ✓ Niri installed: niri 25.11
  ✓ Niri is running
  ✓ Niri config exists
  ✓ Niri config valid

Summary
  ✓ Passed:   18
  ⚠ Warnings: 2
  ✗ Failed:   0

  All checks passed!
```

### sysinfo

```
╔══════════════════════════════════════════════════════╗
║               System Information                     ║
╚══════════════════════════════════════════════════════╝

  OS:             Fedora Linux 43
  Kernel:         6.12.11-200.fc43.x86_64
  Architecture:   x86_64
  CPU:            AMD Ryzen 7 5800X (8 cores)
  Memory:         8.2Gi / 32Gi
  Disk (Root):    45Gi / 500Gi (10% used)
  GPU:            AMD Radeon RX 6700 XT
  Display:        Wayland (wayland-0)
  Window Manager: Niri (niri 25.11)
```

## 🐛 Troubleshooting

### Script not found

Ensure the scripts directory is in your PATH:

```bash
echo $PATH
export PATH="$HOME/dotfiles/scripts/utils:$PATH"
```

### Permission denied

Make scripts executable:

```bash
chmod +x scripts/utils/*.sh
```

### Command not found (dependencies)

Some scripts require additional tools:

```bash
# For procmon.sh
sudo dnf install bc

# For netinfo.sh
sudo dnf install NetworkManager
```
