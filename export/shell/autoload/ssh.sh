# Add ssh key — reuse existing agent across shells
if command -v "boxes" >/dev/null 2>&1 && ! [[ "$TERM_PROGRAM" = "vscode" ]]; then
  _SSH_ENV="$HOME/.ssh/agent.env"

  _ssh_agent_start() {
    ssh-agent | sed 's/^echo/#echo/' > "$_SSH_ENV"
    chmod 600 "$_SSH_ENV"
    source "$_SSH_ENV" >/dev/null
    ssh-add --apple-load-keychain ~/.ssh/id_ed25519 2>&1 | boxes -d unicornthink
  }

  if [[ -f "$_SSH_ENV" ]]; then
    source "$_SSH_ENV" >/dev/null
    # Start a new agent if the existing one is dead
    ssh-add -l >/dev/null 2>&1 || _ssh_agent_start
  else
    _ssh_agent_start
  fi

  unfunction _ssh_agent_start
  unset _SSH_ENV
fi
