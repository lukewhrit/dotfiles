#!/usr/bin/env bash
# Symlink dotfiles into $HOME. Existing files are moved to ~/.dotfiles-backup/<timestamp>/.
set -euo pipefail

DOTFILES="$(cd "$(dirname "$0")" && pwd)"
BACKUP="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

files=(
  .zshrc .zshenv .zprofile .bashrc
  .config/aliasrc
  .config/starship.toml
  .config/alacritty
)

# Linux-only configs
if [[ "$(uname)" == "Linux" ]]; then
  files+=(.config/hypr .config/waybar)
fi

if [[ "$(uname)" == "Darwin" ]] && command -v brew >/dev/null; then
  brew bundle --file="$DOTFILES/Brewfile"
fi

for f in "${files[@]}"; do
  src="$DOTFILES/$f" dst="$HOME/$f"
  if [[ -L "$dst" && "$(readlink "$dst")" == "$src" ]]; then
    continue
  fi
  if [[ -e "$dst" || -L "$dst" ]]; then
    mkdir -p "$BACKUP/$(dirname "$f")"
    mv "$dst" "$BACKUP/$f"
    echo "backed up $dst"
  fi
  mkdir -p "$(dirname "$dst")"
  ln -s "$src" "$dst"
  echo "linked $f"
done

mkdir -p "$HOME/.cache/zsh"
