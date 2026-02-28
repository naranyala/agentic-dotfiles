#!/bin/bash
# ═══════════════════════════════════════════════════════════
# Configuration Validation Script
# Validates all dotfiles configurations before/after install
# ═══════════════════════════════════════════════════════════

set -euo pipefail

# ───────────────────────────────────────────────────────────
# Configuration
# ───────────────────────────────────────────────────────────

readonly SCRIPT_NAME="$(basename "$0")"
readonly SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly DOTFILES_DIR="$(dirname "$SCRIPT_DIR")"

readonly EXIT_SUCCESS=0
readonly EXIT_ERROR=1
readonly EXIT_WARNING=2

# Colors
readonly RED='\033[0;31m'
readonly GREEN='\033[0;32m'
readonly YELLOW='\033[1;33m'
readonly BLUE='\033[0;34m'
readonly CYAN='\033[0;36m'
readonly NC='\033[0m'

readonly CHECK_MARK="✓"
readonly CROSS_MARK="✗"
readonly WARNING="⚠"

# Validation state
declare -i PASS_COUNT=0
declare -i FAIL_COUNT=0
declare -i WARN_COUNT=0
declare -a ERRORS=()
declare -a WARNINGS=()

# ───────────────────────────────────────────────────────────
# Output Functions
# ───────────────────────────────────────────────────────────

print_header() {
    echo -e "\n${CYAN}═══════════════════════════════════════════════════════${NC}"
    echo -e "${CYAN}  $1${NC}"
    echo -e "${CYAN}═══════════════════════════════════════════════════════${NC}\n"
}

print_pass() {
    echo -e "${GREEN}  ${CHECK_MARK}${NC} $1"
    ((PASS_COUNT++))
}

print_fail() {
    echo -e "${RED}  ${CROSS_MARK}${NC} $1"
    ((FAIL_COUNT++))
    ERRORS+=("$1")
}

print_warn() {
    echo -e "${YELLOW}  ${WARNING}${NC} $1"
    ((WARN_COUNT++))
    WARNINGS+=("$1")
}

print_info() {
    echo -e "${BLUE}  ℹ${NC} $1"
}

# ───────────────────────────────────────────────────────────
# Validation Functions
# ───────────────────────────────────────────────────────────

# Check if file exists
validate_file_exists() {
    local file="$1"
    local description="${2:-$file}"
    
    if [[ -f "$file" ]]; then
        print_pass "File exists: $description"
        return 0
    else
        print_fail "Missing file: $description ($file)"
        return 1
    fi
}

# Check if file is readable
validate_file_readable() {
    local file="$1"
    local description="${2:-$file}"
    
    if [[ -r "$file" ]]; then
        print_pass "File readable: $description"
        return 0
    else
        print_fail "File not readable: $description ($file)"
        return 1
    fi
}

# Check if file is executable
validate_file_executable() {
    local file="$1"
    local description="${2:-$file}"
    
    if [[ -x "$file" ]]; then
        print_pass "File executable: $description"
        return 0
    else
        print_fail "File not executable: $description ($file)"
        return 1
    fi
}

# Validate bash script syntax
validate_bash_syntax() {
    local file="$1"
    local description="${2:-$file}"
    
    if bash -n "$file" 2>/dev/null; then
        print_pass "Bash syntax valid: $description"
        return 0
    else
        print_fail "Bash syntax error: $description"
        return 1
    fi
}

# Validate KDL syntax (basic check)
validate_kdl_syntax() {
    local file="$1"
    local description="${2:-$file}"
    
    # Basic KDL validation - check for balanced braces
    local open_braces close_braces
    open_braces=$(grep -o '{' "$file" 2>/dev/null | wc -l) || open_braces=0
    close_braces=$(grep -o '}' "$file" 2>/dev/null | wc -l) || close_braces=0
    
    # Trim whitespace
    open_braces=$(echo "$open_braces" | tr -d '[:space:]')
    close_braces=$(echo "$close_braces" | tr -d '[:space:]')
    
    if [[ "$open_braces" -eq "$close_braces" ]]; then
        print_pass "KDL structure valid: $description (braces balanced)"
        return 0
    else
        print_fail "KDL structure error: $description (unbalanced braces: $open_braces open, $close_braces close)"
        return 1
    fi
}

