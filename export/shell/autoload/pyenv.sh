# Eagerly add pyenv bin + shims to PATH so all shims (uvx, etc.) are available immediately
export PYENV_ROOT="$HOME/.pyenv"
export PATH="$PYENV_ROOT/bin:$PYENV_ROOT/shims:$PATH"

# Lazy-load full pyenv init (completions, shell functions) on first direct use
_pyenv_init() {
  unfunction pyenv python python3 pip pip3 2>/dev/null
  eval "$(pyenv init -)"
}

for _cmd in pyenv python python3 pip pip3; do
  eval "function $_cmd { _pyenv_init && $_cmd \"\$@\"; }"
done
unset _cmd
