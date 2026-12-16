# System variables
export \
  LANG="en_US.UTF-8" \
  GPG_TTY="$(tty)"

# Path (typeset -U drops duplicates)
typeset -gU path PATH

path=(
  "${ASDF_DATA_DIR:-$HOME/.asdf}/shims"
  "$HOME/bin"
  "$HOME/.local/bin"
  $path
  /usr/local/bin
  "$HOME/.deno/bin"
  "$HOME/.cargo/bin"
  /opt/homebrew/opt/rustup/bin
  "$HOME/Projects/go/bin"
  "/Applications/Visual Studio Code.app/Contents/Resources/app/bin"
)

[ -f "$HOME/.ghcup/env" ] && source "$HOME/.ghcup/env" # ghcup-env
[ -f "$HOME/.cargo/env" ] && source "$HOME/.cargo/env"

# Language Setup
export \
  GOPATH="$HOME/Projects/go" \
  CGO_CFLAGS="-g -O2"

# Set Programs
export \
  EDITOR="code --wait" \
  PAGER="less"

# Program Configuration
export \
  PF_INFO="ascii title os host kernel uptime wm pkgs memory"
