################################################################################
#                                                                              #
#   color functions                                                            #
#                                                                              #
#   $Id: color_fns.sh 1.18 2024-10-18 12:48:31 martini Exp $                   #
#                                                                              #
#   Copyright © 2011-2024  Matt Martini <matt@imaginarywave.com>              #
#   This program is free software: distributed under GNU GPLv3, see LICENSE.   #
#                                                                              #
################################################################################

if [[ "${___color_fns_imported:-0}" == 1 ]]; then
  return 0
fi
___color_fns_imported=1


#############################################
#   Terminal colors                         #
#############################################

###   Terminal output colors. Not for use in prompts as not wrapped for zero width

### Set Color Escape Codes
_mkc() {
  printf "%s" "$(tput $1)"      # NOT wrapped for colors to be zero-width
}

assign_color_names() {
  # Color names for colorizing output. No zerowidth wrap

  ###       Normal colors                    Bold colors                        Background colors
    Black=$(_mkc 'setaf 0');    BLACK=$(_mkc 'bold')$(_mkc 'setaf 0');    BGblack=$(_mkc 'setab 0')
      Red=$(_mkc 'setaf 1');      RED=$(_mkc 'bold')$(_mkc 'setaf 1');      BGred=$(_mkc 'setab 1')
    Green=$(_mkc 'setaf 2');    GREEN=$(_mkc 'bold')$(_mkc 'setaf 2');    BGgreen=$(_mkc 'setab 2')
   Yellow=$(_mkc 'setaf 3');   YELLOW=$(_mkc 'bold')$(_mkc 'setaf 3');   BGyellow=$(_mkc 'setab 3')
     Blue=$(_mkc 'setaf 4');     BLUE=$(_mkc 'bold')$(_mkc 'setaf 4');     BGblue=$(_mkc 'setab 4')
  Magenta=$(_mkc 'setaf 5');  MAGENTA=$(_mkc 'bold')$(_mkc 'setaf 5');  BGmagenta=$(_mkc 'setab 5')
     Cyan=$(_mkc 'setaf 6');     CYAN=$(_mkc 'bold')$(_mkc 'setaf 6');     BGcyan=$(_mkc 'setab 6')
    White=$(_mkc 'setaf 7');    WHITE=$(_mkc 'bold')$(_mkc 'setaf 7');    BGwhite=$(_mkc 'setab 7')
     Gray=$(_mkc 'setaf 7');
     Grey=$(_mkc 'setaf 7');

  ###     Special colors
              NC=$(_mkc 'sgr0')                          # NO_COLOR
          # shellcheck disable=SC2016
          CMDSUC=$(printf "\[\033[%sm\]" '${?/[^0]/31}') # Red if cmd failed ✖
        STANDOUT=$(_mkc 'smso')
      NOSTANDOUT=$(_mkc 'rmso')
      UNDERSCORE=$(_mkc 'smul')
    NOUNDERSCORE=$(_mkc 'rmul')
         REVERSE=$(_mkc 'rev')
           BLINK=$(_mkc 'blink')
             DIM=$(_mkc 'dim')
            BOLD=$(_mkc 'bold')
       CONCEALED=$(_mkc 'invis')
         PROTECT=$(_mkc 'prot')
         ITALICS=$(_mkc 'sitm')
       NOITALICS=$(_mkc 'ritm')
     SUPERSCRIPT=$(_mkc 'ssupm')
   NOSUPERSCRIPT=$(_mkc 'rsupm')
       SUBSCRIPT=$(_mkc 'ssubm')
     NOSUBSCRIPT=$(_mkc 'rsubm')
}

assign_color_names


#############################################
#   Prompt colors                           #
#############################################

###   Prompt output colors. For use in prompts, wrapped for zero width

### Set Color Escape Codes
_mkpc() {
  # echo "\[\033[$1m\]"
  # printf "\[\033[%sm\]" $1    # escape no longer needed after change to tput
  printf "\[%s\]" "$(tput $1)"  # however we still need to wrap colors to be zero-width
}

