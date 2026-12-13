# --- OS detection (macOS vs Linux, e.g. Arch over SSH) ---
if [ "$(uname)" = "Darwin" ]; then
  DOTFILES_OS="macos"
else
  DOTFILES_OS="linux"
fi

# --- HOMEbrew prefix (macOS: Apple Silicon + Intel) ---
if [ "$DOTFILES_OS" = "macos" ]; then
  if [ -d "/opt/homebrew" ]; then
    HOMEBREW_PREFIX="/opt/homebrew"
  elif [ -d "/usr/local/Homebrew" ]; then
    HOMEBREW_PREFIX="/usr/local"
  fi
fi

# export for plugins
export HOMEBREW_PREFIX

# --- Load zsh-autocomplete early ---
# This takes over completion — don’t call compinit manually.
if [ -n "${HOMEBREW_PREFIX:-}" ] && [ -f "${HOMEBREW_PREFIX}/share/zsh-autocomplete/zsh-autocomplete.plugin.zsh" ]; then
  source "${HOMEBREW_PREFIX}/share/zsh-autocomplete/zsh-autocomplete.plugin.zsh"
elif [ -f "$HOME/.zsh/zsh-autocomplete/zsh-autocomplete.plugin.zsh" ]; then
  source "$HOME/.zsh/zsh-autocomplete/zsh-autocomplete.plugin.zsh"
fi

# --- HISTORY ---
# Arch has no /etc/zsh/zshrc defaults, so define history here for both machines.
HISTFILE="$HOME/.zsh_history"
HISTSIZE=100000
SAVEHIST=100000
setopt SHARE_HISTORY HIST_IGNORE_ALL_DUPS

# --- ENVIRONMENT & PATHS ---
export NVM_DIR="$HOME/.nvm"

if [ -n "${HOMEBREW_PREFIX:-}" ] && [ -s "$HOMEBREW_PREFIX/opt/nvm/nvm.sh" ]; then
  # Load nvm via Homebrew
  . "$HOMEBREW_PREFIX/opt/nvm/nvm.sh"
  [ -s "$HOMEBREW_PREFIX/opt/nvm/etc/bash_completion.d/nvm" ] && . "$HOMEBREW_PREFIX/opt/nvm/etc/bash_completion.d/nvm"
elif [ -s "$NVM_DIR/nvm.sh" ]; then
  # Load nvm (git install, e.g. Linux)
  . "$NVM_DIR/nvm.sh"
fi

# pnpm
if [ "$DOTFILES_OS" = "macos" ]; then
  export PNPM_HOME="$HOME/Library/pnpm"
else
  export PNPM_HOME="$HOME/.local/share/pnpm"
fi
case ":$PATH:" in
  *":$PNPM_HOME/bin:"*) ;;
  *) export PATH="$PNPM_HOME/bin:$PNPM_HOME:$PATH" ;;
esac

if [ "$DOTFILES_OS" = "macos" ]; then
  #php
  export PATH="/opt/homebrew/opt/php@8.2/bin:$PATH"
  export PATH="/opt/homebrew/opt/php@8.2/sbin:$PATH"

  #mysql
  export PATH="/opt/homebrew/opt/mysql@8.4/bin:$PATH"
fi

# --- zsh-autosuggestions Plugin ---

ZSH_AUTOSUGGEST_STRATEGY=(history completion) # Autosuggestions strategy: try history, then completion

if [ -n "${HOMEBREW_PREFIX:-}" ] && [ -f "${HOMEBREW_PREFIX}/share/zsh-autosuggestions/zsh-autosuggestions.zsh" ]; then
  source "${HOMEBREW_PREFIX}/share/zsh-autosuggestions/zsh-autosuggestions.zsh"
elif [ -f "/usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh" ]; then
  source "/usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh"
fi

ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=8'  # lighter/dimmer text

# --- PROMPT ---
eval "$(starship init zsh)"

if [ "$DOTFILES_OS" = "macos" ]; then
  # Added by Antigravity
  export PATH="/Users/anjana784/.antigravity/antigravity/bin:$PATH"
fi

# Secrets (API keys, tokens) are in ~/.secrets — sourced below
[ -f ~/.secrets ] && source ~/.secrets

# --- ALIASES ---
#alias cat=bat
#alias ls=lsd

# Dotfiles bare repo management
alias dotfiles='git --git-dir=$HOME/.dotfiles --work-tree=$HOME'


export PATH="$PATH:$HOME/go/bin"

if [ "$DOTFILES_OS" = "macos" ]; then
  export PATH="/opt/homebrew/opt/openjdk/bin:$PATH"

  # Android SDK Environment Variables
  export ANDROID_HOME=/opt/homebrew/share/android-commandlinetools
  export PATH=$PATH:$ANDROID_HOME/cmdline-tools/latest/bin
  export PATH=$PATH:$ANDROID_HOME/emulator
  export PATH=$PATH:$ANDROID_HOME/platform-tools

  alias start-android-emulator='emulator -avd android-emulator'
fi

if [ "$DOTFILES_OS" = "macos" ]; then
  export PATH="$HOME/.local/bin:$HOME/Library/Python/3.9/bin:$PATH"
else
  export PATH="$HOME/.local/bin:$PATH"
fi

# --- STARTUP GREETING ---
# OS-aware banner + logo (macOS / Arch Linux). Prints on every new interactive
# shell, including each new tmux pane. Disable with: export GREETING=off
[ -f "$HOME/.config/zsh/greeting.zsh" ] && source "$HOME/.config/zsh/greeting.zsh"
