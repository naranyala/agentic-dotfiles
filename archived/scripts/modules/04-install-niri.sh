#!/bin/bash
# ═══════════════════════════════════════════════════════════
# 04-install-niri.sh - Install Niri window manager
# Usage: ./scripts/modules/04-install-niri.sh
# ═══════════════════════════════════════════════════════════

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib.sh"

main() {
    print_header "Installing Niri Window Manager"

    if command_exists niri; then
        local version
        version=$(niri --version 2>&1 | head -1 || echo "unknown")
        print_success "Niri already installed ($version)"
        return 0
    fi

    print_info "Installing Niri from official repositories..."

    if install_packages niri; then
        print_success "Niri installed"
    else
        print_error "Failed to install Niri"
        print_info "You can install manually from: https://github.com/YaLTeR/niri"
        return 1
    fi
}

main "$@"
