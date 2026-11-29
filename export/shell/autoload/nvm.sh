source ~/.nvm/nvm.sh

if ! command -v "boxes" >/dev/null 2>&1 || [[ "$TERM_PROGRAM" = "vscode" ]]; then
  echo "\nDefault Node Version:"
  echo -e "\e[32m$(nvm version)\e[0m"
else
  echo -e "Default Node Version:\n\e[32m$(nvm version)\e[0m" | boxes -d ansi-double
fi
echo ""

# nvm auto detect
autoload -U add-zsh-hook
load-nvmrc() {
[[ -a .nvmrc ]] || return

local node_version="$(nvm version)"
local nvmrc_path="$(nvm_find_nvmrc)"

if [ -n "$nvmrc_path" ]; then
local nvmrc_node_version=$(nvm version "$(cat "${nvmrc_path}")")

if [ "$nvmrc_node_version" = "N/A" ]; then
nvm install
elif [ "$nvmrc_node_version" != "$node_version" ]; then
nvm use
fi
elif [ "$node_version" != "$(nvm version default)" ]; then
echo "Reverting to nvm default version"
nvm use default
fi
}
add-zsh-hook chpwd load-nvmrc
load-nvmrc