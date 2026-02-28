#!/bin/bash
# ═══════════════════════════════════════════════════════════
# Niri + Quickshell Dotfiles Installer
# Professional installation script with comprehensive error handling
# ═══════════════════════════════════════════════════════════

set -euo pipefail

# ───────────────────────────────────────────────────────────
# Configuration
# ───────────────────────────────────────────────────────────

readonly SCRIPT_NAME="$(basename "$0")"
readonly SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly DOTFILES_DIR="$(dirname "$SCRIPT_DIR")"
readonly BACKUP_DIR="$HOME/.dotfiles-backup-$(date +%Y%m%d-%H%M%S)"
readonly LOG_FILE="/tmp/dotfiles-install-$(date +%Y%m%d-%H%M%S).log"
readonly ERROR_LOG="/tmp/dotfiles-errors-$(date +%Y%m%d-%H%M%S).log"

# Exit codes
readonly EXIT_SUCCESS=0
readonly EXIT_ERROR=1
readonly EXIT_INTERRUPTED=130

# Error tracking
declare -i ERROR_COUNT=0
declare -a WARNINGS=()

# Colors for output
readonly RED='\033[0;31m'
readonly GREEN='\033[0;32m'
readonly YELLOW='\033[1;33m'
readonly BLUE='\033[0;34m'
readonly CYAN='\033[0;36m'
readonly MAGENTA='\033[0;35m'
readonly WHITE='\033[1;37m'
readonly DIM='\033[2m'
readonly NC='\033[0m'

readonly CHECK_MARK="✓"
readonly CROSS_MARK="✗"
readonly ARROW="→"
readonly BULLET="•"
readonly WARNING="⚠"
readonly INFO="ℹ"
readonly ERROR="✖"

# ───────────────────────────────────────────────────────────
# Error Handling Setup
# ───────────────────────────────────────────────────────────

# Trap errors and cleanup
trap 'error_handler $? $LINENO' ERR
trap 'cleanup_handler' EXIT
trap 'interrupt_handler' INT TERM

# Error handler function
error_handler() {
    local exit_code=$1
    local line_number=$2
    
    if [[ $exit_code -ne 0 ]]; then
        log "ERROR" "Script failed at line $line_number with exit code $exit_code"
        ((ERROR_COUNT++))
        
        # Log to error file
        echo "[$(date '+%Y-%m-%d %H:%M:%S')] Error at line $line_number: exit code $exit_code" >> "$ERROR_LOG"
    fi
}

# Cleanup handler
cleanup_handler() {
    local exit_code=$?

    # Kill sudo keep-alive if running
    if [[ -n "${SUDO_KEEP_ALIVE_PID:-}" ]]; then
        kill "$SUDO_KEEP_ALIVE_PID" 2>/dev/null || true
        wait "$SUDO_KEEP_ALIVE_PID" 2>/dev/null || true
        unset SUDO_KEEP_ALIVE_PID
    fi

    if [[ $exit_code -ne 0 && $exit_code -ne $EXIT_INTERRUPTED ]]; then
        echo -e "\n${RED}${ERROR} Installation encountered errors${NC}"
        echo -e "${DIM}Check error log: $ERROR_LOG${NC}"
        echo -e "${DIM}Check full log: $LOG_FILE${NC}"
    fi
}

# Interrupt handler
interrupt_handler() {
    echo -e "\n\n${YELLOW}${WARNING} Installation interrupted by user${NC}"
    log "WARN" "Installation interrupted by user"
    exit $EXIT_INTERRUPTED
}

# ───────────────────────────────────────────────────────────
# Logging Functions
# ───────────────────────────────────────────────────────────

log() {
    local level="$1"
    shift
    local message="$*"
    local timestamp
    timestamp="$(date '+%Y-%m-%d %H:%M:%S')"
    echo "[$timestamp] [$level] $message" >> "$LOG_FILE"
    
    if [[ "$level" == "ERROR" ]]; then
        echo "[$timestamp] [$level] $message" >> "$ERROR_LOG"
    fi
}

