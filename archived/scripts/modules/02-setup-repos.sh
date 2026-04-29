#!/bin/bash
# ═══════════════════════════════════════════════════════════
# 02-setup-repos.sh - Enable repositories (RPM Fusion, COPR)
# Usage: ./scripts/modules/02-setup-repos.sh
# ═══════════════════════════════════════════════════════════

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib.sh"

setup_rpm_fusion() {
    print_info "Setting up RPM Fusion repositories..."

    if rpm -qa | grep -q rpmfusion-nonfree-release; then
        print_success "RPM Fusion already enabled"
        return 0
    fi

    local rpmfusion_url="https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-$(rpm -E %fedora).noarch.rpm"
    local rpmfusion_nonfree_url="https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-$(rpm -E %fedora).noarch.rpm"

    if safe_exec sudo dnf install -y "$rpmfusion_url" "$rpmfusion_nonfree_url"; then
        print_success "RPM Fusion enabled"
    else
        print_warning "Failed to enable RPM Fusion"
        return 1
    fi
}

setup_coprs() {
    print_info "Setting up COPR repositories..."

    # Quickshell COPR
    add_copr "errornointernet/quickshell" || print_warning "Quickshell COPR may not be available"

    # Hyprland COPR (for hyprlock, hyprpolkitagent)
    add_copr "ashbuk/Hyprland-Fedora" || print_warning "Hyprland COPR may not be available"

    # Papirus icon theme COPR
    add_copr "madsa/papirus-icon-theme" 2>/dev/null || true
}

main() {
    print_header "Repository Setup"

    setup_rpm_fusion
    setup_coprs

    print_success "Repository setup complete"
}

main "$@"
