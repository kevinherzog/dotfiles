# ~/.zshrc — sane zsh for a LazyVim + Starship workflow

# --- History -----------------------------------------------------------
HISTFILE=~/.zsh_history
HISTSIZE=50000
SAVEHIST=50000
setopt HIST_IGNORE_ALL_DUPS HIST_IGNORE_SPACE SHARE_HISTORY INC_APPEND_HISTORY
setopt AUTO_CD INTERACTIVE_COMMENTS

# --- Completion --------------------------------------------------------
autoload -Uz compinit && compinit -u
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'

# --- Keybinds ----------------------------------------------------------
bindkey -e  # emacs-style line editing

# --- Plugins (installed via apt: zsh-autosuggestions, zsh-syntax-highlighting) ---
[ -f /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh ] && \
  source /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=8'
# syntax-highlighting must be sourced LAST
[ -f /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ] && \
  source /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# --- Environment -------------------------------------------------------
export EDITOR=nvim
export VISUAL=nvim
export PATH="$HOME/.local/bin:$PATH"

# --- Aliases -----------------------------------------------------------
alias vi=nvim
alias vim=nvim
alias ls='ls --color=auto'
alias ll='ls -alh --color=auto'
alias la='ls -A --color=auto'
alias grep='grep --color=auto'
# Ubuntu ships fd as `fdfind` and bat as `batcat`; alias to the common names.
command -v fdfind >/dev/null && alias fd=fdfind
command -v batcat >/dev/null && alias bat=batcat

# --- Prompt (Starship) -------------------------------------------------
command -v starship >/dev/null && eval "$(starship init zsh)"

export NVM_DIR="$HOME/.nvm"

# bun completions
[ -s "/home/kevin/.bun/_bun" ] && source "/home/kevin/.bun/_bun"

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"

# --- Fast nvm: put default node on PATH directly; load full nvm only on demand ---
export NVM_DIR="$HOME/.nvm"
_nvm_node_bin=("$NVM_DIR"/versions/node/*/bin(Nn[-1]))
[ -n "$_nvm_node_bin" ] && export PATH="$_nvm_node_bin:$PATH"
unset _nvm_node_bin
nvm() { unset -f nvm; [ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh"; nvm "$@"; }
