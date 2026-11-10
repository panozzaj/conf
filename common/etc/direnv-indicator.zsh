# Prompt indicator for direnv: shows a single character when a .envrc is
# loaded. The character is an OSC 8 hyperlink, so in Ghostty:
#   - cmd+hover -> link preview shows the exported variable names, e.g.
#                  file:///Users/me/.cache/direnv-indicator/HEROKU_API_KEY,FOO/code.envrc.txt
#   - cmd+click -> opens the .envrc in the default .txt app (MacVim)
# Pairs with log_format = "-" in ~/.config/direnv/direnv.toml (silent direnv).
#
# Why the hard link: Ghostty refuses OSC 8 file:// links with a #fragment or
# ?query, so the var names can't ride along on a link to the .envrc itself,
# and it resolves symlinks before opening (an extensionless .envrc has no
# default app). A hard link named <VARS>/<folder>.envrc.txt is the same file
# with a path that spells out the names and a .txt extension. Vim edits
# hard-linked files in place (backupcopy=auto), so edits reach the real file.
# Falls back to a symlink to the folder if hard linking fails (other volume).
#
# Usage: include ${direnv_indicator} in a single-quoted PROMPT/RPROMPT.

zmodload -F zsh/stat b:zstat

typeset -g direnv_indicator=''
typeset -g _direnv_indicator_key=''
typeset -g _direnv_indicator_cache_dir=${XDG_CACHE_HOME:-$HOME/.cache}/direnv-indicator

_direnv_indicator_update() {
  if [[ -z $DIRENV_DIR ]]; then
    direnv_indicator=''
    _direnv_indicator_key=''
    return
  fi

  local dir=${DIRENV_DIR#-}
  local rc=$dir/.envrc
  [[ -f $rc ]] || rc=$dir/.env

  # Only rebuild when the directory or the rc file's mtime changes
  local -a mtime
  zstat -A mtime +mtime -- $rc 2>/dev/null
  local key="$dir:${mtime[1]}"
  [[ $key == $_direnv_indicator_key ]] && return
  _direnv_indicator_key=$key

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
  local label=${(j:,:)names}
  [[ -n $label ]] || label='no-exports'
  label=${label[1,200]}  # stay under the 255-byte filename limit

  local link_dir=$_direnv_indicator_cache_dir/$label
  local link=$link_dir/${dir:t}.envrc.txt
  if [[ ! $link -ef $rc ]]; then
    mkdir -p -- $link_dir
    if ! ln -f -- $rc $link 2>/dev/null; then
      link=$link_dir/${dir:t}
      [[ $link -ef $dir ]] || ln -sfn -- $dir $link
    fi
  fi

  # %{...%} marks the escape sequences as zero-width for prompt layout
  direnv_indicator="%{"$'\e]8;;'"file://${link}"$'\e\\'"%}%F{yellow}◆%f%{"$'\e]8;;\e\\'"%} "
}

autoload -Uz add-zsh-hook
add-zsh-hook precmd _direnv_indicator_update
