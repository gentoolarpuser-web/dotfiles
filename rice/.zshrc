HISTFILE=~/.zsh_history
HISTSIZE=10000
SAVEHIST=10000
setopt SHARE_HISTORY
autoload -Uz compinit && compinit

# Zsh plugins
source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# Prompt, smart cd & fuzzy finder
eval "$(starship init zsh)"
eval "$(zoxide init zsh)"
source <(fzf --zsh)

# Modern CLI replacements
alias ls="eza --icons --group-directories-first"
alias ll="eza -la --icons --group-directories-first"
alias tree="eza --tree --icons"
alias cat="bat --style=plain"
alias cd="z"

# Larp & showcase commands
alias fish="asciiquarium"
alias train="sl"
alias flex="fastfetch"

# Startup banner
figlet -f slant "arch-btw" | lolcat

# pfetch-rs minimal Catppuccin config
export PF_INFO="ascii title os kernel wm shell term memory palette"
export PF_ASCII="arch"
export PF_SEP="  "
export PF_COL1=5
export PF_COL2=7
export PF_COL3=4
export PF_ALIGN=10
alias matrix="cmatrix -b -C magenta"
export PATH="$HOME/.local/bin:$PATH"

save() {
  cp -r ~/.config/{hypr,waybar,rofi,swaync,kitty,cava,btop,fastfetch,pipewire,starship.toml} ~/dotfiles/rice/.config/
  cp ~/.zshrc ~/dotfiles/rice/
  cp -r ~/.local/bin ~/dotfiles/rice/.local/
  git -C ~/dotfiles add .
  git -C ~/dotfiles commit -m "${1:-chore: update rice}"
  git -C ~/dotfiles push
}

# Safe live font switcher
font() {
  case "$1" in
    iosevka)     F="Iosevka Nerd Font" ;;
    iosevkaterm) F="IosevkaTerm Nerd Font" ;;
    space)       F="SpaceMono Nerd Font" ;;
    fira)        F="FiraCode Nerd Font" ;;
    cascadia)    F="CaskaydiaCove Nerd Font" ;;
    hack)        F="Hack Nerd Font" ;;
    geist)       F="GeistMono Nerd Font" ;;
    *)           F="JetBrainsMono Nerd Font" ;;
  esac
  sed -i '/^font_family/d' ~/.config/kitty/kitty.conf
  echo "font_family      $F" >> ~/.config/kitty/kitty.conf
  kill -SIGUSR1 $(pidof kitty) 2>/dev/null || true
  echo "Switched to: $F (press SUPER+Q to open a new window with it)"
}

# Custom Shell Icons & Aliases
alias ls='eza --icons=always --color=always --group-directories-first'
alias ll='eza -la --icons=always --color=always --group-directories-first --git'
alias la='eza -a --icons=always --color=always --group-directories-first'
alias lt='eza --tree --level=2 --icons=always --color=always'
alias cat='bat --style=plain --paging=never'

