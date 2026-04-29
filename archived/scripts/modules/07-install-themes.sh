#!/bin/bash
# ═══════════════════════════════════════════════════════════
# 07-install-themes.sh - Install themes, icons, and fonts
# Usage: ./scripts/modules/07-install-themes.sh
# ═══════════════════════════════════════════════════════════

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib.sh"

main() {
    print_header "Installing Themes, Icons, and Fonts"

    local theme_packages=(
        # GTK themes
        adwaita-icon-theme
        
        # KDE Breeze theme and icons (for KDE apps)
        breeze-gtk
        breeze-icon-theme
        
        # Papirus icon theme (alternative)
        papirus-icon-theme
        
        # Fonts
        google-noto-sans-fonts
        google-noto-sans-mono-fonts
        fira-code-fonts
    )

    install_packages "${theme_packages[@]}" || {
        print_warning "Some themes/fonts may not be installed"
    }

    print_success "Themes and fonts installation complete"
}

main "$@"
