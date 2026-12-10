################################################################################
#                                                                              #
#   Text functions: center, flush left/right, pad, trim, adorn, box            #
#                                                                              #
#   $Id: text_fns.sh 1.26 2026-11-14 00:07:22 -0400 martini $                  #
#                                                                              #
#   Copyright © 2010-2026  Matt Martini <matt@imaginarywave.com>               #
#   This program is free software: distributed under GNU GPLv3, see LICENSE.   #
#                                                                              #
################################################################################
# shellcheck disable=SC2154


if [[ "${___text_fns_imported:-0}" == 1 ]]; then
  return 0
fi
___text_fns_imported=1

get_cols() {
  # return current terminal width (cols), protect from unset $TERM (typically crontabs)
  if [[ -z $TERM ]] || [[ $TERM == 'dumb' ]]; then
    printf "%d" "${COLUMNS:-80}"
    return
  fi
  printf "%d" "$(tput cols)"
  return
}

get_term_lines() {
  # return current terminal height (lines), protect from unset $TERM (typically crontabs)
  if [[ -z $TERM ]] || [[ $TERM == 'dumb' ]]; then
    printf "%d" "${LINES:-60}"
    return
  fi
  printf "%d" "$(tput lines)"
  return
}

repl() {
  # replicate a char(s) x times
  local char="${1}"
  local times=${2:-80}
  local len=${#char}
  # shellcheck disable=SC2046
  local text="$(printf '%.s'"${char}" $(eval "echo {1.."$((times))"}");)"
  text=${text:0:$times}
  printf "%s" "${text}"
  return
}


flush_left_text(){
  local text="$*"
  text="${text#"${text%%[![:space:]]*}"}"   # remove leading  whitespace characters
  printf "%s" "${text}"
  return
}


flush_right_text(){
  local text="$*"
  text="${text%"${text##*[![:space:]]}"}"   # remove trailing whitespace characters
  printf "%s" "${text}"
  return
}


trim_text() {
  # trim whitespace from text
  local text="$*"
  text=${text##+([[:space:]])}    # strip leading  whitespace; needs shopt -s extglob
  text=${text%%+([[:space:]])}    # strip trailing whitespace; needs shopt -s extglob
  # text="${text#"${text%%[![:space:]]*}"}"   # remove leading  whitespace characters
  # text="${text%"${text##*[![:space:]]}"}"   # remove trailing whitespace characters
  printf "%s" "${text}"
  return
}


pad_text() {
  # pad text with spaces to width

  # define defaults
  local -A config
  config=(  [w]='width' [width]=$(get_cols) )
  config+=( [t]='text' )
  config+=( [c]='pad_char' [pad_char]=' ' )
  config+=( [l]='length' )

  arg_parse "$@"

  local text="${config[text]}"
  local len=${#text}
  if [[ ${config[length]} ]]; then
    len=${config[length]}
  fi

  if [[ $len -ge ${config[width]} ]]; then
    printf "%s" "$text"
    return
  else
    local halfsp=$(( ( config[width] - len ) / 2 ))
    local oddln=$(( ( config[width] - len ) % 2 ))
    if [[ $oddln -eq 1 ]]; then
      text=$(printf "%s%s" "$text" "${config[pad_char]}")
    fi
    while [ $halfsp -gt 0 ]; do
      text=$(printf "%s%s%s"  "${config[pad_char]}" "$text" "${config[pad_char]}")
      (( halfsp-- ))
    done
    printf "%s" "$text"
    return
  fi
}


pad_center() {
  # pad two text strings with spaces in between to width

  # define defaults
  local -A config
  config=(  [w]='width' [width]=$COLUMNS )
  config+=( [r]='textr' )
  config+=( [l]='textl' )
  config+=( [c]='pad_char' [pad_char]=' ' )

  arg_parse "$@"

  local textr="${config[textr]}"
  local textl="${config[textl]}"
  local textr_clean="$(strip_ascii_ctrl "$textr")"
  local textl_clean="$(strip_ascii_ctrl "$textl")"
  local -i lenr=${#textr_clean}
  local -i lenl=${#textl_clean}
  local -i pad_len=$(( config[width] - lenr - lenl))
  local pad="$(repl "${config[pad_char]}" $pad_len)"

  printf "%s%s%s" "$textl" "$pad" "$textr"
  return
}

comment_ln() {
  # comment line with '# ' or with passed arg
  # surrounding comment too

  # define defaults
  local -A config
  config=(  [m]='message' )
  config+=( [c]='comment_char' [comment_char]='#' )
  config+=( [e]='comment_end' )

  arg_parse "$@"

  printf "%s %s" "${config[comment_char]}" "${config[message]}"
  if [[ "${config[comment_end]}" ]]; then
    printf " %s" "${config[comment_end]}"
  fi
  return
  }

fix_mac_sed() {
  # Mac OSX's GNU sed is installed as gsed
  # use e.g. homebrew 'gnu-sed' to get it
  if ! sed --version &>/dev/null; then
    if gsed --version &>/dev/null; then
      alias sed=gsed
    else
      echo "Error, can't find an acceptable GNU sed." >&2
    fi
  fi
}

strip_ascii_ctrl() {
  local text="$1"
  fix_mac_sed
  # local clean_text=$(echo ${text} | gsed -r 's/(\x1b\(B)*\x1B\[[0-9;]*[JKmsu]//g' \
  # | gawk -v cols=$COLUMNS '{l=length();p=int(cols-l-23); printf "%"(p)"s\n"," "}' )
  local clean_text="$(echo ${text} | sed -r 's/(\x1b\(B)*\x1B\[[0-9;]*[JKmsu]//g' )"
  printf "%s" "$clean_text"
  return
}

ruler() {
  # create a text ruler to window width or optional width
  local width="${1:-$(get_cols)}"
  local ones='1234567890'
  repl $ones $width
  echo

  if [[ width -ge 10 ]]; then
    local decade=$(( width / 10 ))
    local -i tens
    for ((tens=1; tens <= decade; tens++)); do
      printf "         %s" $(( tens % 10 ))
    done
    echo
  fi

  if [[ width -ge 100 ]]; then
    local century=$(( width / 100 ))
    local -i hunds
    for ((hunds=1; hunds <= century; hunds++)); do
      repl ' ' 99
      printf "%s" $(( hunds % 100 ))
    done
    echo
  fi
  return
}


adorn_message() {
  # define defaults
  local -A config
  config=(  [m]='message' )
  config+=( [g]='fg_color' )
  config+=( [b]='bkg_color' )
  config+=( [s]='start_char' [start_char]='#' )
  config+=( [e]='end_char' )
  config+=( [f]='fill' [fill]=' ' )
  config+=( [w]='width' [width]=$(get_cols) )
  config+=( [l]='length' )

  arg_parse "$@"
  config+=( [end_char]=${config[end_char]:-${config[start_char]}} )
  local -i mess_len=$(( ${#config[message]} ))
  local -i start_len=$(( ${#config[start_char]} ))
  local -i end_len=$(( ${#config[end_char]} ))
  local pad_len=$(( config[width] - start_len - end_len ))

  local output=$(pad_text -w $pad_len -c "${config[fill]}" -t "${config[message]}" -l "${config[length]}")

  local tail
  if [[ -z ${config[fg_color]} ]] && [[ -z ${config[bkg_color]} ]]; then
    tail=''
  else
    tail="$NC"
  fi
  printf "%s%s%s%s%s%s\n" "${config[fg_color]}" "${config[bkg_color]}" "${config[start_char]}" "$output" "${config[end_char]}" "$tail"
  return
}


box_message() {
  # define defaults
  local -A config
  config=(  [m]='message' [message]='' )
  config+=( [s]='style' [style]='default' )
  config+=( [z]='size'  [size]='h1' )
  config+=( [w]='width' ) # [width]=$(get_cols) )
  config+=( [g]='fg_color' [fg_color]='' )
  config+=( [b]='bkg_color' [bkg_color]='')
  config+=( [f]='fill' [fill]=' ' )
  config+=( [r]='margin' [margin]=1 )
  config+=( [h]='help' [help]='' )

  arg_parse "$@"

  local -a message_lines
  readarray -t message_lines <<<"${config[message]}"

  if [[ "${config[help]}" != '' ]]; then
    cat <<"EOH"
    box_message -m|--message (can be multi-line)
                -w|--width
                -g|--fg_color
                -b|--bkg_color
                -f|--fill
                -r|--margin
                -h|--help
                -z|--size (h1, h2, h3, h4, h5, h6)
                -s|--style (stars, dash, dashplus, equal, sharp,
                            rounded, bold, double, block, welcome, default )
EOH
return;
  fi

  local -A box_style
  _box_style "${config[style]}"
  _box_size "${config[size]}"

  _box_top
  _box_mid

  for index in "${!message_lines[@]}"
  do
    config[message]="${message_lines[index]}"
    _box_text
    _box_mid
  done

  _box_bot
  return
}


_box_top() {
  adorn_message -s "${box_style[top_left]}" -f "${box_style[top]}" -e "${box_style[top_right]}" -w "${config[width]}" -b "${config[bkg_color]}" -g "${config[fg_color]}"
  return
}


_box_mid() {
  local margin="${config[margin]:-1}"
  local i
  for ((i = 0; i < margin; i++)); do
    adorn_message -s "${box_style[left]}" -f "${config[fill]}" -e "${box_style[right]}" -w "${config[width]}" -b "${config[bkg_color]}" -g "${config[fg_color]}"
  done
  return
}


_box_bot() {
  adorn_message -s "${box_style[bottom_left]}" -f "${box_style[bottom]}" -e "${box_style[bottom_right]}" -w "${config[width]}" -b "${config[bkg_color]}" -g "${config[fg_color]}"
  return
}


_box_text() {
  adorn_message -m "${config[message]}" -w "${config[width]}" -s "${box_style[left]}" -f "${config[fill]}" -e "${box_style[right]}" -b "${config[bkg_color]}" -g "${config[fg_color]}" -l "${config[length]}"
  config[length]=''
  return
}


_box_size() {
  local size=$1
  local _test_ref=${2:-} # flag for bats test
  local width

  case "$size" in
    'h1')
      width=$(get_cols)
      ;;
    'h2')
      width=80
      ;;
    'h3')
      width=65
      ;;
    'h4')
      width=50
      ;;
    'h5')
      width=40
      ;;
    'h6')
      width=20
      ;;
    *)
      width=$(get_cols)
      ;;
  esac

  config[width]=$width

  if [[ $_test_ref ]]; then # only output for bats test
    echo $width
  fi

  return
}


_box_style() {
  local style=$1

  case "$style" in
    'stars')
      box_style[top]='*';
      box_style[bottom]='*';
      box_style[left]='*';
      box_style[right]='*';
      box_style[top_left]='*';
      box_style[top_right]='*';
      box_style[bottom_left]='*';
      box_style[bottom_right]='*';
      ;;
    'welcome')
      box_style[top]='*';
      box_style[bottom]='*';
      box_style[left]='*****';
      box_style[right]='*****';
      box_style[top_left]='*';
      box_style[top_right]='*';
      box_style[bottom_left]='*';
      box_style[bottom_right]='*';
      ;;
    'dash')
      box_style[top]='-';
      box_style[bottom]='-';
      box_style[left]='|';
      box_style[right]='|';
      box_style[top_left]='#';
      box_style[top_right]='#';
      box_style[bottom_left]='#';
      box_style[bottom_right]='#';
      ;;
    'dashplus')
      box_style[top]='-';
      box_style[bottom]='-';
      box_style[left]='|';
      box_style[right]='|';
      box_style[top_left]='+';
      box_style[top_right]='+';
      box_style[bottom_left]='+';
      box_style[bottom_right]='+';
      ;;
    'equal')
      box_style[top]='=';
      box_style[bottom]='=';
      box_style[left]='#';
      box_style[right]='#';
      box_style[top_left]='#';
      box_style[top_right]='#';
      box_style[bottom_left]='#';
      box_style[bottom_right]='#';
      ;;
    'alternating')
      box_style[top]='=-';
      box_style[bottom]='=-';
      box_style[left]='|';
      box_style[right]='|';
      box_style[top_left]='+';
      box_style[top_right]='+';
      box_style[bottom_left]='+';
      box_style[bottom_right]='+';
      ;;
    'sharp')
      box_style[top]='─';
      box_style[bottom]='─';
      box_style[left]='│';
      box_style[right]='│';
      box_style[top_left]='┌';
      box_style[top_right]='┐';
      box_style[bottom_left]='└';
      box_style[bottom_right]='┘';
      ;;
    'rounded')
      box_style[top]='─';
      box_style[bottom]='─';
      box_style[left]='│';
      box_style[right]='│';
      box_style[top_left]='╭';
      box_style[top_right]='╮';
      box_style[bottom_left]='╰';
      box_style[bottom_right]='╯';
      ;;
    'bold')
      box_style[top]='━';
      box_style[bottom]='━';
      box_style[left]='┃';
      box_style[right]='┃';
      box_style[top_left]='┏';
      box_style[top_right]='┓';
      box_style[bottom_left]='┗';
      box_style[bottom_right]='┛';
      ;;
    'double')
      box_style[top]='═';
      box_style[bottom]='═';
      box_style[left]='║';
      box_style[right]='║';
      box_style[top_left]='╔';
      box_style[top_right]='╗';
      box_style[bottom_left]='╚';
      box_style[bottom_right]='╝';
      ;;
    'block')
      box_style[top]='▀';
      box_style[bottom]='▄';
      box_style[left]='▌';
      box_style[right]='▐';
      box_style[top_left]='▛';
      box_style[top_right]='▜';
      box_style[bottom_left]='▙';
      box_style[bottom_right]='▟';
      ;;
    'thinblock')
      box_style[top]='▔';
      box_style[bottom]='▁';
      box_style[left]='▏';
      box_style[right]='▕';
      box_style[top_left]='🭽';
      box_style[top_right]='🭾';
      box_style[bottom_left]='🭼';
      box_style[bottom_right]='🭿';
      ;;
    *) # default
      box_style[top]='#';
      box_style[bottom]='#';
      box_style[left]='#';
      box_style[right]='#';
      box_style[top_left]='#';
      box_style[top_right]='#';
      box_style[bottom_left]='#';
      box_style[bottom_right]='#';
      ;;
  esac

  return
}

