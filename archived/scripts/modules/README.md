# Installation Modules

Modular installation scripts for the Niri + Quickshell dotfiles. Each script is independent and can be run separately.

## 📁 Module Structure

```
scripts/
├── install.sh              # Main orchestrator (runs all modules)
└── modules/
    ├── lib.sh              # Common library (shared functions)
    ├── 01-preflight.sh     # Pre-installation checks
    ├── 02-setup-repos.sh   # Enable repositories (RPM Fusion, COPR)
    ├── 03-install-core.sh  # Install core Wayland dependencies
    ├── 04-install-niri.sh  # Install Niri window manager
    ├── 05-install-quickshell.sh  # Install Quickshell
    ├── 06-install-utilities.sh   # Install utilities and applications
    ├── 07-install-themes.sh      # Install themes, icons, and fonts
    ├── 08-install-lazyvim.sh     # Install LazyVim Neovim configuration
    ├── 09-configure-dotfiles.sh  # Configure dotfiles (symlinks, etc.)
    └── 10-summary.sh       # Show installation summary
```

## 🚀 Usage

### Full Installation (Recommended)

```bash
./scripts/install.sh
# or
./scripts/install.sh --full
```

### Minimal Installation

Installs only core dependencies and configures Niri + Quickshell:

```bash
./scripts/install.sh --minimal
```

### Configuration Only

Skips package installation, only links configuration files:

```bash
./scripts/install.sh --config
```

## 🔧 Running Individual Modules

Each module is independent and can be run separately:

```bash
# Run pre-flight checks
./scripts/modules/01-preflight.sh

# Setup repositories only
./scripts/modules/02-setup-repos.sh

# Install LazyVim only
./scripts/modules/08-install-lazyvim.sh

# Configure dotfiles only
./scripts/modules/09-configure-dotfiles.sh
```

## 📋 Module Descriptions

| Module | Description | Requires Sudo |
|--------|-------------|---------------|
| `01-preflight.sh` | System checks (sudo, internet, disk space) | ✓ |
| `02-setup-repos.sh` | Enable RPM Fusion and COPR repositories | ✓ |
| `03-install-core.sh` | Install Wayland and graphics dependencies | ✓ |
| `04-install-niri.sh` | Install Niri window manager | ✓ |
| `05-install-quickshell.sh` | Install Quickshell (COPR or source) | ✓ |
| `06-install-utilities.sh` | Install applications and utilities | ✓ |
| `07-install-themes.sh` | Install themes, icons, and fonts | ✓ |
| `08-install-lazyvim.sh` | Install LazyVim with oil.nvim | ✗ |
| `09-configure-dotfiles.sh` | Link configuration files | ✗ |
| `10-summary.sh` | Display installation summary | ✗ |

## 🛠 Common Library (lib.sh)

The common library provides shared functions:

### Output Functions
- `print_banner()` - Display installation banner
- `print_header()` - Display section header
- `print_step()` - Display step indicator
- `print_success()` - Display success message
- `print_error()` - Display error message
- `print_warning()` - Display warning message
- `print_info()` - Display info message

### Utility Functions
- `command_exists()` - Check if command is available
- `package_installed()` - Check if RPM package is installed
- `safe_exec()` - Execute command with retry logic
- `backup_config()` - Backup existing configuration

### Installation Functions
- `install_packages()` - Install packages via DNF
- `add_copr()` - Enable COPR repository

### Check Functions
- `check_not_root()` - Ensure not running as root
- `check_sudo()` - Verify sudo privileges
- `check_internet()` - Verify internet connection
- `check_disk_space()` - Verify available disk space

## 📝 Examples

### Install LazyVim on existing system

```bash
# Just install LazyVim without other components
./scripts/modules/08-install-lazyvim.sh
```

### Reconfigure dotfiles only

```bash
# Skip all package installations, just link configs
./scripts/modules/09-configure-dotfiles.sh
```

### Custom installation sequence

```bash
# Run specific modules in custom order
./scripts/modules/01-preflight.sh && \
./scripts/modules/02-setup-repos.sh && \
./scripts/modules/04-install-niri.sh && \
./scripts/modules/09-configure-dotfiles.sh
```

## 🔍 Logs

Installation logs are stored in:
- **Full log:** `/tmp/dotfiles-YYYYMMDD-HHMMSS.log`
- **Error log:** `/tmp/dotfiles-errors-YYYYMMDD-HHMMSS.log`

## 🎯 Installation Types

### Full Installation
- All dependencies
- All utilities (kitty, firefox, nautilus, etc.)
- Themes and fonts
- LazyVim Neovim configuration
- All dotfiles

### Minimal Installation
- Core Wayland dependencies
- Niri window manager
- Quickshell
- Essential dotfiles

### Configuration Only
- Links existing configuration files
- Creates backups of existing configs
- Sets up autostart and aliases

## 🐛 Troubleshooting

### Module fails with permission error

Ensure you have sudo privileges:
```bash
./scripts/modules/01-preflight.sh
```

### Package installation fails

Check logs for details:
```bash
cat /tmp/dotfiles-errors-*.log
```

### Need to re-run a specific step

Modules are idempotent - safe to run multiple times:
```bash
./scripts/modules/09-configure-dotfiles.sh
```
