#!/bin/bash
# ═══════════════════════════════════════════════════════════
# 03a-install-shell.sh - Install Zsh and Starship prompt
# Usage: ./scripts/modules/03a-install-shell.sh
# ═══════════════════════════════════════════════════════════

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib.sh"

install_zsh() {
    print_step "1" "Installing Zsh"

    if command -v zsh &> /dev/null; then
        print_success "Zsh already installed: $(zsh --version)"
        return 0
    fi

    local zsh_packages=(
        zsh
        zsh-autosuggestions
        zsh-syntax-highlighting
        zsh-history-substring-search
    )

    install_packages "${zsh_packages[@]}" || {
        print_warning "Failed to install some zsh packages"
    }

    if command -v zsh &> /dev/null; then
        print_success "Zsh installed: $(zsh --version)"
    else
        print_error "Zsh installation failed"
        return 1
    fi
}

install_starship() {
    print_step "2" "Installing Starship Prompt"

    if command -v starship &> /dev/null; then
        print_success "Starship already installed: $(starship --version)"
        return 0
    fi

    print_info "Installing Starship via curl..."

    if curl -sS https://starship.rs/install.sh | sh -s -- -y; then
        print_success "Starship installed: $(starship --version)"
    else
        print_warning "Direct installation failed, trying alternative method"

        if command -v cargo &> /dev/null; then
            cargo install starship --locked 2>/dev/null && {
                print_success "Starship installed via cargo"
                return 0
            }
        fi

        print_info "Trying via dnf..."
        if sudo dnf copr enable atim/starship &>> "$LOG_FILE"; then
            sudo dnf install -y starship &>> "$LOG_FILE" && {
                print_success "Starship installed via COPR"
                return 0
            }
        fi

        print_error "Failed to install Starship"
        return 1
    fi
}

install_zinit() {
    print_step "3" "Installing Zinit (Zsh plugin manager)"

    local zinit_dir="$HOME/.local/share/zinit"

    if [[ -d "$zinit_dir" ]]; then
        print_info "Zinit already installed"
        return 0
    fi

    print_info "Installing Zinit..."

    mkdir -p "$zinit_dir"

    if sh -c "$(curl -fsSL https://raw.githubusercontent.com/zdharma-continuum/zinit/master/scripts/install.sh)" -s -- -a; then
        print_success "Zinit installed"
    else
        print_warning "Zinit installation failed"
    fi
}

set_default_shell() {
    print_step "4" "Configuring default shell"

    local zsh_path
    zsh_path=$(command -v zsh)

    if [[ -z "$zsh_path" ]]; then
        print_warning "Zsh not found, skipping default shell configuration"
        return 0
    fi

    if [[ "$SHELL" == "$zsh_path" ]]; then
        print_info "Zsh is already the default shell"
        return 0
    fi

    print_info "Current shell: $SHELL"
    print_info "To change to zsh, run: chsh -s $zsh_path"
    print_warning "Manual step required: Run 'chsh -s $(command -v zsh)' to set zsh as default"
}

main() {
    print_header "Installing Zsh and Starship"

    install_zsh
    install_starship
    install_zinit
    set_default_shell

    print_success "Shell installation complete"
    print_info "Run 'chsh -s $(command -v zsh 2>/dev/null || echo '/bin/zsh')' to set zsh as default"
}

main "$@"
