#!/bin/bash
# ═══════════════════════════════════════════════════════════
# 10-summary.sh - Show installation summary
# Usage: ./scripts/modules/10-summary.sh [error_count]
# ═══════════════════════════════════════════════════════════

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib.sh"

DOTFILES_DIR="$(dirname "$SCRIPT_DIR")"
BACKUP_DIR="$HOME/.dotfiles-backup-$(date +%Y%m%d-%H%M%S)"

show_summary() {
    local error_count="${1:-0}"

    echo ""
    print_header "Installation Summary"

    if [[ $error_count -eq 0 ]]; then
        echo -e "${GREEN}${CHECK_MARK} Installation completed successfully!${NC}"
    else
        echo -e "${YELLOW}${WARNING} Installation completed with $error_count error(s)${NC}"
    fi

    echo ""
    echo -e "${YELLOW}Next Steps:${NC}"
    echo ""
    echo "  1. ${CYAN}Logout${NC} of your current session"
    echo ""
    echo "  2. At the login screen, select ${CYAN}Niri${NC} as the session type"
    echo "     (Look for the gear icon ⚙️ and choose 'Niri' or 'Wayland')"
    echo ""
    echo "  3. Login and enjoy your new desktop!"
    echo ""
    echo -e "${YELLOW}Configuration Files:${NC}"
    echo ""
    print_bullet "Niri:       ~/.config/niri/config.kdl"
    print_bullet "Quickshell: ~/.config/quickshell/"
    print_bullet "Dunst:      ~/.config/dunst/dunstrc"
    print_bullet "Bemenu:     ~/.config/bemenu/config"
    print_bullet "Hyprlock:   ~/.config/hypr/hyprlock.conf"
    print_bullet "LazyVim:    ~/.config/nvim/"
    echo ""
    echo -e "${YELLOW}Useful Commands:${NC}"
    echo ""
    print_bullet "niri-reload     - Reload Niri configuration"
    print_bullet "qs-reload       - Reload Quickshell taskbar"
    print_bullet "dotfiles        - Navigate to dotfiles directory"
    print_bullet "screenshot      - Take screenshots"
    print_bullet "nvim            - Open Neovim (LazyVim)"
    echo ""
    echo -e "${CYAN}LazyVim Quick Start:${NC}"
    echo ""
    print_bullet "First run: nvim (plugins will auto-install)"
    print_bullet "File explorer: Press <CR> on directories (oil.nvim)"
    print_bullet "Find files: <leader> + f + f"
    print_bullet "Find text: <leader> + f + g"
    print_bullet "Buffers: <leader> + b + b"
    print_bullet "LazyVim menu: <leader> + L"
    echo ""
    echo -e "${YELLOW}Backup Location:${NC}"
    echo ""
    print_bullet "$BACKUP_DIR"
    echo ""

    if [[ -s "$ERROR_LOG" ]]; then
        echo -e "${RED}${YELLOW}Error Log:${NC}${RED}"
        print_bullet "$ERROR_LOG"
        echo -e "${NC}"
    fi

    echo -e "${YELLOW}Installation Log:${NC}"
    echo ""
    print_bullet "$LOG_FILE"
    echo ""

    echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""
}

show_keybindings() {
    echo -e "${YELLOW}Quick Reference - Essential Keybindings:${NC}"
    echo ""
    echo "  ${DIM}Super + Return${NC}   Open terminal"
    echo "  ${DIM}Super + D${NC}        App launcher"
    echo "  ${DIM}Super + Q${NC}        Close window"
    echo "  ${DIM}Super + H/J/K/L${NC}  Navigate windows"
    echo "  ${DIM}Super + 1-9${NC}      Switch workspaces"
    echo "  ${DIM}Super + Print${NC}    Screenshot"
    echo "  ${DIM}Super + L${NC}        Lock screen"
    echo ""
}

main() {
    local error_count="${1:-0}"
    
    show_summary "$error_count"
    show_keybindings

    if [[ $error_count -eq 0 ]]; then
        print_success "All done! Enjoy your new desktop setup!"
        exit $EXIT_SUCCESS
    else
        print_warning "Installation completed with errors. Check logs for details."
        exit $EXIT_ERROR
    fi
}

main "${1:-0}"
