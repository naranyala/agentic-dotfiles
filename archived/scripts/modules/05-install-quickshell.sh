#!/bin/bash
# ═══════════════════════════════════════════════════════════
# 05-install-quickshell.sh - Install Quickshell
# Usage: ./scripts/modules/05-install-quickshell.sh
# ═══════════════════════════════════════════════════════════

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib.sh"

build_quickshell_from_source() {
    print_warning "Building Quickshell from source..."
    print_info "This may take several minutes"

    local temp_dir
    temp_dir=$(mktemp -d) || {
        print_error "Failed to create temporary directory"
        return 1
    }

    cd "$temp_dir" || {
        print_error "Failed to change to temp directory"
        return 1
    }

    print_info "Cloning Quickshell..."
    if ! git clone https://github.com/quickshell/quickshell.git &>> "$LOG_FILE"; then
        print_error "Failed to clone Quickshell repository"
        return 1
    fi

    cd quickshell || {
        print_error "Failed to enter Quickshell directory"
        return 1
    }

    print_info "Building Quickshell..."
    mkdir -p build && cd build || {
        print_error "Failed to create build directory"
        return 1
    }

    if ! cmake .. -DCMAKE_BUILD_TYPE=Release &>> "$LOG_FILE"; then
        print_error "CMake configuration failed"
        return 1
    fi

    if ! make -j"$(nproc)" &>> "$LOG_FILE"; then
        print_error "Build failed"
        return 1
    fi

    if ! sudo make install &>> "$LOG_FILE"; then
        print_error "Installation failed"
        return 1
    fi

    cd ../../.. || {
        print_warning "Could not return to original directory"
    }

    rm -rf "$temp_dir" || {
        print_warning "Could not clean up temp directory"
    }

    print_success "Quickshell built and installed from source"
}

main() {
    print_header "Installing Quickshell"

    if command_exists quickshell; then
        print_success "Quickshell already installed"
        return 0
    fi

    print_info "Installing Quickshell dependencies..."
    local qt_packages=(
        qt5-qtbase-devel
        qt5-qtdeclarative-devel
        qt5-qtwayland
        qt5-qtsvg-devel
        qt5-qtimageformats
        cmake
        gcc-c++
        git
    )

    if ! install_packages "${qt_packages[@]}"; then
        print_error "Failed to install Quickshell dependencies"
        return 1
    fi

    # Try COPR first
    if add_copr "errornointernet/quickshell"; then
        if install_packages quickshell; then
            print_success "Quickshell installed from COPR"
            return 0
        fi
    fi

    # Build from source as fallback
    build_quickshell_from_source
}

main "$@"
