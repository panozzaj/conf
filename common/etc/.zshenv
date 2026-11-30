export PATH="${ASDF_DATA_DIR:-$HOME/.asdf}/shims:$PATH"

# Let asdf resolve partial .nvmrc versions ("22", "v22", "lts/iron") to the
# newest installed match, like nvm did. Requires legacy_version_file in ~/.asdfrc.
export ASDF_NODEJS_LEGACY_FILE_DYNAMIC_STRATEGY=latest_installed

# shimmer: must be in .zshenv (not .zshrc) so non-interactive shells
# (e.g. Claude Code's bash tool) also get shimmer first in PATH
export PATH="$HOME/.shimmer:${PATH//$HOME\/.shimmer:/}"

# eslint_d daemons exit after 5 idle minutes (default 15) to limit memory with many worktrees
export ESLINT_D_IDLE=5

# Claude Code writes bash-style scripts; make unquoted $vars word-split like bash.
# Only for the Bash tool's own `zsh -c` commands (CLAUDECODE=1 + -c string), so
# interactive zsh and zsh scripts (even ones Claude runs) keep normal zsh behavior.
[[ -n $CLAUDECODE && -n $ZSH_EXECUTION_STRING ]] && setopt SH_WORD_SPLIT
