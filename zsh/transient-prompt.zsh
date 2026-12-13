set_cursor_beam() {
  printf '\e[6 q'
}
precmd_functions+=(set_cursor_beam)

autoload -Uz add-zle-hook-widget

transient_prompt_finish() {
  emulate -L zsh
  local saved_prompt=$PROMPT
  local saved_rprompt=$RPROMPT
  PROMPT='$(starship module character)'
  RPROMPT=''
  zle .reset-prompt
  PROMPT=$saved_prompt
  RPROMPT=$saved_rprompt
}
add-zle-hook-widget zle-line-finish transient_prompt_finish

zle-keymap-select() {
  zle .reset-prompt
}
zle -N zle-keymap-select
