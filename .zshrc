# Powerlevel10k instant prompt: keep before initialization that produces output.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# Locale and editor.
export LANG=es_ES.UTF-8
export LC_ALL=es_ES.UTF-8
export EDITOR=nano
export PYTORCH_ENABLE_MPS_FALLBACK=1

# Homebrew: discover Apple Silicon or Intel installation.
if [[ -x /opt/homebrew/bin/brew ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
elif [[ -x /usr/local/bin/brew ]]; then
  eval "$(/usr/local/bin/brew shellenv)"
fi
typeset -g DOTFILES_BREW_PREFIX="${HOMEBREW_PREFIX:-/opt/homebrew}"

# Zsh ties $path to $PATH. Keep the first occurrence of each directory.
typeset -U path
path=(
  "$HOME/.local/bin"
  "$HOME/.antigravity-ide/antigravity-ide/bin"
  "/Applications/Visual Studio Code - Insiders.app/Contents/Resources/app/bin"
  $path
  "$HOME/.lmstudio/bin"
)
export PATH

# Node: nvm alone owns shell initialization; do not also enable the OMZ nvm plugin.
# Homebrew's Node remains available as `nvm use system`.
export NVM_DIR="$HOME/.nvm"
if [[ -r "$DOTFILES_BREW_PREFIX/opt/nvm/nvm.sh" ]]; then
  source "$DOTFILES_BREW_PREFIX/opt/nvm/nvm.sh"
elif [[ -r "$NVM_DIR/nvm.sh" ]]; then
  source "$NVM_DIR/nvm.sh"
fi

# Existing standalone pnpm installation, kept until its project usage is audited.
# This directory currently takes precedence over Corepack's pnpm shim.
export PNPM_HOME="$HOME/.pnpm"
path=("$PNPM_HOME" $path)

# Python.
export PYENV_ROOT="$HOME/.pyenv"
path=("$PYENV_ROOT/bin" $path)
if (( $+commands[pyenv] )); then
  eval "$(pyenv init - zsh)"
  eval "$(pyenv virtualenv-init -)"
fi

# Optional Haskell environment.
[[ ! -r "$HOME/.ghcup/env" ]] || source "$HOME/.ghcup/env"

# Register completions before Oh My Zsh runs compinit.
if [[ -d "$HOME/.docker/completions" ]]; then
  fpath=("$HOME/.docker/completions" $fpath)
fi
typeset -U fpath

# Oh My Zsh and prompt. Powerlevel10k is loaded by the theme, once.
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="powerlevel10k/powerlevel10k"
plugins=(git docker docker-compose node npm brew)
[[ ! -r "$ZSH/oh-my-zsh.sh" ]] || source "$ZSH/oh-my-zsh.sh"
[[ ! -r "$HOME/.p10k.zsh" ]] || source "$HOME/.p10k.zsh"

# Shared history. SHARE_HISTORY already writes incrementally.
HISTFILE="${HISTFILE:-$HOME/.zsh_history}"
HISTSIZE=100000
SAVEHIST=100000
setopt SHARE_HISTORY HIST_IGNORE_DUPS

# Personal aliases after OMZ, so these definitions take precedence.
alias httpserve='npx serve .'
alias d='docker'
alias dc='docker compose'
alias dps='docker ps'
alias dcu='docker compose up'
alias dcd='docker compose down'
alias dcl='docker compose logs -f'
alias g='git'
alias gs='git status'
alias ga='git add .'
alias gc='git commit -m'
alias gp='git push'
alias gl='git pull'
alias gco='git checkout'
alias gb='git branch'
alias ll='ls -lah'
alias ..='cd ..'
alias ...='cd ../..'
alias cls='clear'

alias ll='eza -lah --icons --group-directories-first'
alias lt='eza --tree --level=2 --icons --git-ignore'

# Interactive navigation and search.
if (( $+commands[zoxide] )); then eval "$(zoxide init zsh)"; fi
if (( $+commands[fzf] )); then source <(fzf --zsh); fi

# Optional IDE integration.
if [[ "$TERM_PROGRAM" == kiro ]] && (( $+commands[kiro] )); then
  source "$(kiro --locate-shell-integration-path zsh)"
fi

# Machine-specific overrides and credentials stay outside Git.
[[ ! -r "$HOME/.secrets.zsh" ]] || source "$HOME/.secrets.zsh"
[[ ! -r "$HOME/.zshrc.local" ]] || source "$HOME/.zshrc.local"

# Load highlighting after widgets/bindings from other integrations.
if [[ -r "$DOTFILES_BREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh" ]]; then
  source "$DOTFILES_BREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh"
fi
if [[ -r "$DOTFILES_BREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ]]; then
  source "$DOTFILES_BREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
fi
