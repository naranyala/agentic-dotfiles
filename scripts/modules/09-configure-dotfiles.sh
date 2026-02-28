#!/bin/bash
# ═══════════════════════════════════════════════════════════
# 09-configure-dotfiles.sh - Configure dotfiles with symlink management
# Usage: ./scripts/modules/09-configure-dotfiles.sh [--dry-run] [--force]
# ═══════════════════════════════════════════════════════════

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib.sh"

# DOTFILES_DIR is the repository root (two levels up from modules/)
DOTFILES_DIR="$(dirname "$(dirname "$SCRIPT_DIR")")"
BACKUP_DIR="$HOME/.dotfiles-backup-$(date +%Y%m%d-%H%M%S)"

# Options
DRY_RUN=false
FORCE=false

# ───────────────────────────────────────────────────────────
# Parse Arguments
# ───────────────────────────────────────────────────────────

parse_args() {
    while [[ $# -gt 0 ]]; do
        case "$1" in
            --dry-run|-n)
                DRY_RUN=true
                shift
                ;;
            --force|-f)
                FORCE=true
                shift
                ;;
            *)
                print_error "Unknown option: $1"
                exit 1
                ;;
        esac
    done
}

# ───────────────────────────────────────────────────────────
# Configuration Linking Functions
# ───────────────────────────────────────────────────────────

link_niri_config() {
    local source="$DOTFILES_DIR/niri/config.kdl"
    local target="$HOME/.config/niri/config.kdl"

    if [[ "$DRY_RUN" == "true" ]]; then
        create_symlink_dry_run "$source" "$target"
        return 0
    fi

    if create_symlink "$source" "$target" "$FORCE" "$BACKUP_DIR" "niri-config"; then
        print_success "Niri config linked"
    else
        print_warning "Could not link Niri config"
    fi
}

link_quickshell_config() {
    local source="$DOTFILES_DIR/quickshell"
    local target="$HOME/.config/quickshell"

    if [[ "$DRY_RUN" == "true" ]]; then
        create_symlink_dry_run "$source" "$target"
        return 0
    fi

    # For directories, we copy instead of symlink to avoid breaking Qt imports
    if [[ -d "$target" ]]; then
        backup_target "$target" "$BACKUP_DIR" "quickshell-config"
        rm -rf "$target"
    fi

    mkdir -p "$(dirname "$target")"
    if cp -r "$source" "$target"; then
        print_success "Quickshell config installed"
    else
        print_warning "Could not install Quickshell config"
    fi
}

link_dunst_config() {
    local source="$DOTFILES_DIR/dunst/dunstrc"
    local target="$HOME/.config/dunst/dunstrc"

    if [[ "$DRY_RUN" == "true" ]]; then
        create_symlink_dry_run "$source" "$target"
        return 0
    fi

    if create_symlink "$source" "$target" "$FORCE" "$BACKUP_DIR" "dunst-config"; then
        print_success "Dunst config linked"
    else
        print_warning "Could not link Dunst config"
    fi
}

link_bemenu_config() {
    local source="$DOTFILES_DIR/bemenu/config"
    local target="$HOME/.config/bemenu/config"

    if [[ "$DRY_RUN" == "true" ]]; then
        create_symlink_dry_run "$source" "$target"
        return 0
    fi

    if create_symlink "$source" "$target" "$FORCE" "$BACKUP_DIR" "bemenu-config"; then
        print_success "Bemenu config linked"
    else
        print_warning "Could not link Bemenu config"
    fi
}

link_hyprlock_config() {
    local source="$DOTFILES_DIR/hypr/hyprlock.conf"
    local target="$HOME/.config/hypr/hyprlock.conf"

    if [[ "$DRY_RUN" == "true" ]]; then
        create_symlink_dry_run "$source" "$target"
        return 0
    fi

    if create_symlink "$source" "$target" "$FORCE" "$BACKUP_DIR" "hyprlock-config"; then
        print_success "Hyprlock config linked"
    else
        print_warning "Could not link Hyprlock config"
    fi
}

link_starship_config() {
    local source="$DOTFILES_DIR/starship.toml"
    local target="$HOME/.config/starship.toml"

    if [[ "$DRY_RUN" == "true" ]]; then
        create_symlink_dry_run "$source" "$target"
        return 0
    fi

    if create_symlink "$source" "$target" "$FORCE" "$BACKUP_DIR" "starship"; then
        print_success "Starship config linked"
    else
        print_warning "Could not link Starship config"
    fi
}

setup_gtk_config() {
    local source="$DOTFILES_DIR/gtk/settings.ini"
    local target_3="$HOME/.config/gtk-3.0/settings.ini"
    local target_4="$HOME/.config/gtk-4.0/settings.ini"

    if [[ "$DRY_RUN" == "true" ]]; then
        create_symlink_dry_run "$source" "$target_3"
        create_symlink_dry_run "$source" "$target_4"
        return 0
    fi

    # GTK configs need to be actual files, not symlinks
    mkdir -p "$HOME/.config/gtk-3.0" "$HOME/.config/gtk-4.0"

    if [[ -f "$source" ]]; then
        # Backup existing
        backup_target "$target_3" "$BACKUP_DIR" "gtk3-settings"
        backup_target "$target_4" "$BACKUP_DIR" "gtk4-settings"

        # Copy settings
        cp "$source" "$target_3" 2>/dev/null || true
        cp "$source" "$target_4" 2>/dev/null || true
        print_success "GTK settings configured"
    else
        print_warning "GTK settings file not found"
    fi
}