assign_prompt_color_names() {
  # Color names for colorizing prompts. With zerowidth wrap

  ###       Normal colors                    Bold colors                        Background colors
   pBlack=$(_mkpc 'setaf 0');   pBLACK=$(_mkpc 'bold')$(_mkpc 'setaf 0');   pBGblack=$(_mkpc 'setab 0')
     pRed=$(_mkpc 'setaf 1');     pRED=$(_mkpc 'bold')$(_mkpc 'setaf 1');     pBGred=$(_mkpc 'setab 1')
   pGreen=$(_mkpc 'setaf 2');   pGREEN=$(_mkpc 'bold')$(_mkpc 'setaf 2');   pBGgreen=$(_mkpc 'setab 2')
  pYellow=$(_mkpc 'setaf 3');  pYELLOW=$(_mkpc 'bold')$(_mkpc 'setaf 3');  pBGyellow=$(_mkpc 'setab 3')
    pBlue=$(_mkpc 'setaf 4');    pBLUE=$(_mkpc 'bold')$(_mkpc 'setaf 4');    pBGblue=$(_mkpc 'setab 4')
 pMagenta=$(_mkpc 'setaf 5'); pMAGENTA=$(_mkpc 'bold')$(_mkpc 'setaf 5'); pBGmagenta=$(_mkpc 'setab 5')
    pCyan=$(_mkpc 'setaf 6');    pCYAN=$(_mkpc 'bold')$(_mkpc 'setaf 6');    pBGcyan=$(_mkpc 'setab 6')
   pWhite=$(_mkpc 'setaf 7');   pWHITE=$(_mkpc 'bold')$(_mkpc 'setaf 7');   pBGwhite=$(_mkpc 'setab 7')
    pGray=$(_mkpc 'setaf 7');
    pGrey=$(_mkpc 'setaf 7');

  ###     Special colors
             pNC=$(_mkpc 'sgr0')                          # NO_COLOR
          # shellcheck disable=SC2016
          CMDSUC=$(printf "\[\033[%sm\]" '${?/[^0]/31}') # Red if cmd failed ✖
       pSTANDOUT=$(_mkpc 'smso')
     pNOSTANDOUT=$(_mkpc 'rmso')
     pUNDERSCORE=$(_mkpc 'smul')
   pNOUNDERSCORE=$(_mkpc 'rmul')
        pREVERSE=$(_mkpc 'rev')
          pBLINK=$(_mkpc 'blink')
            pDIM=$(_mkpc 'dim')
           pBOLD=$(_mkpc 'bold')
      pCONCEALED=$(_mkpc 'invis')
        pPROTECT=$(_mkpc 'prot')
        pITALICS=$(_mkpc 'sitm')
      pNOITALICS=$(_mkpc 'ritm')
    pSUPERSCRIPT=$(_mkpc 'ssupm')
  pNOSUPERSCRIPT=$(_mkpc 'rsupm')
      pSUBSCRIPT=$(_mkpc 'ssubm')
    pNOSUBSCRIPT=$(_mkpc 'rsubm')
}

assign_prompt_color_names


hex_to_rgb() {
    # Usage: hex_to_rgb "#FFFFFF"
    #        hex_to_rgb "000000"
    : "${1/\#}"
    ((r=16#${_:0:2},g=16#${_:2:2},b=16#${_:4:2}))
    printf '%s\n' "$r $g $b"
}

rgb_to_hex() {
    # Usage: rgb_to_hex "r" "g" "b"
    printf '#%02x%02x%02x\n' "$1" "$2" "$3"
}


# show_color_names
color_names_tput() {

  declare -a color_name_list=(
             Black    BLACK    BGblack
               Red      RED      BGred
             Green    GREEN    BGgreen
            Yellow   YELLOW   BGyellow
              Blue     BLUE     BGblue
           Magenta  MAGENTA  BGmagenta
              Cyan     CYAN     BGcyan
             White    WHITE    BGwhite
              Gray
              Grey

                   STANDOUT
                 NOSTANDOUT
                 UNDERSCORE
               NOUNDERSCORE
                    REVERSE
                      BLINK
                        DIM
                       BOLD
                  CONCEALED
                    PROTECT
                    ITALICS
                  NOITALICS
                SUPERSCRIPT
              NOSUPERSCRIPT
                  SUBSCRIPT
                NOSUBSCRIPT
                         NC
    )

    local name
    for name in "${color_name_list[@]}"
    do
      # shellcheck disable=SC2016
      printf '${%-14s %s\n' "$name}" "${!name}${name}${NC}"
    done

}

#-# vim:ft=bash

