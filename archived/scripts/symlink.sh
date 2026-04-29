#!/bin/bash
# ═══════════════════════════════════════════════════════════
# symlink.sh - Symlink management utility
# Usage: ./scripts/symlink.sh <command> [options]
#
# Commands:
#   status    - Show symlink status
#   create    - Create a symlink
#   remove    - Remove a symlink
#   restore   - Restore from symlink
#   check     - Check all symlinks in directory
# ═══════════════════════════════════════════════════════════

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/modules/lib.sh"

# ───────────────────────────────────────────────────────────
# Commands
# ───────────────────────────────────────────────────────────

cmd_status() {
    local target="$1"

    if [[ -z "$target" ]]; then
        echo "Usage: $0 status <target>"
        exit 1
    fi

    show_link_status "$target"
}

cmd_create() {
    local source=""
    local target=""
    local force=false
    local backup_dir=""

    while [[ $# -gt 0 ]]; do
        case "$1" in
            -s|--source)
                source="$2"
                shift 2
                ;;
            -t|--target)
                target="$2"
                shift 2
                ;;
            -f|--force)
                force=true
                shift
                ;;
            -b|--backup)
                backup_dir="$2"
                shift 2
                ;;
            *)
                echo "Unknown option: $1"
                exit 1
                ;;
        esac
    done

    if [[ -z "$source" || -z "$target" ]]; then
        echo "Usage: $0 create -s <source> -t <target> [-f] [-b <backup-dir>]"
        exit 1
    fi

    create_symlink "$source" "$target" "$force" "$backup_dir"
}

cmd_remove() {
    local target=""
    local backup_dir=""

    while [[ $# -gt 0 ]]; do
        case "$1" in
            -t|--target)
                target="$2"
                shift 2
                ;;
            -b|--backup)
                backup_dir="$2"
                shift 2
                ;;
            *)
                echo "Unknown option: $1"
                exit 1
                ;;
        esac
    done

    if [[ -z "$target" ]]; then
        echo "Usage: $0 remove -t <target> [-b <backup-dir>]"
        exit 1
    fi

    remove_symlink "$target" "$backup_dir"
}

cmd_restore() {
    local target="$1"

    if [[ -z "$target" ]]; then
        echo "Usage: $0 restore <target>"
        exit 1
    fi

    restore_from_symlink "$target"
}

cmd_check() {
    local directory="${1:-$HOME/.config}"

    check_all_symlinks "$directory"
}

cmd_list() {
    local directory="${1:-$HOME/.config}"

    list_symlinks "$directory"
}

show_help() {
    echo "Symlink Management Utility"
    echo ""
    echo "Usage: $0 <command> [options]"
    echo ""
    echo "Commands:"
    echo "  status <target>              Show status of a symlink"
    echo "  create -s <src> -t <tgt>     Create a symlink"
    echo "    -f, --force                Force overwrite existing"
    echo "    -b, --backup <dir>         Backup before overwrite"
    echo "  remove -t <target>           Remove a symlink"
    echo "    -b, --backup <dir>         Backup before removing"
    echo "  restore <target>             Replace symlink with copy"
    echo "  check [directory]            Check all symlinks in directory"
    echo "  list [directory]             List all symlinks in directory"
    echo "  help                         Show this help"
    echo ""
    echo "Examples:"
    echo "  $0 status ~/.config/niri/config.kdl"
    echo "  $0 create -s ~/dotfiles/niri/config.kdl -t ~/.config/niri/config.kdl -f -b ~/backup"
    echo "  $0 remove -t ~/.config/niri/config.kdl -b ~/backup"
    echo "  $0 check ~/.config"
    echo ""
}

# ───────────────────────────────────────────────────────────
# Main
# ───────────────────────────────────────────────────────────

main() {
    if [[ $# -eq 0 ]]; then
        show_help
        exit 0
    fi

    local command="$1"
    shift

    case "$command" in
        status)
            cmd_status "$@"
            ;;
        create)
            cmd_create "$@"
            ;;
        remove)
            cmd_remove "$@"
            ;;
        restore)
            cmd_restore "$@"
            ;;
        check)
            cmd_check "$@"
            ;;
        list)
            cmd_list "$@"
            ;;
        help|--help|-h)
            show_help
            ;;
        *)
            echo "Unknown command: $command"
            echo ""
            show_help
            exit 1
            ;;
    esac
}

main "$@"