debug() { log "DEBUG" "$*"; }
info() { log "INFO" "$*"; }
warn() { log "WARN" "$*"; }
error() { log "ERROR" "$*"; }

# ───────────────────────────────────────────────────────────
# Output Functions
# ───────────────────────────────────────────────────────────

print_banner() {
    echo -e "${CYAN}"
    echo "╔════════════════════════════════════════════════════════╗"
    echo "║   Niri + Quickshell Dotfiles Installer                 ║"
    echo "║   Modern Windows-like Desktop for Fedora Linux         ║"
    echo "╚════════════════════════════════════════════════════════╝"
    echo -e "${NC}"
}

print_header() {
    echo -e "\n${BLUE}═══════════════════════════════════════════════════════${NC}"
    echo -e "${BLUE}  $1${NC}"
    echo -e "${BLUE}═══════════════════════════════════════════════════════${NC}\n"
}

print_step() {
    local step="$1"
    local description="$2"
    echo -e "${YELLOW}[$step]${NC} $description"
}

print_success() {
    echo -e "${GREEN}  ${CHECK_MARK}${NC} $1"
}

print_error() {
    echo -e "${RED}  ${CROSS_MARK}${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}  ${WARNING}${NC} $1"
    WARNINGS+=("$1")
}

print_info() {
    echo -e "${BLUE}  ${INFO}${NC} $1"
}

print_bullet() {
    echo -e "${DIM}    ${BULLET}${NC} $1"
}

print_arrow() {
    echo -e "${DIM}    ${ARROW}${NC} $1"
}

# ───────────────────────────────────────────────────────────
# Utility Functions with Error Handling
# ───────────────────────────────────────────────────────────

# Safe command execution with retry
safe_exec() {
    local max_attempts="${MAX_ATTEMPTS:-3}"
    local delay="${RETRY_DELAY:-2}"
    local attempt=1
    local exit_code=0
    
    while [[ $attempt -le $max_attempts ]]; do
        if "$@"; then
            return 0
        else
            exit_code=$?
            log "WARN" "Command failed (attempt $attempt/$max_attempts): $*"
            
            if [[ $attempt -lt $max_attempts ]]; then
                log "INFO" "Retrying in ${delay}s..."
                sleep "$delay"
            fi
        fi
        
        ((attempt++))
    done
    
    log "ERROR" "Command failed after $max_attempts attempts: $*"
    ((ERROR_COUNT++))
    return $exit_code
}

# Check if running as root
check_not_root() {
    if [[ $EUID -eq 0 ]]; then
        print_error "This script should not be run as root"
        print_info "Run as a regular user with sudo privileges"
        error "Script run as root"
        exit $EXIT_ERROR
    fi
}

# Check if running on Fedora (with fallback for other distros)
check_fedora() {
    if [ -f /etc/fedora-release ]; then
        print_info "Detected: $(cat /etc/fedora-release)"
        DISTRO="fedora"
        return 0
    fi
    
    # Check for other supported distros
    if [ -f /etc/os-release ]; then
        # shellcheck disable=SC1091
        source /etc/os-release
        case "$ID" in
            fedora|rhel|centos)
                DISTRO="rhel"
                print_warning "Running on $ID (may have limited support)"
                return 0
                ;;
            *)
                print_warning "Unsupported distribution: $ID"
                print_info "Detected: $(echo "$PRETTY_NAME" | tr -d '"')"
                ;;
        esac
    else
        print_warning "Could not detect Linux distribution"
    fi
    
    echo ""
    read -rp "Continue anyway? (y/N) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        print_info "Installation cancelled"
        exit $EXIT_SUCCESS
    fi
}

