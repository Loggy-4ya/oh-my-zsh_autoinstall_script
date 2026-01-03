# Oh My Zsh Install and Config

![License](https://img.shields.io/badge/license-MIT-blue?style=for-the-badge)
![Shell Script](https://img.shields.io/badge/shell_script-%23121011.svg?style=for-the-badge&logo=gnu-bash&logoColor=white)
![Linux](https://img.shields.io/badge/Linux-FCC624?style=for-the-badge&logo=linux&logoColor=black)
![macOS](https://img.shields.io/badge/mac%20os-000000?style=for-the-badge&logo=macos&logoColor=F0F0F0)


This repository provides automated scripts to install and configure Oh My Zsh, making the setup process faster and more comfortable. It detects your operating system, installs necessary dependencies, and sets up popular plugins based on available tools.

## Features

- **Automated OS Detection**: Supports Linux distributions (Ubuntu, Debian, Fedora, Arch, OpenSUSE, etc.) and macOS.
- **Dependency Installation**: Installs Zsh, curl, git, and fonts automatically.
- **Plugin Setup**: Detects installed tools (e.g., Python, Node.js, Docker) and installs corresponding Oh My Zsh plugins.
- **Backup and Safety**: Backs up your `.zshrc` before making changes.
- **User-Friendly**: Prompts for optional plugins like vi-mode.

## Prerequisites

- A Unix-like system (Linux or macOS).
- Internet connection for downloading dependencies and plugins.
- Basic permissions (may require sudo for package installation).

## Scripts Overview

- **`setup.sh`**: The main entry point. Orchestrates the installation of Zsh, Oh My Zsh, themes, and plugins.
- **`install.sh`**: Background script that installs Zsh, curl, git, and fonts using the system package manager.
Check the script [repository](https://github.com/Loggy-4ya/auto-install-script-generator) for more information.
- **`add-plugins.sh`**: Detects installed tools and adds relevant plugins to your configuration.

## Supported Plugins

See [PLUGINS.md](oh-my-zsh_Plugins.md) for a detailed list of plugins handled by the scripts.

## Usage

##### IMPORTANT: Script is sudo sensitive, so if you're installing it for your regular user do not use sudo.

1. **Clone the Repository and cd into it**:

2. **Run the Setup Script**:
   ```bash
   chmod +x setup.sh
   ./setup.sh
   ```
   This automated script handles everything: installing Zsh, Oh My Zsh, Powerlevel10k theme, and detecting/installing plugins.

3. **Restart Your Shell**:
   ```bash
   source ~/.zshrc
   ```

4. ***Optional***: Install additional plugins:
   ```bash
   ./add-plugins.sh
   ```

## Troubleshooting

- If package installation fails, ensure you have sudo access or run as root.
- For macOS, Homebrew is installed if not present.
- Check the script output for errors and consult the [Oh My Zsh wiki](https://github.com/ohmyzsh/ohmyzsh/wiki) for plugin-specific issues.

## Contributing

Feel free to submit issues or pull requests to improve the scripts.

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.