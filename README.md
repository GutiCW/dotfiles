# dotfiles

Portable developer tools and configuration for dev containers and other
development environments.

## Prerequisites

- A POSIX-compatible shell (`sh`)
- `git`
- `mise`
- GNU `stow`
- `zsh`

All commands must be available on `PATH`. The target environment must also
provide a writable `$HOME`.

## How it works

- **[mise](https://mise.jdx.dev/)** manages developer-tool versions.
- **[GNU Stow](https://www.gnu.org/software/stow/)** links each tool's
  configuration into `$HOME`.
- **[Zsh](https://www.zsh.org/)** is the shared interactive shell.
- **[Starship](https://starship.rs/)** provides the Git-aware shell prompt.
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
|-- git/
|   `-- .gitconfig
|-- starship/
|   `-- .config/
|       `-- starship.toml
|-- zsh/
|   `-- .zshrc
`-- <tool>/
    `-- ...
```

Store only shared, non-secret configuration here.

## Installation

The dev-container image must provide `git`, `mise`, GNU `stow`, and `zsh`.
`install.sh` validates these prerequisites instead of downloading or
installing them, keeping startup fast and predictable.

Install or update the dotfiles with:

```sh
curl -LsSf https://raw.githubusercontent.com/GutiCW/dotfiles/main/install.sh | sh
```

The installer clones this repository into `$HOME/.dotfiles` on the first run,
fast-forwards the existing checkout on later runs, and then applies the
configuration. The install is non-interactive and safe to rerun.

Set `DOTFILES_DIR` to use a checkout location other than `$HOME/.dotfiles`.
Set `DOTFILES_REPOSITORY` only when mirroring the repository.

An existing checkout can also be installed directly:

```sh
"$HOME/.dotfiles/install.sh"
```

The installer stows the selected packages, installs mise-managed tools, and
must remain non-interactive and safe to rerun.

Consumers follow the checked-out branch without pinning a configuration
revision. New checkouts use the repository's default branch (`main`). The
installer stows the selected packages and installs mise-managed tools.

The Zsh configuration activates mise, initializes Starship, and initializes
[zoxide](https://github.com/ajeetdsouza/zoxide), making its `z` and `zi`
commands available in new interactive shells.

The prompt uses the compact `user:~/directory(branch*)%` format. Paths below
the user's home directory are abbreviated with `~`. A `*` indicates that the
repository has any tracked or untracked changes.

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

Project-specific dependencies belong in the consuming repository; shared shell
configuration belongs here.