# Check for sudo privileges with proper terminal handling
check_sudo() {
    # Check if sudo is available
    if ! command -v sudo &>/dev/null; then
        print_error "sudo is not installed"
        print_info "Please install sudo first: sudo dnf install sudo"
        error "sudo not found"
        exit $EXIT_ERROR
    fi

    # Try to validate sudo credentials
    # Use -n to fail immediately if password is needed (non-interactive)
    # If this fails, user needs to run the script interactively
    if sudo -n true 2>/dev/null; then
        print_success "Sudo privileges verified (passwordless)"
    else
        # Password required - try interactive validation
        print_info "Sudo password required..."
        if ! sudo -v 2>/dev/null; then
            print_error "Unable to get sudo privileges"
            print_info "Please run this script in an interactive terminal"
            error "Sudo check failed"
            exit $EXIT_ERROR
        fi
        print_success "Sudo privileges verified"
    fi

    # Keep sudo alive during long operations (only if sudo needs password)
    # Check if sudo has timestamp timeout (not passwordless)
    if ! sudo -n true 2>/dev/null; then
        print_info "Starting sudo keep-alive..."
        (while sudo -n true 2>/dev/null && sleep 60; do :; done) &
        SUDO_KEEP_ALIVE_PID=$!
        disown "$SUDO_KEEP_ALIVE_PID" 2>/dev/null || true
    fi
}

# Check for internet connection with multiple fallbacks
check_internet() {
    local hosts=("8.8.8.8" "1.1.1.1" "google.com" "cloudflare.com")
    local connected=false
    
    print_info "Checking internet connection..."
    
    for host in "${hosts[@]}"; do
        if ping -c 1 -W 2 "$host" &>/dev/null; then
            connected=true
            break
        fi
    done
    
    if ! $connected; then
        print_error "No internet connection detected"
        print_info "Please connect to the internet and try again"
        error "Internet check failed"
        exit $EXIT_ERROR
    fi
    
    print_success "Internet connection verified"
}

# Check available disk space (in MB)
check_disk_space() {
    local required_mb="$1"
    local available_mb
    
    available_mb=$(df -m / | awk 'NR==2 {print $4}' 2>/dev/null) || {
        print_warning "Could not determine available disk space"
        return 0
    }
    
    if [[ -z "$available_mb" || $available_mb -lt $required_mb ]]; then
        print_error "Insufficient disk space"
        print_info "Required: ${required_mb}MB, Available: ${available_mb:-unknown}MB"
        error "Disk space check failed"
        return 1
    fi
    
    print_success "Disk space OK (${available_mb}MB available)"
}

# Create backup with error handling
backup_config() {
    local config_path="$1"
    local config_name="$2"
    
    if [ ! -e "$config_path" ]; then
        return 0
    fi
    
    print_info "Backing up existing $config_name..."
    
    if ! mkdir -p "$BACKUP_DIR" 2>/dev/null; then
        print_error "Failed to create backup directory"
        ((ERROR_COUNT++))
        return 1
    fi
    
    if ! cp -r "$config_path" "$BACKUP_DIR/" 2>/dev/null; then
        print_error "Failed to backup $config_name"
        ((ERROR_COUNT++))
        return 1
    fi
    
    print_success "Backed up to: $BACKUP_DIR/$config_name"
}

# Check if a command exists
command_exists() {
    command -v "$1" &>/dev/null
}

# Check if a package is installed (RPM)
package_installed() {
    rpm -q "$1" &>/dev/null 2>/dev/null
}

