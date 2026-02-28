#!/bin/bash
# ═══════════════════════════════════════════════════════════
# Common Library - Shared functions and variables
# Source this file in other scripts: source lib/common.sh
# ═══════════════════════════════════════════════════════════

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Source symlink management
source "$SCRIPT_DIR/lib/symlink.sh"

# Exit codes
readonly EXIT_SUCCESS=0
readonly EXIT_ERROR=1
readonly EXIT_CANCELLED=2

# Colors
readonly RED='\033[0;31m'
readonly GREEN='\033[0;32m'
readonly YELLOW='\033[1;33m'
readonly BLUE='\033[0;34m'
readonly CYAN='\033[0;36m'
readonly MAGENTA='\033[0;35m'
readonly WHITE='\033[1;37m'
readonly DIM='\033[2m'
readonly NC='\033[0m'

# Symbols
readonly CHECK_MARK="✓"
readonly CROSS_MARK="✗"
readonly ARROW="→"
readonly BULLET="•"
readonly WARNING="⚠"
readonly INFO="ℹ"
readonly ERROR="✖"

# Logging
LOG_FILE="${LOG_FILE:-/tmp/dotfiles-$(date +%Y%m%d-%H%M%S).log}"
ERROR_LOG="${ERROR_LOG:-/tmp/dotfiles-errors-$(date +%Y%m%d-%H%M%S).log}"

# Error tracking
declare -i ERROR_COUNT=0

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
}

print_info() {
    echo -e "${BLUE}  ${INFO}${NC} $1"
}

print_bullet() {
    echo -e "${DIM}    ${BULLET}${NC} $1"
}

# ───────────────────────────────────────────────────────────
# Utility Functions
# ───────────────────────────────────────────────────────────

# Check if a command exists
command_exists() {
    command -v "$1" &>/dev/null
}

# Check if a package is installed (RPM)
package_installed() {
    rpm -q "$1" &>/dev/null 2>/dev/null
}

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

# Check for sudo privileges
check_sudo() {
    if ! command -v sudo &>/dev/null; then
        print_error "sudo is not installed"
        print_info "Please install sudo first: sudo dnf install sudo"
        error "sudo not found"
        exit $EXIT_ERROR
    fi

    if sudo -n true 2>/dev/null; then
        print_success "Sudo privileges verified (passwordless)"
        return 0
    fi

    print_info "Sudo password required..."
    if ! sudo -v 2>/dev/null; then
        print_error "Unable to get sudo privileges"
        print_info "Please run this script in an interactive terminal"
        error "Sudo check failed"
        exit $EXIT_ERROR
    fi
    print_success "Sudo privileges verified"
}

# Check for internet connection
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

# Create backup
backup_config() {
    local config_path="$1"
    local config_name="$2"
    local backup_dir="${3:-$HOME/.dotfiles-backup-$(date +%Y%m%d-%H%M%S)}"

    if [ ! -e "$config_path" ]; then
        return 0
    fi

    print_info "Backing up existing $config_name..."

    if ! mkdir -p "$backup_dir" 2>/dev/null; then
        print_error "Failed to create backup directory"
        return 1
    fi

    if ! cp -r "$config_path" "$backup_dir/" 2>/dev/null; then
        print_error "Failed to backup $config_name"
        return 1
    fi

    print_success "Backed up to: $backup_dir/$config_name"
}

# Install packages with DNF
install_packages() {
    local packages=("$@")
    local missing=()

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

    sudo -n true 2>/dev/null || true

    if sudo dnf install -y --skip-unavailable --skip-broken "${missing[@]}" &>> "$LOG_FILE"; then
        print_success "Installed ${#missing[@]} package(s)"
        return 0
    fi

    print_info "Retrying with relaxed GPG checks..."
    if sudo dnf install -y --skip-unavailable --skip-broken --nogpgcheck "${missing[@]}" &>> "$LOG_FILE"; then
        print_success "Installed ${#missing[@]} package(s)"
        return 0
    fi

    print_error "Failed to install some packages"
    for pkg in "${missing[@]}"; do
        if ! package_installed "$pkg"; then
            print_bullet "Failed: $pkg"
        fi
    done

    return 1
}

# Add COPR repository
add_copr() {
    local repo="$1"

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
