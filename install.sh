#!/usr/bin/env sh
#
# Verifies required dependencies and installs dotfiles into $HOME via GNU Stow.

set -eu

# Ensures all required commands are installed before proceeding.
check_prerequisites() {
    missing=0
    for command in git mise stow zsh; do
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

    stow --dir="$dotfiles_dir" --target="$HOME" --restow git mise zsh
    mise install
}

# --------------------
### Main execution ###
# --------------------
check_prerequisites
install_dotfiles