setup_autostart() {
    if [[ "$DRY_RUN" == "true" ]]; then
        echo "[DRY RUN] Would create autostart entries"
        return 0
    fi

    local autostart_dir="$HOME/.config/autostart"
    mkdir -p "$autostart_dir"

    # Polkit autostart
    local polkit_target="$autostart_dir/org.gnome.Polkit.desktop"
    if [[ ! -f "$polkit_target" ]]; then
        cat > "$polkit_target" << 'EOF'
[Desktop Entry]
Type=Application
Name=Polkit Authentication Agent
Exec=/usr/bin/hyprpolkitagent
Hidden=false
NoDisplay=false
X-GNOME-Autostart-enabled=true
EOF
        print_success "Polkit autostart configured"
    else
        print_info "Polkit autostart already exists"
    fi

    # Quickshell autostart (backup to Niri's spawn-at-startup)
    local quickshell_target="$autostart_dir/quickshell.desktop"
    if [[ ! -f "$quickshell_target" ]]; then
        cat > "$quickshell_target" << 'EOF'
[Desktop Entry]
Type=Application
Name=Quickshell Taskbar
Comment=Windows-like taskbar for Niri
Exec=quickshell
Hidden=false
NoDisplay=false
X-GNOME-Autostart-enabled=true
EOF
        print_success "Quickshell autostart configured"
    else
        print_info "Quickshell autostart already exists"
    fi
}

setup_shell_aliases() {
    if [[ "$DRY_RUN" == "true" ]]; then
        echo "[DRY RUN] Would add shell aliases to .bashrc"
        return 0
    fi

    if [[ -f "$HOME/.bashrc" ]]; then
        if ! grep -q "# Niri dotfiles aliases" "$HOME/.bashrc" 2>/dev/null; then
            cat >> "$HOME/.bashrc" << EOF

# Niri dotfiles aliases
alias niri-reload="niri msg reload"
alias niri-debug="niri msg debug"
alias qs-reload="quickshell reload"
alias dotfiles="cd $DOTFILES_DIR"
EOF
            print_success "Shell aliases added to .bashrc"
        else
            print_info "Shell aliases already exist"
        fi
    fi
}

install_utilities() {
    if [[ "$DRY_RUN" == "true" ]]; then
        echo "[DRY RUN] Would install utility scripts"
        return 0
    fi

    mkdir -p "$HOME/bin"

    # Screenshot utility
    if [[ -f "$DOTFILES_DIR/bin/screenshot.sh" ]]; then
        local target="$HOME/bin/screenshot.sh"
        if [[ ! -f "$target" ]]; then
            cp "$DOTFILES_DIR/bin/screenshot.sh" "$target" 2>/dev/null && \
                chmod +x "$target" 2>/dev/null && \
                print_success "Screenshot utility installed" || \
                print_warning "Could not install screenshot utility"
        else
            print_info "Screenshot utility already exists"
        fi
    fi

    # Launch utility
    if [[ -f "$DOTFILES_DIR/bin/launch.sh" ]]; then
        local target="$HOME/bin/launch.sh"
        if [[ ! -f "$target" ]]; then
            cp "$DOTFILES_DIR/bin/launch.sh" "$target" 2>/dev/null && \
                chmod +x "$target" 2>/dev/null && \
                print_success "Launch utility installed" || \
                print_warning "Could not install launch utility"
        else
            print_info "Launch utility already exists"
        fi
    fi
}

# ───────────────────────────────────────────────────────────
# Show Status
# ───────────────────────────────────────────────────────────

show_symlink_status() {
    print_header "Symlink Status"

    echo "Checking existing symlinks..."
    echo ""

    # Check each config location
    for config_dir in "$HOME/.config/niri" "$HOME/.config/quickshell" \
                      "$HOME/.config/dunst" "$HOME/.config/bemenu" \
                      "$HOME/.config/hypr"; do
        if [[ -d "$config_dir" ]]; then
            echo "$config_dir:"
            check_all_symlinks "$config_dir" 2>/dev/null || true
            echo ""
        fi
    done
}

# ───────────────────────────────────────────────────────────
# Main
# ───────────────────────────────────────────────────────────

main() {
    parse_args "$@"

    if [[ "$DRY_RUN" == "true" ]]; then
        print_header "Configure Dotfiles (Dry Run)"
        print_info "No changes will be made"
    else
        print_header "Configuring Dotfiles"
    fi

    # Create backup directory
    if [[ "$DRY_RUN" != "true" ]]; then
        if ! mkdir -p "$BACKUP_DIR" 2>/dev/null; then
            print_error "Failed to create backup directory"
            exit 1
        fi
        print_info "Backup directory: $BACKUP_DIR"
    fi

    echo ""

    # Link configurations
    link_niri_config
    link_quickshell_config
    link_dunst_config
    link_bemenu_config
    link_hyprlock_config
    link_starship_config
    setup_gtk_config
    setup_autostart
    setup_shell_aliases
    install_utilities

    echo ""

    # Show status
    if [[ "$DRY_RUN" != "true" ]]; then
        show_symlink_status
    fi

    if [[ "$DRY_RUN" == "true" ]]; then
        print_info "Dry run complete. Run without --dry-run to apply changes."
    else
        print_success "Dotfiles configuration complete"
        print_info "Backup location: $BACKUP_DIR"
    fi
}

main "$@"
