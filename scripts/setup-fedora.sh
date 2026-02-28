#!/bin/bash
# ═══════════════════════════════════════════════════════════
# LEGACY SETUP SCRIPT
# This script is deprecated. Please use scripts/install.sh
# ═══════════════════════════════════════════════════════════

echo "⚠️  This script is deprecated!"
echo ""
echo "Please use the new installer instead:"
echo ""
echo "  ./scripts/install.sh"
echo ""
echo "The new installer provides:"
echo "  • Interactive prompts"
echo "  • Multiple installation modes"
echo "  • Better error handling"
echo "  • Detailed logging"
echo "  • Uninstall support"
echo ""
echo "Continuing with legacy script in 3 seconds... (Ctrl+C to cancel)"
sleep 3
echo ""

# Fedora Setup Script for Niri + Quickshell Dotfiles
# This script installs all required dependencies and configures the system

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOTFILES_DIR="$(dirname "$SCRIPT_DIR")"

echo -e "${BLUE}╔════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║   Niri + Quickshell Dotfiles Setup for Fedora         ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════════════════════╝${NC}"
echo ""

print_error() {
    echo -e "${RED}✗${NC} $1"
}

print_info() {
    echo -e "${BLUE}ℹ${NC} $1"
}

# Check if running as root
if [[ $EUID -eq 0 ]]; then
    print_error "This script should not be run as root"
    exit 1
fi

# Check if running on Fedora
if [ ! -f /etc/fedora-release ]; then
    print_error "This script is designed for Fedora Linux"
    read -p "Continue anyway? (y/N) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
fi

print_info "System: $(cat /etc/fedora-release)"
echo ""

# Step 1: Update system
echo -e "${YELLOW}[1/8]${NC} Updating system packages..."
sudo dnf update -y
print_status "System updated"
echo ""

# Step 2: Enable RPM Fusion repositories (if not already enabled)
echo -e "${YELLOW}[2/8]${NC} Setting up RPM Fusion repositories..."
if ! rpm -qa | grep -q rpmfusion-nonfree-release; then
    sudo dnf install -y https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-$(rpm -E %fedora).noarch.rpm https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-$(rpm -E %fedora).noarch.rpm
    print_status "RPM Fusion repositories enabled"
else
    print_status "RPM Fusion already enabled"
fi
echo ""

# Step 3: Install core Wayland and graphics dependencies
echo -e "${YELLOW}[3/8]${NC} Installing core Wayland and graphics dependencies..."
sudo dnf install -y \
    wayland-protocols \
    wayland-devel \
    mesa-libEGL \
    mesa-libGL \
    mesa-vulkan-drivers \
    mesa-vulkan-drivers.i686 \
    libinput \
    libinput-devel \
    xdg-desktop-portal \
    xdg-desktop-portal-gtk \
    xdg-desktop-portal-gnome \
    pipewire \
    pipewire-pulseaudio \
    pipewire-alsa \
    wireplumber
print_status "Core Wayland dependencies installed"
echo ""

# Step 4: Install Niri window manager
echo -e "${YELLOW}[4/8]${NC} Installing Niri window manager..."

# Check if niri is already installed
if command -v niri &> /dev/null; then
    print_status "Niri is already installed"
else
    # Install from COPR (recommended for Fedora)
    if ! sudo dnf copr list | grep -q "gmod/niri"; then
        print_info "Adding Niri COPR repository..."
        sudo dnf copr enable -y gmod/niri
    fi
    
    sudo dnf install -y niri
    print_status "Niri window manager installed"
fi
echo ""

# Step 5: Install Quickshell
echo -e "${YELLOW}[5/8]${NC} Installing Quickshell..."

# Check if quickshell is already installed
if command -v quickshell &> /dev/null; then
    print_status "Quickshell is already installed"
else
    # Quickshell needs to be built from source or installed from COPR if available
    print_info "Installing Quickshell dependencies..."
    sudo dnf install -y \
        qt5-qtbase-devel \
        qt5-qtdeclarative-devel \
        qt5-qtwayland \
        cmake \
        gcc-c++ \
        git
    
    # Try COPR first
    if sudo dnf copr enable -y fynney/quickshell 2>/dev/null; then
        sudo dnf install -y quickshell
        print_status "Quickshell installed from COPR"
    else
        print_warning "Quickshell COPR not available, building from source..."
        cd /tmp
        git clone https://github.com/quickshell/quickshell.git
        cd quickshell
        mkdir build && cd build
        cmake .. -DCMAKE_BUILD_TYPE=Release
        make -j$(nproc)
        sudo make install
        cd ../..
        rm -rf /tmp/quickshell
        print_status "Quickshell built and installed from source"
    fi
fi
echo ""

# Step 6: Install additional utilities
echo -e "${YELLOW}[6/8]${NC} Installing additional utilities..."
sudo dnf install -y \
    kitty \
    firefox \
    nautilus \
    gnome-text-editor \
    bemenu \
    dunst \
    pavucontrol \
    pavucontrol-qt \
    brightnessctl \
    playerctl \
    grim \
    slurp \
    wl-clipboard \
    swappy \
    hyprpolkitagent \
    network-manager-applet \
    blueman \
    wlogout \
    hyprlock \
    adwaita-qt5 \
    adwaita-qt6 \
    fzf \
    ripgrep \
    bat \
    eza \
    fastfetch \
    git \
    vim \
    curl \
    wget

print_status "Additional utilities installed"
echo ""

