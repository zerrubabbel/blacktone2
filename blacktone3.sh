# blacktone3.sh
# ENVIRONMENT CHECKS

if [[ $EUID -eq 0 ]]; then
    echo "blacktonep2.sh cannot be run as root"
    exit 1
fi

if [[ "${XDG_CURRENT_DESKTOP:-}" != *GNOME* ]]; then
    echo "BlacktoneP2 must be run from a GNOME session."
    exit 1
fi

if [[ ! -f /etc/arch-release ]]; then
    echo "This script requires Arch Linux."
    exit 1
fi

if ! command -v systemctl >/dev/null; then
    echo "systemd is required."
    exit 1
fi

set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
#THREADS=${THREADS:-$(nproc)} # prepped for Code Red setup script

clear

# FILE CHECKS

echo "Checking for needed files... "

git_clone_check() {
    [[ -d "$SCRIPT_DIR/configs" ]] || {
        echo "Configs directory not found."
        echo "Was blacktone3.sh launched from the cloned repository?"
        exit 1
    }
}

git_clone_check

dependency_check() {
    local required_files=(
        "$SCRIPT_DIR/configs/.bashrc"
        "$SCRIPT_DIR/configs/.arch-notes"
        "$SCRIPT_DIR/configs/config.jsonc"
        "$SCRIPT_DIR/configs/logo.png"
        "$SCRIPT_DIR/configs/kitty.conf"
        "$SCRIPT_DIR/configs/environment"
        "$SCRIPT_DIR/configs/Bibata-Original-Classic.tar.xz"
        "$SCRIPT_DIR/configs/BeautyDream-GTK-20240521180535.tar.gz"
    )

    for file in "${required_files[@]}"; do
        if [[ ! -f "$file" ]]; then
            echo "Missing required file: $file"
            exit 1
        fi
    done

    local required_dirs=(
        "$SCRIPT_DIR/configs/Wallpeppers"
    )

    for dir in "${required_dirs[@]}"; do
        if [[ ! -d "$dir" ]]; then
            echo "Missing required directory: $dir"
            exit 1
        fi
    done

    echo "Needed files found... "
    echo "Needed directories found... "
    sleep 3
}

dependency_check

clear

# PREAMBLE

echo "This is Blacktone setup part 2."
echo " "
echo "This Blacktone script assumes some prerequisite conditions are met"
sleep 3
echo " "
echo "1. You have completed Blacktone setup part 1"
echo "2. YOu are using systemd"
echo "3. You are logged into Gnome"
echo "4. You are familiar with the curated software and configurations provided by Blacktone"
echo "    - See README.md for details"
echo "5. You are running this script as your user, not as root"
sleep 3

echo " "

readyup() {
  local readystate

  echo "Are the prerequisite conditions met, and do you wish to continue?"

  read -rp "to continue, type exactly 'yes', and press enter:  " readystate

  if [[ "$readystate" != 'yes' ]]; then
    echo "Exiting Blacktone setup part 2"
    exit 1
  fi
}

readyup

clear

# DESKTOP ENVIRONMENTS

echo "Installing Desktop Environments... "

sudo pacman -Syu
sudo pacman -S --needed --noconfirm \
  plasma \
  cinnamon \
  cosmic \
  sddm \
  dolphin

clear
sleep 2

echo "Enabling services... "
sleep 2

echo "Blacktone is about to enable the sddm display manager, do you wish to continue?"

sddm_enable() {
  local dm_choice

  read -rp "to enable sddm, type exactly 'yes', and press enter:  " dm_choice

  if [[ "$dm_choice" = 'yes' ]]; then
    sudo systemctl disable gdm.service
    sudo systemctl enable sddm.service
  fi
}

sddm_enable

clear

# GUI SOFTWARE

echo "Installing GUI software... "

sudo pacman -S --needed --noconfirm \
  gimp \
  steam \
  obsidian \
  gamescope \
  vlc

flatpak install --noninteractive flathub \
  com.brave.Browser \
  app.zen_browser.zen \
  dev.edfloreshz.CosmicTweaks \
  com.mattjakeman.ExtensionManager \
  net.davidotek.pupgui2

