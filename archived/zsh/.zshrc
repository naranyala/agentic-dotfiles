# ═══════════════════════════════════════════════════════════
# .zshrc - Zsh configuration
# ═══════════════════════════════════════════════════════════

# ───────────────────────────────────────────────────────────
# Initialization
# ───────────────────────────────────────────────────────────

# Enable Powerlevel10k instant prompt
if [[ -r "${XDG_CONFIG_HOME:-$HOME/.config}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CONFIG_HOME:-$HOME/.config}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# ───────────────────────────────────────────────────────────
# Starship Prompt
# ───────────────────────────────────────────────────────────

# Initialize starship
if command -v starship &> /dev/null; then
    eval "$(starship init zsh)"
fi

# ───────────────────────────────────────────────────────────
# History Configuration
# ───────────────────────────────────────────────────────────

setopt HIST_IGNORE_ALL_DUPS
setopt HIST_FIND_NO_DUPS
setopt HIST_SAVE_NO_DUPS
setopt SHARE_HISTORY
setopt APPEND_HISTORY
setopt INC_APPEND_HISTORY
setopt AUTO_CD
setopt AUTO_PUSHD
setopt PUSHD_IGNORE_DUPS

# ───────────────────────────────────────────────────────────
# Completion
# ───────────────────────────────────────────────────────────

autoload -Uz compinit
compinit

# Enable completion caching
zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path "$XDG_CACHE_HOME/zsh/zcompcache"

# Enable menu selection
zstyle ':completion:*' menu select

# Case-insensitive completion
zstyle ':completion:*' matcher-list 'r:|[._-]=* r:|=*' 'l:|=* r:|=*'

# Group completions by type
zstyle ':completion:*' group-name ''
zstyle ':completion:*:descriptions' format '%B%d%b'

# Enable colors in completions
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"

# ───────────────────────────────────────────────────────────
# Keybindings
# ───────────────────────────────────────────────────────────

# Use emacs keybindings (default)
bindkey -e

# ───────────────────────────────────────────────────────────
# Aliases
# ───────────────────────────────────────────────────────────

# General
alias ll='eza -la --icons --group-directories-first'
alias ls='eza --icons --group-directories-first'
alias la='eza -la --icons'
alias l='eza -la --icons'
alias tree='eza --tree --icons'

# Navigation
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias ~='cd ~'

# Dotfiles
alias dotfiles='cd "$DOTFILES_DIR"'
alias dotfiles-update='cd "$DOTFILES_DIR" && git pull && ./scripts/install.sh --config'

# Niri/Quickshell
alias niri-reload='niri msg reload'
alias niri-debug='niri msg debug'
alias qs-reload='quickshell reload'

# System
alias cleanup='sudo dnf autoremove -y && sudo dnf autoclean -y'
alias update='sudo dnf update -y'
alias update-flatpak='flatpak update'

# Quick edit
alias zshrc='$EDITOR "$HOME/.config/zsh/.zshrc"'
alias vim='nvim'
alias vi='nvim'

# ───────────────────────────────────────────────────────────
# Functions
# ───────────────────────────────────────────────────────────

# Create directory and cd into it
mkcd() {
    mkdir -p "$1" && cd "$1"
}

# Extract archives
extract() {
    if [[ -f "$1" ]]; then
        case "$1" in
            *.tar.bz2) tar xjf "$1" ;;
            *.tar.gz) tar xzf "$1" ;;
            *.bz2) bunzip2 "$1" ;;
            *.rar) unrar x "$1" ;;
            *.gz) gunzip "$1" ;;
            *.tar) tar xf "$1" ;;
            *.tbz2) tar xjf "$1" ;;
            *.tgz) tar xzf "$1" ;;
            *.zip) unzip "$1" ;;
            *.Z) uncompress "$1" ;;
            *.7z) 7z x "$1" ;;
            *) echo "'$1' cannot be extracted via extract()" ;;
        esac
    else
        echo "'$1' is not a valid file"
    fi
}

# Find and kill process
killport() {
    local port="$1"
    if lsof -ti:$port | xargs -r kill -9; then
        echo "Killed process on port $port"
    else
        echo "No process found on port $port"
    fi
}

# ───────────────────────────────────────────────────────────
# Zinit (Plugin Manager)
# ───────────────────────────────────────────────────────────

# Load zinit if installed
if [[ -f "$HOME/.local/share/zinit/zinit.zsh" ]]; then
    source "$HOME/.local/share/zinit/zinit.zsh"

    # Add plugins
    zinit light zsh-users/zsh-syntax-highlighting
    zinit light zsh-users/zsh-completions
    zinit light zsh-users/zsh-autosuggestions
    zinit light agkozak/zsh-z
fi

# ───────────────────────────────────────────────────────────
# Niri-specific
# ───────────────────────────────────────────────────────────

# Wayland environment
export XDG_CURRENT_DESKTOP=GNOME
export XDG_SESSION_TYPE=wayland
export QT_QPA_PLATFORMTHEME=qt5ct
export QT_WAYLAND_DISABLE_WINDOWDECORATION=1
export SDL_VIDEODRIVER=wayland
export GDK_BACKEND=wayland
export CLUTTER_BACKEND=wayland

# ───────────────────────────────────────────────────────────
# Initialize Starship (fallback if not in zshenv)
# ───────────────────────────────────────────────────────────

if [[ -r "$HOME/.config/starship.toml" ]]; then
    if ! command -v starship &> /dev/null; then
        # Fallback: try to install starship if not found
        print_warning "Starship not found. Run: curl -sS https://starship.rs/install.sh | sh"
    fi
fi
