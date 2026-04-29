#!/bin/bash
# ═══════════════════════════════════════════════════════════
# install.sh - Main Installation Orchestrator
# Usage: ./scripts/install.sh [options]
#
# Options:
#   --full, -f       Full installation (default)
#   --minimal, -m    Minimal installation
#   --config, -c     Configuration only
#   --help, -h       Show help
# ═══════════════════════════════════════════════════════════

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MODULES_DIR="$SCRIPT_DIR/modules"
DOTFILES_DIR="$(dirname "$SCRIPT_DIR")"

# Source common library
source "$MODULES_DIR/lib.sh"

# Installation type
INSTALL_TYPE="full"

# Parse arguments
parse_args() {
    while [[ $# -gt 0 ]]; do
        case "$1" in
            --full|-f)
                INSTALL_TYPE="full"
                shift
                ;;
            --minimal|-m)
                INSTALL_TYPE="minimal"
                shift
                ;;
            --config|-c)
                INSTALL_TYPE="config"
                shift
                ;;
            --help|-h)
                show_help
                exit 0
                ;;
            *)
                print_error "Unknown option: $1"
                show_help
                exit $EXIT_ERROR
                ;;
        esac
    done
}

show_help() {
    echo "Niri + Quickshell Dotfiles Installer"
    echo ""
    echo "Usage: $0 [options]"
    echo ""
    echo "Options:"
    echo "  --full, -f       Full installation (default)"
    echo "                   - Install all dependencies and applications"
    echo "                   - Configure all dotfiles"
    echo ""
    echo "  --minimal, -m    Minimal installation"
    echo "                   - Install only core dependencies"
    echo "                   - Configure Niri and Quickshell only"
    echo ""
    echo "  --config, -c     Configuration only"
    echo "                   - Skip package installation"
    echo "                   - Only link configuration files"
    echo ""
    echo "  --help, -h       Show this help message"
    echo ""
}

run_module() {
    local module="$1"
    local module_path="$MODULES_DIR/$module"

    if [[ ! -f "$module_path" ]]; then
        print_error "Module not found: $module"
        ((ERROR_COUNT++))
        return 1
    fi

    chmod +x "$module_path"
    if ! bash "$module_path"; then
        ((ERROR_COUNT++))
        return 1
    fi

    return 0
}

install_full() {
    run_module "01-preflight.sh"
    run_module "02-setup-repos.sh"
    run_module "03-install-core.sh"
    run_module "03a-install-shell.sh"
    run_module "04-install-niri.sh"
    run_module "05-install-quickshell.sh"
    run_module "06-install-utilities.sh"
    run_module "07-install-themes.sh"
    run_module "08-install-lazyvim.sh"
    run_module "09-configure-dotfiles.sh"
}

install_minimal() {
    run_module "01-preflight.sh"
    run_module "02-setup-repos.sh"
    run_module "03-install-core.sh"
    run_module "04-install-niri.sh"
    run_module "05-install-quickshell.sh"
    run_module "09-configure-dotfiles.sh"
}

install_config_only() {
    run_module "09-configure-dotfiles.sh"
}

main() {
    parse_args "$@"

    print_banner

    echo -e "${DIM}Log file: $LOG_FILE${NC}"
    echo -e "${DIM}Error log: $ERROR_LOG${NC}"
    echo ""

    print_header "Installation"
    print_info "Installation type: $INSTALL_TYPE"
    echo ""

    case "$INSTALL_TYPE" in
        full)
            install_full
            ;;
        minimal)
            install_minimal
            ;;
        config)
            install_config_only
            ;;
    esac

    # Show summary
    bash "$MODULES_DIR/10-summary.sh" "$ERROR_COUNT"
}

main "$@"
