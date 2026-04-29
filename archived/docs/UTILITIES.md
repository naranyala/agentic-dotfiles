# Utility Scripts Documentation

Documentation for the general-purpose utility scripts included with the dotfiles.

## Table of Contents

- [Overview](#overview)
- [System Utilities](#system-utilities)
- [Configuration Utilities](#configuration-utilities)
- [Maintenance Utilities](#maintenance-utilities)
- [Installation](#installation)

---

## Overview

The `scripts/utils/` directory contains general-purpose bash scripts for daily system management and productivity. These scripts are independent of the installation process and can be used on their own.

### Available Scripts

| Script | Description |
|--------|-------------|
| `sysinfo.sh` | Display system information |
| `health-check.sh` | System and configuration health check |
| `backup-config.sh` | Backup and restore configurations |
| `reload-config.sh` | Reload configuration files |
| `clean-cache.sh` | Clean system and application caches |
| `quick-launch.sh` | Application launcher with search |
| `netinfo.sh` | Network information display |
| `procmon.sh` | Process and resource monitoring |

---

## Installation

### Add to PATH

Add the scripts directory to your PATH in `~/.bashrc`:

```bash
export PATH="$HOME/dotfiles/scripts/utils:$PATH"
```

Then reload your shell:

```bash
source ~/.bashrc
```

### Create Symlinks

Alternatively, create symlinks in `~/.local/bin`:

```bash
mkdir -p ~/.local/bin
for script in ~/dotfiles/scripts/utils/*.sh; do
    ln -s "$script" ~/.local/bin/$(basename "$script" .sh)
done
```

---

## System Utilities

### sysinfo.sh

Display comprehensive system information.

**Usage**:
```bash
sysinfo
```

**Output includes**:
- OS and kernel version
- CPU model and core count
- Memory usage
- Disk usage
- GPU information
- Display server (Wayland/X11)
- Window manager version
- Installed packages count
- Key packages status

**Example output**:
```
System Information
==================================================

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

---

### netinfo.sh

Display network information.

**Usage**:
```bash
netinfo
```

**Output includes**:
- External IP address
- Hostname
- Network interfaces (name, status, IP, MAC)
- DNS servers
- Default gateway
- Connection test results
- Network manager status
- Listening ports

**Example output**:
```
Network Information
==================================================

External IP
──────────────────────────────────────────────────
  Public IP:    203.0.113.42

Host Information
──────────────────────────────────────────────────
  Hostname:     mycomputer
  OS:           Fedora Linux 43

Network Interfaces
──────────────────────────────────────────────────
  Interface:    enp1s0
  Status:       UP
  IP Address:   192.168.1.100
  MAC Address:  aa:bb:cc:dd:ee:ff
```

---

### procmon.sh

Process and resource monitoring.

**Usage**:
```bash
procmon top           # Top CPU consumers
procmon mem           # Top memory consumers
procmon tree          # Process tree
procmon search nvim   # Search for process
procmon kill          # Interactive process killer
```

**Options**:
- `top` - Show top 15 processes by CPU usage
- `mem` - Show top 15 processes by memory usage
- `tree` - Display process tree
- `search <pattern>` - Search for processes by name
- `kill` - Interactive process killer

**Example**:
```bash
# Find high CPU processes
procmon top

# Search for firefox
procmon search firefox

# Kill a process interactively
procmon kill
```

---

## Configuration Utilities

### health-check.sh

Run system and configuration health checks.

**Usage**:
```bash
health-check
```

**Checks performed**:
- Disk usage (warning at 80%, critical at 90%)
- Memory usage
- System updates available
- Wayland session status
- XDG Desktop Portal status
- Niri installation and running status
- Niri configuration validity
- Quickshell installation and running status
- Utility applications installed
- Neovim/LazyVim status
- Configuration symlinks status

**Exit codes**:
- 0 - All checks passed
- 1 - Some checks failed

**Example output**:
```
System & Configuration Health Check
==================================================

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

---

### backup-config.sh

Backup and restore configuration files.

**Usage**:
```bash
backup-config             # Create backup
backup-config mybackup    # Create named backup
backup-config --list      # List existing backups
backup-config --restore   # Restore from backup
```

**Configurations backed up**:
- `~/.config/niri`
- `~/.config/quickshell`
- `~/.config/dunst`
- `~/.config/bemenu`
- `~/.config/hypr`
- `~/.config/nvim`
- `~/.config/gtk-3.0`
- `~/.config/gtk-4.0`

**Backup location**: `~/.config-backups/`

**Examples**:
```bash
# Create backup before making changes
backup-config pre-update

# List all backups
backup-config --list

# Restore from a specific backup
backup-config --restore
```

**Output**:
```
Backing up configurations...

  ✓ Backed up: niri
  ✓ Backed up: quickshell
  ✓ Backed up: dunst
  ⚠ Skipped (not found): bemenu
  ✓ Backed up: hypr

Backup complete: /home/user/.config-backups/pre-update-20260228-120000
Files: 6 backed up, 2 skipped
Size: 15M
```

---

### reload-config.sh

Reload configuration files without restarting applications.

**Usage**:
```bash
reload-config             # Reload all
reload-config niri        # Reload only Niri
reload-config quickshell  # Reload only Quickshell
reload-config dunst       # Reload only Dunst
reload-config gtk         # Reload GTK settings
reload-config shell       # Reload shell configuration
```

**Examples**:
```bash
# Reload everything
reload-config

# Reload only Niri after editing config
reload-config niri

# Reload Quickshell after editing QML
reload-config quickshell
```

---

## Maintenance Utilities

### clean-cache.sh

Clean system and application caches.

**Usage**:
```bash
clean-cache               # Clean all caches
clean-cache system        # Package cache only
clean-cache neovim        # Neovim cache only
clean-cache thumbnails    # Thumbnail cache only
clean-cache tmp           # Temporary files only
clean-cache logs          # Log files only
clean-cache --dry-run     # Preview without cleaning
```

**Targets**:
- `system` - DNF package cache
- `neovim` - Neovim cache and state
- `thumbnails` - Thumbnail cache
- `tmp` - Temporary files and trash
- `logs` - Old log files (7+ days)

**Examples**:
```bash
# Preview what would be cleaned
clean-cache --dry-run

# Clean Neovim cache only
clean-cache neovim

# Clean everything
clean-cache
```

**Output**:
```
Cache Cleanup
==================================================

Current cache sizes:

  /home/user/.cache: 1.2G
  /home/user/.local/share/nvim: 45M
  /home/user/.local/state/nvim: 12M

Cleaning system package cache...
  ✓ System package cache cleaned

Cleaning Neovim cache...
  ✓ Removed: /home/user/.cache/nvim
  ✓ Removed: /home/user/.local/state/nvim

Cache cleanup complete

New cache sizes:

  /home/user/.cache: 256M
  /home/user/.local/share/nvim: 0
  /home/user/.local/state/nvim: 0
```

---

### quick-launch.sh

Quick application launcher with search functionality.

**Usage**:
```bash
quick-launch firefox      # Launch Firefox
quick-launch term         # Search for terminal apps
quick-launch --list       # List all applications
quick-launch --favorite   # Show favorite applications
```

**Options**:
- `--list` - List all available applications
- `--favorite` - Show favorite applications
- `--recent` - Show recent applications (not implemented)

**Examples**:
```bash
# Launch Firefox directly
quick-launch firefox

# Search for terminal emulators
quick-launch term

# List all applications
quick-launch --list
```

**Customize favorites**:

Edit the `FAVORITES` array in `quick-launch.sh`:

```bash
declare -a FAVORITES=(
    "firefox:Firefox Browser"
    "kitty:Terminal"
    "dolphin:File Manager"
    "kate:Text Editor"
)
```

---

## Script Options

### Common Options

Most scripts support these common options:

| Option | Description |
|--------|-------------|
| `--help`, `-h` | Show help message |
| `--dry-run`, `-n` | Preview actions without executing |

### Color Output

All scripts use colored output:

- Green - Success
- Yellow - Warning
- Red - Error
- Blue - Information
- Cyan - Headers

---

## Integration

### Shell Aliases

Add convenient aliases to `~/.bashrc`:

```bash
alias sysinfo='~/dotfiles/scripts/utils/sysinfo.sh'
alias health='~/dotfiles/scripts/utils/health-check.sh'
alias backup='~/dotfiles/scripts/utils/backup-config.sh'
alias reload='~/dotfiles/scripts/utils/reload-config.sh'
alias clean='~/dotfiles/scripts/utils/clean-cache.sh'
alias netinfo='~/dotfiles/scripts/utils/netinfo.sh'
alias procmon='~/dotfiles/scripts/utils/procmon.sh'
```

### Keybindings

Add keybindings in `~/.config/niri/config.kdl`:

```kdl
binds {
    Mod {
        I spawn "sysinfo"
        H spawn "health-check"
        B spawn "backup-config"
    }
}
```

---

## Troubleshooting

### Script Not Found

Ensure the scripts directory is in your PATH:

```bash
echo $PATH
export PATH="$HOME/dotfiles/scripts/utils:$PATH"
```

### Permission Denied

Make scripts executable:

```bash
chmod +x ~/dotfiles/scripts/utils/*.sh
```

### Missing Dependencies

Some scripts require additional tools:

```bash
# For procmon.sh
sudo dnf install bc

# For netinfo.sh
sudo dnf install NetworkManager
```

---

## Examples

### Daily Workflow

```bash
# Morning system check
health-check

# Check network status
netinfo

# Check resource usage
procmon top
```

### Before Making Changes

```bash
# Backup current configuration
backup-config pre-changes

# Make changes to config files
# ...

# Reload affected services
reload-config niri
reload-config quickshell

# Verify everything works
health-check
```

### Maintenance

```bash
# Clean caches
clean-cache

# Check for issues
health-check

# View system info
sysinfo
```

---

## Resources

- [Bash Scripting Guide](https://tldp.org/LDP/abs/html/)
- [Fedora Documentation](https://docs.fedoraproject.org/)
- [Shell Style Guide](https://google.github.io/styleguide/shellguide.html)