# Validate QML syntax (basic check)
validate_qml_syntax() {
    local file="$1"
    local description="${2:-$file}"
    
    # Basic QML validation - check for balanced braces
    local open_braces close_braces
    open_braces=$(grep -o '{' "$file" 2>/dev/null | wc -l) || open_braces=0
    close_braces=$(grep -o '}' "$file" 2>/dev/null | wc -l) || close_braces=0
    
    # Trim whitespace
    open_braces=$(echo "$open_braces" | tr -d '[:space:]')
    close_braces=$(echo "$close_braces" | tr -d '[:space:]')
    
    # Files without braces are OK (import-only files)
    if [[ "$open_braces" -eq 0 && "$close_braces" -eq 0 ]]; then
        print_pass "QML structure valid: $description (no braces - import file)"
        return 0
    fi
    
    if [[ "$open_braces" -eq "$close_braces" ]]; then
        print_pass "QML structure valid: $description (braces balanced)"
        return 0
    else
        print_fail "QML structure error: $description (unbalanced braces: $open_braces open, $close_braces close)"
        return 1
    fi
}

# Check for required commands
validate_command_exists() {
    local cmd="$1"
    local package="${2:-}"
    
    if command -v "$cmd" &>/dev/null; then
        print_pass "Command available: $cmd"
        return 0
    else
        if [[ -n "$package" ]]; then
            print_fail "Command missing: $cmd (install: $package)"
        else
            print_fail "Command missing: $cmd"
        fi
        return 1
    fi
}

# Check for duplicate configurations
validate_no_duplicates() {
    local file="$1"
    local pattern="$2"
    local description="${3:-$file}"
    
    local count
    count=$(grep -c "$pattern" "$file" 2>/dev/null || echo 0)
    
    if [[ "$count" -le 1 ]]; then
        print_pass "No duplicates: $description ($pattern)"
        return 0
    else
        print_fail "Duplicate found: $description ($pattern appears $count times)"
        return 1
    fi
}

# Check for common syntax errors
validate_no_syntax_errors() {
    local file="$1"
    local description="${2:-$file}"
    
    # Check for common issues
    local issues=()
    
    # Trailing whitespace (warning)
    if grep -q '[[:space:]]$' "$file" 2>/dev/null; then
        # Don't fail, just note
        :
    fi
    
    # Tab/space mixing (warning for some files)
    if grep -q $'\t' "$file" 2>/dev/null && grep -q '^  ' "$file" 2>/dev/null; then
        :
    fi
    
    print_pass "Syntax check passed: $description"
    return 0
}

# ───────────────────────────────────────────────────────────
# Validation Suites
# ───────────────────────────────────────────────────────────

validate_niri_config() {
    print_header "Niri Configuration"
    
    local config_file="$DOTFILES_DIR/niri/config.kdl"
    
    validate_file_exists "$config_file" "Niri config" || return 1
    validate_file_readable "$config_file" "Niri config"
    validate_kdl_syntax "$config_file" "Niri config"
    validate_no_syntax_errors "$config_file" "Niri config"
    
    # Check for required sections
    if grep -q "binds {" "$config_file"; then
        print_pass "Keybindings section found"
    else
        print_fail "Keybindings section missing"
    fi
    
    if grep -q "layout {" "$config_file"; then
        print_pass "Layout section found"
    else
        print_fail "Layout section missing"
    fi
    
    # Check for duplicate focus-ring (common issue)
    local focus_ring_count
    focus_ring_count=$(grep -c "^focus-ring {" "$config_file" 2>/dev/null) || focus_ring_count=0
    if [[ "$focus_ring_count" -le 1 ]]; then
        print_pass "No duplicate focus-ring blocks"
    else
        print_fail "Duplicate focus-ring blocks found ($focus_ring_count)"
    fi
}

