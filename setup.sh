#!/usr/bin/bash

set -euo pipefail

# Dynamically find binaries to handle aliases
safe_find_binary() {
  local bin_name=$1
  if type -P "$bin_name" &>/dev/null; then
    echo "$(type -P "$bin_name")"
  elif command -v whence &>/dev/null; then
    echo "$(whence -p "$bin_name")"
  else
    echo "$(which "$bin_name")"
  fi
}

./install.sh


GREP=$(safe_find_binary grep)
SED=$(safe_find_binary sed)
GIT=$(safe_find_binary git)
ZSH_BIN=$(safe_find_binary zsh)

[ -z "$GREP" ] && echo "Error: grep not found" && exit 1
[ -z "$SED" ] && echo "Error: sed not found" && exit 1
[ -z "$GIT" ] && echo "Error: git not found" && exit 1


# ----------- Set ZSH as Default Shell -----------
# ----------- Set ZSH as Default Shell -----------


ZSH_PATH="$ZSH_BIN"
if ! "$GREP" -q "$ZSH_PATH" /etc/shells 2>/dev/null; then
    echo "[INFO] Adding zsh to /etc/shells..."
    echo "$ZSH_PATH" | tee -a /etc/shells
fi

if [ "$SHELL" != "$ZSH_PATH" ]; then
    echo "[INFO] Changing shell to ZSH..."
    chsh -s "$ZSH_PATH"
fi

# ----------- Install Oh My Zsh Officially -----------
echo "[INFO] Installing Oh My Zsh via official script..."
RUNZSH=no sh -c "$(curl -fsSL https://install.ohmyz.sh)"

# ----------- Setup Custom Directories -----------
ZSH_CUSTOM="$HOME/.oh-my-zsh/custom"

cat >> "$HOME/.zshrc" << EOF

# Adding custom way to your themes and plugins 
export ZSH_CUSTOM="$HOME/.oh-my-zsh/custom"

EOF

mkdir -p "$ZSH_CUSTOM/aliases" "$ZSH_CUSTOM/theme" "$ZSH_CUSTOM/plugins" "$ZSH_CUSTOM/themes"

# ----------- Install Powerlevel10k theme -----------
echo "[INFO] Installing the Powerlevel10k theme..."
"$GIT" clone --depth=1 https://github.com/romkatv/powerlevel10k.git "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k"
"$SED" -i 's/^ZSH_THEME=.*/ZSH_THEME="powerlevel10k\/powerlevel10k"/' ~/.zshrc


echo
echo "[✅ DONE] ZSH, Oh My Zsh, Powerlevel10k, and Plugins installed..."
echo "Run source ~/.zshrc to apply changes."
echo "Restart your terminal or run: exec zsh"

