# ~/.bashrc: executed by bash(1) for non-login shells.
# see /usr/share/doc/bash/examples/startup-files (in the package bash-doc)
# for examples

# If not running interactively, don't do anything
case $- in
    *i*) ;;
      *) return;;
esac

# don't put duplicate lines or lines starting with space in the history.
# See bash(1) for more options
HISTCONTROL=ignoreboth

# append to the history file, don't overwrite it
shopt -s histappend

# for setting history length see HISTSIZE and HISTFILESIZE in bash(1)
HISTSIZE=50000
HISTFILESIZE=50000
# add timestamps to history
HISTTIMEFORMAT="%F %T  "

# check the window size after each command and, if necessary,
# update the values of LINES and COLUMNS.
shopt -s checkwinsize

# If set, the pattern "**" used in a pathname expansion context will
# match all files and zero or more directories and subdirectories.
#shopt -s globstar

# let Ctrl-S work (useful with fzf/readline)
stty -ixon

# make less more friendly for non-text input files, see lesspipe(1)
[ -x /usr/bin/lesspipe ] && eval "$(SHELL=/bin/sh lesspipe)"

# set variable identifying the chroot you work in (used in the prompt below)
if [ -z "${debian_chroot:-}" ] && [ -r /etc/debian_chroot ]; then
    debian_chroot=$(cat /etc/debian_chroot)
fi

# set a fancy prompt (non-color, unless we know we "want" color)
case "$TERM" in
    xterm-color|*-256color) color_prompt=yes;;
esac

# uncomment for a colored prompt, if the terminal has the capability; turned
# off by default to not distract the user: the focus in a terminal window
# should be on the output of commands, not on the prompt
#force_color_prompt=yes

if [ -n "$force_color_prompt" ]; then
    if [ -x /usr/bin/tput ] && tput setaf 1 >&/dev/null; then
        # We have color support; assume it's compliant with Ecma-48
        # (ISO/IEC-6429). (Lack of such support is extremely rare, and such
        # a case would tend to support setf rather than setaf.)
        color_prompt=yes
    else
        color_prompt=
    fi
fi

if [ "$color_prompt" = yes ]; then
    PS1='${debian_chroot:+($debian_chroot)}\[\033[01;32m\]\u@\h\[\033[00m\]:\[\033[01;34m\]\w\[\033[00m\]\$ '
else
    PS1='${debian_chroot:+($debian_chroot)}\u@\h:\w\$ '
fi
unset color_prompt force_color_prompt

# If this is an xterm set the title to user@host:dir
case "$TERM" in
xterm*|rxvt*)
    PS1="\[\e]0;${debian_chroot:+($debian_chroot)}\u@\h: \w\a\]$PS1"
    ;;
*)
    ;;
esac

# enable color support of ls and also add handy aliases
if [ -x /usr/bin/dircolors ]; then
    test -r ~/.dircolors && eval "$(dircolors -b ~/.dircolors)" || eval "$(dircolors -b)"
    alias ls='ls --color=auto'
    #alias dir='dir --color=auto'
    #alias vdir='vdir --color=auto'

    alias grep='grep --color=auto'
    alias fgrep='fgrep --color=auto'
    alias egrep='egrep --color=auto'
fi

# colored GCC warnings and errors
#export GCC_COLORS='error=01;31:warning=01;35:note=01;36:caret=01;32:locus=01:quote=01'

# some more ls aliases
alias ll='ls -alF'
alias la='ls -A'
alias l='ls -CF'

# Add an "alert" alias for long running commands.  Use like so:
#   sleep 10; alert
alias alert='notify-send --urgency=low -i "$([ $? = 0 ] && echo terminal || echo error)" "$(history|tail -n1|sed -e '\''s/^\s*[0-9]\+\s*//;s/[;&|]\s*alert$//'\'')"'

# Alias definitions.
# You may want to put all your additions into a separate file like
# ~/.bash_aliases, instead of adding them here directly.
# See /usr/share/doc/bash-doc/examples in the bash-doc package.

if [ -f ~/.bash_aliases ]; then
    . ~/.bash_aliases
fi

# enable programmable completion features (you don't need to enable
# this, if it's already enabled in /etc/bash.bashrc and /etc/profile
# sources /etc/bash.bashrc).
if ! shopt -oq posix; then
  if [ -f /usr/share/bash-completion/bash_completion ]; then
    . /usr/share/bash-completion/bash_completion
  elif [ -f /etc/bash_completion ]; then
    . /etc/bash_completion
  fi