# Step 7: Install icon themes and fonts
echo -e "${YELLOW}[7/8]${NC} Installing icon themes and fonts..."
sudo dnf install -y \
    adwaita-icon-theme \
    papirus-icon-theme \
    google-noto-sans-fonts \
    google-noto-sans-mono-fonts \
    google-noto-emoji-fonts \
    fira-code-fonts \
    jetbrains-mono-fonts

print_status "Icon themes and fonts installed"
echo ""

# Step 8: Setup dotfiles
echo -e "${YELLOW}[8/8]${NC} Setting up dotfiles..."

# Create backup of existing configs
BACKUP_DIR="$HOME/.dotfiles-backup-$(date +%Y%m%d-%H%M%S)"
echo ""
print_info "Creating backup directory: $BACKUP_DIR"
mkdir -p "$BACKUP_DIR"

# Backup and link Niri config
if [ -d "$HOME/.config/niri" ]; then
    print_info "Backing up existing Niri config..."
    mv "$HOME/.config/niri" "$BACKUP_DIR/niri"
fi
mkdir -p "$HOME/.config/niri"
ln -s "$DOTFILES_DIR/niri/config.kdl" "$HOME/.config/niri/config.kdl"
print_status "Niri config linked"

# Backup and link Quickshell config
if [ -d "$HOME/.config/quickshell" ]; then
    print_info "Backing up existing Quickshell config..."
    mv "$HOME/.config/quickshell" "$BACKUP_DIR/quickshell"
fi
mkdir -p "$HOME/.config/quickshell"
cp -r "$DOTFILES_DIR/quickshell/"* "$HOME/.config/quickshell/"
print_status "Quickshell config linked"

# Setup GTK theme
mkdir -p "$HOME/.config/gtk-3.0"
mkdir -p "$HOME/.config/gtk-4.0"

# Create GTK settings
cat > "$HOME/.config/gtk-3.0/settings.ini" << EOF
[Settings]
gtk-theme-name=Adwaita-dark
gtk-icon-theme-name=Papirus-Dark
gtk-font-name=Cantarell 11
gtk-cursor-theme-name=Adwaita
gtk-cursor-theme-size=24
gtk-toolbar-style=GTK_TOOLBAR_ICONS
gtk-toolbar-icon-size=GTK_ICON_SIZE_LARGE_TOOLBAR
gtk-button-images=0
gtk-menu-images=0
gtk-enable-event-sounds=0
gtk-enable-input-feedback-sounds=0
gtk-xft-antialias=1
gtk-xft-hinting=1
gtk-xft-hintstyle=hintslight
gtk-xft-rgba=rgb
gtk-application-prefer-dark-theme=1
EOF

cat > "$HOME/.config/gtk-4.0/settings.ini" << EOF
[Settings]
gtk-theme-name=Adwaita-dark
gtk-icon-theme-name=Papirus-Dark
gtk-font-name=Cantarell 11
gtk-cursor-theme-name=Adwaita
gtk-cursor-theme-size=24
gtk-enable-event-sounds=0
gtk-enable-input-feedback-sounds=0
gtk-xft-antialias=1
gtk-xft-hinting=1
gtk-xft-hintstyle=hintslight
gtk-xft-rgba=rgb
gtk-application-prefer-dark-theme=1
EOF

print_status "GTK settings configured"

# Setup autostart for polkit
mkdir -p "$HOME/.config/autostart"
if [ ! -f "$HOME/.config/autostart/org.gnome.Polkit.desktop" ]; then
    cat > "$HOME/.config/autostart/org.gnome.Polkit.desktop" << EOF
[Desktop Entry]
Type=Application
Name=Polkit Authentication Agent
Exec=/usr/bin/hyprpolkitagent
Hidden=false
NoDisplay=false
X-GNOME-Autostart-enabled=true
EOF
    print_status "Polkit autostart configured"
fi

# Setup shell aliases
if ! grep -q "# Niri dotfiles aliases" "$HOME/.bashrc" 2>/dev/null; then
    cat >> "$HOME/.bashrc" << 'EOF'

# Niri dotfiles aliases
alias niri-reload="niri msg reload"
alias niri-debug="niri msg debug"
alias qs-reload="quickshell reload"
alias dotfiles="cd $DOTFILES_DIR"
EOF
    print_status "Shell aliases added to .bashrc"
fi

print_status "Dotfiles setup complete"
echo ""

# Final configuration
echo -e "${GREEN}╔════════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║              Setup Complete!                           ║${NC}"
echo -e "${GREEN}╚════════════════════════════════════════════════════════╝${NC}"
echo ""
echo -e "${YELLOW}Next steps:${NC}"
echo ""
echo "1. Logout and select 'Niri' from the login screen (Wayland)"
echo "   or add 'exec niri' to your ~/.config/niri/start script"
echo ""
echo "2. If using startx or similar, create ~/.config/niri/start:"
echo -e "   ${BLUE}#!/bin/bash${NC}"
echo -e "   ${BLUE}export XDG_SESSION_TYPE=wayland${NC}"
echo -e "   ${BLUE}export XDG_CURRENT_DESKTOP=niri${NC}"
echo -e "   ${BLUE}exec niri${NC}"
echo ""
echo "3. Customize your configuration:"
echo "   - Niri config: ~/.config/niri/config.kdl"
echo "   - Quickshell:  ~/.config/quickshell/"
echo ""
echo "4. Useful commands:"
echo "   - niri msg reload          # Reload niri config"
echo "   - quickshell reload        # Reload quickshell bar"
echo "   - dotfiles                 # Navigate to dotfiles directory"
echo ""
echo -e "Backup of old configs saved to: ${BLUE}$BACKUP_DIR${NC}"
echo ""
