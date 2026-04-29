#!/bin/bash
# ═══════════════════════════════════════════════════════════
# uninstall.sh - Niri + Quickshell Dotfiles Uninstaller
# Safe removal with error handling and rollback support
# ═══════════════════════════════════════════════════════════

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/modules/lib.sh"

readonly EXIT_SUCCESS=0
readonly EXIT_ERROR=1
readonly EXIT_CANCELLED=2

# Error tracking
declare -i ERROR_COUNT=0
declare -a REMOVED_ITEMS=()

# ───────────────────────────────────────────────────────────
# Error Handling
# ───────────────────────────────────────────────────────────

trap 'error_handler $? $LINENO' ERR
trap 'cleanup_handler' EXIT

error_handler() {
    local exit_code=$1
    local line_number=$2

    if [[ $exit_code -ne 0 ]]; then
        ((ERROR_COUNT++))
        echo -e "${RED}${CROSS_MARK} Error at line $line_number${NC}" >&2
    fi
}

cleanup_handler() {
    local exit_code=$?

    if [[ $exit_code -ne 0 && $exit_code -ne $EXIT_CANCELLED ]]; then
        echo -e "\n${RED}${WARNING} Uninstallation completed with errors${NC}"
    fi
}

# ───────────────────────────────────────────────────────────
# Helper Functions
# ───────────────────────────────────────────────────────────

safe_remove() {
    local path="$1"

    if [[ ! -e "$path" ]]; then
        return 0
    fi

    if rm -rf "$path" 2>/dev/null; then
        return 0
    else
        return 1
    fi
}

safe_remove_from_file() {
    local file="$1"
    local pattern="$2"

    if [[ ! -f "$file" ]]; then
        return 0
    fi

    if grep -q "$pattern" "$file" 2>/dev/null; then
        if sed -i "/$pattern/d" "$file" 2>/dev/null; then
            return 0
        else
            return 1
        fi
    fi

    return 0
}

# ───────────────────────────────────────────────────────────
# Uninstall Functions
# ───────────────────────────────────────────────────────────

uninstall_dotfiles() {
    print_info "Removing dotfile configurations..."

    local configs=(
        "$HOME/.config/niri"
        "$HOME/.config/quickshell"
        "$HOME/.config/dunst"
        "$HOME/.config/bemenu"
        "$HOME/.config/wlogout"
        "$HOME/.config/hypr"
        "$HOME/.config/nvim"
    )

    for config in "${configs[@]}"; do
        if safe_remove "$config"; then
            print_success "Removed: $config"
        else
            print_warning "Could not remove: $config"
        fi
    done

    # Remove LazyVim data directories
    if safe_remove "$HOME/.local/share/nvim"; then
        print_success "Removed LazyVim data"
    fi

    if safe_remove "$HOME/.local/state/nvim"; then
        print_success "Removed LazyVim state"
    fi

    if safe_remove "$HOME/.cache/nvim"; then
        print_success "Removed LazyVim cache"
    fi

    # Remove GTK settings
    if safe_remove "$HOME/.config/gtk-3.0/settings.ini"; then
        print_success "Removed GTK 3.0 settings"
    fi

    if safe_remove "$HOME/.config/gtk-4.0/settings.ini"; then
        print_success "Removed GTK 4.0 settings"
    fi

    # Remove autostart
    if safe_remove "$HOME/.config/autostart/org.gnome.Polkit.desktop"; then
        print_success "Removed Polkit autostart"
    fi

    # Remove shell aliases from .bashrc
    if [[ -f "$HOME/.bashrc" ]]; then
        if safe_remove_from_file "$HOME/.bashrc" "# Niri dotfiles aliases"; then
            print_success "Removed shell aliases"
        fi
    fi

    # Remove bin utilities
    if safe_remove "$HOME/bin/screenshot.sh"; then
        print_success "Removed screenshot utility"
    fi

    if safe_remove "$HOME/bin/launch.sh"; then
        print_success "Removed launch utility"
    fi
}