fi

########################
# fzf integration
########################

# If fzf was installed via its installer, this file usually exists
if command -v fzf >/dev/null 2>&1; then
    # Use ripgrep as the default source if available
    if command -v rg >/dev/null 2>&1; then
        export FZF_DEFAULT_COMMAND='rg --files --hidden --follow --glob "!.git/*"'
    fi

    [ -f "$HOME/.fzf.bash" ] && source "$HOME/.fzf.bash"
fi

########################
# ripgrep helpers (no vim)
########################

# rga: nice rg default (if installed)
if command -v rg >/dev/null 2>&1; then
    alias rga='rg -n --hidden --glob "!.git/*"'
fi

# ff: fuzzy find file and print path
ff() {
    if ! command -v fzf >/dev/null 2>&1; then
        echo "fzf not found. Install fzf to use ff."
        return 1
    fi
    local file
    file="$(fzf)" || return 1
    printf '%s\n' "$file"
}

# fopen: fuzzy pick a file and open with best available viewer
fopen() {
    if ! command -v fzf >/dev/null 2>&1; then
        echo "fzf not found. Install fzf to use fopen."
        return 1
    fi
    local file
    file="$(fzf)" || return 1

    # try GUI opener if available, else less
    if command -v xdg-open >/dev/null 2>&1; then
        xdg-open "$file" >/dev/null 2>&1 &
    elif command -v open >/dev/null 2>&1; then
        open "$file" >/dev/null 2>&1 &
    else
        less "$file"
    fi
}

########################
# rsh: history reverse search using fzf
########################
rsh() {
    if ! command -v fzf >/dev/null 2>&1; then
        echo "fzf not found. Install fzf to use rsh."
        return 1
    fi
    local cmd
    cmd="$(history | fzf | sed 's/ *[0-9]\+ *//')" || return 1
    printf "%s\n" "$cmd"
    printf "Run? [y/N] "
    read -r ans
    if [[ "$ans" == "y" || "$ans" == "Y" ]]; then
        eval "$cmd"
    fi
}

########################
# Safety & QoL aliases
########################

alias rm='rm -i'
alias cp='cp -i'
alias mv='mv -i'
alias diff='diff --color=auto'

# quick directory jumps
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'

# mkcd: make dir + cd into it
mkcd() {
    mkdir -p "$1" && cd "$1"
}

# sudo last command (where sudo is allowed)
please() {
    if command -v sudo >/dev/null 2>&1; then
        sudo "$(history -p !!)"
    else
        echo "sudo not available"
    fi
}

########################
# Navigation shortcuts (tune paths)
########################

alias proj='cd ~/projects'
alias mns='cd ~/MANTruckScene'
alias rigs='cd ~/rig_config'
alias hpc='ssh palakons@vision09'

########################
# Git helpers
########################

alias gs='git status'
alias gl='git log --oneline --graph --decorate'
alias ga='git add .'
alias gc='git commit -m'
alias gco='git checkout'
alias gp='git push'
alias gpl='git pull'

########################
# Conda helpers (non-intrusive)
########################

if [ -f "$HOME/miniconda3/etc/profile.d/conda.sh" ]; then
    . "$HOME/miniconda3/etc/profile.d/conda.sh"
fi

alias baseenv='conda activate base'
alias radarenv='conda activate radar_gen'
alias diffenv='conda activate diffusion'

########################
# GPU / ML helpers
########################

alias gpumon='watch -n 1 nvidia-smi'

alias g0='CUDA_VISIBLE_DEVICES=0'
alias g1='CUDA_VISIBLE_DEVICES=1'
alias g2='CUDA_VISIBLE_DEVICES=2'
alias g3='CUDA_VISIBLE_DEVICES=3'


capture() {
    local tmp="$HOME/.last_output"
    "$@" | tee "$tmp"
}

searchout() {
    if [ ! -f "$HOME/.last_output" ]; then
        echo "No captured output yet."
        return 1
    fi
    less "$HOME/.last_output"
}

fzo() {
    if [ ! -f "$HOME/.last_output" ]; then
        echo "No captured output yet."
        return 1
    fi
    fzf < "$HOME/.last_output"
}

########################
# Final message
########################

echo "Loaded .bashrc with fzf, rsh, rga, ff/fopen, git & ML helpers 🎧"