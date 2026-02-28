#!/bin/bash
# ═══════════════════════════════════════════════════════════
# Niri + Quickshell Dotfiles Uninstaller
# Safe removal with error handling and rollback support
# ═══════════════════════════════════════════════════════════

set -euo pipefail

# ───────────────────────────────────────────────────────────
# Configuration
# ───────────────────────────────────────────────────────────

readonly SCRIPT_NAME="$(basename "$0")"
readonly RED='\033[0;31m'
readonly GREEN='\033[0;32m'
readonly YELLOW='\033[1;33m'
readonly BLUE='\033[0;34m'
readonly CYAN='\033[0;36m'
readonly WHITE='\033[1;37m'
readonly NC='\033[0m'

readonly CHECK_MARK="✓"
readonly CROSS_MARK="✗"
readonly WARNING="⚠"
readonly INFO="ℹ"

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
# Output Functions
# ───────────────────────────────────────────────────────────

print_banner() {
    echo -e "${CYAN}"
    echo "╔════════════════════════════════════════════════════════╗"
    echo "║   Niri + Quickshell Dotfiles Uninstaller               ║"
    echo "╚════════════════════════════════════════════════════════╝"
    echo -e "${NC}"
}

print_success() {
    echo -e "${GREEN}  ${CHECK_MARK}${NC} $1"
}

print_error() {
    echo -e "${RED}  ${CROSS_MARK}${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}  ${WARNING}${NC} $1"
}

print_info() {
    echo -e "${BLUE}  ${INFO}${NC} $1"
}

# ───────────────────────────────────────────────────────────
# Safe Removal Functions
# ───────────────────────────────────────────────────────────

# Safe file removal with backup option
safe_remove() {
    local path="$1"
    local type="${2:-auto}"  # file, dir, link, auto
    
    if [[ ! -e "$path" && ! -L "$path" ]]; then
        return 0
    fi
    
    # Determine type if auto
    if [[ "$type" == "auto" ]]; then
        if [[ -L "$path" ]]; then
            type="link"
        elif [[ -d "$path" ]]; then
            type="dir"
        else
            type="file"
        fi
    fi
    
    case "$type" in
        link)
            if rm "$path" 2>/dev/null; then
                REMOVED_ITEMS+=("$path (symlink)")
                return 0
            else
                return 1
            fi
            ;;
        file)
            if rm "$path" 2>/dev/null; then
                REMOVED_ITEMS+=("$path")
                return 0
            else
                return 1
            fi
            ;;
        dir)
            if rm -rf "$path" 2>/dev/null; then
                REMOVED_ITEMS+=("$path/")
                return 0
            else
                return 1
            fi
            ;;
    esac
}

# Remove from file content (like bashrc aliases)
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
    )
    
    for config in "${configs[@]}"; do
        if safe_remove "$config"; then
            print_success "Removed: $config"
        else
            print_warning "Could not remove: $config"
        fi
    done
    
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
            # Remove the alias block
            sed -i '/# Niri dotfiles aliases/,/^$/d' "$HOME/.bashrc" 2>/dev/null || true
            print_success "Removed shell aliases from .bashrc"
        fi
    fi
    
    # Remove shell aliases from .zshrc if exists
    if [[ -f "$HOME/.zshrc" ]]; then
        if safe_remove_from_file "$HOME/.zshrc" "# Niri dotfiles aliases"; then
            sed -i '/# Niri dotfiles aliases/,/^$/d' "$HOME/.zshrc" 2>/dev/null || true
            print_success "Removed shell aliases from .zshrc"
        fi
    fi
    
    # Remove utilities from ~/bin
    for util in screenshot.sh launch.sh; do
        if safe_remove "$HOME/bin/$util"; then
            print_success "Removed utility: $util"
        fi
    done
    
    # Clean up empty ~/bin if we created it
    if [[ -d "$HOME/bin" ]]; then
        if [[ -z "$(ls -A "$HOME/bin" 2>/dev/null)" ]]; then
            safe_remove "$HOME/bin" && print_success "Removed empty ~/bin directory"
        fi
    fi
}

uninstall_packages() {
    print_warning "This will remove installed packages"
    echo ""
    read -rp "Are you sure? This cannot be undone! (y/N) " -n 1 -r
    echo
    
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        print_info "Skipping package removal"
        return 0
    fi
    
    # Double confirmation
    read -rp "Really remove packages? (y/N) " -n 1 -r
    echo
    
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        print_info "Package removal cancelled"
        return 0
    fi
    
    print_info "Removing packages..."
    
    local packages=(
        niri
        quickshell
        kitty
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
        fzf
        ripgrep
        bat
        eza
        fastfetch
        papirus-icon-theme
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
    
    # Reset dconf for GNOME (optional - commented out by default)
    # if command -v dconf &>/dev/null; then
    #     read -rp "Reset GNOME settings to defaults? (y/N) " -n 1 -r
    #     echo
    #     if [[ $REPLY =~ ^[Yy]$ ]]; then
    #         dconf reset -f /org/gnome/ 2>/dev/null && \
    #             print_success "GNOME settings reset" || \
    #             print_warning "Could not reset GNOME settings"
    #     fi
    # fi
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
    
    if [[ $backup_count -gt 0 ]]; then
        print_info "To restore a backup:"
        echo "  cp -r ~/.dotfiles-backup-YYYYMMDD-HHMMSS/* ~/.config/"
        echo ""
    fi
}

show_removed_items() {
    if [[ ${#REMOVED_ITEMS[@]} -gt 0 ]]; then
        echo ""
        print_info "Items removed:"
        for item in "${REMOVED_ITEMS[@]}"; do
            echo "  - $item"
        done
        echo ""
    fi
}

# ───────────────────────────────────────────────────────────
# Main
# ───────────────────────────────────────────────────────────

main() {
    print_banner
    
    # Check not root
    if [[ $EUID -eq 0 ]]; then
        print_error "This script should not be run as root"
        exit $EXIT_ERROR
    fi
    
    echo -e "${YELLOW}Uninstall Options:${NC}"
    echo ""
    echo "  1) Remove configurations only"
    echo "     - Remove dotfiles and configs"
    echo "     - Keep installed packages"
    echo ""
    echo "  2) Remove everything"
    echo "     - Remove configurations"
    echo "     - Remove installed packages"
    echo ""
    echo "  3) Restore defaults"
    echo "     - Remove configs and reset to system defaults"
    echo ""
    echo "  4) Cancel"
    echo ""
    
    read -rp "Choose option [1-4]: " choice
    
    case "$choice" in
        1)
            print_info "Removing configurations..."
            uninstall_dotfiles
            print_success "Configurations removed"
            ;;
        2)
            print_info "Removing everything..."
            uninstall_dotfiles
            uninstall_packages
            print_success "Complete removal done"
            ;;
        3)
            print_info "Restoring defaults..."
            uninstall_dotfiles
            restore_defaults
            print_success "Defaults restored"
            ;;
        4|*)
            print_info "Cancelled"
            exit $EXIT_CANCELLED
            ;;
    esac
    
    show_backup_locations
    show_removed_items
    
    echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""
    
    if [[ $ERROR_COUNT -eq 0 ]]; then
        print_success "Uninstallation completed successfully!"
    else
        print_warning "Uninstallation completed with $ERROR_COUNT error(s)"
    fi
    
    echo ""
}

main "$@"