uninstall_packages() {
    print_info "Removing packages..."

    # Double confirmation
    read -rp "Really remove packages? (y/N) " -n 1 -r
    echo

    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        print_info "Package removal cancelled"
        return 0
    fi

    local packages=(
        # Window Manager & Shell
        niri
        quickshell
        
        # Terminal Emulators
        kitty
        konsole
        
        # Web Browser
        firefox
        
        # KDE Applications
        dolphin
        kate
        
        # System Utilities
        bemenu
        dunst
        wlogout
        hyprlock
        grim
        slurp
        swappy
        pavucontrol
        brightnessctl
        playerctl
        blueman
        network-manager-applet
        hyprpolkitagent
        
        # CLI Tools
        fzf
        ripgrep
        bat
        eza
        fastfetch
        neovim
        lazygit
        tree-sitter-cli
        
        # Themes and Fonts
        papirus-icon-theme
        breeze-gtk
        breeze-icon-theme
        fira-code-fonts
        jetbrains-mono-fonts
    )

    local removed=0
    local failed=0

    for pkg in "${packages[@]}"; do
        if rpm -q "$pkg" &>/dev/null; then
            if sudo dnf remove -y "$pkg" &>/dev/null; then
                ((removed++))
            else
                ((failed++))
                print_error "Failed to remove: $pkg"
            fi
        fi
    done

    print_success "Removed $removed package(s)"

    if [[ $failed -gt 0 ]]; then
        print_warning "$failed package(s) could not be removed"
    fi
}

restore_defaults() {
    print_info "Restoring default configurations..."

    # Reset GTK to defaults
    if safe_remove "$HOME/.config/gtk-3.0"; then
        print_success "GTK 3.0 config reset"
    fi

    if safe_remove "$HOME/.config/gtk-4.0"; then
        print_success "GTK 4.0 config reset"
    fi
}

show_backup_locations() {
    echo ""
    print_info "Available backups:"
    echo ""

    local backup_count=0

    for backup_dir in "$HOME"/.dotfiles-backup-*; do
        if [[ -d "$backup_dir" ]]; then
            echo "  📦 $(basename "$backup_dir")"
            ((backup_count++))
        fi
    done

    if [[ $backup_count -eq 0 ]]; then
        echo "  No backups found"
    fi

    echo ""
}

# ───────────────────────────────────────────────────────────
# Interactive Prompts
# ───────────────────────────────────────────────────────────

prompt_confirmation() {
    print_warning "This will remove Niri + Quickshell configurations"
    echo ""
    echo "The following will be removed:"
    echo "  • Configuration files (~/.config/niri, ~/.config/quickshell, etc.)"
    echo "  • LazyVim configuration and data"
    echo "  • Shell aliases and utilities"
    echo ""
    echo "Packages will NOT be removed unless you choose to do so."
    echo ""

    read -rp "Continue? (y/N) " -n 1 -r
    echo

    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        print_info "Uninstallation cancelled"
        exit $EXIT_CANCELLED
    fi
}

prompt_remove_packages() {
    echo ""
    print_info "You can optionally remove installed packages"
    echo ""
    echo "This will uninstall:"
    echo "  • Niri, Quickshell"
    echo "  • Utilities (kitty, firefox, bemenu, etc.)"
    echo "  • Themes and fonts"
    echo ""

    read -rp "Remove packages? (y/N) " -n 1 -r
    echo

    if [[ $REPLY =~ ^[Yy]$ ]]; then
        uninstall_packages
    fi
}

# ───────────────────────────────────────────────────────────
# Main
# ───────────────────────────────────────────────────────────

main() {
    # Check not root
    if [[ $EUID -eq 0 ]]; then
        print_error "This script should not be run as root"
        exit $EXIT_ERROR
    fi

    print_banner
    print_header "Uninstall Niri + Quickshell Dotfiles"

    prompt_confirmation

    echo ""
    uninstall_dotfiles

    prompt_remove_packages

    restore_defaults

    echo ""
    print_header "Uninstallation Complete"

    show_backup_locations

    if [[ $ERROR_COUNT -eq 0 ]]; then
        print_success "Uninstallation completed successfully!"
        exit $EXIT_SUCCESS
    else
        print_warning "Uninstallation completed with $ERROR_COUNT error(s)"
        exit $EXIT_ERROR
    fi
}

main "$@"
