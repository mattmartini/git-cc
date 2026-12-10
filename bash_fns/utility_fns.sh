################################################################################
# vim: set filetype=bash :                                                     #
#                                                                              #
#   library of utility functions                                               #
#                                                                              #
#   $Id: utility_fns.sh 1.12 2026-10-23 07:28:15 martini Exp $                 #
#                                                                              #
#   Copyright © 2024-2026  Matt Martini <matt@imaginarywave.com>               #
#   This program is free software: distributed under GNU GPLv3, see LICENSE.   #
#                                                                              #
################################################################################

if [[ "${___utility_fns_imported:-0}" == 1 ]]; then
  return 0
fi
___utility_fns_imported=1

arg_parse() {
  # parse args and set config hash values
  local param
  local -i debug=0

  while [[ "$#" -gt 0 ]]; do
    if [[ $1 == *"--"* ]]; then
      param="${1#--}"
    elif [[ $1 == *"-"* ]]; then
      param="${1#-}"
    fi
    if [[ "$1" =~ '=' ]]; then
      param="${param%%=*}"
      if [[ "$param" =~ ^.$ ]]; then
        param=${config[$param]}
      fi
      config[$param]="${1#*=}"
    else
      shift
      if [[ "$param" =~ ^.$ ]]; then
        param=${config[$param]}
      fi
      config[$param]="${1}"
    fi
    if [[ debug -eq 1 ]]; then
      printf "param: %s value: %s\n" "$param" "${config[$param]}"
    fi
    shift
  done
}
# my_function() {
#   arg_parse "$@"

#   # do stuff
# }
# # Usage:
# #   my_function --color red -size small --shape=round


# for serializing arrays
# IFS=$'\037' # ascii unit separator
# myFunction() {
#   local fnArray=( $1 )
#   echo "${fnArray[0]}"
# }
# myarray=( "one" "two three" "four" )
# myFunction "${myarray[*]"


sourced () {
  [[ ${FUNCNAME[1]} == source ]]
}
# use: run main if file run, don't if file sourced
# main() { : # all code beside fn defs }
# [[ $FUNCNAME == source ]] && return
# main "$@"


showcall() {
  # show function call, put at top of function
  local Green=$'\E[32m'
  local NC="$(tput sgr0)"
  printf "\n%s\n" "${Green}${FUNCNAME[2]} --> ${FUNCNAME[1]}${NC}"
}


showreturn() {
  # show function return, put at bottom of function
  local Yellow=$'\E[33m'
  local NC="$(tput sgr0)"
  printf "%s\n\n" "${Yellow}${FUNCNAME[2]} <-- ${FUNCNAME[1]}${NC}"
}


watch_and_run() {
  # watches for changes in cmd file and runs cmd
  local cmd="$1"
  shift
  echo $cmd | entr   bash $cmd "$@"
}
# entr -c - clear
# entr -x - status filter
# entr -s 'two commands; one and then the other'


watch_and_perl() {
  # watches for changes in cmd file and runs perl cmd
  local cmd="$1"
  shift
  echo $cmd | entr -s " echo -e \"\033]1337;ClearScrollback\x07\" ; perl $cmd \"$@\""
}


define_multiline_str() {
  IFS=$'\n' read -r -d '' ${1} || true;
}
# define_multiline_str my_string_var <<"EOS"
# Line 1
# Line 2
# Line 3
# EOS

traperr() {
  echo "ERROR: ${BASH_SOURCE[1]} at about ${BASH_LINENO[0]}"
}
# set -o errtrace
# trap traperr ERR


function spinner() {
  # make sure we use non-unicode character type locale
  # (that way it works for any locale as long as the font supports the characters)
  local LC_CTYPE=C

  local pid=$1 # Process Id of the previous running command
  local spin_type=${2:-$((RANDOM % 14))}

  case $spin_type in
  0)
    local spin='⠁⠂⠄⡀⢀⠠⠐⠈'
    local charwidth=3
    ;;
  1)
    local spin='-\|/'
    local charwidth=1
    ;;
  2)
    local spin="▁▂▃▄▅▆▇█▇▆▅▄▃▂▁"
    local charwidth=3
    ;;
  3)
    local spin="▉▊▋▌▍▎▏▎▍▌▋▊▉"
    local charwidth=3
    ;;
  4)
    local spin='←↖↑↗→↘↓↙'
    local charwidth=3
    ;;
  5)
    local spin='▖▘▝▗'
    local charwidth=3
    ;;
  6)
    local spin='┤┘┴└├┌┬┐'
    local charwidth=3
    ;;
  7)
    local spin='◢◣◤◥'
    local charwidth=3
    ;;
  8)
    local spin='◰◳◲◱'
    local charwidth=3
    ;;
  9)
    local spin='◴◷◶◵'
    local charwidth=3
    ;;
  10)
    local spin='◐◓◑◒'
    local charwidth=3
    ;;
  11)
    local spin='⣾⣽⣻⢿⡿⣟⣯⣷'
    local charwidth=3
    ;;
  12)
    local spin='⚬⚭⚮⚯'
    local charwidth=3
    ;;
  13)
    local spin='⠋⠙⠚⠞⠖⠦⠴⠲⠳⠓'
    local charwidth=3
    ;;
  14)
    local spin='░▒▓█▓▒'
    local charwidth=3
    ;;
  15)
    local spin='☉◎◉●◉'
    local charwidth=3
    ;;
  16)
    local spin='䷀䷍䷈䷉䷌'
    local charwidth=3
    ;;
  17)
    local spin='䷀䷍䷙䷨䷩䷘䷌'
    local charwidth=3
    ;;
  18)
    local spin='䷀䷍䷈䷉䷌䷉䷈䷍'
    local charwidth=3
    ;;
  19)
    local spin='䷀䷍䷥䷤䷌䷤䷥䷍'
    local charwidth=3
    ;;
  esac

  local i=0
  tput civis # cursor invisible
  while kill -0 $pid 2>/dev/null; do
    local i=$(((i + $charwidth) % ${#spin}))
    printf "%s" "${spin:$i:$charwidth}"
    tput cub1
    sleep .1
  done

  tput cnorm
  wait $pid # capture exit code
  return $?
}

