#!/bin/bash
# ═══════════════════════════════════════════════════════════
# 03-install-core.sh - Install core Wayland dependencies
# Usage: ./scripts/modules/03-install-core.sh
# ═══════════════════════════════════════════════════════════

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib.sh"

main() {
    print_header "Installing Core Wayland Dependencies"

    local core_packages=(
        wayland-protocols-devel
        wayland-devel
        mesa-libEGL
        mesa-libGL
        mesa-vulkan-drivers
        libinput
        xdg-desktop-portal
        xdg-desktop-portal-gtk
        pipewire
        pipewire-pulseaudio
        wireplumber
    )

    install_packages "${core_packages[@]}" || {
        print_warning "Some core dependencies may not be installed"
    }

    print_success "Core dependencies installation complete"
}

main "$@"
