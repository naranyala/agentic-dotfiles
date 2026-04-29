#!/bin/bash
# ═══════════════════════════════════════════════════════════
# 01-preflight.sh - Pre-installation checks
# Usage: ./scripts/modules/01-preflight.sh
# ═══════════════════════════════════════════════════════════

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib.sh"

main() {
    print_header "Pre-flight Checks"

    check_not_root
    check_sudo
    check_internet
    check_disk_space 2000 || {
        print_warning "Disk space check failed"
    }

    # Detect distribution
    if [ -f /etc/fedora-release ]; then
        print_info "Detected: $(cat /etc/fedora-release)"
    elif [ -f /etc/os-release ]; then
        # shellcheck disable=SC1091
        source /etc/os-release
        print_info "Detected: $PRETTY_NAME"
    fi

    print_success "All pre-flight checks passed"
}

main "$@"
