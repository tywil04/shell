#!/usr/bin/env bash

# example: [bash][17:28:17][tyler@fedora][~/repo][git:main*] $

PROMPT_COMPACT="${PROMPT_COMPACT:-1}"
PROMPT_COMPACT_SHELL="${PROMPT_COMPACT_SHELL:-0}"

PROMPT_SHOW_SHELL="${PROMPT_SHOW_SHELL:-1}"
PROMPT_SHOW_TIME="${PROMPT_SHOW_TIME:-1}"
PROMPT_SHOW_HOST="${PROMPT_SHOW_HOST:-1}"
PROMPT_SHOW_CWD="${PROMPT_SHOW_CWD:-1}"
PROMPT_SHOW_GIT="${PROMPT_SHOW_GIT:-1}"

set_prompt() {
  # ensure shell is bash and interactive
  if ! [[ -n "${BASH_VERSION}" ]] || ! [[ $- == *i* ]]; then 
    return 1
  fi

  if [ "${PROMPT_COMPACT}" -eq 0 ]; then
    printf "\n"
  fi

  local e=$'\e'     # escape
  local es="\[${e}" # escape start
  local ee="\]"     # escape end
  local nl=$'\n'    # new line

  local grey="${es}[38;5;8m${ee}"
  local light_grey="${es}[38;5;7m${ee}"
  local white="${es}[38;5;253m${ee}"
  local pink="${es}[38;5;168m${ee}"
  local green="${es}[38;5;42m${ee}"
  local blue="${es}[38;5;39m${ee}"
  local yellow="${es}[38;5;228m${ee}"
  local b="${es}[1m${ee}"               # bold
  local r="${es}[0m${ee}"               # reset
  
  local lsb="${grey}[${r}" # left square bracket
  local rsb="${grey}]${r}" # right square bracket
  local c="${white}:${r}"  # colon

  local prompt_shell
  if [ "${PROMPT_SHOW_SHELL}" -eq 1 ]; then
    local shell="bash"
    if [ "${PROMPT_COMPACT_SHELL}" -eq 1 ]; then 
      shell="b"
    fi

    prompt_shell="${lsb}${light_grey}${shell}${r}${rsb}"
  fi

  local prompt_time
  if [ "${PROMPT_SHOW_TIME}" -eq 1 ]; then
    local t=$(date +%T)
    local hh mm ss
    local IFS=':' 
    read -r hh mm ss <<< "${t}"
    prompt_time="${lsb}${pink}${b}${hh}${r}${c}${pink}${b}${mm}${r}${c}${pink}${b}${ss}${r}${rsb}"
  fi

  local prompt_host
  if [ "${PROMPT_SHOW_HOST}" -eq 1 ]; then
    prompt_host="${lsb}${green}${b}\u${r}${white}@${r}${green}${b}\h${r}${rsb}"
  fi

  local prompt_cwd
  if [ "${PROMPT_SHOW_CWD}" -eq 1 ]; then
    prompt_cwd="${lsb}${blue}${b}\w${r}${rsb}"
  fi

  local prompt_git
  if [ "${PROMPT_SHOW_GIT}" -eq 1 ]; then
    local git_info=$(~/.shell/bash/git_branch_info.bash 2>/dev/null)
    if [ -n "${git_info}" ]; then
      local git_branch git_branch_status
      local IFS=" "
      read -r git_branch git_branch_status <<< "${git_info}"
      if [ -n "$git_branch" ]; then
        prompt_git="${lsb}${yellow}${b}git${r}${c}${yellow}${b}${git_branch}${r}${white}${git_branch_status}${r}${rsb}"
      fi
    fi
  fi

  local prompt_symbol="${white}\$${r}"
  if [ "${PROMPT_COMPACT}" -eq 0 ]; then
    prompt_symbol="${nl}${prompt_symbol}"
  else
    prompt_symbol=" ${prompt_symbol}"
  fi

  PS1="${prompt_shell}${prompt_time}${prompt_host}${prompt_cwd}${prompt_git}${prompt_symbol} "
}

PROMPT_COMMAND='set_prompt'