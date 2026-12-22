alias ls="ls --color"
alias la="ls -a"
alias ll="ls -ahl"
alias grep="grep --color"

alias c-dev="cd ~/Developer/"
alias c-dots="cd ~/Developer/dotfiles/"
alias v="vi"
alias vi="vim"

# Clean up old flox/nix files (defined in flox-cleanup.zsh)
alias fclean="flox-cleanup"

# Env dependent aliases

## Flox reliant aliases
### Use eza for ls instead
if command -v eza >/dev/null 2>&1
then
  # Only at a terminal: without one, eza waits for file names on its input and never finishes.
  unalias ls 2>/dev/null
  function ls {
    if [[ -t 0 && -t 1 ]]; then
      eza --icons --grid --classify --colour=auto --sort=type --group-directories-first --header --modified --created --git --binary --group "$@"
    else
      command ls "$@"
    fi
  }
fi

if command -v rg >/dev/null 2>&1
then
  alias grep="rg"
fi

if command -v nvim >/dev/null 2>&1
then
  alias vim="nvim"
fi