# FLATPAK INDEX
# Brave Browser
# Zen Browser
# Cosmic Tweaks
# Gnome Shell Extension Manager
# ProtonUp-QT

clear
sleep 2

jp_lang() {
    local lang_choice

    read -rp "Would you like Japanese input support? [Y/n] " lang_choice

    if [[ ! "$lang_choice" =~ ^[Nn] ]]; then
        sudo pacman -S --needed --noconfirm \
            fcitx5 \
            fcitx5-configtool \
            fcitx5-gtk \
            fcitx5-mozc \
            fcitx5-qt
    fi
}

jp_lang

clear
sleep 2
    
# SYSTEM CONFIGURATION

echo "Configuring Blacktone software... "

## .bashrc and arch-notes

cp "$SCRIPT_DIR/configs/.bashrc" "$HOME/.bashrc"
cp "$SCRIPT_DIR/configs/.arch-notes" "$HOME/.arch-notes"

## fastfetch

if [[ ! -d "$HOME/.config/fastfetch/" ]]; then
    mkdir -p "$HOME/.config/fastfetch/"
fi

cp "$SCRIPT_DIR/configs/config.jsonc" "$HOME/.config/fastfetch/config.jsonc"
cp "$SCRIPT_DIR/configs/logo.png" "$HOME/.config/fastfetch/logo.png"

## kitty

if [[ ! -d "$HOME/.config/kitty/" ]]; then
    mkdir -p "$HOME/.config/kitty/"
fi

cp "$SCRIPT_DIR/configs/kitty.conf" "$HOME/.config/kitty/kitty.conf"

## Wallpeppers and icons

if [[ ! -d "$HOME/Pictures/" ]]; then
    mkdir -p "$HOME/Pictures/"
fi

cp -r "$SCRIPT_DIR/configs/Wallpeppers" "$HOME/Pictures/Wallpeppers/"

if [[ ! -d "/usr/share/icons/" ]]; then
    sudo mkdir -p "/usr/share/icons/"
fi

sudo tar -xvf "$SCRIPT_DIR/configs/Bibata-Original-Classic.tar.xz" -C "/usr/share/icons/"
sudo tar -xzvf "$SCRIPT_DIR/configs/BeautyDream-GTK-20240521180535.tar.gz" -C "/usr/share/icons/"

if [[ ! -f "/etc/environment" ]]; then
    sudo touch "/etc/environment"
fi

sudo cp "/etc/environment" "/etc/environment.bak"
sudo cp "$SCRIPT_DIR/configs/environment" "/etc/environment"

# CINNAMON CONFIGURATION



# COSMIC CONFIGURATION



# CLEANUP AND EXIT

cleanup() {
    local keep_choice
    
    echo "Would you like to KEEP Blacktone build resources in your filesystem? [no] "

    read -rp "To KEEP Blacktone build resources, type exactly 'yes' and press enter:  " keep_choice

    if [[ "$keep_choice" = 'yes' ]]; then
        echo "Build resources will be left alone... "
        echo " "
        echo "Default Locations:"
        echo "/blacktone1.sh"
        echo "~/blacktone2.sh"
        echo "~/.blacktone2/"
    else
        echo "Removing Blacktone build resources... "

        if [[ -f "/blacktone1.sh" ]]; then
            sudo rm -f "/blacktone1.sh"
        fi

        if [[ -f "$HOME/blacktone1.sh" ]]; then
            rm -f "$HOME/blacktone1.sh"
        fi

        if [[ -f "./blacktone1.sh" ]]; then
            sudo rm -f "./blacktone1.sh"
        fi

        if [[ -f "$HOME/blacktone2.sh" ]]; then
            rm -f "$HOME/blacktone2.sh"
        fi

        if [[ -d "$HOME/.blacktone2/" ]]; then
            rm -rf "$HOME/.blacktone2/"
        fi

        echo "Cleanup complete... "
    fi

    sleep 3
}

cleanup

clear
echo "Blacktone software is configured... "
sleep 4
exit 0