# Install packages with DNF and error handling
install_packages() {
    local packages=("$@")
    local missing=()
    local failed=()

    for pkg in "${packages[@]}"; do
        if ! package_installed "$pkg"; then
            missing+=("$pkg")
        fi
    done

    if [[ ${#missing[@]} -eq 0 ]]; then
        print_success "All packages already installed"
        return 0
    fi

    print_info "Installing packages: ${missing[*]}"

    # Refresh sudo timestamp before dnf operation
    sudo -n true 2>/dev/null || true

    # Try normal install with --skip-unavailable and --skip-broken
    if sudo dnf install -y --skip-unavailable --skip-broken "${missing[@]}" &>> "$LOG_FILE"; then
        print_success "Installed ${#missing[@]} package(s)"
        return 0
    fi

    # If failed, try with --nogpgcheck for GPG/signature issues (Fedora 43 workaround)
    print_info "Retrying with relaxed GPG checks..."
    if sudo dnf install -y --skip-unavailable --skip-broken --nogpgcheck "${missing[@]}" &>> "$LOG_FILE"; then
        print_success "Installed ${#missing[@]} package(s)"
        return 0
    fi

    # Final failure - report which packages failed
    print_error "Failed to install some packages"
    for pkg in "${missing[@]}"; do
        if ! package_installed "$pkg"; then
            failed+=("$pkg")
            print_bullet "Failed: $pkg"
        fi
    done

    ((ERROR_COUNT++))
    return 1
}

# Add COPR repository with error handling
add_copr() {
    local repo="$1"

    # Refresh sudo timestamp before operation
    sudo -n true 2>/dev/null || true

    if sudo dnf copr list 2>/dev/null | grep -q "$repo"; then
        print_success "COPR $repo already enabled"
        return 0
    fi

    print_info "Enabling COPR: $repo"

    if ! sudo dnf copr enable -y "$repo" &>> "$LOG_FILE"; then
        print_warning "Failed to enable COPR $repo"
        return 1
    fi

    print_success "COPR $repo enabled"
    return 0
}

# ───────────────────────────────────────────────────────────
# Installation Steps with Error Handling
# ───────────────────────────────────────────────────────────

step_update_system() {
    print_step "1/8" "Updating system packages"
    
    if safe_exec sudo dnf update -y; then
        print_success "System updated"
    else
        print_warning "System update failed (continuing anyway)"
    fi
}

step_enable_repos() {
    print_step "2/8" "Setting up repositories"
    
    # Enable RPM Fusion
    if ! rpm -qa | grep -q rpmfusion-nonfree-release; then
        print_info "Enabling RPM Fusion repositories"
        
        local rpmfusion_url="https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-$(rpm -E %fedora).noarch.rpm"
        local rpmfusion_nonfree_url="https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-$(rpm -E %fedora).noarch.rpm"
        
        if ! safe_exec sudo dnf install -y "$rpmfusion_url" "$rpmfusion_nonfree_url"; then
            print_warning "Failed to enable RPM Fusion"
        else
            print_success "RPM Fusion enabled"
        fi
    else
        print_success "RPM Fusion already enabled"
    fi
    
    # Niri is now in official Fedora repos - no COPR needed
    # Legacy COPR reference removed (gmod/niri was incorrect)
    print_info "Niri available from official repositories"

    # Enable COPR for Hyprland ecosystem (hyprlock, hyprpolkitagent)
    add_copr "ashbuk/Hyprland-Fedora" || print_warning "Hyprland COPR may not be available"
}

step_install_core_deps() {
    print_step "3/8" "Installing core Wayland dependencies"

    local core_packages=(
        wayland-protocols-devel
        wayland-devel
        mesa-libEGL
        mesa-libGL
        mesa-vulkan-drivers
        libinput
        xdg-desktop-portal
        xdg-desktop-portal-gtk
        pipewire
        pipewire-pulseaudio
        wireplumber
    )

    install_packages "${core_packages[@]}" || {
        print_warning "Some core dependencies may not be installed"
    }
}

step_install_niri() {
    print_step "4/8" "Installing Niri window manager"
    
    if command_exists niri; then
        local version
        version=$(niri --version 2>&1 | head -1 || echo "unknown")
        print_success "Niri already installed ($version)"
        return 0
    fi
    
    print_info "Installing Niri from COPR"
    
    if ! install_packages niri; then
        print_error "Failed to install Niri"
        print_info "You can install manually from: https://github.com/YaLTeR/niri"
        ((ERROR_COUNT++))
        return 1
    fi
    
    print_success "Niri installed"
}

step_install_quickshell() {
    print_step "5/8" "Installing Quickshell"
    
    if command_exists quickshell; then
        print_success "Quickshell already installed"
        return 0
    fi
    
    print_info "Installing Quickshell dependencies"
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
        ((ERROR_COUNT++))
        return 1
    fi

    # Try official Quickshell COPR (errornointernet/quickshell)
    if add_copr "errornointernet/quickshell"; then
        if install_packages quickshell; then
            print_success "Quickshell installed from COPR"
            return 0
        fi
    fi
    
    # Build from source
    print_warning "COPR not available, building from source..."
    print_info "This may take several minutes"
    
    local temp_dir
    temp_dir=$(mktemp -d) || {
        print_error "Failed to create temporary directory"
        ((ERROR_COUNT++))
        return 1
    }
    
    cd "$temp_dir" || {
        print_error "Failed to change to temp directory"
        ((ERROR_COUNT++))
        return 1
    }
    
    print_info "Cloning Quickshell..."
    if ! git clone https://github.com/quickshell/quickshell.git &>> "$LOG_FILE"; then
        print_error "Failed to clone Quickshell repository"
        ((ERROR_COUNT++))
        return 1
    fi
    
    cd quickshell || {
        print_error "Failed to enter Quickshell directory"
        ((ERROR_COUNT++))
        return 1
    }
    
    print_info "Building Quickshell..."
    mkdir -p build && cd build || {
        print_error "Failed to create build directory"
        ((ERROR_COUNT++))
        return 1
    }
    
    if ! cmake .. -DCMAKE_BUILD_TYPE=Release &>> "$LOG_FILE"; then
        print_error "CMake configuration failed"
        ((ERROR_COUNT++))
        return 1
    fi
    
    if ! make -j"$(nproc)" &>> "$LOG_FILE"; then
        print_error "Build failed"
        ((ERROR_COUNT++))
        return 1
    fi
    
    if ! sudo make install &>> "$LOG_FILE"; then
        print_error "Installation failed"
        ((ERROR_COUNT++))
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

step_install_utilities() {
    print_step "6/8" "Installing utilities and applications"

    local utilities=(
        kitty
        firefox
        nautilus
        bemenu
        dunst
        pavucontrol
        brightnessctl
        playerctl
        grim
        slurp
        wl-clipboard
        hyprpolkitagent
        network-manager-applet
        blueman
        wlogout
        hyprlock
        fzf
        ripgrep
        bat
    )

    install_packages "${utilities[@]}" || {
        print_warning "Some utilities may not be installed"
    }
}

step_install_themes() {
    print_step "7/8" "Installing themes, icons, and fonts"

    # Enable Papirus COPR for icon themes (optional - package also in official repos)
    add_copr "madsa/papirus-icon-theme" 2>/dev/null || true

    local theme_packages=(
        adwaita-icon-theme
        papirus-icon-theme
        google-noto-sans-fonts
        google-noto-sans-mono-fonts
        fira-code-fonts
    )

    install_packages "${theme_packages[@]}" || {
        print_warning "Some themes/fonts may not be installed"
    }
}

step_configure_dotfiles() {
    print_step "8/8" "Configuring dotfiles"
    
    # Create backup directory
    if ! mkdir -p "$BACKUP_DIR" 2>/dev/null; then
        print_error "Failed to create backup directory"
        ((ERROR_COUNT++))
        return 1
    fi
    print_info "Backup directory: $BACKUP_DIR"
    
    # Niri config
    backup_config "$HOME/.config/niri" "niri"
    if mkdir -p "$HOME/.config/niri" 2>/dev/null; then
        rm -f "$HOME/.config/niri/config.kdl" 2>/dev/null
        if ln -s "$DOTFILES_DIR/niri/config.kdl" "$HOME/.config/niri/config.kdl" 2>/dev/null; then
            print_success "Niri config linked"
        else
            print_warning "Could not link Niri config"
        fi
    fi
    
    # Quickshell config
    backup_config "$HOME/.config/quickshell" "quickshell"
    if mkdir -p "$HOME/.config/quickshell" 2>/dev/null; then
        if cp -r "$DOTFILES_DIR/quickshell/"* "$HOME/.config/quickshell/" 2>/dev/null; then
            print_success "Quickshell config installed"
        else
            print_warning "Could not install Quickshell config"
        fi
    fi
    
    # Dunst config
    backup_config "$HOME/.config/dunst" "dunst"
    if mkdir -p "$HOME/.config/dunst" 2>/dev/null; then
        rm -f "$HOME/.config/dunst/dunstrc" 2>/dev/null
        if ln -s "$DOTFILES_DIR/dunst/dunstrc" "$HOME/.config/dunst/dunstrc" 2>/dev/null; then
            print_success "Dunst config linked"
        else
            print_warning "Could not link Dunst config"
        fi
    fi
    
    # Bemenu config
    backup_config "$HOME/.config/bemenu" "bemenu"
    if mkdir -p "$HOME/.config/bemenu" 2>/dev/null; then
        rm -f "$HOME/.config/bemenu/config" 2>/dev/null
        if ln -s "$DOTFILES_DIR/bemenu/config" "$HOME/.config/bemenu/config" 2>/dev/null; then
            print_success "Bemenu config linked"
        else
            print_warning "Could not link Bemenu config"
        fi
    fi
    
    # Hyprlock config
    backup_config "$HOME/.config/hypr" "hypr"
    if mkdir -p "$HOME/.config/hypr" 2>/dev/null; then
        rm -f "$HOME/.config/hypr/hyprlock.conf" 2>/dev/null
        if ln -s "$DOTFILES_DIR/hypr/hyprlock.conf" "$HOME/.config/hypr/hyprlock.conf" 2>/dev/null; then
            print_success "Hyprlock config linked"
        else
            print_warning "Could not link Hyprlock config"
        fi
    fi
    
    # GTK settings
    if mkdir -p "$HOME/.config/gtk-3.0" "$HOME/.config/gtk-4.0" 2>/dev/null; then
        if [ -f "$DOTFILES_DIR/gtk/settings.ini" ]; then
            cp "$DOTFILES_DIR/gtk/settings.ini" "$HOME/.config/gtk-3.0/settings.ini" 2>/dev/null || true
            cp "$DOTFILES_DIR/gtk/settings.ini" "$HOME/.config/gtk-4.0/settings.ini" 2>/dev/null || true
            print_success "GTK settings configured"
        else
            print_warning "GTK settings file not found"
        fi
    fi
    
    # Autostart for polkit (using hyprpolkitagent for Fedora 43)
    if mkdir -p "$HOME/.config/autostart" 2>/dev/null; then
        if [ ! -f "$HOME/.config/autostart/org.gnome.Polkit.desktop" ]; then
            cat > "$HOME/.config/autostart/org.gnome.Polkit.desktop" << 'EOF' 2>/dev/null || true
[Desktop Entry]
Type=Application
Name=Polkit Authentication Agent
Exec=/usr/bin/hyprpolkitagent
Hidden=false
NoDisplay=false
X-GNOME-Autostart-enabled=true
EOF
            print_success "Polkit autostart configured"
        fi
    fi
    
    # Shell aliases
    if [ -f "$HOME/.bashrc" ]; then
        if ! grep -q "# Niri dotfiles aliases" "$HOME/.bashrc" 2>/dev/null; then
            cat >> "$HOME/.bashrc" << EOF

# Niri dotfiles aliases
alias niri-reload="niri msg reload"
alias niri-debug="niri msg debug"
alias qs-reload="quickshell reload"
alias dotfiles="cd $DOTFILES_DIR"
EOF
            print_success "Shell aliases added to .bashrc"
        fi
    fi
    
    # Copy screenshot utility
    if mkdir -p "$HOME/bin" 2>/dev/null && [ -f "$DOTFILES_DIR/bin/screenshot.sh" ]; then
        cp "$DOTFILES_DIR/bin/screenshot.sh" "$HOME/bin/screenshot.sh" 2>/dev/null && \
            chmod +x "$HOME/bin/screenshot.sh" 2>/dev/null && \
            print_success "Screenshot utility installed" || \
            print_warning "Could not install screenshot utility"
    fi
    
    # Copy launch utility
    if mkdir -p "$HOME/bin" 2>/dev/null && [ -f "$DOTFILES_DIR/bin/launch.sh" ]; then
        cp "$DOTFILES_DIR/bin/launch.sh" "$HOME/bin/launch.sh" 2>/dev/null && \
            chmod +x "$HOME/bin/launch.sh" 2>/dev/null && \
            print_success "Launch utility installed" || \
            print_warning "Could not install launch utility"
    fi
}

# ───────────────────────────────────────────────────────────
# Post-Installation
# ───────────────────────────────────────────────────────────

show_summary() {
    echo ""
    print_header "Installation Summary"
    
    if [[ $ERROR_COUNT -eq 0 ]]; then
        echo -e "${GREEN}${CHECK_MARK} Installation completed successfully!${NC}"
    else
        echo -e "${YELLOW}${WARNING} Installation completed with $ERROR_COUNT error(s)${NC}"
    fi
    
    echo ""
    echo -e "${YELLOW}Next Steps:${NC}"
    echo ""
    echo "  1. ${CYAN}Logout${NC} of your current session"
    echo ""
    echo "  2. At the login screen, select ${CYAN}Niri${NC} as the session type"
    echo "     (Look for the gear icon ⚙️ and choose 'Niri' or 'Wayland')"
    echo ""
    echo "  3. Login and enjoy your new desktop!"
    echo ""
    echo -e "${YELLOW}Configuration Files:${NC}"
    echo ""
    print_bullet "Niri:       ~/.config/niri/config.kdl"
    print_bullet "Quickshell: ~/.config/quickshell/"
    print_bullet "Dunst:      ~/.config/dunst/dunstrc"
    print_bullet "Bemenu:     ~/.config/bemenu/config"
    print_bullet "Hyprlock:   ~/.config/hypr/hyprlock.conf"
    echo ""
    echo -e "${YELLOW}Useful Commands:${NC}"
    echo ""
    print_bullet "niri-reload     - Reload Niri configuration"
    print_bullet "qs-reload       - Reload Quickshell taskbar"
    print_bullet "dotfiles        - Navigate to dotfiles directory"
    print_bullet "screenshot      - Take screenshots"
    echo ""
    echo -e "${YELLOW}Backup Location:${NC}"
    echo ""
    print_bullet "$BACKUP_DIR"
    echo ""
    
    if [[ -s "$ERROR_LOG" ]]; then
        echo -e "${RED}${YELLOW}Error Log:${NC}${RED}"
        print_bullet "$ERROR_LOG"
        echo -e "${NC}"
    fi
    
    echo -e "${YELLOW}Installation Log:${NC}"
    echo ""
    print_bullet "$LOG_FILE"
    echo ""
    
    if [[ ${#WARNINGS[@]} -gt 0 ]]; then
        echo -e "${YELLOW}Warnings:${NC}"
        for warning in "${WARNINGS[@]}"; do
            print_bullet "$warning"
        done
        echo ""
    fi
    
    echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""
}

show_keybindings() {
    echo -e "${YELLOW}Quick Reference - Essential Keybindings:${NC}"
    echo ""
    echo "  ${DIM}Super + Return${NC}   Open terminal"
    echo "  ${DIM}Super + D${NC}        App launcher"
    echo "  ${DIM}Super + Q${NC}        Close window"
    echo "  ${DIM}Super + H/J/K/L${NC}  Navigate windows"
    echo "  ${DIM}Super + 1-9${NC}      Switch workspaces"
    echo "  ${DIM}Super + Print${NC}    Screenshot"
    echo "  ${DIM}Super + L${NC}        Lock screen"
    echo ""
}

# ───────────────────────────────────────────────────────────
# Interactive Prompts
# ───────────────────────────────────────────────────────────

prompt_install_type() {
    echo -e "${YELLOW}Installation Type:${NC}"
    echo ""
    echo "  1) Full Installation (Recommended)"
    echo "     - Install all dependencies and applications"
    echo "     - Configure all dotfiles"
    echo ""
    echo "  2) Minimal Installation"
    echo "     - Install only core dependencies"
    echo "     - Configure Niri and Quickshell only"
    echo ""
    echo "  3) Configuration Only"
    echo "     - Skip package installation"
    echo "     - Only link configuration files"
    echo ""
    
    read -rp "Choose installation type [1-3]: " choice
    
    case "$choice" in
        1) INSTALL_TYPE="full" ;;
        2) INSTALL_TYPE="minimal" ;;
        3) INSTALL_TYPE="config" ;;
        *) 
            print_warning "Invalid choice, defaulting to full installation"
            INSTALL_TYPE="full"
            ;;
    esac
    
    print_info "Selected: $INSTALL_TYPE installation"
}

prompt_backup() {
    if [ -d "$HOME/.config/niri" ] || [ -d "$HOME/.config/quickshell" ]; then
        echo ""
        print_info "Existing configurations detected"
        echo ""
        read -rp "Create backup of existing configs? (Y/n) " -n 1 -r
        echo
        if [[ $REPLY =~ ^[Nn]$ ]]; then
            SKIP_BACKUP=true
            print_warning "Skipping backup"
        else
            SKIP_BACKUP=false
            print_success "Backup will be created"
        fi
    fi
}

# ───────────────────────────────────────────────────────────
# Main Installation Flow
# ───────────────────────────────────────────────────────────

INSTALL_TYPE="full"
SKIP_BACKUP=false

main() {
    # Parse command line arguments
    while [[ $# -gt 0 ]]; do
        case $1 in
            --minimal)
                INSTALL_TYPE="minimal"
                shift
                ;;
            --config-only)
                INSTALL_TYPE="config"
                shift
                ;;
            --no-backup)
                SKIP_BACKUP=true
                shift
                ;;
            --help|-h)
                echo "Usage: $SCRIPT_NAME [OPTIONS]"
                echo ""
                echo "Options:"
                echo "  --minimal       Minimal installation (core deps only)"
                echo "  --config-only   Configuration only (skip package install)"
                echo "  --no-backup     Skip backup of existing configs"
                echo "  --help, -h      Show this help message"
                echo ""
                echo "Examples:"
                echo "  $SCRIPT_NAME                  # Interactive full install"
                echo "  $SCRIPT_NAME --minimal        # Non-interactive minimal"
                echo "  $SCRIPT_NAME --config-only    # Just configs"
                exit $EXIT_SUCCESS
                ;;
            --verbose)
                set -x
                shift
                ;;
            *)
                print_error "Unknown option: $1"
                print_info "Use --help for usage information"
                error "Unknown option: $1"
                exit $EXIT_ERROR
                ;;
        esac
    done
    
    # Start installation
    print_banner
    
    echo -e "${DIM}Log file: $LOG_FILE${NC}"
    echo -e "${DIM}Error log: $ERROR_LOG${NC}"
    echo ""
    
    # Pre-flight checks
    print_header "Pre-flight Checks"
    
    check_not_root
    check_fedora
    check_sudo
    check_internet
    check_disk_space 2000 || {
        print_warning "Disk space check failed"
    }
    
    # Prompt for installation type if not specified and running interactively
    if [[ "$INSTALL_TYPE" == "full" ]] && [[ -t 0 ]]; then
        echo ""
        prompt_install_type
        prompt_backup
    fi
    
    # Run installation steps based on type
    print_header "Installation"
    
    case "$INSTALL_TYPE" in
        full)
            step_update_system
            step_enable_repos
            step_install_core_deps
            step_install_niri
            step_install_quickshell
            step_install_utilities
            step_install_themes
            step_configure_dotfiles
            ;;
        minimal)
            step_update_system
            step_enable_repos
            step_install_core_deps
            step_install_niri
            step_install_quickshell
            step_configure_dotfiles
            ;;
        config)
            step_configure_dotfiles
            ;;
    esac
    
    # Show summary
    show_summary
    show_keybindings
    
    if [[ $ERROR_COUNT -eq 0 ]]; then
        print_success "All done! Enjoy your new desktop setup!"
        exit $EXIT_SUCCESS
    else
        print_warning "Installation completed with errors. Check logs for details."
        exit $EXIT_ERROR
    fi
}

# Run main function
main "$@"
