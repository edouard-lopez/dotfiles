#!/usr/bin/env bash
# DESCRIPTION
#	  link all config files to the user $HOME directory.
#
# USAGE
#	  bash $HOME/dotfiles/install.sh
#

function backup() {
    targetfile="$1"

    if [[ -f "$targetfile" || -L "$targetfile" ]]; then
        printf "\t💾 Backup to: %s\n" "$targetfile".bak
        mv "$targetfile"{,.bak}
    fi
}

function install_fish() {
    sourcefile="$1"
    targetfile="$HOME/.config/fish/"
    echo "$sourcefile" "$targetfile"

    if ! test -d "$targetfile"; then
        rm "$targetfile"
    fi
    ln -nfs "$sourcefile" "$targetfile"
}

function install_tmux() {
    tmux_directory="$1"

    files_to_symlink=(.tmux .tmux.conf)
    for file in "${files_to_symlink[@]}"; do
        sourcefile="$tmux_directory/$file"
        target="$HOME/$file"
        echo "$sourcefile" "$target"

        rm --force --recursive "$target"
        ln -nfs "$sourcefile" "$target"
    done
    if [[ ! -d "$HOME/.tmux/plugins/tpm" ]]; then
        git clone https://github.com/tmux-plugins/tpm "$HOME/.tmux/plugins/tpm"
    fi
}

function update() {
    sourcefile="$1"
    targetfile="$2"

    if [[ -f "$sourcefile" || -L "$sourcefile" ]]; then
        # symlink to file
        printf "\t🔗 Linking to: %s\n" "$targetfile"
        ln -nfs "$sourcefile" "$targetfile"
    else
        printf "\tOverriding to: %s\n" "$targetfile"
        rsync --recursive --exclude '.git' "$sourcefile" "${targetfile%/*}"
    fi
}

function install_tinted() {
    echo "Installing tinted-theming"
    rm --force --recursive "$HOME/.config/tinted-theming"
    ln -nfs "$HOME/dotfiles/tinted-theming" "$HOME/.config/tinted-theming"
    ln -nfs $HOME/.local/share/tinted-theming/tinty/repos/tinted-vim/colors $HOME/.vim/
}

function install_systemd() {
    echo "Installing systemd user units"
    mkdir -p "$HOME/.config/systemd/user"
    ln -nfs "$HOME"/dotfiles/systemd/* "$HOME/.config/systemd/user/"
    systemctl --user daemon-reload
    systemctl --user enable --now tinty-theme.timer
}

function install() {
    scriptDir="$1"

    for sourcefile in "$scriptDir"/{*,.*}; do
        filename="$(basename "$sourcefile")"
        [[ "$filename" == *.git ]] && continue
        [[ "$filename" == install.sh || "$filename" == *.swp ]] && continue # ignore install.sh and *.swp
        [[ "$filename" == "." || "$filename" == ".." ]] && continue
        [[ "$filename" == "config.fish" ]] && install_fish "$sourcefile" && continue
        [[ "$filename" == "fish_plugins" ]] && install_fish "$sourcefile" && continue
        [[ "$filename" == ".tmux" ]] && install_tmux "$sourcefile" && continue
        [[ "$filename" == "tinted-theming" ]] && install_tinted && continue
        [[ "$filename" == "systemd" ]] && install_systemd && continue
        [[ "$filename" == "includes" ]] && continue
        [[ "$filename" == ".config" ]] && true
        [[ "$filename" == "ssh.config" ]] && ln -nfs "$sourcefile" $HOME/.ssh/config && continue

        targetfile="$HOME/$filename"
        printf "%s\n" "$sourcefile"
        backup "$targetfile"
        update "$sourcefile" "$targetfile"
    done

    {
        rsync --recursive --backup  $HOME/dotfiles/includes/fish/ $(fish -c 'echo $__fish_config_dir') \
        && printf '✅' \
        || printf '❌'
    } && echo " Installing Fish custom functions"
}

scriptDir="$(dirname "$0")"
install "$scriptDir"
