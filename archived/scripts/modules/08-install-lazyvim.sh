#!/bin/bash
# ═══════════════════════════════════════════════════════════
# 08-install-lazyvim.sh - Install LazyVim Neovim configuration
# Usage: ./scripts/modules/08-install-lazyvim.sh
# ═══════════════════════════════════════════════════════════

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib.sh"

DOTFILES_DIR="$(dirname "$SCRIPT_DIR")"
BACKUP_DIR="$HOME/.dotfiles-backup-$(date +%Y%m%d-%H%M%S)"

backup_neovim_config() {
    print_info "Backing up existing Neovim configuration..."

    if [ -d "$HOME/.config/nvim" ]; then
        if cp -r "$HOME/.config/nvim" "$BACKUP_DIR/nvim" 2>/dev/null; then
            print_success "Backed up ~/.config/nvim"
        else
            print_warning "Could not backup ~/.config/nvim"
        fi
    fi

    if [ -d "$HOME/.local/share/nvim" ]; then
        if cp -r "$HOME/.local/share/nvim/"* "$BACKUP_DIR/nvim-data/" 2>/dev/null; then
            print_success "Backed up ~/.local/share/nvim"
        else
            print_warning "Could not backup ~/.local/share/nvim"
        fi
    fi

    if [ -d "$HOME/.local/state/nvim" ]; then
        cp -r "$HOME/.local/state/nvim" "$BACKUP_DIR/nvim-state" 2>/dev/null && \
            print_success "Backed up ~/.local/state/nvim" || \
            print_warning "Could not backup ~/.local/state/nvim"
    fi

    if [ -d "$HOME/.cache/nvim" ]; then
        cp -r "$HOME/.cache/nvim" "$BACKUP_DIR/nvim-cache" 2>/dev/null && \
            print_success "Backed up ~/.cache/nvim" || \
            print_warning "Could not backup ~/.cache/nvim"
    fi
}

setup_lazyvim_config() {
    print_info "Setting up custom LazyVim configuration with oil.nvim..."

    mkdir -p "$HOME/.config/nvim/lua/plugins" 2>/dev/null || {
        print_error "Failed to create lua/plugins directory"
        return 1
    }

    # Copy from dotfiles or create default
    if [ -d "$DOTFILES_DIR/neovim/lua/plugins" ]; then
        cp "$DOTFILES_DIR/neovim/lua/plugins/"*.lua "$HOME/.config/nvim/lua/plugins/" 2>/dev/null || \
            print_warning "Could not copy plugin configurations"
        print_success "Copied LazyVim plugin configurations"
    fi

    if [ -f "$DOTFILES_DIR/neovim/.lazyvim.json" ]; then
        cp "$DOTFILES_DIR/neovim/.lazyvim.json" "$HOME/.config/nvim/.lazyvim.json" 2>/dev/null && \
            print_success "Copied .lazyvim.json configuration" || true
    fi

    print_info "Oil.nvim will replace netrw as the default file explorer"
}

main() {
    print_header "Installing LazyVim Neovim Configuration"

    # Check if neovim is installed
    if ! command_exists nvim; then
        print_warning "Neovim not found, installing..."
        install_packages neovim || {
            print_error "Failed to install Neovim"
            return 1
        }
    fi

    print_success "Neovim version: $(nvim --version | head -1)"

    # Backup existing config
    backup_neovim_config

    # Clone LazyVim starter
    print_info "Cloning LazyVim starter configuration..."
    
    if [ -d "$HOME/.config/nvim" ]; then
        print_info "Removing existing nvim config directory..."
        rm -rf "$HOME/.config/nvim" 2>/dev/null || {
            print_error "Failed to remove existing nvim config"
            return 1
        }
    fi

    if ! git clone --depth 1 https://github.com/LazyVim/starter "$HOME/.config/nvim" &>> "$LOG_FILE"; then
        print_error "Failed to clone LazyVim starter"
        return 1
    fi

    rm -rf "$HOME/.config/nvim/.git" 2>/dev/null || true
    print_success "LazyVim starter cloned"

    # Setup custom config with oil.nvim
    setup_lazyvim_config

    print_success "LazyVim configuration complete"
    print_info "Run 'nvim' to start LazyVim (plugins will install on first run)"
}

main "$@"
