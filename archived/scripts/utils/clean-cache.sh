#!/bin/bash
# ═══════════════════════════════════════════════════════════
# Clean Cache - Clean various system and application caches
# Usage: clean-cache [target]
# ═══════════════════════════════════════════════════════════

set -euo pipefail

# Colors
readonly GREEN='\033[0;32m'
readonly YELLOW='\033[1;33m'
readonly RED='\033[0;31m'
readonly NC='\033[0m'

print_success() { echo -e "${GREEN}✓${NC} $1"; }
print_warning() { echo -e "${YELLOW}⚠${NC} $1"; }
print_error() { echo -e "${RED}✗${NC} $1"; }
print_info() { echo -e "${BLUE}ℹ${NC} $1"; }

usage() {
    cat << EOF
Clean system and application caches

Usage: $0 [target]

Targets:
    all         Clean all caches (default)
    system      Clean system package cache
    neovim      Clean Neovim cache and data
    thumbnails  Clean thumbnail cache
    tmp         Clean temporary files
    logs        Clean old log files

Options:
    --dry-run   Show what would be cleaned
    --help, -h  Show this help

Examples:
    $0                  # Clean all caches
    $0 neovim           # Clean only Neovim cache
    $0 --dry-run        # Preview what would be cleaned
EOF
}

DRY_RUN=false

clean_system() {
    echo "Cleaning system package cache..."
    
    if [[ "$DRY_RUN" == "true" ]]; then
        echo "  [DRY RUN] Would run: sudo dnf clean all"
        return 0
    fi
    
    if command -v dnf &>/dev/null; then
        if sudo dnf clean all &>/dev/null; then
            print_success "System package cache cleaned"
        else
            print_warning "Could not clean system package cache"
        fi
    else
        print_warning "DNF not found"
    fi
}

clean_neovim() {
    echo "Cleaning Neovim cache..."
    
    local dirs=(
        "$HOME/.cache/nvim"
        "$HOME/.local/state/nvim"
    )
    
    for dir in "${dirs[@]}"; do
        if [[ -d "$dir" ]]; then
            if [[ "$DRY_RUN" == "true" ]]; then
                local size
                size=$(du -sh "$dir" 2>/dev/null | cut -f1)
                echo "  [DRY RUN] Would remove: $dir ($size)"
            else
                if rm -rf "$dir" 2>/dev/null; then
                    print_success "Removed: $dir"
                else
                    print_warning "Could not remove: $dir"
                fi
            fi
        else
            if [[ "$DRY_RUN" != "true" ]]; then
                print_warning "Not found: $dir"
            fi
        fi
    done
}

clean_thumbnails() {
    echo "Cleaning thumbnail cache..."
    
    local thumb_dir="$HOME/.cache/thumbnails"
    
    if [[ -d "$thumb_dir" ]]; then
        if [[ "$DRY_RUN" == "true" ]]; then
            local size
            size=$(du -sh "$thumb_dir" 2>/dev/null | cut -f1)
            echo "  [DRY RUN] Would remove: $thumb_dir ($size)"
        else
            if rm -rf "$thumb_dir"/* 2>/dev/null; then
                print_success "Thumbnail cache cleaned"
            else
                print_warning "Could not clean thumbnail cache"
            fi
        fi
    else
        if [[ "$DRY_RUN" != "true" ]]; then
            print_warning "Thumbnail cache not found"
        fi
    fi
}

clean_tmp() {
    echo "Cleaning temporary files..."
    
    local tmp_dirs=(
        "/tmp"
        "$HOME/.local/share/Trash"
    )
    
    for dir in "${tmp_dirs[@]}"; do
        if [[ -d "$dir" ]]; then
            if [[ "$DRY_RUN" == "true" ]]; then
                local count
                count=$(find "$dir" -type f 2>/dev/null | wc -l)
                echo "  [DRY RUN] Would clean: $dir ($count files)"
            else
                # Only clean files older than 1 day in /tmp
                if [[ "$dir" == "/tmp" ]]; then
                    find "$dir" -type f -mtime +1 -delete 2>/dev/null && \
                        print_success "Old temporary files cleaned" || \
                        print_warning "Could not clean temporary files"
                fi
                
                # Clean trash
                if [[ "$dir" == "$HOME/.local/share/Trash" ]]; then
                    rm -rf "$dir"/* 2>/dev/null && \
                        print_success "Trash emptied" || \
                        print_warning "Could not empty trash"
                fi
            fi
        fi
    done
}

clean_logs() {
    echo "Cleaning old log files..."
    
    local log_dirs=(
        "$HOME/.cache/log"
        "$HOME/.local/state/log"
    )
    
    for dir in "${log_dirs[@]}"; do
        if [[ -d "$dir" ]]; then
            if [[ "$DRY_RUN" == "true" ]]; then
                local count
                count=$(find "$dir" -name "*.log" -mtime +7 2>/dev/null | wc -l)
                echo "  [DRY RUN] Would remove: $count old log files from $dir"
            else
                find "$dir" -name "*.log" -mtime +7 -delete 2>/dev/null && \
                    print_success "Old logs cleaned: $dir" || true
            fi
        fi
    done
    
    # Clean journal logs
    if [[ "$DRY_RUN" == "true" ]]; then
        echo "  [DRY RUN] Would run: journalctl --vacuum-time=7d"
    else
        if command -v journalctl &>/dev/null; then
            journalctl --vacuum-time=7d 2>/dev/null && \
                print_success "Journal logs vacuumed" || true
        fi
    fi
}

show_cache_size() {
    echo ""
    echo "Current cache sizes:"
    echo ""
    
    local caches=(
        "$HOME/.cache"
        "$HOME/.local/share/nvim"
        "$HOME/.local/state/nvim"
    )
    
    for cache in "${caches[@]}"; do
        if [[ -d "$cache" ]]; then
            local size
            size=$(du -sh "$cache" 2>/dev/null | cut -f1)
            echo "  $cache: $size"
        fi
    done
    
    echo ""
}

main() {
    local target="${1:-all}"
    
    # Parse arguments
    while [[ $# -gt 0 ]]; do
        case "$1" in
            --dry-run|-n)
                DRY_RUN=true
                shift
                ;;
            --help|-h)
                usage
                exit 0
                ;;
            *)
                target="$1"
                shift
                ;;
        esac
    done
    
    if [[ "$DRY_RUN" == "true" ]]; then
        echo "╔══════════════════════════════════════════════════════╗"
        echo "║              Cache Cleanup (Dry Run)                 ║"
        echo "╚══════════════════════════════════════════════════════╝"
    else
        echo "╔══════════════════════════════════════════════════════╗"
        echo "║                  Cache Cleanup                       ║"
        echo "╚══════════════════════════════════════════════════════╝"
    fi
    echo ""
    
    # Show current sizes
    if [[ "$DRY_RUN" != "true" ]]; then
        show_cache_size
    fi
    
    case "$target" in
        all)
            clean_system
            clean_neovim
            clean_thumbnails
            clean_tmp
            clean_logs
            ;;
        system)
            clean_system
            ;;
        neovim)
            clean_neovim
            ;;
        thumbnails)
            clean_thumbnails
            ;;
        tmp)
            clean_tmp
            ;;
        logs)
            clean_logs
            ;;
        *)
            print_error "Unknown target: $target"
            usage
            exit 1
            ;;
    esac
    
    echo ""
    
    if [[ "$DRY_RUN" == "true" ]]; then
        print_info "Dry run complete. Run without --dry-run to apply changes."
    else
        print_success "Cache cleanup complete"
        
        # Show new sizes
        echo ""
        show_cache_size
    fi
}

main "$@"
