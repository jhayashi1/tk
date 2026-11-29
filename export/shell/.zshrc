autoload bashcompinit && bashcompinit
autoload -Uz compinit && compinit

source ~/.aliases

for file in ~/autoload/*; do
  source "$file"
done

# Lazy-load thefuck — initialize on first use
fuck() {
  unfunction fuck
  eval "$(thefuck --alias)"
  fuck "$@"
}
export DOCKER_HOST=unix://$HOME/.docker/run/docker.sock
export COPILOT_CUSTOM_INSTRUCTIONS_DIRS="~/.copilot/copilot-instructions.md"

function cd {
  builtin cd "$@"

  # Update iTerm2's tab title
  if [[ $TERM_PROGRAM == "iTerm.app" ]]; then
    echo -ne "\033]0;$(pwd | awk -F '/' '{print $NF}' | sed "s/$(whoami)/~/")\007"
  fi
}
export PATH="$HOME/.local/bin:$PATH"
export PATH="$HOME/.bun/bin:$PATH"
export HOMEBREW_ASSUME_YES=1

# tmux: attach to named session or create it
t() {
  tmux new-session -A -s "${1:-main}"
}




if command -v rbenv >/dev/null 2>&1; then
  eval "$(rbenv init - zsh)"
fi

# pnpm
export PNPM_HOME="$HOME/Library/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME/bin:"*) ;;
  *) export PATH="$PNPM_HOME/bin:$PATH" ;;
esac
# pnpm end
export PATH="$HOME/.krew/bin:$PATH"
