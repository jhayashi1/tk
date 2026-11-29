#!/bin/bash
# Sets up a new Apple Silicon MacBook from the configs in export/.
# Safe to re-run. Replaced files are copied to ~/.dotfiles-backup/<timestamp>/ first.
# Must stay compatible with the bash 3.2 that ships with macOS.
set -euo pipefail

EXPORT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/export"
BACKUP_DIR="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

ZSH_SCRIPTS="aws fzf npm nvm pnpm pyenv sdkman ssh starship zsh"
NODE_VERSION=24
NPM_GLOBALS="chrome-devtools-mcp typescript typescript-language-server"
BUN_GLOBALS="@tobilu/qmd@2.5.2 ocx@2.0.7 skills@1.7.0"
PYTHON_VERSIONS="3.10.13 3.11.7 3.12.10"
PYTHON_DEFAULT=3.12.10
JAVA_VERSIONS="8.0.502-zulu 11.0.26-amzn 17.0.19-amzn"
JAVA_DEFAULT=17.0.19-amzn
MAVEN_VERSION=3.9.16
GRADLE_VERSION=8.12.1
GROOVY_VERSION=4.0.25

WARNINGS=""

step() { printf '\n==> %s\n' "$1"; }

warn() {
  printf 'WARNING: %s\n' "$1" >&2
  WARNINGS="${WARNINGS}  - $1"$'\n'
}

install_file() {
  local source_file="$1" target="$2"
  mkdir -p "$(dirname "$target")"
  if [[ -e "$target" ]] && ! cmp -s "$source_file" "$target"; then
    local backup="$BACKUP_DIR/${target#"$HOME"/}"
    mkdir -p "$(dirname "$backup")"
    cp "$target" "$backup"
  fi
  cp "$source_file" "$target"
}

install_cask_app() {
  local cask="$1" app="$2"
  if [[ ! -d "/Applications/$app" ]]; then
    brew install --cask "$cask" || warn "Could not install $app"
  fi
}

if [[ "$(uname -s)" != "Darwin" || "$(uname -m)" != "arm64" ]]; then
  echo "This script is for Apple Silicon Macs (the configs assume /opt/homebrew)." >&2
  exit 1
fi

if [[ ! -f "$EXPORT_DIR/shell/.zshrc" ]]; then
  echo "Missing $EXPORT_DIR/shell/.zshrc. Run this script from a full clone of the repo:" >&2
  echo "  git clone https://github.com/jhayashi1/tk.git && ./tk/setup-mac.sh" >&2
  exit 1
fi

