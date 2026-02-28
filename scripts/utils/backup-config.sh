#!/bin/bash
# ═══════════════════════════════════════════════════════════
# Backup Config - Backup configuration files
# Usage: backup-config [name]
# ═══════════════════════════════════════════════════════════

set -euo pipefail

readonly BACKUP_ROOT="$HOME/.config-backups"
readonly DATE=$(date +%Y%m%d-%H%M%S)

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
Backup configuration files

Usage: $0 [name]

Options:
    name        Optional backup name (default: config)
    --list      List existing backups
    --restore   Restore from backup
    --help      Show this help

Examples:
    $0                  # Backup default configs
    $0 niri             # Backup with name 'niri'
    $0 --list           # List all backups
    $0 --restore        # Restore from backup
EOF
}

list_backups() {
    echo "Available backups:"
    echo ""
    
    if [[ ! -d "$BACKUP_ROOT" ]]; then
        echo "  No backups found"
        return 0
    fi
    
    local count=0
    for backup_dir in "$BACKUP_ROOT"/*; do
        if [[ -d "$backup_dir" ]]; then
            local name
            name=$(basename "$backup_dir")
            local file_count
            file_count=$(find "$backup_dir" -type f | wc -l)
            local size
            size=$(du -sh "$backup_dir" 2>/dev/null | cut -f1)
            echo "  📦 $name ($file_count files, $size)"
            ((count++))
        fi
    done
    
    if [[ $count -eq 0 ]]; then
        echo "  No backups found"
    fi
    echo ""
}

restore_backup() {
    echo "Available backups:"
    echo ""
    
    if [[ ! -d "$BACKUP_ROOT" ]] || [[ -z "$(ls -A "$BACKUP_ROOT" 2>/dev/null)" ]]; then
        print_error "No backups found"
        return 1
    fi
    
    # List backups
    local backups=()
    local i=1
    for backup_dir in "$BACKUP_ROOT"/*; do
        if [[ -d "$backup_dir" ]]; then
            backups+=("$(basename "$backup_dir")")
            echo "  $i) ${backups[-1]}"
            ((i++))
        fi
    done
    
    echo ""
    read -rp "Select backup to restore: " -n 1 -r
    echo
    
    if [[ ! $REPLY =~ ^[0-9]+$ ]] || [[ $REPLY -gt ${#backups[@]} ]]; then
        print_error "Invalid selection"
        return 1
    fi
    
    local selected="${backups[$((REPLY-1))]}"
    local backup_path="$BACKUP_ROOT/$selected"
    
    echo ""
    print_warning "This will restore configs from: $selected"
    read -rp "Continue? (y/N) " -n 1 -r
    echo
    
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo "Cancelled"
        return 0
    fi
    
    # Restore each config
    for config_dir in "$backup_path"/*; do
        if [[ -d "$config_dir" ]]; then
            local config_name
            config_name=$(basename "$config_dir")
            local target="$HOME/.config/$config_name"
            
            print_warning "Restoring $config_name..."
            
            # Backup current config first
            if [[ -e "$target" ]]; then
                cp -r "$target" "${target}.backup.$DATE" 2>/dev/null || true
            fi
            
            # Restore
            rm -rf "$target" 2>/dev/null || true
            cp -r "$config_dir" "$target" 2>/dev/null && \
                print_success "Restored: $config_name" || \
                print_error "Failed: $config_name"
        fi
    done
    
    echo ""
    print_success "Restore complete!"
}

backup_configs() {
    local name="${1:-config}"
    local backup_dir="$BACKUP_ROOT/$name-$DATE"
    
    # Configs to backup
    local configs=(
        "niri"
        "quickshell"
        "dunst"
        "bemenu"
        "hypr"
        "nvim"
        "gtk-3.0"
        "gtk-4.0"
    )
    
    mkdir -p "$backup_dir"
    
    echo "Backing up configurations..."
    echo ""
    
    local backed_up=0
    local skipped=0
    
    for config in "${configs[@]}"; do
        local source="$HOME/.config/$config"
        
        if [[ -e "$source" ]]; then
            if cp -r "$source" "$backup_dir/" 2>/dev/null; then
                print_success "Backed up: $config"
                ((backed_up++))
            else
                print_error "Failed: $config"
            fi
        else
            print_warning "Skipped (not found): $config"
            ((skipped++))
        fi
    done
    
    echo ""
    print_success "Backup complete: $backup_dir"
    print_success "Files: $backed_up backed up, $skipped skipped"
    
    # Show size
    local size
    size=$(du -sh "$backup_dir" 2>/dev/null | cut -f1)
    echo "  Size: $size"
}

main() {
    if [[ $# -eq 0 ]]; then
        backup_configs
        exit 0
    fi
    
    case "${1:-}" in
        --list|-l)
            list_backups
            ;;
        --restore|-r)
            restore_backup
            ;;
        --help|-h)
            usage
            ;;
        *)
            backup_configs "$1"
            ;;
    esac
}

main "$@"
