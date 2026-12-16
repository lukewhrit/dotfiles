#!/usr/bin/env bash
# Symlink dotfiles into $HOME. Existing files are moved to ~/.dotfiles-backup/<timestamp>/.
set -euo pipefail

DOTFILES="$(cd "$(dirname "$0")" && pwd)"
BACKUP="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

files=(
  .zshrc .zshenv .zprofile .bashrc .gitconfig
  .config/aliasrc
  .config/git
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

# iTerm2: load the dotfiles profile and make it the default
if [[ "$(uname)" == "Darwin" ]]; then
  dyn="$HOME/Library/Application Support/iTerm2/DynamicProfiles"
  mkdir -p "$dyn"
  ln -sf "$DOTFILES/iterm2/profiles.json" "$dyn/dotfiles.json"
  guid="$(sed -n 's/.*"Guid": "\(.*\)".*/\1/p' "$DOTFILES/iterm2/profiles.json")"
  defaults write com.googlecode.iterm2 "Default Bookmark Guid" -string "$guid"
fi

# Language toolchains (safe to re-run)
if [[ "${SKIP_TOOLCHAINS:-}" != 1 ]]; then
  if command -v asdf >/dev/null; then
    asdf plugin add nodejs 2>/dev/null || true
    node_lts="$(asdf latest nodejs 24)"
    asdf install nodejs "$node_lts" && asdf set -u nodejs "$node_lts"
  fi
  command -v rustup >/dev/null || PATH="/opt/homebrew/opt/rustup/bin:$PATH"
  command -v rustup >/dev/null && rustup default stable
  command -v uv >/dev/null && uv python install --default
fi