step "Homebrew"
if [[ ! -x /opt/homebrew/bin/brew ]] && ! command -v brew >/dev/null 2>&1; then
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
if [[ -x /opt/homebrew/bin/brew ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
fi

step "Command line tools"
brew install gh fzf eza boxes starship awscli zsh-autosuggestions zsh-syntax-highlighting
brew install --cask font-meslo-lg-nerd-font || warn "Could not install the Meslo Nerd Font"

step "Zsh config"
for file in .zshrc .zprofile .aliases; do
  install_file "$EXPORT_DIR/shell/$file" "$HOME/$file"
done
for name in $ZSH_SCRIPTS; do
  if [[ "$name" == "nvm" ]]; then
    # The exported script expects a curl-installed nvm; point it at the Homebrew one.
    brew_nvm_script="$(mktemp)"
    sed 's|^source ~/.nvm/nvm.sh$|export NVM_DIR="$HOME/.nvm"; source /opt/homebrew/opt/nvm/nvm.sh|' \
      "$EXPORT_DIR/shell/autoload/nvm.sh" >"$brew_nvm_script"
    install_file "$brew_nvm_script" "$HOME/autoload/nvm.sh"
    rm "$brew_nvm_script"
  else
    install_file "$EXPORT_DIR/shell/autoload/$name.sh" "$HOME/autoload/$name.sh"
  fi
done

if [[ ! -d /opt/fzf-tab ]]; then
  echo "Cloning fzf-tab into /opt (needs sudo)"
  sudo git clone --depth 1 https://github.com/Aloxaf/fzf-tab /opt/fzf-tab
fi

step "Starship prompt"
install_file "$EXPORT_DIR/shell/starship.toml" "$HOME/.config/starship.toml"

step "Git config"
git_name="$(git config --global user.name || true)"
git_email="$(git config --global user.email || true)"
if [[ -z "$git_name" || "$git_name" == "<your name>" ]]; then
  read -r -p "Git user name: " git_name
fi
if [[ -z "$git_email" || "$git_email" == "<your email>" ]]; then
  read -r -p "Git email: " git_email
fi
install_file "$EXPORT_DIR/git/.gitconfig" "$HOME/.gitconfig"
git config --file "$HOME/.gitconfig" user.name "$git_name"
git config --file "$HOME/.gitconfig" user.email "$git_email"

step "Node (nvm, pnpm, bun)"
brew install nvm pnpm oven-sh/bun/bun
mkdir -p "$HOME/.nvm"
export NVM_DIR="$HOME/.nvm"
# nvm is not safe under 'set -eu'
set +eu
source /opt/homebrew/opt/nvm/nvm.sh
if nvm install "$NODE_VERSION"; then
  nvm alias default "$NODE_VERSION"
  npm install -g $NPM_GLOBALS || warn "Some global npm packages failed to install"
else
  warn "Could not install Node $NODE_VERSION"
fi
set -eu
for package in $BUN_GLOBALS; do
  bun add -g "$package" || warn "Could not install bun package $package"
done

step "Python (pyenv)"
brew install pyenv openssl@3 readline sqlite xz zlib
for version in $PYTHON_VERSIONS; do
  pyenv install --skip-existing "$version" || warn "Could not build Python $version"
done
pyenv global "$PYTHON_DEFAULT" || warn "Could not set Python $PYTHON_DEFAULT as the default"

step "Java (SDKMAN)"
# The SDKMAN installer needs a newer bash than macOS ships.
brew install bash
if [[ ! -s "$HOME/.sdkman/bin/sdkman-init.sh" ]]; then
  curl -fsSL "https://get.sdkman.io?rcupdate=false" | /opt/homebrew/bin/bash
fi
# Runs in the newer bash; sdk is a shell function and is not safe under 'set -eu'.
/opt/homebrew/bin/bash -s <<EOF || warn "Some SDKMAN installs failed; check 'sdk list java'"
source "\$HOME/.sdkman/bin/sdkman-init.sh"
failed=0
install_candidate() {
  [[ -d "\$HOME/.sdkman/candidates/\$1/\$2" ]] && return
  echo n | sdk install "\$1" "\$2" || true
  if [[ ! -d "\$HOME/.sdkman/candidates/\$1/\$2" ]]; then
    echo "Could not install \$1 \$2" >&2
    failed=1
  fi
}
for version in $JAVA_VERSIONS; do
  install_candidate java "\$version"
done
install_candidate maven $MAVEN_VERSION
install_candidate gradle $GRADLE_VERSION
install_candidate groovy $GROOVY_VERSION
sdk default java $JAVA_DEFAULT || failed=1
exit \$failed
EOF

step "iTerm2"
install_cask_app iterm2 iTerm.app
if pgrep -x iTerm2 >/dev/null 2>&1; then
  warn "iTerm2 is running, so its preferences were not imported. Quit it and re-run from Terminal.app"
else
  iterm_plist="$(mktemp)"
  sed "s|\$HOME|$HOME|g" "$EXPORT_DIR/terminal/com.googlecode.iterm2.plist" >"$iterm_plist"
  if defaults read com.googlecode.iterm2 >/dev/null 2>&1; then
    mkdir -p "$BACKUP_DIR"
    defaults export com.googlecode.iterm2 "$BACKUP_DIR/com.googlecode.iterm2.plist"
  fi
  defaults import com.googlecode.iterm2 "$iterm_plist"
  rm "$iterm_plist"
  # The imported profiles start in this directory
  mkdir -p "$HOME/bench"
fi

step "VS Code"
install_cask_app visual-studio-code "Visual Studio Code.app"
vscode_user_dir="$HOME/Library/Application Support/Code/User"
for file in settings.json keybindings.json; do
  install_file "$EXPORT_DIR/editors/vscode/$file" "$vscode_user_dir/$file"
done
code_cli="$(command -v code || echo "/Applications/Visual Studio Code.app/Contents/Resources/app/bin/code")"
if [[ -x "$code_cli" ]]; then
  while read -r extension; do
    [[ -z "$extension" ]] && continue
    "$code_cli" --install-extension "$extension" </dev/null || warn "Could not install VS Code extension $extension"
  done <"$EXPORT_DIR/editors/vscode/extensions.txt"
else
  warn "VS Code command line tool not found; extensions were not installed"
fi

step "Done"
if [[ -d "$BACKUP_DIR" ]]; then
  echo "Replaced files were backed up to $BACKUP_DIR"
fi
if [[ -n "$WARNINGS" ]]; then
  printf '\nThings that need attention:\n%s' "$WARNINGS"
fi
cat <<'EOF'

Next steps:
  1. gh auth login
  2. ssh-keygen -t ed25519   (if you have no ~/.ssh/id_ed25519), then ssh-add --apple-use-keychain ~/.ssh/id_ed25519
  3. Open a new terminal
EOF
