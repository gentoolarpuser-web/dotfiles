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

step "1/8 Updating Arch & installing core Hyprland + CLI packages..."
sudo pacman -Syu --needed --noconfirm \
  base-devel git github-cli stow \
  hyprland waybar awww rofi-wayland swaync hyprlock hypridle hyprpicker hyprpolkitagent \
  xdg-desktop-portal-hyprland grim slurp wl-clipboard playerctl \
  pipewire pipewire-alsa pipewire-pulse wireplumber sof-firmware alsa-ucm-conf alsa-utils pavucontrol \
  sddm qt6-svg qt6-virtualkeyboard qt6-multimedia-ffmpeg \
  kitty zsh zsh-autosuggestions zsh-syntax-highlighting starship \
  eza bat zoxide fzf fastfetch pfetch-rs btop cava cmatrix asciiquarium sl figlet lolcat \
  python-requests otf-geist-mono-nerd ttf-jetbrains-mono-nerd ttf-nerd-fonts-symbols \
  nwg-look papirus-icon-theme
ok "Core packages installed."

step "2/8 Installing paru AUR helper (if missing)..."
if ! command -v paru >/dev/null 2>&1; then
  rm -rf /tmp/paru
  git clone https://archlinux.org /tmp/paru
  (cd /tmp/paru && makepkg -si --noconfirm)
  rm -rf /tmp/paru
fi
ok "paru ready."

step "3/8 Installing Qt6 SDDM theme from AUR..."
paru -S --needed --noconfirm sddm-astronaut-theme
ok "sddm-astronaut-theme installed."

step "4/8 Backing up any existing user configs..."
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
ok "Existing configs backed up to $BACKUP_DIR."

step "5/8 Symlinking dotfiles via GNU Stow..."
mkdir -p "$HOME/.config" "$HOME/.local/bin" "$HOME/Pictures/Wallpapers" "$HOME/.cache/awww"
stow -v -R -d "$DOTFILES_DIR" -t "$HOME" rice
chmod +x "$HOME/.local/bin/"* 2>/dev/null || true
if [[ $(ls -1 "$HOME/Pictures/Wallpapers" 2>/dev/null | wc -l) -lt 10 ]]; then
  rm -rf /tmp/walls && git clone --depth 1 "https://github.com" /tmp/walls && find /tmp/walls -maxdepth 1 -type f \( -iname "*.png" -o -iname "*.jpg" -o -iname "*.jpeg" \) | sort | head -n 100 | xargs -I {} cp -n "{}" "$HOME/Pictures/Wallpapers/" && rm -rf /tmp/walls
fi
ok "Dotfiles symlinked."

step "6/8 Configuring SDDM login screen & wallpaper..."
sudo mkdir -p /etc/sddm.conf.d
cat << 'SDDM_EOF' | sudo tee /etc/sddm.conf.d/theme.conf >/dev/null
[Theme]
Current=sddm-astronaut-theme
CursorTheme=Adwaita

[General]
InputMethod=qtvirtualkeyboard
Numlock=on
SDDM_EOF

if [[ -f "$HOME/Pictures/Wallpapers/wall.png" ]]; then
  sudo cp "$HOME/Pictures/Wallpapers/wall.png" /usr/share/sddm/themes/sddm-astronaut-theme/Backgrounds/wall.png
  sudo sed -i 's|^Background=.*|Background="Backgrounds/wall.png"|g' /usr/share/sddm/themes/sddm-astronaut-theme/Themes/astronaut.conf
fi
sudo systemctl enable sddm.service
ok "SDDM themed and enabled."

step "7/8 Enabling PipeWire audio & user permissions..."
systemctl --user enable --now pipewire.service pipewire-pulse.service wireplumber.service 2>/dev/null || true
sudo usermod -aG input "$USER" 2>/dev/null || true
ok "PipeWire active and input group configured."

step "8/8 Setting Zsh as default shell & refreshing font cache..."
if [[ "$SHELL" != "/usr/bin/zsh" ]]; then
  sudo chsh -s /usr/bin/zsh "$USER"
fi
fc-cache -f >/dev/null 2>&1 || true
ok "Zsh and Nerd Fonts ready."

echo -e "\n${GREEN}=====================================================${RESET}"
echo -e "  ${MAUVE}Arch + Hyprland + SDDM Catppuccin Rice Installed!${RESET}"
echo -e "  • Reboot to see your themed ${BLUE}SDDM${RESET} login screen"
echo -e "  • ${YELLOW}SUPER + Q${RESET}: Terminal   ${YELLOW}SUPER + R${RESET}: Apps"
echo -e "  • ${YELLOW}SUPER + D${RESET}: dmenu      ${YELLOW}SUPER + C${RESET}: Close"
echo -e "${GREEN}=====================================================${RESET}"
