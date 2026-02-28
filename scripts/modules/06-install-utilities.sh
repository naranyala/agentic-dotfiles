#!/bin/bash
# ═══════════════════════════════════════════════════════════
# 06-install-utilities.sh - Install utilities and applications
# Usage: ./scripts/modules/06-install-utilities.sh
# ═══════════════════════════════════════════════════════════

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib.sh"

main() {
    print_header "Installing Utilities and Applications"

    local utilities=(
        # Terminal
        konsole
        kitty
        
        # Web Browser
        firefox
        
        # File Manager (KDE)
        dolphin
        
        # Text Editor (KDE)
        kate
        
        # System Utilities
        bemenu
        dunst
        pavucontrol
        brightnessctl
        playerctl
        grim
        slurp
        wl-clipboard
        hyprpolkitagent
        network-manager-applet
        blueman
        wlogout
        hyprlock
        
        # CLI Tools
        fzf
        ripgrep
        bat
        eza
        neovim
        git
        curl
        tree-sitter-cli
        lazygit
        xclip
    )

    install_packages "${utilities[@]}" || {
        print_warning "Some utilities may not be installed"
    }

    print_success "Utilities installation complete"
}

main "$@"
