# dotfiles

Portable developer tools and configuration for dev containers and other
development environments.

## Prerequisites

- A POSIX-compatible shell (`sh`)
- `git`
- `mise`
- GNU `stow`

All commands must be available on `PATH`. The target environment must also
provide a writable `$HOME`.

## How it works

- **[mise](https://mise.jdx.dev/)** manages developer-tool versions.
- **[GNU Stow](https://www.gnu.org/software/stow/)** links each tool's
  configuration into `$HOME`.
- `install.sh` is the supported, location-independent entry point.

Each tool has one Stow package whose contents mirror paths relative to
`$HOME`.

## Planned repository layout

```text
.
|-- install.sh
|-- mise/
|   `-- .config/
|       `-- mise/
|           `-- config.toml
|-- bash/
|   `-- .config/
|       `-- bash/
|           `-- init.sh
|-- git/
|   `-- .gitconfig
|-- zsh/
|   `-- .zshrc
`-- <tool>/
    `-- ...
```

Store only shared, non-secret configuration here.

## Installation

The dev-container image must provide `git`, `mise`, and GNU `stow`.
`install.sh` validates these prerequisites instead of downloading or
installing them, keeping startup fast and predictable.

```sh
git clone https://github.com/GutiCW/dotfiles.git "$HOME/.dotfiles"
"$HOME/.dotfiles/install.sh"
```

Consumers follow `main` without pinning a configuration revision, so repeated
container setup should refresh the checkout if it already exists:

```sh
if [ ! -d "$HOME/.dotfiles/.git" ]; then
  git clone https://github.com/GutiCW/dotfiles.git "$HOME/.dotfiles"
else
  git -C "$HOME/.dotfiles" pull --ff-only
fi
"$HOME/.dotfiles/install.sh"
```

The installer stows the selected packages, installs mise-managed tools, and
must remain non-interactive and safe to rerun.

The installer adds an idempotent source line to the existing `~/.bashrc`.
The shared Bash configuration activates mise and initializes
[zoxide](https://github.com/ajeetdsouza/zoxide), making its `z` and `zi`
commands available in new interactive shells.

The managed Git configuration includes `~/.gitconfig.local` last. Use that file
for your name, email, signing settings, and machine-specific overrides.

`main` is the stable channel and must stay backward-compatible with supported
dev-container images and documented prerequisite versions. Breaking changes
need an explicit migration or new compatibility channel. Existing files are
never silently overwritten; Stow conflicts produce a clear error.

## Adding a tool

Create one top-level package per tool, mirror paths relative to `$HOME`, add
its version to mise when applicable, and register it with the installer. Test
both clean and repeated installation in a disposable environment.

Project-specific dependencies belong in the consuming repository. Shared
developer tools and their shell initialization belong here.
