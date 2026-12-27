#!/usr/bin/env sh
#
# Verifies required dependencies and installs dotfiles into $HOME via GNU Stow.

set -eu

# Ensures all required commands are installed before proceeding.
check_prerequisites() {
    missing=0
    for command in git mise stow; do
        if ! command -v "$command" >/dev/null 2>&1; then
            printf 'Missing required command: %s\n' "$command" >&2
            missing=1
        fi
    done

    if [ "$missing" -ne 0 ]; then
        exit 1
    fi
}

# Installs the dotfiles using GNU Stow.
install_dotfiles() {
    dotfiles_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)

    stow --dir="$dotfiles_dir" --target="$HOME" --restow bash git mise
    mise install
}

# Sources the shared interactive-shell setup without replacing $HOME/.bashrc.
install_bash_setup() {
    source_line='. "$HOME/.config/bash/init.sh"'
    bashrc="$HOME/.bashrc"

    if [ -f "$bashrc" ] && grep -Fqx "$source_line" "$bashrc"; then
        return
    fi

    printf '\n%s\n' "$source_line" >> "$bashrc"
}

# --------------------
### Main execution ###
# --------------------
check_prerequisites
install_dotfiles
install_bash_setup
