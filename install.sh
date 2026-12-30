#!/usr/bin/env bash
set -euo pipefail

MAUVE="\033[38;2;203;166;247m\033[1m"
BLUE="\033[38;2;137;180;250m\033[1m"
GREEN="\033[38;2;166;227;161m\033[1m"
YELLOW="\033[38;2;249;226;175m\033[1m"
RESET="\033[0m"

step() { echo -e "\n${MAUVE}❯${RESET} ${BLUE}$1${RESET}"; }
ok()   { echo -e "  ${GREEN}✓${RESET} $1"; }

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [[ $EUID -eq 0 ]]; then
  echo "Do not run install.sh as root — run as your normal user (sudo will be prompted when needed)."
  exit 1
fi

step "1/6 Updating Arch keyring & installing Hyprland rice packages..."
sudo pacman -Syu --needed --noconfirm \
  hyprland waybar awww rofi-wayland swaync hyprlock hypridle hyprpicker hyprpolkitagent \
  xdg-desktop-portal-hyprland grim slurp wl-clipboard playerctl \
  pipewire pipewire-alsa pipewire-pulse wireplumber sof-firmware alsa-ucm-conf alsa-utils pavucontrol \
  kitty zsh zsh-autosuggestions zsh-syntax-highlighting starship \
  eza bat zoxide fzf fastfetch pfetch-rs btop cava cmatrix asciiquarium sl figlet lolcat \
  python-requests ttf-jetbrains-mono-nerd ttf-nerd-fonts-symbols \
  nwg-look papirus-icon-theme stow git github-cli
ok "All packages installed."

step "2/6 Backing up any existing configs to ~/.config-backup..."
BACKUP_DIR="$HOME/.config-backup-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$BACKUP_DIR"
for item in hypr waybar rofi swaync kitty cava btop fastfetch pipewire starship.toml; do
  if [[ -e "$HOME/.config/$item" && ! -L "$HOME/.config/$item" ]]; then
    mv "$HOME/.config/$item" "$BACKUP_DIR/"
  fi
done
if [[ -f "$HOME/.zshrc" && ! -L "$HOME/.zshrc" ]]; then
  mv "$HOME/.zshrc" "$BACKUP_DIR/"
fi
ok "Existing configs safely moved to $BACKUP_DIR."

step "3/6 Symlinking dotfiles via GNU Stow..."
mkdir -p "$HOME/.config" "$HOME/.local/bin" "$HOME/Pictures/Wallpapers" "$HOME/.cache/awww"
stow -v -R -d "$DOTFILES_DIR" -t "$HOME" rice
chmod +x "$HOME/.local/bin/"* 2>/dev/null || true
ok "Symlinks created cleanly."

step "4/6 Enabling PipeWire audio & user permissions..."
systemctl --user enable --now pipewire.service pipewire-pulse.service wireplumber.service 2>/dev/null || true
sudo usermod -aG input "$USER" 2>/dev/null || true
ok "PipeWire active and input group configured."

step "5/6 Setting Zsh as default shell & refreshing font cache..."
if [[ "$SHELL" != "/usr/bin/zsh" ]]; then
  sudo chsh -s /usr/bin/zsh "$USER"
fi
fc-cache -f >/dev/null 2>&1 || true
ok "Zsh and Nerd Fonts ready."

step "6/6 Installation Complete!"
echo -e "${GREEN}=====================================================${RESET}"
echo -e "  ${MAUVE}Arch + Hyprland Catppuccin Rice Installed!${RESET}"
echo -e "  • Log out and start ${BLUE}Hyprland${RESET}"
echo -e "  • ${YELLOW}SUPER + Q${RESET}: Terminal   ${YELLOW}SUPER + R${RESET}: Apps"
echo -e "  • ${YELLOW}SUPER + C${RESET}: Close      ${YELLOW}SUPER + V${RESET}: Float"
echo -e "  • Run ${BLUE}lyrics${RESET}, ${BLUE}matrix${RESET}, ${BLUE}cava${RESET}, ${BLUE}btop${RESET}, or ${BLUE}flex${RESET}"
echo -e "${GREEN}=====================================================${RESET}"