# ****************************************************************************************
# *****                                                                              *****
# ****  Welcome, $USERNAME, to the $HWMODEL ($SILICON) host $HOST (docker container)  ****
# ****           $OS $OSRELEASE - $DISTRO $DISTROREL ($DISTROVER)                     ****
# *****                                                                              *****
# ****************************************************************************************

welcome_message() {
  # define defaults
  local -A config
  config=(  [m]='message' )
  config+=( [s]='style' [style]='welcome' )
  config+=( [z]='size'  [size]='h1' )
  config+=( [w]='width' [width]=$(get_cols) )
  config+=( [g]='fg_color' )
  config+=( [b]='bkg_color' )
  config+=( [f]='fill' [fill]=' ' )
  config+=( [l]='length' )

  arg_parse "$@"

  if is_linuxterm; then
    config[bkg_color]=''
  elif is_appleterm; then
    config[fg_color]="$Black"
    config[bkg_color]="$BGwhite"
  else
    config[bkg_color]="$BGwhite"
  fi

  local -A box_style
  _box_style "${config[style]}"
  _box_size "${config[size]}"

  clear -x
  echo
  _box_top
  _box_mid

  box_style[left]='****'
  box_style[right]='****'

  local greeting='Welcome, '
  greeting+="${BLACK}${USERNAME}${NC}${config[fg_color]}${config[bkg_color]}"
  greeting+=', to the '
  greeting+="${YELLOW}${HWMODEL:-}${NC}${config[fg_color]}${config[bkg_color]}"
  greeting+="$( if is_silicon;then echo " ${Yellow}┃Si┃${NC}${config[fg_color]}${config[bkg_color]}";fi )"
  greeting+=' host '
  greeting+="${RED}${HOST}${NC}${config[fg_color]}${config[bkg_color]}"
  greeting+="$( if [[ -n "${CONTAINER}" ]];then echo " ${Yellow}(${CONTAINER} container)${NC}${config[fg_color]}${config[bkg_color]}";fi )"
  config[message]=$greeting
  local clean_greeting='Welcome, '
  clean_greeting+="${USERNAME}"
  clean_greeting+=', to the '
  clean_greeting+="${HWMODEL:-}"
  clean_greeting+="$( if is_silicon;then echo " ┃Si┃";fi )"
  clean_greeting+=' host '
  clean_greeting+="${HOST}"
  clean_greeting+="$( if [[ -n "${CONTAINER}" ]];then echo " (${CONTAINER} container)";fi )"
  config[length]=${#clean_greeting}
  _box_text

  local sys_desc="${OS} "
  sys_desc+="${OSRELEASE} - "
  sys_desc+="${DISTRO:-} "
  sys_desc+="${DISTROREL:-} "
  sys_desc+="$( if [[ "${DISTROVER}" != '' ]]; then echo "(${DISTROVER})";fi )"
  config[message]=$sys_desc
  _box_text

  box_style[left]='*****'
  box_style[right]='*****'

  _box_mid

  if [ -n "$SSH_CLIENT" ]; then
    local ssh_flag
    local ssh_flag_delm
    local ssh_flag_color
    if [ -n "$MOSH" ]; then
      ssh_flag=' MOSH '
      ssh_flag_color=${BGgreen}
    elif [ -n "$OSEWA" ]; then
      ssh_flag=' OSEWA '
      ssh_flag_color=${BGmagenta}
    else
      ssh_flag=' SSH '
      ssh_flag_color=${BGblue}
    fi
    if [ -n "$SSH_AUTH_SOCK" ]; then
      ssh_flag_delm=':'
    else
      ssh_flag_delm='-'
      ssh_flag_color=${BGred}
    fi
    config[length]=$((${#ssh_flag} + 2))
    config[message]="${ssh_flag_color}${WHITE}${ssh_flag_delm}${ssh_flag}${ssh_flag_delm}${NC}${config[fg_color]}${config[bkg_color]}"
    config[fill]='*'
    _box_text
  else
    _box_bot
  fi
  return
}


# mini progress bar
mini_progress_bar() {
  # Usage: mini_progress_bar 1
  #                          ^----- Elapsed Percentage (0-100).
  # example:
  # for ((i=0;i<=100;i++)); do
  #   mini_progress_bar "$i"
  # done ; printf '\n'
  #
  local cols=$(( $(get_cols) - 10))
  local elapsed
  ((elapsed=$1*cols/100))

  # Create the bar with spaces.
  printf -v prog  "%${elapsed}s"
  printf -v total "%$((cols-elapsed))s"

  printf '%s\r' "[${prog// /-}${total}]"
}


# vim:ft=bash
