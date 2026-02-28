# Troubleshooting Guide

Comprehensive troubleshooting guide for common issues with the Niri + Quickshell dotfiles.

## Table of Contents

- [Installation Issues](#installation-issues)
- [Niri Issues](#niri-issues)
- [Quickshell Issues](#quickshell-issues)
- [Display Issues](#display-issues)
- [Audio Issues](#audio-issues)
- [Application Issues](#application-issues)
- [Performance Issues](#performance-issues)
- [Network Issues](#network-issues)

---

## Installation Issues

### Script Fails with Sudo Error

**Problem**: Installation script fails with "Unable to get sudo privileges"

**Solution**:
```bash
# Verify sudo is installed
which sudo

# Test sudo access
sudo -v

# If sudo is not installed
su -
dnf install sudo
usermod -aG wheel yourusername
```

### Package Installation Fails

**Problem**: DNF fails to install packages

**Solution**:
```bash
# Clean DNF cache
sudo dnf clean all

# Refresh metadata
sudo dnf makecache

# Remove problematic COPR
sudo dnf copr remove <repo-name>

# Retry installation
./scripts/install.sh
```

### COPR Repository Issues

**Problem**: COPR repository not available or fails

**Solution**:
```bash
# List enabled COPRs
sudo dnf copr list

# Manually enable Quickshell COPR
sudo dnf copr enable errornointernet/quickshell

# Manually enable Hyprland COPR
sudo dnf copr enable ashbuk/Hyprland-Fedora
```

### Disk Space Issues

**Problem**: "Insufficient disk space" error

**Solution**:
```bash
# Check available space
df -h

# Clean DNF cache
sudo dnf clean all

# Remove old kernels
sudo dnf remove --oldinstallonly

# Check large files
du -sh ~/* | sort -h | tail -10
```

---

## Niri Issues

### Niri Won't Start

**Problem**: Niri fails to start or crashes immediately

**Solution**:
```bash
# Check session type
echo $XDG_SESSION_TYPE

# Try software rendering
WLR_RENDERER=pixman niri

# Check GPU drivers
dmesg | grep -i drm
lspci | grep -i vga

# Check for Wayland compositor conflicts
pkill gnome-shell
pkill kwin_wayland
```

### Niri Starts but No Windows Visible

**Problem**: Niri runs but windows are not visible

**Solution**:
```bash
# Check if windows are floating
# Press Super + Space to toggle floating mode

# Check workspace
# Press Super + 1 to return to workspace 1

# Reload configuration
niri msg reload
```

### Keybindings Not Working

**Problem**: Keyboard shortcuts do not work

**Solution**:
```bash
# Check keyboard layout
localectl status

# Test keybinding
niri msg debug

# Reload configuration
niri msg reload

# Check for conflicting keybindings
cat ~/.config/niri/config.kdl | grep -A 5 binds
```

### Niri Configuration Errors

**Problem**: Configuration file has errors

**Solution**:
```bash
# Validate configuration
niri msg reload 2>&1

# Check syntax
cat ~/.config/niri/config.kdl

# Restore default config
cp ~/dotfiles/niri/config.kdl ~/.config/niri/config.kdl
```

---

## Quickshell Issues

### Quickshell Not Visible

**Problem**: Taskbar does not appear

**Solution**:
```bash
# Check if running
pgrep quickshell

# View logs
journalctl --user -u quickshell

# Restart Quickshell
killall quickshell && quickshell &

# Manual reload
quickshell reload
```

### Quickshell Crashes

**Problem**: Quickshell crashes or freezes

**Solution**:
```bash
# Check for Qt errors
QT_LOGGING_RULES="*.debug=true" quickshell

# Restart
killall quickshell
quickshell &

# Check configuration
ls -la ~/.config/quickshell/
```

### Pinned Apps Not Launching

**Problem**: Clicking pinned apps does nothing

**Solution**:
```bash
# Verify applications are installed
which dolphin
which konsole
which kate
which firefox

# Check icon theme
gtk-update-icon-cache

# Restart Quickshell
quickshell reload
```

### Clock or System Tray Missing

**Problem**: System tray or clock not displaying

**Solution**:
```bash
# Check system tray applications
pgrep nm-applet
pgrep blueman-applet

# Restart applets
killall nm-applet
nm-applet --indicator &

# Reload Quickshell
quickshell reload
```

---

## Display Issues

### Screen Tearing

**Problem**: Screen tearing during window movement

**Solution**:

Add to `~/.config/niri/config.kdl`:
```kdl
environment {
    WLR_NO_HARDWARE_CURSORS "1"
    WLR_DRM_NO_ATOMIC "1"
}
```

### Fractional Scaling Issues

**Problem**: UI elements too small or blurry

**Solution**:

Add to `~/.config/niri/config.kdl`:
```kdl
environment {
    WLR_SCALE_BUFFER_HANDOVER "1"
    QT_AUTO_SCREEN_SCALE_FACTOR "1"
    GDK_SCALE "1"
    GDK_DPI_SCALE "1"
}
```

### Multiple Monitor Issues

**Problem**: Monitors not detected or wrong arrangement

**Solution**:
```bash
# List outputs
wlr-randr

# Configure outputs in niri/config.kdl
output "DP-1" {
    position 0 0
    scale 1.0
}

output "HDMI-A-1" {
    position 1920 0
    scale 1.0
}
```

### Black Screen on Login

**Problem**: Black screen after selecting Niri session

**Solution**:
```bash
# Switch to TTY
Ctrl + Alt + F3

# Login and check logs
journalctl -u gdm

# Try starting manually
niri
```

---

## Audio Issues

### No Sound Output

**Problem**: No audio from applications

**Solution**:
```bash
# Check PipeWire status
systemctl --user status pipewire

# Restart audio services
systemctl --user restart pipewire pipewire-pulse wireplumber

# Check default sink
wpctl status

# Open volume control
pavucontrol
```

### Microphone Not Working

**Problem**: Microphone not detected or not working

**Solution**:
```bash
# Check input devices
wpctl status

# Unmute microphone
wpctl set-mute @DEFAULT_AUDIO_SOURCE@ 0

# Test microphone
arecord -d 5 test.wav
aplay test.wav
```

### Volume Keys Not Working

**Problem**: Media keys do not change volume

**Solution**:
```bash
# Test key events
evtest

# Check wireplumber
systemctl --user status wireplumber

# Restart wireplumber
systemctl --user restart wireplumber
```

---

## Application Issues

### Applications Not Starting

**Problem**: Applications fail to launch

**Solution**:
```bash
# Check if application is installed
which <application>

# Try launching from terminal
<application>

# Check for errors
journalctl -xe
```

### GTK Applications Look Wrong

**Problem**: GTK applications have wrong theme

**Solution**:
```bash
# Verify GTK config
cat ~/.config/gtk-3.0/settings.ini

# Install theme
sudo dnf install breeze-gtk

# Restart applications
```

### KDE Applications Not Starting

**Problem**: Dolphin, Konsole, or Kate fail to start

**Solution**:
```bash
# Install KDE dependencies
sudo dnf install kde-filesystem kf5-kio

# Try launching
dolphin --no-splash

# Check for errors
journalctl -xe
```

### Firefox Display Issues

**Problem**: Firefox has rendering issues

**Solution**:
```bash
# Disable hardware acceleration in Firefox
# Settings > General > Performance > Uncheck "Use recommended performance settings"

# Or launch with software rendering
MOZ_WEBRENDER=0 firefox
```

---

## Performance Issues

### Slow Performance

**Problem**: System feels sluggish

**Solution**:
```bash
# Check resource usage
htop

# Check for memory pressure
free -h

# Disable animations in niri/config.kdl
animations {
    off
}

# Reduce blur effects
```

### High Memory Usage

**Problem**: High memory consumption

**Solution**:
```bash
# Check memory hogs
ps -eo pid,user,%mem,comm --sort=-%mem | head -10

# Restart Quickshell if using too much memory
killall quickshell && quickshell &

# Reduce open applications
```

### Slow Startup

**Problem**: Slow login or application startup

**Solution**:
```bash
# Check startup time
systemd-analyze blame

# Disable unnecessary startup applications
# Edit ~/.config/niri/config.kdl and remove unnecessary spawn-at-startup

# Clean cache
./scripts/utils/clean-cache.sh
```

---

## Network Issues

### WiFi Not Working

**Problem**: WiFi not connecting

**Solution**:
```bash
# Check network manager
nmcli device status

# Restart network manager
sudo systemctl restart NetworkManager

# Check WiFi device
nmcli radio wifi

# Enable WiFi
nmcli radio wifi on
```

### Network Applet Not Showing

**Problem**: Network manager applet not in system tray

**Solution**:
```bash
# Start applet manually
nm-applet --indicator &

# Add to autostart
echo "nm-applet --indicator &" >> ~/.config/niri/config.kdl
```

### Bluetooth Not Working

**Problem**: Bluetooth not connecting

**Solution**:
```bash
# Check Bluetooth status
systemctl status bluetooth

# Start Bluetooth service
sudo systemctl start bluetooth

# Open Bluetooth manager
blueman-manager
```

---

## Notification Issues

### Notifications Not Appearing

**Problem**: No notifications showing

**Solution**:
```bash
# Check if dunst is running
pgrep dunst

# Start dunst manually
dunst &

# Check notification portal
systemctl --user status xdg-desktop-portal

# Test notification
notify-send "Test" "Notification test"
```

### Notification Styling Wrong

**Problem**: Notifications look incorrect

**Solution**:
```bash
# Check dunst configuration
cat ~/.config/dunst/dunstrc

# Restart dunst
killall dunst && dunst &
```

---

## Screen Lock Issues

### Hyprlock Not Starting

**Problem**: Screen lock does not activate

**Solution**:
```bash
# Test hyprlock
hyprlock

# Check configuration
cat ~/.config/hypr/hyprlock.conf

# Install hyprlock if missing
sudo dnf install hyprlock
```

### Cannot Unlock

**Problem**: Unable to unlock screen

**Solution**:
```bash
# Check PAM configuration
sudo pam-auth-update

# Verify polkit agent is running
pgrep hyprpolkitagent

# Restart polkit agent
killall hyprpolkitagent && hyprpolkitagent &
```

---

## Backup and Recovery

### Restore Configuration

**Problem**: Need to restore previous configuration

**Solution**:
```bash
# List backups
ls -la ~/.dotfiles-backup-*

# Restore from backup
cp -r ~/.dotfiles-backup-YYYYMMDD-HHMMSS/niri ~/.config/

# Or use backup utility
./scripts/utils/backup-config.sh --restore
```

### Reset to Defaults

**Problem**: Want to reset all configurations

**Solution**:
```bash
# Remove configurations
rm -rf ~/.config/niri
rm -rf ~/.config/quickshell
rm -rf ~/.config/dunst

# Reinstall from dotfiles
./scripts/modules/09-configure-dotfiles.sh --force
```

---

## Getting Help

### Check Logs

```bash
# Installation logs
cat /tmp/dotfiles-install-*.log
cat /tmp/dotfiles-errors-*.log

# System logs
journalctl -xe

# User session logs
journalctl --user -xe
```

### System Information

```bash
# Run system info utility
./scripts/utils/sysinfo.sh

# Check health
./scripts/utils/health-check.sh
```

### Report Issues

When reporting issues, include:

1. Fedora version: `cat /etc/fedora-release`
2. Niri version: `niri --version`
3. Error logs from `/tmp/`
4. Steps to reproduce the issue

---

## Resources

- [Niri Wiki](https://github.com/YaLTeR/niri/wiki)
- [Quickshell GitHub](https://github.com/quickshell/quickshell)
- [Fedora Documentation](https://docs.fedoraproject.org/)
- [Arch Wiki - Wayland](https://wiki.archlinux.org/title/Wayland)
