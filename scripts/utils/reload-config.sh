#!/bin/bash
# ═══════════════════════════════════════════════════════════
# Reload Config - Reload various configuration files
# Usage: reload-config [component]
# ═══════════════════════════════════════════════════════════

set -euo pipefail

# Colors
readonly GREEN='\033[0;32m'
readonly YELLOW='\033[1;33m'
readonly RED='\033[0;31m'
readonly NC='\033[0m'

print_success() { echo -e "${GREEN}✓${NC} $1"; }
print_warning() { echo -e "${YELLOW}⚠${NC} $1"; }
print_error() { echo -e "${RED}✗${NC} $1"; }

usage() {
    cat << EOF
Reload configuration files

Usage: $0 [component]

Components:
    all         Reload all configurations (default)
    niri        Reload Niri window manager
    quickshell  Reload Quickshell bar
    dunst       Reload Dunst notifications
    gtk         Reload GTK theme settings
    shell       Reload shell configuration

Options:
    --help, -h  Show this help

Examples:
    $0                  # Reload all configs
    $0 niri             # Reload only Niri
    $0 quickshell       # Reload only Quickshell
EOF
}

reload_niri() {
    echo "Reloading Niri..."
    
    if ! command -v niri &>/dev/null; then
        print_error "Niri not installed"
        return 1
    fi
    
    if niri msg reload 2>/dev/null; then
        print_success "Niri configuration reloaded"
    else
        print_warning "Could not reload Niri (may not be running)"
    fi
}

reload_quickshell() {
    echo "Reloading Quickshell..."
    
    if ! command -v quickshell &>/dev/null; then
        print_error "Quickshell not installed"
        return 1
    fi
    
    if pgrep -x quickshell &>/dev/null; then
        if quickshell reload 2>/dev/null; then
            print_success "Quickshell reloaded"
        else
            print_warning "Could not reload Quickshell"
        fi
    else
        print_warning "Quickshell not running"
    fi
}

reload_dunst() {
    echo "Reloading Dunst..."
    
    if ! command -v dunst &>/dev/null; then
        print_error "Dunst not installed"
        return 1
    fi
    
    if pgrep -x dunst &>/dev/null; then
        # Send SIGHUP to reload config
        pkill -HUP dunst && print_success "Dunst reloaded" || print_warning "Could not reload Dunst"
    else
        print_warning "Dunst not running"
    fi
}

reload_gtk() {
    echo "Reloading GTK settings..."
    
    # Reload GTK3 settings
    if command -v gsettings &>/dev/null; then
        # Trigger GTK settings reload
        gsettings set org.gnome.desktop.interface gtk-theme "$(gsettings get org.gnome.desktop.interface gtk-theme)" 2>/dev/null && \
            print_success "GTK settings refreshed" || \
            print_warning "Could not refresh GTK settings"
    else
        print_warning "gsettings not available"
    fi
}

reload_shell() {
    echo "Reloading shell configuration..."
    
    if [[ -f "$HOME/.bashrc" ]]; then
        # Source bashrc for current session
        source "$HOME/.bashrc" 2>/dev/null && \
            print_success "Shell configuration reloaded" || \
            print_warning "Could not reload shell configuration"
    else
        print_warning ".bashrc not found"
    fi
}

main() {
    local component="${1:-all}"
    
    case "$component" in
        --help|-h)
            usage
            ;;
        all)
            echo "Reloading all configurations..."
            echo ""
            reload_niri
            reload_quickshell
            reload_dunst
            reload_gtk
            reload_shell
            echo ""
            print_success "All configurations reloaded"
            ;;
        niri)
            reload_niri
            ;;
        quickshell)
            reload_quickshell
            ;;
        dunst)
            reload_dunst
            ;;
        gtk)
            reload_gtk
            ;;
        shell)
            reload_shell
            ;;
        *)
            print_error "Unknown component: $component"
            echo ""
            usage
            exit 1
            ;;
    esac
}

main "$@"
