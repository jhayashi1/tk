# Workstation export

Portable copy of terminal, shell, editor and AI harness configuration.
Organisation-specific values were removed. Secrets were replaced with placeholders.

| Folder | Contents | Restore to |
|---|---|---|
| shell/ | `.zshrc`, `.zprofile`, `.aliases`, `.bash_profile`, `autoload/`, `starship.toml`, thefuck, micro | `~/`, `~/autoload/`, `~/.config/` |
| tmux/ | `.tmux.conf` (install TPM first) | `~/` |
| git/ | `.gitconfig` template (set name and email) | `~/` |
| terminal/ | iTerm2, Ghostty and Rectangle preferences | `~/Library/Preferences/` (convert iTerm2 with `plutil`) |
| editors/ | VS Code and Insiders settings, keybindings, snippets, extension lists | `~/Library/Application Support/Code*/User/` |
| packages/ | Brewfile and lists of npm, cargo, go, pyenv, rbenv, nvm, sdkman installs | `brew bundle --file=packages/Brewfile` |
| ai/opencode | `opencode.json`, `cli.json`, agents, commands, plugins config | `~/.config/opencode/`. `agents/` holds the orchestrate and general agents; `~/.config/opencode/agents` can be a symlink to it |
| ai/claude | settings, instructions, commands, skills | `~/.claude/` |
| ai/copilot | settings, MCP config, hooks, instructions | `~/.copilot/` |
| ai/codex | `config.toml`, `AGENTS.md` | `~/.codex/` |
| ai/skills | Generic skills shared by all harnesses | `~/.agents/skills/` |
| ai/litellm.yaml | Local Copilot proxy config | `~/.litellm.yaml` |

## Placeholders to fill in
- `git/.gitconfig`: `name`, `email`
- `ai/claude/settings.json` and `ai/litellm.yaml`: `<local-proxy-key>`

## Not included (do this by hand)
- SSH and GPG keys, `gh auth login`, tokens and `.env*` files
- Raycast: use Export Settings in the app
- Harness login state and session history
