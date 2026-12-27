# Minimal two-line prompt
#
#   ~/code/project  main*  3s
#   ❯ _
#
# line 1: [user@host over ssh]  directory  git branch (* = dirty)  duration if > 2s
# line 2: ❯ in magenta, red if the last command failed

autoload -Uz vcs_info add-zsh-hook
setopt PROMPT_SUBST

zstyle ':vcs_info:*' enable git
zstyle ':vcs_info:git:*' check-for-changes true
zstyle ':vcs_info:git:*' unstagedstr '*'
zstyle ':vcs_info:git:*' stagedstr '+'
zstyle ':vcs_info:git:*' formats '%F{green}%b%f%F{yellow}%u%c%f'
zstyle ':vcs_info:git:*' actionformats '%F{green}%b%f %F{red}%a%f%F{yellow}%u%c%f'

_prompt_preexec() { _prompt_start=$EPOCHSECONDS }

_prompt_precmd() {
  vcs_info

  _prompt_took=''
  if [[ -n $_prompt_start ]]; then
    local s=$(( EPOCHSECONDS - _prompt_start ))
    if (( s > 2 )); then
      if (( s >= 60 )); then _prompt_took="$((s / 60))m$((s % 60))s"
      else _prompt_took="${s}s"; fi
    fi
    unset _prompt_start
  fi

  print -Pn '\e]0;%~\a'   # terminal title
  _prompt_report_pwd
  (( _prompt_n++ )) && print   # blank line between commands (not on the first prompt)
}

# Tell the terminal the working directory (OSC 7), as Ghostty's shell
# integration does. Ghostty's `title-source = pwd` titles tabs with it,
# also in Rex's terminals, where that integration isn't loaded.
_prompt_report_pwd() {
  print -rn -- $'\e]7;kitty-shell-cwd://'"${HOST//[[:cntrl:]]}${PWD//[[:cntrl:]]}"$'\a'
}

zmodload zsh/datetime
add-zsh-hook preexec _prompt_preexec
add-zsh-hook precmd  _prompt_precmd
add-zsh-hook chpwd   _prompt_report_pwd

_prompt_host=''
[[ -n $SSH_CONNECTION ]] && _prompt_host='%F{242}%n@%m%f'

PROMPT='${_prompt_host}%F{blue}%B%~%b%f${vcs_info_msg_0_:+ ${vcs_info_msg_0_}}${_prompt_took:+ %242F${_prompt_took}%f}
%(?.%F{magenta}.%F{red})$ %f'

PROMPT2='%F{242}·%f'


