#!/bin/bash
# ═══════════════════════════════════════════════════════════
# System Info - Display system information
# Usage: sysinfo
# ═══════════════════════════════════════════════════════════

set -euo pipefail

# Colors
readonly RED='\033[0;31m'
readonly GREEN='\033[0;32m'
readonly YELLOW='\033[1;33m'
readonly BLUE='\033[0;34m'
readonly CYAN='\033[0;36m'
readonly NC='\033[0m'

print_header() {
    echo -e "${CYAN}$1${NC}"
    echo -e "${CYAN}$(printf '=%.0s' {1..50})${NC}"
}

print_item() {
    printf "  ${YELLOW}%-15s${NC} %s\n" "$1:" "$2"
}

main() {
    echo ""
    print_header "System Information"
    echo ""

    # OS Info
    if [[ -f /etc/os-release ]]; then
        # shellcheck disable=SC1091
        source /etc/os-release
        print_item "OS" "$PRETTY_NAME"
    fi

    # Kernel
    print_item "Kernel" "$(uname -r)"

    # Architecture
    print_item "Architecture" "$(uname -m)"

    # CPU
    if [[ -f /proc/cpuinfo ]]; then
        local cpu_model
        cpu_model=$(grep "model name" /proc/cpuinfo | head -1 | cut -d: -f2 | xargs)
        local cpu_cores
        cpu_cores=$(nproc)
        print_item "CPU" "$cpu_model ($cpu_cores cores)"
    fi

    # Memory
    if command -v free &>/dev/null; then
        local total_mem
        total_mem=$(free -h | awk '/^Mem:/ {print $2}')
        local used_mem
        used_mem=$(free -h | awk '/^Mem:/ {print $3}')
        print_item "Memory" "$used_mem / $total_mem"
    fi

    # Disk
    if command -v df &>/dev/null; then
        local disk_info
        disk_info=$(df -h / | awk 'NR==2 {print $3 " / " $2 " (" $5 " used)"}')
        print_item "Disk (Root)" "$disk_info"
    fi

    # GPU (if available)
    if command -v lspci &>/dev/null; then
        local gpu
        gpu=$(lspci | grep -i vga | head -1 | cut -d: -f3 | xargs)
        if [[ -n "$gpu" ]]; then
            print_item "GPU" "$gpu"
        fi
    fi

    # Display Server
    if [[ -n "${WAYLAND_DISPLAY:-}" ]]; then
        print_item "Display" "Wayland ($WAYLAND_DISPLAY)"
    elif [[ -n "${DISPLAY:-}" ]]; then
        print_item "Display" "X11 ($DISPLAY)"
    fi

    # Desktop Environment / WM
    if [[ -n "${XDG_CURRENT_DESKTOP:-}" ]]; then
        print_item "Desktop" "$XDG_CURRENT_DESKTOP"
    fi

    if command -v niri &>/dev/null; then
        local niri_version
        niri_version=$(niri --version 2>&1 | head -1 || echo "installed")
        print_item "Window Manager" "Niri ($niri_version)"
    fi

    echo ""
    print_header "Installed Packages"
    echo ""

    # Count installed packages
    if command -v dnf &>/dev/null; then
        local pkg_count
        pkg_count=$(dnf list installed 2>/dev/null | wc -l)
        print_item "RPM Packages" "$pkg_count"
    fi

    # Check for key packages
    local key_packages=("niri" "quickshell" "kitty" "firefox" "neovim")
    echo ""
    echo -e "  ${CYAN}Key Packages:${NC}"
    for pkg in "${key_packages[@]}"; do
        if rpm -q "$pkg" &>/dev/null; then
            local version
            version=$(rpm -q "$pkg" --qf '%{VERSION}-%{RELEASE}' 2>/dev/null | cut -d'.' -f1-2)
            echo -e "    ${GREEN}✓${NC} $pkg ($version)"
        else
            echo -e "    ${RED}✗${NC} $pkg"
        fi
    done

    echo ""
}

main "$@"
