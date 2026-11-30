# Shared by Linux and macOS. Every tool is optional: nothing happens if it isn't installed.
command -v zoxide >/dev/null && eval "$(zoxide init zsh)"                        # z foo: jump to a folder you use
command -v atuin  >/dev/null && eval "$(atuin init zsh --disable-up-arrow)"      # Ctrl+R: searchable history, local only
command -v mise   >/dev/null && eval "$(mise activate zsh)"                      # per-project Node/Python/Bun versions
if command -v yazi >/dev/null; then                                              # y: file manager, cd on quit
  y() {
    local t cwd; t="$(mktemp -t yazi-cwd.XXXXXX)"
    yazi "$@" --cwd-file="$t"
    cwd="$(command cat -- "$t")"; rm -f -- "$t"
    [ -n "$cwd" ] && [ "$cwd" != "$PWD" ] && builtin cd -- "$cwd"
  }
fi
