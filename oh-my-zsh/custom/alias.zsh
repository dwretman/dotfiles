picoterm(){
  picocom $1 \
    -b 115200 -e q --omap crlf \
    -s "ascii-xfr -s -n" \
    --receive-cmd "ascii-xfr -r -n" \
    --flow n
}

# Set surrent value of SSH_AUTH_SOCK, use to get ssh agent forwarding working
# in e.g. tmux after ssh reconnection 
fixssh() {
  eval $(tmux show-env -s |grep '^SSH_')
}

alias lg='lazygit'
alias n='nvim'

# Git worktree add + cd: add a worktree at <path>/<branch> and cd into it.
# Checks out <branch> if it already exists (locally or on a remote),
# otherwise creates it from HEAD. Named to sit beside oh-my-zsh's git plugin
# worktree aliases (gwt, gwta, gwtls, gwtmv, gwtrm).
gwtac() {
  if (( $# != 2 )); then
    echo "usage: gwtac <branch> <path>" >&2
    return 1
  fi
  local dir="${2%/}/$1"
  if git show-ref --verify --quiet "refs/heads/$1" ||
     [[ -n "$(git for-each-ref --format=x "refs/remotes/*/$1")" ]]; then
    git worktree add "$dir" "$1" && cd "$dir"
  else
    git worktree add -b "$1" "$dir" && cd "$dir"
  fi
}
