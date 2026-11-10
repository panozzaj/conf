# Prompt indicator for direnv: shows a single character when a .envrc is
# loaded. The character is an OSC 8 hyperlink to the .envrc, with the exported
# variable names in the URL fragment, so in Ghostty:
#   - hover  -> link preview shows e.g. file:///path/.envrc#HEROKU_API_KEY,FOO
#   - cmd+click -> opens the .envrc
# Pairs with log_format = "-" in ~/.config/direnv/direnv.toml (silent direnv).
#
# Usage: include ${direnv_indicator} in a single-quoted PROMPT/RPROMPT.

typeset -g direnv_indicator=''

_direnv_indicator_update() {
  if [[ -z $DIRENV_DIR ]]; then
    direnv_indicator=''
    return
  fi

  local dir=${DIRENV_DIR#-}
  local rc=$dir/.envrc
  [[ -f $rc ]] || rc=$dir/.env

  # Pure-zsh parse (no fork): names from `export FOO=...` / `FOO=...` lines
  local -a names
  local line
  if [[ -r $rc ]]; then
    for line in "${(@f)$(<$rc)}"; do
      if [[ $line =~ '^[[:space:]]*(export[[:space:]]+)?([A-Za-z_][A-Za-z0-9_]*)=' ]]; then
        names+=$match[2]
      fi
    done
  fi

  names=(${(u)names})
  local url="file://${rc}#${(j:,:)names}"
  # %{...%} marks the escape sequences as zero-width for prompt layout
  direnv_indicator="%{"$'\e]8;;'"${url}"$'\e\\'"%}%F{yellow}◆%f%{"$'\e]8;;\e\\'"%} "
}

autoload -Uz add-zsh-hook
add-zsh-hook precmd _direnv_indicator_update
