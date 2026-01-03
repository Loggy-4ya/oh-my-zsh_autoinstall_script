#!/usr/bin/bash

set -e


ZSHRC="$HOME/.zshrc"

# Dynamically find grep binary, avoiding aliases
# 'type -P' forces path search in bash; 'whence -p' does the same in zsh
if type -P grep &>/dev/null; then
  GREP=$(type -P grep)
elif command -v whence &>/dev/null; then
  GREP=$(whence -p grep)
else
  GREP=$(which grep)
fi

if type -P sed &>/dev/null; then
  SED=$(type -P sed)
elif command -v whence &>/dev/null; then
  SED=$(whence -p sed)
else
  SED=$(which sed)
fi

if type -P git &>/dev/null; then
  GIT=$(type -P git)
elif command -v whence &>/dev/null; then
  GIT=$(whence -p git)
else
  GIT=$(which git)
fi


if [ -z "$GREP" ]; then
  echo "Error: grep not found in PATH"
  exit 1
fi

if [ -z "$SED" ]; then
  echo "Error: sed not found in PATH"
  exit 1
fi


# ----------- Helper functions -----------
command_exists() {
  command -v "$1" &> /dev/null
}

add_plugin() {
  local PLUGIN="$1"

  # Check if plugin is already in the file (using stricter boundary check)
  if "$GREP" -qE "plugins=.*\b$PLUGIN\b" "$ZSHRC"; then
    echo -e "\U0001F501 Plugin '$PLUGIN' already present in .zshrc."
    return
  fi

  # Check if plugins list exists (searching for 'plugins=(' literal anywhere)
  if "$GREP" -Fq "plugins=(" "$ZSHRC"; then
    # Insert plugin using robust regex that finds 'plugins=(...)' block anywhere
    # This avoids start-of-line anchor issues
    $SED -i "/^plugins=(/ s/)/ $PLUGIN)/" "$ZSHRC"
    echo -e "\u2705 Added plugin '$PLUGIN' to existing plugins line in .zshrc."
  else
    {
      echo ""
      echo "Connects plugins to .zshrc file"
      echo "plugins=($PLUGIN)"
    } >> "$ZSHRC"
    echo -e "\u2705 Created plugins line with '$PLUGIN' at the end of .zshrc."
  fi
}

install_plugin() {
  local NAME="$1"
  local REPO="$2"
  local PATH="$ZSH_CUSTOM/plugins/$NAME"

  echo "[INFO] Installing plugin $NAME"

  if [[ -n "$REPO" ]]; then
    if [ -d "$PATH" ]; then
      echo "[INFO] Plugin '$NAME' already exists at $PATH, skipping clone..."
    else
      $GIT clone "$REPO" "$PATH"
    fi
  else
    echo "[INFO] No repo provided for plugin '$NAME', skipping clone."
  fi

  add_plugin "$NAME"
}

# ----------- Tool detection and setup -----------
detect_plugins() {
  echo "\U0001F50D Detecting available tools and assigning plugins..."

  command_exists dnf && install_plugin "dnf"
  command_exists pacman && install_plugin "archlinux"
  command_exists swift && install_plugin "swiftpm"
  if [[ "$OSTYPE" == "darwin"* ]]; then install_plugin "macos" && install_plugin "macports" && install_plugin "marked2" && install_plugin "mysql-macports"; fi
  command_exists zypper && install_plugin "suse"
  command_exists snap && install_plugin "snap"
  command_exists brew && install_plugin "brew"

  command_exists python3 && install_plugin "python" && install_plugin "pip" && install_plugin "pylint" && install_plugin "pyenv" && install_plugin "pipenv" && install_plugin "autopep8" && install_plugin "virtualenv"
  command_exists node && install_plugin "node" && install_plugin "npm" && install_plugin "nvm"
  command_exists deno && install_plugin "deno"
  command_exists bun && install_plugin "bun"
  (command_exists node || command_exists deno || command_exists bun) && install_plugin "react-native"
  command_exists rustc && install_plugin "rust"
  command_exists go && install_plugin "golang"
  command_exists dotnet && install_plugin "dotnet"

  command_exists docker && install_plugin "docker" && install_plugin "docker-compose"
  command_exists git && install_plugin "gh" && install_plugin "git" && install_plugin "gitfast" && install_plugin "gitignore"
  command_exists kubectl && install_plugin "kubectl" &&   install_plugin "svcat"
  command_exists redis-cli && install_plugin "redis-cli"
  command_exists mongocli && install_plugin "mongocli"

  command_exists code && install_plugin "vscode"
  command_exists tmux && install_plugin "tmux" && install_plugin "tmux-cssh"
  command_exists systemctl && install_plugin "systemd"

  install_plugin "command-not-found"
  install_plugin "alias-finder"
  install_plugin "history"
  install_plugin "jump"
  install_plugin "dotenv"
  install_plugin "pj"
  install_plugin "ssh"

  echo "Do you want to install ssh-agent plugin? It autoenables ssh-agent on login and improves SSH experience and security(y/n)"
  read -r install_ssh_agent
  if [[ "$install_ssh_agent" == "y" || "$install_ssh_agent" == "Y" ]]; then
  install_plugin "ssh-agent"
  fi
  install_plugin "sudo"
  install_plugin "supervisor"
  install_plugin "universalarchive"
  
  # Optional vi mode plugin cause of its usage differences
  echo "Do you want to install VI mode plugin? It changes your shell to vi mode(y/n)"
  read -r install_vi
  if [[ "$install_vi" == "y" || "$install_vi" == "Y" ]]; then
  install_plugin "vi-mode"
  fi
  # This avoids start-of-line anchor issues
  
  install_plugin "wakeonlan"
  install_plugin "wd"
  install_plugin "web-search"

  # Smart shell plugins
  install_plugin "zsh-autosuggestions" "https://github.com/zsh-users/zsh-autosuggestions.git"
  install_plugin "zsh-syntax-highlighting" "https://github.com/zsh-users/zsh-syntax-highlighting.git"
  install_plugin "zsh-autocomplete" "https://github.com/marlonrichert/zsh-autocomplete.git"
}

# ----------- Main logic -----------
main() {
  echo "\U0001F527 Starting plugin setup..."

  [[ ! -f "$HOME/.zshrc.bak" ]] && cp "$HOME/.zshrc" "$HOME/.zshrc.bak"

  detect_plugins

  echo "\U0001F389 Plugin setup completed!"
  echo "\u2139\uFE0F  Restart your shell or run: source ~/.zshrc"
}

main
