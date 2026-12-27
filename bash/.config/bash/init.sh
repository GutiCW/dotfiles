# Initialize shared mise-managed tools for interactive shells.
if command -v mise >/dev/null 2>&1; then
    eval "$(mise activate bash)"
fi

if command -v zoxide >/dev/null 2>&1; then
    eval "$(zoxide init bash)"
fi
