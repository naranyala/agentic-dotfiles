#!/bin/bash
# ═══════════════════════════════════════════════════════════
# .zshenv - Zsh environment variables ( sourced for all sessions )
# This file should contain only environment variables
# ═══════════════════════════════════════════════════════════

# Set XDG Base Directory spec
export XDG_CONFIG_HOME="$HOME/.config"
export XDG_DATA_HOME="$HOME/.local/share"
export XDG_CACHE_HOME="$HOME/.cache"
export XDG_STATE_HOME="$HOME/.local/state"

# Set dotfiles directory
export DOTFILES_DIR="${DOTFILES_DIR:-$HOME/dotfiles}"

# Set default programs
export EDITOR="${EDITOR:-nvim}"
export VISUAL="${VISUAL:-nvim}"
export PAGER="${PAGER:-less}"

# Less options
export LESS='-R -i -w -M -z-4'

# Set language
export LANG=en_US.UTF-8
export LC_ALL=en_US.UTF-8

# Enable color support
export CLICOLOR=1
export COLORTERM=truecolor

# History settings
export HISTSIZE=10000
export SAVEHIST=10000
export HISTFILE="$HOME/.zsh_history"
export HIST_STAMPS="yyyy-mm-dd"

# Direnv
export DIRENV_LOG_FORMAT=""

# Rust/Cargo
export CARGO_HOME="$HOME/.cargo"
export RUSTUP_HOME="$HOME/.rustup"

# Go
export GOPATH="$HOME/go"
export PATH="$GOPATH/bin:$PATH"

# Node.js (fnm)
export FNM_DIR="$HOME/.local/share/fnm"
