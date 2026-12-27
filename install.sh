#!/usr/bin/env sh
#
# Installs dotfiles into $HOME. When downloaded directly, this script first
# clones or updates the local checkout and then installs from that checkout.

set -eu

dotfiles_repository=${DOTFILES_REPOSITORY:-\
https://github.com/GutiCW/dotfiles.git}
dotfiles_dir=${DOTFILES_DIR:-"$HOME/.dotfiles"}

# Checks if the given directory is a valid dotfiles checkout.
is_dotfiles_checkout() {
    [ -d "$1/.git" ] &&
        [ -f "$1/install.sh" ] &&
        [ -d "$1/git" ] &&
        [ -d "$1/mise" ] &&
        [ -d "$1/starship" ] &&
        [ -d "$1/zsh" ]
}

# Checks if the given directory has at least one entry.
directory_has_entries() {
    [ -n "$(find "$1" -mindepth 1 -maxdepth 1 -print -quit)" ]
}

# Bootstraps the dotfiles repository by cloning or updating it as needed.
bootstrap_dotfiles() {
    if ! command -v git >/dev/null 2>&1; then
        printf 'Missing required command: git\n' >&2
        exit 1
    fi

    if [ -d "$dotfiles_dir/.git" ]; then
        git -C "$dotfiles_dir" pull --ff-only
    # Reject existing paths that are not empty directories.
    elif [ -e "$dotfiles_dir" ] &&
        { [ ! -d "$dotfiles_dir" ] || directory_has_entries "$dotfiles_dir"; }; then
        printf 'Cannot install dotfiles: %s exists and is not empty.\n' \
            "$dotfiles_dir" >&2
        exit 1
    else
        git clone "$dotfiles_repository" "$dotfiles_dir"
    fi

    if ! is_dotfiles_checkout "$dotfiles_dir"; then
        printf 'Cannot install dotfiles: %s is not a valid dotfiles checkout\n' \
            "$dotfiles_dir" >&2
        exit 1
    fi
    exec "$dotfiles_dir/install.sh"
}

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
    checkout_dir=$1

    stow --dir="$checkout_dir" --target="$HOME" --restow git mise starship zsh
    mise install
}

# --------------------
### Main execution ###
# --------------------

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
# Bootstrap remote installs (e.g. curl | sh); otherwise use the local checkout.
case ${0##*/} in
    sh | ash | dash | bash | ksh | zsh)
        bootstrap_dotfiles
        ;;
    *)
        if ! is_dotfiles_checkout "$script_dir"; then
            bootstrap_dotfiles
        fi
        ;;
esac

check_prerequisites
install_dotfiles "$script_dir"
