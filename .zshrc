# export http_proxy="http://127.0.0.1:7890"
# export https_proxy=$http_proxy

# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi
# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

### Added by Zinit's installer
if [[ ! -f $HOME/.local/share/zinit/zinit.git/zinit.zsh ]]; then
    print -P "%F{33} %F{220}Installing %F{33}ZDHARMA-CONTINUUM%F{220} Initiative Plugin Manager (%F{33}zdharma-continuum/zinit%F{220})…%f"
    command mkdir -p "$HOME/.local/share/zinit" && command chmod g-rwX "$HOME/.local/share/zinit"
    command git clone https://github.com/zdharma-continuum/zinit "$HOME/.local/share/zinit/zinit.git" && \
        print -P "%F{33} %F{34}Installation successful.%f%b" || \
        print -P "%F{160} The clone has failed.%f%b"
fi

autoload -Uz compinit;
source "$HOME/.local/share/zinit/zinit.git/zinit.zsh"
autoload -Uz _zinit
(( ${+_comps} )) && _comps[zinit]=_zinit
### End of Zinit's installer chunk

# Load powerlevel10k theme
zinit ice depth"1" # git clone depth
zinit light romkatv/powerlevel10k

zinit ice lucid wait atload='_zsh_autosuggest_start'
zinit light zsh-users/zsh-autosuggestions
zinit light zsh-users/zsh-completions
zinit light zdharma-continuum/fast-syntax-highlighting 
compinit

# bindkey -v # for vi
bindkey -e # for emacs
bindkey '^P' history-beginning-search-backward
bindkey '^N' history-beginning-search-forward
# 使用 Home End 键
bindkey '\e[H'    beginning-of-line
bindkey '\e[F'    end-of-line

export EDITOR=nvim
export MANPAGER='nvim +Man!'

# the detailed meaning of the below three variable can be found in `man zshparam`.
HISTFILE=~/.histfile
HISTSIZE=50000   # the number of items for the internal history list
SAVEHIST=50000   # maximum number of items for the history file

# The meaning of these options can be found in man page of `zshoptions`.
setopt HIST_IGNORE_ALL_DUPS  # do not put duplicated command into history list
setopt HIST_SAVE_NO_DUPS  # do not save duplicated command
setopt HIST_REDUCE_BLANKS  # remove unnecessary blanks
setopt INC_APPEND_HISTORY_TIME  # append command to history file immediately after execution
setopt EXTENDED_HISTORY  # record command start time
setopt HIST_IGNORE_SPACE # ignore lines which start with space.

# 使用通配符
setopt NO_NOMATCH
zstyle ':completion:*' completer _expand _complete _ignored
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}'

# 控制 CTRL-W 行为
WORDCHARS=${WORDCHARS/\/}

function zshaddhistory() {
  [[ "$1" =~ '(^|[[:space:]])(http|reset|(un)?rar|(un)?zip)' ]] && return 1
  return 0
}

alias ..='cd ..'
alias cp='cp -ri'
alias aa='sudo chattr +a .'

alias au='aunpack'

alias cb='cmake -S . -B build && cmake --build build'
alias cbr='cmake -S . -B build && cmake --build build && ./build/bin/main'
alias clbf='sudo sh -c "echo 3 > /proc/sys/vm/drop_caches"'

alias em='emerge'

alias ffmpeg="ffmpeg -hide_banner"
alias ffprobe='ffprobe -hide_banner'

alias gcl='git clone'
alias gss='git status -s'

alias ll='ls -lh'
alias la='ls -A'
alias lla='ls -lAh'
alias ls='ls --color=tty'
alias lg='lazygit'

alias mountntfs="mount -t ntfs3 -o rw,uid=$(id -u),gid=$(id -g),umask=0022"
alias mountusb="mount -o uid=1000,gid=1000,utf8,umask=022"

alias nvcc='/opt/cuda/bin/nvcc'

# alias ra='. ranger'
alias reboot='sudo reboot'
alias rf='rm -rf'

alias sudo='sudo '

alias ta='tmux attach -t'
alias tn='tmux new -s'
alias todo='vi ~/.todo'

alias vr='VIMRUNTIME=runtime ./build/bin/nvim'
alias vv='nvim -O ~/.config/nvim/lua/plugins/config.lua ~/.config/nvim/lua/config/keymaps.lua -c "cd /home/cui/.config/nvim/lua"'
alias vz='nvim ~/.zshrc'

alias ssh="TERM=xterm-256color $(which ssh)"

function tmp {
    prefix=$(date +"%Y%m%d_%H%M%S")
    temp_dir=$(mktemp -d /tmp/$prefix.XXXXXX)

    cd "$temp_dir"
}

function ra() {
	local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
	yazi "$@" --cwd-file="$tmp"
	if cwd="$(command cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
		builtin cd -- "$cwd"
	fi
	rm -f -- "$tmp"
}

function niris() {
  dbus-run-session niri --session
}

function towindows () {
  sudo efibootmgr --bootnext 0000
  reboot
}

_fmt_elapsed() {
  local -F t=$1
  local formatted total frac
  printf -v formatted '%.3f' $t
  total=${formatted%%.*}
  frac=${formatted#*.}

  if (( total >= 3600 )); then
    printf '%d 小时 %d 分 %d.%s 秒' \
      $(( total / 3600 )) $(( (total / 60) % 60 )) $(( total % 60 )) "$frac"
  elif (( total >= 60 )); then
    printf '%d 分 %d.%s 秒' $(( total / 60 )) $(( total % 60 )) "$frac"
  else
    printf '%d.%s 秒' $total "$frac"
  fi
}

stopwatch() {
  typeset -F SECONDS=0          # 变成浮点并从 0 计时（局部变量）
  printf '开始时间: %s\n' "$(date '+%Y-%m-%d %H:%M:%S')"
  {
    while :; do
      printf '\r\033[K已用时间: %s' "$(_fmt_elapsed $SECONDS)"
      sleep 0.05
    done
  } always {
    print                       # Ctrl-C 后换行，留下最终结果
  }
}

export CMAKE_GENERATOR=Ninja
