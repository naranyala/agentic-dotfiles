#!/bin/bash
# ═══════════════════════════════════════════════════════════
# run-module.sh - Run individual installation modules
# Usage: ./scripts/run-module.sh <module-name>
#
# Examples:
#   ./scripts/run-module.sh preflight
#   ./scripts/run-module.sh lazyvim
#   ./scripts/run-module.sh configure
# ═══════════════════════════════════════════════════════════

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MODULES_DIR="$SCRIPT_DIR/modules"

# Module mapping
declare -A MODULES=(
    ["preflight"]="01-preflight.sh"
    ["repos"]="02-setup-repos.sh"
    ["core"]="03-install-core.sh"
    ["niri"]="04-install-niri.sh"
    ["quickshell"]="05-install-quickshell.sh"
    ["utilities"]="06-install-utilities.sh"
    ["themes"]="07-install-themes.sh"
    ["lazyvim"]="08-install-lazyvim.sh"
    ["configure"]="09-configure-dotfiles.sh"
    ["summary"]="10-summary.sh"
)

show_help() {
    echo "Run individual installation modules"
    echo ""
    echo "Usage: $0 <module-name>"
    echo ""
    echo "Available modules:"
    echo "  preflight    - Pre-installation checks (sudo, internet, disk)"
    echo "  repos        - Setup repositories (RPM Fusion, COPR)"
    echo "  core         - Install core Wayland dependencies"
    echo "  niri         - Install Niri window manager"
    echo "  quickshell   - Install Quickshell"
    echo "  utilities    - Install utilities and applications"
    echo "  themes       - Install themes, icons, and fonts"
    echo "  lazyvim      - Install LazyVim Neovim configuration"
    echo "  configure    - Configure dotfiles (symlinks, etc.)"
    echo "  summary      - Show installation summary"
    echo ""
    echo "Examples:"
    echo "  $0 preflight     # Run pre-flight checks"
    echo "  $0 lazyvim       # Install LazyVim only"
    echo "  $0 configure     # Configure dotfiles only"
    echo ""
}

main() {
    if [[ $# -eq 0 ]]; then
        show_help
        exit 1
    fi

    if [[ "$1" == "--help" || "$1" == "-h" ]]; then
        show_help
        exit 0
    fi

    local module_name="$1"
    local module_file="${MODULES[$module_name]:-}"

    if [[ -z "$module_file" ]]; then
        echo "Error: Unknown module '$module_name'"
        echo ""
        echo "Available modules:"
        for key in "${!MODULES[@]}"; do
            echo "  $key"
        done
        echo ""
        echo "Use '$0 --help' for more information"
        exit 1
    fi

    local module_path="$MODULES_DIR/$module_file"

    if [[ ! -f "$module_path" ]]; then
        echo "Error: Module file not found: $module_path"
        exit 1
    fi

    # Run the module
    chmod +x "$module_path"
    bash "$module_path"
}

main "$@"
