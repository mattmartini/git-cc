################################################################################
# vim: set filetype=bash :                                                     #
#                                                                              #
#   terminal functions                                                         #
#                                                                              #
#   $Id: term.sh 1.6.2 2026-04-09 22:37:38 martini Exp $                         #
#                                                                              #
#   Copyright © 1999-2026  Matt Martini <matt@imaginarywave.com>              #
#   This program is free software: distributed under GNU GPLv3, see LICENSE.   #
#                                                                              #
################################################################################

if [[ "${___term_fns_imported:-0}" == 1 ]]; then
  return 0
fi
___term_fns_imported=1


### term -- a shell function to set the terminal type interactively or not.
term() {
  local t

  if [ $# != 0 ] ; then
    eval "$(tset -sQ $1)"
  else        # interactive
    if [ -z "$TERM" ] ; then
      TERM="unknown"
    fi

    case "$TERM" in
      network|dialup|unknown|lat)
        TERM=unknown
        ;;
      *)
        eval "$(tset -sQ)"
        ;;
    esac

    while [ "$TERM" = "unknown" ] ; do
      echo -n "Terminal type: "
      read -r t
      if [ -n "$t" ] ; then
        eval "$(tset -sQ $t)"
      fi
    done
  fi
}

is_appleterm() {
  if [[ ${TERM_PROGRAM} == 'Apple_Terminal' ]]; then
    return 0
  fi
  return 1
}

is_linuxterm() {
  if [[ ${TERM} == 'linux' ]]; then
    return 0
  fi
  return 1
}


### clear the screen, cursor to bottom of the page
c() {
  local lines=$(tput lines)
  tput clear
  tput cup $lines 0
}

### flash screen once
flash() {
  printf  "\e[?5h"  # screen mode reverse
  sleep 0.1
  printf  "\e[?5l"  # screen mode normal
}
### flash screen until keypress
flasher () {
  while true ; do
    flash
    read -sr -n1 -t1 && break
  done
}

save_restore_screen() {
  # printf "\e[?47h"    # save screen
  tput sc               # save cursor position
  tput smcup            # save screen
  tput clear
  tput cup 20 20
  echo "save screen then clear...restore screen"
  sleep 5
  # printf "\e[?47l"    # restore screen
  tput rmcup
  tput rc               # restore cursor position
}

get_term_size() {
  # Usage: get_term_size

  # (:;:) is a micro sleep to ensure the variables are
  # exported immediately.
  shopt -s checkwinsize; (:;:)
  printf '%s\n' "$LINES $COLUMNS"
}

get_window_size() {
  # Usage: get_window_size
  printf '%b' "${TMUX:+\\ePtmux;\\e}\\e[14t${TMUX:+\\e\\\\}"
  IFS=';t' read -d t -t 0.05 -sra term_size
  printf '%s\n' "${term_size[1]}x${term_size[2]}"
}

get_cursor_pos() {
  # Usage: get_cursor_pos
  IFS='[;' read -p $'\e[6n' -d R -rs _ y x _
  printf '%s\n' "$x $y"
}

# https://linuxcommand.org/lc3_adv_tput.php

t_cursor_invisible() {
  tput civis
}

t_cursor_very_visible() {
  tput cvvis
}

t_cursor_visible() {
  tput cnorm
}

t_cursor_position() {
  # based on a script from http://invisible-island.net/xterm/xterm.faq.html
  exec < /dev/tty
  oldstty=$(stty -g)
  stty raw -echo min 0
  # on my system, the following line can be replaced by the line below it
  # echo -en "\033[6n" > /dev/tty
  tput u7 > /dev/tty    # when TERM=xterm (and relatives)
  IFS=';' read -r -d R -a pos
  stty $oldstty
  # change from one-based to zero based so they work with: tput cup $row $col
  local row=$((${pos[0]:2} - 1))    # strip off the esc-[
  local col=$((${pos[1]} - 1))

  # echo -n "(row,col): "
  echo "$row,$col"
}

t_cursor_row() {
  local row=$(t_cursor_position)
  echo "${row%,*}"
}

t_cursor_col() {
  local col=$(t_cursor_position)
  echo "${col#*,}"
}

t_save_screen() {
  tput smcup
}


t_restore_screen() {
  tput rmcup
}

t_save_cursor_pos() {
  tput sc
}

t_restore_cursor_pos() {
  tput rc
}

# Change scroll region
t_scroll_region() {
  local top="${1}"
  local bottom="${2}"
  tput csr $top $bottom
}

t_restore_scroll_region() {
  local lines=$(tput lines)
  t_scroll_region 0 $lines
}

t_scroll_up_one_line() {
  tput ind
}

t_scroll_up_n_lines() {
  local lines_to_sroll=$1
  tput indn $lines_to_scroll
}

t_scroll_down_one_line() {
  tput ri
}

t_scroll_down_n_lines() {
  local lines_to_sroll=$1
  tput rin $lines_to_scroll
}

