#!/bin/bash
# ═══════════════════════════════════════════════════════════
# Health Check - System and configuration health check
# Usage: health-check
# ═══════════════════════════════════════════════════════════

set -euo pipefail

# Colors
readonly RED='\033[0;31m'
readonly GREEN='\033[0;32m'
readonly YELLOW='\033[1;33m'
readonly BLUE='\033[0;34m'
readonly NC='\033[0m'

readonly CHECK_MARK="✓"
readonly CROSS_MARK="✗"
readonly WARNING="⚠"

# Counters
declare -i PASS=0
declare -i FAIL=0
declare -i WARN=0

check_pass() {
    echo -e "  ${GREEN}${CHECK_MARK}${NC} $1"
    ((PASS++))
}

check_fail() {
    echo -e "  ${RED}${CROSS_MARK}${NC} $1"
    ((FAIL++))
}

check_warn() {
    echo -e "  ${YELLOW}${WARNING}${NC} $1"
    ((WARN++))
}

check_header() {
    echo ""
    echo -e "${BLUE}$1${NC}"
}

main() {
    echo ""
    echo "╔══════════════════════════════════════════════════════╗"
    echo "║          System & Configuration Health Check         ║"
    echo "╚══════════════════════════════════════════════════════╝"
    echo ""

    # ───────────────────────────────────────────────────────
    # System Checks
    # ───────────────────────────────────────────────────────

    check_header "System"

    # Check disk space
    local disk_usage
    disk_usage=$(df -h / | awk 'NR==2 {print $5}' | tr -d '%')
    if [[ $disk_usage -lt 80 ]]; then
        check_pass "Disk usage: ${disk_usage}%"
    elif [[ $disk_usage -lt 90 ]]; then
        check_warn "Disk usage: ${disk_usage}%"
    else
        check_fail "Disk usage: ${disk_usage}%"
    fi

    # Check memory
    local mem_usage
    mem_usage=$(free | awk '/^Mem:/ {printf "%.0f", $3/$2 * 100}')
    if [[ $mem_usage -lt 80 ]]; then
        check_pass "Memory usage: ${mem_usage}%"
    elif [[ $mem_usage -lt 90 ]]; then
        check_warn "Memory usage: ${mem_usage}%"
    else
        check_fail "Memory usage: ${mem_usage}%"
    fi

    # Check for updates
    if command -v dnf &>/dev/null; then
        local updates_available
        updates_available=$(dnf check-update -q 2>/dev/null | wc -l)
        if [[ $updates_available -eq 0 ]]; then
            check_pass "System up to date"
        else
            check_warn "$updates_available updates available"
        fi
    fi

    # ───────────────────────────────────────────────────────
    # Wayland Session
    # ───────────────────────────────────────────────────────

    check_header "Wayland Session"

    if [[ -n "${WAYLAND_DISPLAY:-}" ]]; then
        check_pass "Running on Wayland ($WAYLAND_DISPLAY)"
    else
        check_fail "Not running on Wayland"
    fi

    # Check XDG desktop portal
    if systemctl --user is-active xdg-desktop-portal &>/dev/null; then
        check_pass "XDG Desktop Portal running"
    else
        check_warn "XDG Desktop Portal not running"
    fi

    # ───────────────────────────────────────────────────────
    # Niri Window Manager
    # ───────────────────────────────────────────────────────

    check_header "Niri Window Manager"

    if command -v niri &>/dev/null; then
        local niri_version
        niri_version=$(niri --version 2>&1 | head -1 || echo "unknown")
        check_pass "Niri installed: $niri_version"

        # Check if niri is running
        if pgrep -x niri &>/dev/null; then
            check_pass "Niri is running"
        else
            check_warn "Niri is not running"
        fi
    else
        check_fail "Niri not installed"
    fi

    # Check niri config
    if [[ -f "$HOME/.config/niri/config.kdl" ]]; then
        check_pass "Niri config exists"
        
        # Validate config syntax if niri is available
        if command -v niri &>/dev/null; then
            if niri msg reload 2>/dev/null; then
                check_pass "Niri config valid"
            else
                check_warn "Could not validate config"
            fi
        fi
    else
        check_fail "Niri config missing"
    fi

    # ───────────────────────────────────────────────────────
    # Quickshell
    # ───────────────────────────────────────────────────────

    check_header "Quickshell"

    if command -v quickshell &>/dev/null; then
        check_pass "Quickshell installed"

        if pgrep -x quickshell &>/dev/null; then
            check_pass "Quickshell is running"
        else
            check_warn "Quickshell is not running"
        fi
    else
        check_fail "Quickshell not installed"
    fi

    # Check quickshell config
    if [[ -d "$HOME/.config/quickshell" ]]; then
        check_pass "Quickshell config exists"
    else
        check_fail "Quickshell config missing"
    fi

    # ───────────────────────────────────────────────────────
    # Utilities
    # ───────────────────────────────────────────────────────

    check_header "Utilities"

    local utilities=("kitty" "bemenu" "dunst" "wlogout" "hyprlock")
    
    for util in "${utilities[@]}"; do
        if command -v "$util" &>/dev/null; then
            check_pass "$util installed"
        else
            check_warn "$util not installed"
        fi
    done

    # ───────────────────────────────────────────────────────
    # Neovim / LazyVim
    # ───────────────────────────────────────────────────────

    check_header "Neovim / LazyVim"

    if command -v nvim &>/dev/null; then
        check_pass "Neovim installed"
        
        if [[ -d "$HOME/.config/nvim" ]]; then
            check_pass "LazyVim config exists"
        else
            check_warn "LazyVim config not found"
        fi
    else
        check_warn "Neovim not installed"
    fi

    # ───────────────────────────────────────────────────────
    # Symlinks
    # ───────────────────────────────────────────────────────

    check_header "Configuration Symlinks"

    local symlinks=(
        "$HOME/.config/niri/config.kdl"
        "$HOME/.config/dunst/dunstrc"
        "$HOME/.config/bemenu/config"
        "$HOME/.config/hypr/hyprlock.conf"
    )

    for link in "${symlinks[@]}"; do
        if [[ -L "$link" ]]; then
            if [[ -e "$link" ]]; then
                check_pass "$(basename "$link") linked"
            else
                check_fail "$(basename "$link") broken symlink"
            fi
        elif [[ -f "$link" ]]; then
            check_warn "$(basename "$link") is file (not symlink)"
        else
            check_warn "$(basename "$link") missing"
        fi
    done

    # ───────────────────────────────────────────────────────
    # Summary
    # ───────────────────────────────────────────────────────

    echo ""
    echo "╔══════════════════════════════════════════════════════╗"
    echo "║                      Summary                         ║"
    echo "╚══════════════════════════════════════════════════════╝"
    echo ""
    echo -e "  ${GREEN}${CHECK_MARK} Passed:${NC}   $PASS"
    echo -e "  ${YELLOW}${WARNING}${NC} Warnings: $WARN"
    echo -e "  ${RED}${CROSS_MARK}${NC} Failed:   $FAIL"
    echo ""

    if [[ $FAIL -eq 0 && $WARN -eq 0 ]]; then
        echo -e "  ${GREEN}All checks passed!${NC}"
    elif [[ $FAIL -eq 0 ]]; then
        echo -e "  ${YELLOW}Some warnings found${NC}"
    else
        echo -e "  ${RED}Issues detected - review failed checks${NC}"
    fi

    echo ""

    # Return exit code based on results
    if [[ $FAIL -gt 0 ]]; then
        return 1
    fi
    return 0
}

main "$@"
