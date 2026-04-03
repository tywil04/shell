#!/usr/bin/env zsh

# example: [zsh][17:28:17][tyler@fedora][~/repo][git:main*] $

PROMPT_COMPACT="${PROMPT_COMPACT:-1}"
PROMPT_COMPACT_SHELL="${PROMPT_COMPACT_SHELL:-0}"

PROMPT_SHOW_SHELL="${PROMPT_SHOW_SHELL:-1}"
PROMPT_SHOW_TIME="${PROMPT_SHOW_TIME:-1}"
PROMPT_SHOW_HOST="${PROMPT_SHOW_HOST:-1}"
PROMPT_SHOW_CWD="${PROMPT_SHOW_CWD:-1}"
PROMPT_SHOW_GIT="${PROMPT_SHOW_GIT:-1}"

set_prompt() {
  # ensure shell is zsh and interactive
  if ! [[ -n "${ZSH_VERSION-}" ]] || ! [[ -o interactive ]]; then 
    return 1
  fi

  if [ "${PROMPT_COMPACT}" -eq 0 ]; then
    print ""
  fi

  local nl=$'\n'

  local grey="%F{8}"
  local light_grey="%F{7}"
  local white="%F{253}"
  local pink="%F{168}"
  local green="%F{42}"
  local blue="%F{39}"
  local yellow="%F{228}"
  local cr="%f"            # color reset
  local b="%B"             # bold
  local br="%b"            # bold reset

  local lsb="${grey}[${cr}" # left square bracket
  local rsb="${grey}]${cr}" # right square bracket
  local c="${white}:${cr}"  # colon

  local prompt_shell
  if [ "${PROMPT_SHOW_SHELL}" -eq 1 ]; then
    local shell="zsh"
    if [ "${PROMPT_COMPACT_SHELL}" -eq 1 ]; then 
      shell="z"
    fi

    prompt_shell="${lsb}${light_grey}${shell}${cr}${rsb}"
  fi

  local prompt_time
  if [ "${PROMPT_SHOW_TIME}" -eq 1 ]; then
    local t=$(print -Pr '%*')
    local hh mm ss
    local IFS=':' 
    read -r hh mm ss <<< "${t}"
    prompt_time="${lsb}${pink}${b}${hh}${br}${cr}${c}${pink}${b}${mm}${br}${cr}${c}${pink}${b}${ss}${br}${cr}${rsb}"
  fi

  local prompt_host
  if [ "${PROMPT_SHOW_HOST}" -eq 1 ]; then
    prompt_host="${lsb}${green}${b}%n${br}${cr}${white}@${cr}${green}${b}%m${br}${cr}${rsb}"
  fi

  local prompt_cwd
  if [ "${PROMPT_SHOW_CWD}" -eq 1 ]; then
    prompt_cwd="${lsb}${blue}${b}%~${br}${cr}${rsb}"
  fi

  local prompt_git
  if [ "${PROMPT_SHOW_GIT}" -eq 1 ]; then
    local git_info=$(~/.shell/bash/git_branch_info.bash 2>/dev/null)
    if [ -n "${git_info}" ]; then
      local git_branch git_branch_status
      local IFS=" "
      read -r git_branch git_branch_status <<< "${git_info}"
      if [ -n "${git_branch}" ]; then
        prompt_git="${lsb}${yellow}${b}git${br}${cr}${c}${yellow}${b}${git_branch}${br}${cr}${white}${git_branch_status}${cr}${rsb}"
      fi
    fi
  fi
  
  local prompt_symbol="${white}%#${cr}"
  if [ "${PROMPT_COMPACT}" -eq 0 ]; then
    prompt_symbol="${nl}${prompt_symbol}"
  else
    prompt_symbol=" ${prompt_symbol}"
  fi

  PROMPT="${prompt_shell}${prompt_time}${prompt_host}${prompt_cwd}${prompt_git}${prompt_symbol} "
}

precmd() { 
  set_prompt 
}