t_cursor_home() {
  # move cursor to upper left corner (0,0)
  tput home
}

t_cursor_last() {
  # move cursor to lower left corner (lastline,0)
  # tput ll # not implemented in iTerm2
  local lines=$(tput lines)
  tput cup $lines 0
}

t_goto() {
  local row="${1}"
  local col="${2}"
  tput cup $row $col
}

t_cursor_up() {
  local number_to_move=$1
  tput cuu $number_to_move
}

t_cursor_up1() {
  tput cuu1
}

t_cursor_down() {
  local number_to_move=$1
  tput cud $number_to_move
}

t_cursor_down1() {
  tput cud1
}

t_cursor_left1() {
  tput cub1
}

t_cursor_left() {
  local number_to_move=$1
  tput cub $number_to_move
}

t_cursor_right1() {
  tput cuf1
}

t_cursor_right() {
  local number_to_move=$1
  tput cuf $number_to_move
}

t_cursor_to_col() {
  local newcol=$1
  tput hpa $newcol
}

t_cursor_up_half() {
  # up a half-line
  tput hu
}

t_cursor_down_half() {
  # down a half-line
  tput hd
}

t_form_feed() {
  tput ff
}

t_reset() {
  tput reset
}

t_reset_sane() {
  stty sane
  tput rs1
}

t_reset_force() {
  reset
  tput reset
  stty sane
  tput rs1
  clear
  echo -e "\ec"
}

t_alt_char_set_enable() {
  tput enacs
}

t_alt_char_set() {
  tput smacs
}

t_alt_char_set_end() {
  tput rmacs
}

t_clear_to_eol() {
  tput el
}

t_clear_to_bol() {
  # clear to beginning of line
  tput el1
}

t_clear_to_end_of_screen() {
  tput ed
}

t_delete_a_line() {
  tput dl1
}

t_delete_n_lines() {
  local number_lines_to_delete=$1
  tput dl $number_lines_to_delete
}

t_delete_a_character() {
  tput dch1
}

t_delete_n_characters() {
  local number_chars_to_delete=$1
  tput dch $number_chars_to_delete
}

t_erase_n() {
  local number_chars_to_erase=$1
  tput ech $number_chars_to_erase
}

t_insert_n() {
  local number_chars_to_insert=$1
  tput ich $number_chars_to_insert
}

t_insert_a_line() {
  tput il 1
}

t_insert_n_lines() {
  local number_lines_to_insert=$1
  tput il $number_lines_to_insert
}

t_insert_crlf() {
  tput nel
}

# display box_message on top of screen in a scroll protected area
t_box_message() {
  local CONTENT="$*"
  local lines=$(tput lines)
  t_save_cursor_pos
  t_scroll_region 3 $lines
  t_cursor_invisible
  t_cursor_home
  t_clear_to_eol
  t_cursor_down
  t_clear_to_eol
  t_cursor_down
  t_clear_to_eol
  t_cursor_home
  box_message -s bold -r 0 -z h3 -b $BGcyan -g $BLACK -m "${CONTENT}"
  t_restore_cursor_pos
  t_cursor_visible
}


# Source - https://stackoverflow.com/q/51175911
t_bottomLine() {
  clear
  # Get all arguments and assign them to a var
  CONTENT="$*"
  t_save_cursor_pos
  t_cursor_invisible
  t_insert_a_line
  # Change scroll region to exclude the last lines
  t_scroll_region 0 $(($(tput lines) - 1))
  t_cursor_last
  tput t_clear_to_eol
  # Echo the content on that row
  echo -ne "${CONTENT}"
  t_restore_cursor_pos
  t_cursor_visible
}


t_has_status_line() {
  if tput hs ; then
    return 0
  else
    return 1
  fi
}

t_disable_status_line() {
  tput dsl
  # tput ds  # TODO find out if ds or dsl is correct
}

t_enter_status_line(){
  tput tsl
}

t_exit_status_line(){
  tput fsl
}

t_status_line_msg() {
  if t_has_status_line; then
    local CONTENT="$*"
    t_save_cursor_pos
    t_cursor_invisible
    t_enter_status_line
    echo -ne "${CONTENT}"
    t_exit_status_line
    t_restore_cursor_pos
    t_cursor_visible
  else
    echo "Status line not supported"
  fi
}


# OSC 9;4 progress bars
t_progress_bar_off() {
  printf "\e]9;4;0;0\e\\"
}

t_progress_bar_on() {
  local percentage=$1
  printf "\e]9;4;1;%s\e\\" "${percentage}"  # normal mode
}

t_progress_bar_warn() {
  local percentage=$1
  printf "\e]9;4;4;%s\e\\" "${percentage}"  # warning mode (orange)
}

t_progress_bar_error() {
  local percentage=$1
  printf "\e]9;4;2;%s\e\\" "${percentage}"  # error mode (red)
}

t_progress_bar_unknown() {
  printf "\e]9;4;3;0\e\\"                   # indeterminate mode (pulsing)
}




