#!/bin/bash
# ═══════════════════════════════════════════════════════════
# Quick Launch - Application launcher with search
# Usage: quick-launch [search-term]
# ═══════════════════════════════════════════════════════════

set -euo pipefail

# Colors
readonly GREEN='\033[0;32m'
readonly YELLOW='\033[1;33m'
readonly BLUE='\033[0;34m'
readonly NC='\033[0m'

usage() {
    cat << EOF
Quick application launcher

Usage: $0 [search-term]

Options:
    --list, -l      List all applications
    --recent, -r    Show recent applications
    --favorite, -f  Show favorite applications
    --help, -h      Show this help

Examples:
    $0 firefox      # Launch Firefox
    $0 term         # Search for terminal apps
    $0 --list       # List all applications
EOF
}

# Favorite applications
declare -a FAVORITES=(
    "firefox:Firefox Browser"
    "kitty:Terminal"
    "nautilus:File Manager"
    "code:VS Code"
    "nvim:Neovim"
)

# Find application by search term
find_app() {
    local search="$1"
    local results=()
    
    # Search .desktop files
    while IFS= read -r desktop_file; do
        local name
        name=$(grep "^Name=" "$desktop_file" 2>/dev/null | head -1 | cut -d= -f2)
        local exec
        exec=$(grep "^Exec=" "$desktop_file" 2>/dev/null | head -1 | cut -d= -f2 | awk '{print $1}')
        local comment
        comment=$(grep "^Comment=" "$desktop_file" 2>/dev/null | head -1 | cut -d= -f2)
        
        if [[ -n "$name" ]]; then
            # Check if search term matches
            if echo "$name $comment $exec" | grep -qi "$search"; then
                results+=("$exec:$name:$comment")
            fi
        fi
    done < <(find /usr/share/applications "$HOME/.local/share/applications" -name "*.desktop" 2>/dev/null)
    
    # Return results
    printf '%s\n' "${results[@]}" | sort -u
}

list_apps() {
    echo "Available applications:"
    echo ""
    
    local count=0
    while IFS= read -r desktop_file; do
        local name
        name=$(grep "^Name=" "$desktop_file" 2>/dev/null | head -1 | cut -d= -f2)
        if [[ -n "$name" ]]; then
            echo "  • $name"
            ((count++))
        fi
    done < <(find /usr/share/applications "$HOME/.local/share/applications" -name "*.desktop" 2>/dev/null | head -50)
    
    echo ""
    echo "Total: $count applications (showing first 50)"
}

show_favorites() {
    echo "Favorite applications:"
    echo ""
    
    for fav in "${FAVORITES[@]}"; do
        local app="${fav%%:*}"
        local name="${fav##*:}"
        
        if command -v "$app" &>/dev/null || [[ -f "/usr/share/applications/${app}.desktop" ]]; then
            echo -e "  ${GREEN}✓${NC} $name ($app)"
        else
            echo -e "  ${YELLOW}⚠${NC} $name ($app) - not installed"
        fi
    done
}

launch_app() {
    local search="$1"
    
    # First, check if it's a direct command
    if command -v "$search" &>/dev/null; then
        echo "Launching: $search"
        "$search" &
        disown
        return 0
    fi
    
    # Search for applications
    local results
    results=$(find_app "$search")
    
    if [[ -z "$results" ]]; then
        echo "No applications found matching: $search"
        echo ""
        echo "Try:"
        echo "  $0 --list     # List all applications"
        echo "  $0 --favorite # Show favorites"
        return 1
    fi
    
    # If only one result, launch it
    local count
    count=$(echo "$results" | wc -l)
    
    if [[ $count -eq 1 ]]; then
        local exec_cmd
        exec_cmd=$(echo "$results" | cut -d: -f1)
        local name
        name=$(echo "$results" | cut -d: -f2)
        
        echo "Launching: $name"
        $exec_cmd &
        disown
        return 0
    fi
    
    # Multiple results - show list
    echo "Found $count applications:"
    echo ""
    
    local i=1
    while IFS=: read -r exec name comment; do
        echo "  $i) $name"
        if [[ -n "$comment" ]]; then
            echo "     $comment"
        fi
        ((i++))
    done <<< "$results"
    
    echo ""
    read -rp "Select application (1-$count): " -n 1 -r
    echo
    
    if [[ ! $REPLY =~ ^[0-9]+$ ]] || [[ $REPLY -gt $count ]]; then
        echo "Invalid selection"
        return 1
    fi
    
    local selected
    selected=$(echo "$results" | sed -n "${REPLY}p")
    local exec_cmd
    exec_cmd=$(echo "$selected" | cut -d: -f1)
    local name
    name=$(echo "$selected" | cut -d: -f2)
    
    echo "Launching: $name"
    $exec_cmd &
    disown
}

main() {
    if [[ $# -eq 0 ]]; then
        usage
        exit 0
    fi
    
    case "${1:-}" in
        --list|-l)
            list_apps
            ;;
        --favorite|-f)
            show_favorites
            ;;
        --recent|-r)
            echo "Recent applications: (not implemented)"
            ;;
        --help|-h)
            usage
            ;;
        *)
            launch_app "$1"
            ;;
    esac
}

main "$@"
