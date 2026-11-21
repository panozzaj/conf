# Homebrew's stable opt/ symlink always points at the installed version
# (avoids running `brew --cellar` several times per shell, ~80ms)
fzf_dir=/opt/homebrew/opt/fzf

# Setup fzf
# ---------
if [[ ! "$PATH" == *$fzf_dir/bin* ]]; then
  export PATH="${PATH:+${PATH}:}$fzf_dir/bin"
fi

# Auto-completion
# ---------------
[[ $- == *i* ]] && source "$fzf_dir/shell/completion.zsh" 2> /dev/null

# Key bindings
# ------------
source "$fzf_dir/shell/key-bindings.zsh"
