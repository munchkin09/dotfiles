#!/usr/bin/env bash
# Compatible with macOS Bash 3.2.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
mode=all
dry=false
backup=
usage() { echo 'Usage: ./install.sh [--brew-only|--links-only|--shell-only|--check] [--dry-run]'; }
for arg in "$@"; do
  case "$arg" in
    --dry-run) dry=true ;;
    --brew-only|--links-only|--shell-only|--check)
      [[ "$mode" == all ]] || { usage >&2; exit 2; }
      mode="${arg#--}" ;;
    --help|-h) usage; exit 0 ;;
    *) usage >&2; exit 2 ;;
  esac
done
run() {
  if "$dry"; then printf '[dry-run]'; printf ' %q' "$@"; printf '\n'; else "$@"; fi
}
link_file() {
  local src="$1" dst="$2" relative
  [[ -e "$src" ]] || { echo "Missing source: $src" >&2; return 1; }
  if [[ -L "$dst" && "$dst" -ef "$src" ]]; then echo "Already linked: $dst"; return; fi
  if [[ -e "$dst" || -L "$dst" ]]; then
    if [[ -z "$backup" ]]; then
      if "$dry"; then backup="$HOME/.dotfiles-backup/PREVIEW";
      else mkdir -p "$HOME/.dotfiles-backup"; backup="$(mktemp -d "$HOME/.dotfiles-backup/install.XXXXXXXX")"; fi
    fi
    relative="${dst#"$HOME"/}"
    run mkdir -p "$(dirname "$backup/$relative")"
    run mv "$dst" "$backup/$relative"
  fi
  run mkdir -p "$(dirname "$dst")"
  run ln -s "$src" "$dst"
}
# Discover existing Homebrew before attempting installation.
if ! command -v brew >/dev/null 2>&1; then
  for candidate in /opt/homebrew/bin/brew /usr/local/bin/brew; do
    if [[ -x "$candidate" ]]; then eval "$("$candidate" shellenv)"; break; fi
  done
fi
if [[ "$mode" == check ]]; then
  status=0
  for pair in '.zshrc:.zshrc' '.gitconfig:.gitconfig' 'kitty:.config/kitty'; do
    src="$ROOT/${pair%%:*}"; dst="$HOME/${pair#*:}"
    if [[ -L "$dst" && "$dst" -ef "$src" ]]; then echo "OK: $dst";
    else echo "Missing or different link: $dst"; status=1; fi
  done
  for file in "$HOME/.oh-my-zsh/oh-my-zsh.sh" "$HOME/.oh-my-zsh/custom/themes/powerlevel10k/powerlevel10k.zsh-theme"; do
    [[ -r "$file" ]] || { echo "Missing: $file"; status=1; }
  done
  [[ -r "$HOME/.p10k.zsh" ]] || echo 'Optional: run p10k configure to configure your prompt.'
  if command -v brew >/dev/null 2>&1; then brew bundle check --file="$ROOT/Brewfile" || status=1;
  else echo 'Homebrew missing'; status=1; fi
  hooks="$(git -C "$ROOT" config --local --get core.hooksPath || true)"
  [[ "$hooks" == "$ROOT/.githooks" ]] || { echo 'Repository hooks not configured'; status=1; }
  exit "$status"
fi
if [[ "$mode" == all || "$mode" == brew-only || "$mode" == shell-only ]]; then
  [[ "$(uname -s)" == Darwin ]] || { echo 'Homebrew/shell provisioning requires macOS.' >&2; exit 1; }
fi
if [[ "$mode" == all || "$mode" == brew-only ]]; then
  if ! command -v brew >/dev/null 2>&1; then
    if "$dry"; then echo '[dry-run] Install Homebrew using its official installer';
    else
      installer="$(mktemp)"
      trap 'rm -f "$installer"' EXIT
      curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh -o "$installer"
      /bin/bash "$installer"
      if [[ -x /opt/homebrew/bin/brew ]]; then eval "$(/opt/homebrew/bin/brew shellenv)";
      else eval "$(/usr/local/bin/brew shellenv)"; fi
    fi
  fi
  run brew bundle install --no-upgrade --file="$ROOT/Brewfile"
fi
clone_missing() {
  local url="$1" dst="$2" required="$3"
  if [[ -e "$dst" || -L "$dst" ]]; then
    [[ -r "$dst/$required" ]] || { echo "Incomplete installation: $dst (left untouched)" >&2; return 1; }
    echo "Already installed: $dst"
  else run mkdir -p "$(dirname "$dst")"; run git clone --depth=1 "$url" "$dst"; fi
}
if [[ "$mode" == all || "$mode" == shell-only ]]; then
  clone_missing https://github.com/ohmyzsh/ohmyzsh.git "$HOME/.oh-my-zsh" oh-my-zsh.sh
  clone_missing https://github.com/romkatv/powerlevel10k.git "$HOME/.oh-my-zsh/custom/themes/powerlevel10k" powerlevel10k.zsh-theme
  run mkdir -p "$HOME/.nvm"
fi
if [[ "$mode" == all || "$mode" == links-only ]]; then
  link_file "$ROOT/.zshrc" "$HOME/.zshrc"
  link_file "$ROOT/.gitconfig" "$HOME/.gitconfig"
  link_file "$ROOT/kitty" "$HOME/.config/kitty"
  if [[ -f "$ROOT/.p10k.zsh" ]]; then link_file "$ROOT/.p10k.zsh" "$HOME/.p10k.zsh"; fi
  existing_hooks="$(git -C "$ROOT" config --local --get core.hooksPath || true)"
  if [[ -n "$existing_hooks" && "$existing_hooks" != "$ROOT/.githooks" ]]; then
    echo "Keeping existing hooksPath: $existing_hooks (integrate .githooks/pre-commit manually)"
  else run git -C "$ROOT" config --local core.hooksPath "$ROOT/.githooks"; fi
fi
[[ -z "$backup" ]] || echo "Backup: $backup"
echo 'Done. Open a new terminal to load shell changes.'
