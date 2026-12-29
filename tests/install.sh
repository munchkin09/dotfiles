#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
# Copy into a path with spaces; never touch the user's real HOME or git config.
repo="$tmp/repo with spaces"
mkdir -p "$repo" "$tmp/home/.config/kitty"
cp -R "$root/." "$repo/"
rm -rf "$repo/.git"
git -C "$repo" init -q
export HOME="$tmp/home"
printf 'original\n' > "$HOME/.zshrc"
ln -s "$tmp/missing" "$HOME/.gitconfig"
printf 'local theme\n' > "$HOME/.config/kitty/local.conf"
bash "$repo/install.sh" --links-only --dry-run > "$tmp/preview"
[[ ! -L "$HOME/.zshrc" && ! -d "$HOME/.dotfiles-backup" ]]
[[ -z "$(git -C "$repo" config --local --get core.hooksPath || true)" ]]
bash "$repo/install.sh" --links-only
[[ "$HOME/.zshrc" -ef "$repo/.zshrc" ]]
[[ "$HOME/.gitconfig" -ef "$repo/.gitconfig" ]]
[[ "$HOME/.config/kitty" -ef "$repo/kitty" ]]
backup=("$HOME/.dotfiles-backup"/install.*)
[[ "$(cat "${backup[0]}/.zshrc")" == original ]]
[[ -L "${backup[0]}/.gitconfig" ]]
[[ -f "${backup[0]}/.config/kitty/local.conf" ]]
bash "$repo/install.sh" --links-only
backups=("$HOME/.dotfiles-backup"/install.*)
[[ ${#backups[@]} == 1 ]]
# An equivalent relative symlink must also be preserved.
rm "$HOME/.zshrc"
ln -s '../repo with spaces/.zshrc' "$HOME/.zshrc"
bash "$repo/install.sh" --links-only
[[ "$(readlink "$HOME/.zshrc")" == '../repo with spaces/.zshrc' ]]
if bash "$repo/install.sh" --unknown; then exit 1; fi
printf 'Installer tests passed\n'