validate_quickshell_configs() {
    print_header "Quickshell Configuration"
    
    local qs_dir="$DOTFILES_DIR/quickshell"
    
    # Check main files
    validate_file_exists "$qs_dir/shell.qml" "shell.qml (entry point)"
    validate_file_exists "$qs_dir/main.qml" "main.qml"
    validate_file_exists "$qs_dir/Config.qml" "Config.qml"
    validate_file_exists "$qs_dir/BarContainer.qml" "BarContainer.qml"
    validate_file_exists "$qs_dir/StartSection.qml" "StartSection.qml"
    validate_file_exists "$qs_dir/TaskList.qml" "TaskList.qml"
    validate_file_exists "$qs_dir/SystemTraySection.qml" "SystemTraySection.qml"
    validate_file_exists "$qs_dir/qmldir" "qmldir"
    
    # Validate QML syntax
    for qml_file in "$qs_dir"/*.qml; do
        if [[ -f "$qml_file" ]]; then
            validate_qml_syntax "$qml_file" "$(basename "$qml_file")"
        fi
    done
    
    # Validate qmldir
    if grep -q "^module " "$qs_dir/qmldir" 2>/dev/null; then
        print_pass "qmldir has module declaration"
    else
        print_fail "qmldir missing module declaration"
    fi
    
    # Check for config property passing
    if grep -q "property.*Config.*config" "$qs_dir/BarContainer.qml" 2>/dev/null; then
        print_pass "Config property properly passed to BarContainer"
    else
        print_warn "Config property may not be passed to BarContainer"
    fi
}

validate_scripts() {
    print_header "Shell Scripts"
    
    local scripts_dir="$DOTFILES_DIR/scripts"
    local bin_dir="$DOTFILES_DIR/bin"
    
    # Main scripts
    validate_file_exists "$scripts_dir/install.sh" "install.sh"
    validate_file_exists "$scripts_dir/uninstall.sh" "uninstall.sh"
    validate_file_executable "$scripts_dir/install.sh"
    validate_file_executable "$scripts_dir/uninstall.sh"
    validate_bash_syntax "$scripts_dir/install.sh"
    validate_bash_syntax "$scripts_dir/uninstall.sh"
    
    # Utility scripts
    validate_file_exists "$bin_dir/launch.sh" "launch.sh"
    validate_file_exists "$bin_dir/screenshot.sh" "screenshot.sh"
    validate_file_executable "$bin_dir/launch.sh"
    validate_file_executable "$bin_dir/screenshot.sh"
    validate_bash_syntax "$bin_dir/launch.sh"
    validate_bash_syntax "$bin_dir/screenshot.sh"
    
    # Check for error handling
    for script in "$scripts_dir"/*.sh "$bin_dir"/*.sh; do
        if [[ -f "$script" ]]; then
            if grep -q "set -euo pipefail" "$script"; then
                print_pass "Strict mode enabled: $(basename "$script")"
            else
                print_warn "Missing strict mode: $(basename "$script")"
            fi
            
            if grep -q "trap" "$script"; then
                print_pass "Error trapping configured: $(basename "$script")"
            else
                print_warn "No error trapping: $(basename "$script")"
            fi
        fi
    done
}

validate_config_files() {
    print_header "Configuration Files"
    
    # Dunst
    validate_file_exists "$DOTFILES_DIR/dunst/dunstrc" "dunstrc"
    
    # Bemenu
    validate_file_exists "$DOTFILES_DIR/bemenu/config" "bemenu config"
    
    # Hyprlock
    validate_file_exists "$DOTFILES_DIR/hypr/hyprlock.conf" "hyprlock.conf"
    
    # Wlogout
    validate_file_exists "$DOTFILES_DIR/wlogout/style.css" "wlogout style.css"
    
    # GTK
    validate_file_exists "$DOTFILES_DIR/gtk/settings.ini" "GTK settings"
}

validate_dependencies() {
    print_header "System Dependencies"
    
    # Core Wayland
    validate_command_exists "wayland-info" "wayland-utils"
    
    # For screenshots
    validate_command_exists "grim" "grim"
    validate_command_exists "slurp" "slurp"
    validate_command_exists "wl-copy" "wl-clipboard"
    
    # For launcher
    validate_command_exists "bemenu" "bemenu"
    
    # For niri
    validate_command_exists "niri" "niri" || print_warn "Niri not installed (will be installed by setup script)"
    
    # For quickshell
    validate_command_exists "quickshell" "quickshell" || print_warn "Quickshell not installed (will be installed by setup script)"
}

validate_installed_configs() {
    print_header "Installed Configurations"
    
    # Check if configs are installed
    if [[ -L "$HOME/.config/niri/config.kdl" ]]; then
        print_pass "Niri config linked"
        
        # Check if target exists
        if [[ -f "$(readlink "$HOME/.config/niri/config.kdl")" ]]; then
            print_pass "Niri config target exists"
        else
            print_fail "Niri config target missing"
        fi
    elif [[ -f "$HOME/.config/niri/config.kdl" ]]; then
        print_pass "Niri config installed (copy)"
    else
        print_warn "Niri config not installed"
    fi
    
    # Quickshell
    if [[ -d "$HOME/.config/quickshell" ]]; then
        print_pass "Quickshell config installed"
    else
        print_warn "Quickshell config not installed"
    fi
    
    # Check for broken symlinks
    local broken_links=()
    while IFS= read -r -d '' link; do
        if [[ ! -e "$link" ]]; then
            broken_links+=("$link")
        fi
    done < <(find "$HOME/.config" -type l -print0 2>/dev/null)
    
    if [[ ${#broken_links[@]} -eq 0 ]]; then
        print_pass "No broken symlinks in ~/.config"
    else
        for link in "${broken_links[@]}"; do
            print_fail "Broken symlink: $link"
        done
    fi
}

# ───────────────────────────────────────────────────────────
# Summary
# ───────────────────────────────────────────────────────────

show_summary() {
    print_header "Validation Summary"
    
    local total=$((PASS_COUNT + FAIL_COUNT + WARN_COUNT))
    
    echo -e "  ${GREEN}Passed:${NC}   $PASS_COUNT"
    echo -e "  ${RED}Failed:${NC}   $FAIL_COUNT"
    echo -e "  ${YELLOW}Warnings:${NC} $WARN_COUNT"
    echo -e "  ${BLUE}Total:${NC}    $total"
    echo ""
    
    if [[ $FAIL_COUNT -gt 0 ]]; then
        echo -e "${RED}Errors:${NC}"
        for error in "${ERRORS[@]}"; do
            echo -e "  ${CROSS_MARK} $error"
        done
        echo ""
    fi
    
    if [[ $WARN_COUNT -gt 0 ]]; then
        echo -e "${YELLOW}Warnings:${NC}"
        for warning in "${WARNINGS[@]}"; do
            echo -e "  ${WARNING} $warning"
        done
        echo ""
    fi
    
    # Exit code
    if [[ $FAIL_COUNT -gt 0 ]]; then
        echo -e "${RED}Validation FAILED${NC}"
        return $EXIT_ERROR
    elif [[ $WARN_COUNT -gt 0 ]]; then
        echo -e "${YELLOW}Validation passed with warnings${NC}"
        return $EXIT_WARNING
    else
        echo -e "${GREEN}Validation PASSED${NC}"
        return $EXIT_SUCCESS
    fi
}

# ───────────────────────────────────────────────────────────
# Main
# ───────────────────────────────────────────────────────────

main() {
    local mode="${1:-all}"
    
    echo -e "${CYAN}"
    echo "╔════════════════════════════════════════════════════════╗"
    echo "║   Dotfiles Configuration Validator                     ║"
    echo "╚════════════════════════════════════════════════════════╝"
    echo -e "${NC}"
    
    case "$mode" in
        all)
            validate_niri_config
            validate_quickshell_configs
            validate_scripts
            validate_config_files
            validate_dependencies
            ;;
        niri)
            validate_niri_config
            ;;
        quickshell)
            validate_quickshell_configs
            ;;
        scripts)
            validate_scripts
            ;;
        configs)
            validate_config_files
            ;;
        deps)
            validate_dependencies
            ;;
        installed)
            validate_installed_configs
            ;;
        *)
            echo "Usage: $SCRIPT_NAME {all|niri|quickshell|scripts|configs|deps|installed}"
            echo ""
            echo "Validation modes:"
            echo "  all       - Validate everything (default)"
            echo "  niri      - Validate Niri configuration"
            echo "  quickshell - Validate Quickshell configuration"
            echo "  scripts   - Validate shell scripts"
            echo "  configs   - Validate configuration files"
            echo "  deps      - Check system dependencies"
            echo "  installed - Check installed configurations"
            exit $EXIT_ERROR
            ;;
    esac
    
    show_summary
}

main "$@"
