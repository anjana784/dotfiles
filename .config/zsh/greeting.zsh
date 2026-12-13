# ─────────────────────────────────────────────────────────────────────────────
#  ~/.config/zsh/greeting.zsh
#  Dependency-free startup banner for macOS and Arch Linux.
#  Sourced from ~/.zshrc — appears on every new interactive shell,
#  including every new tmux pane.
#
#  Controls:
#    GREETING=off        disable the banner
#    GREETING_NAME=...   change the name used in the greeting
#    GREETING_FORCE=1    print even without a tty (for testing)
#    GREETING_COLS=N     pretend the terminal is N columns wide (for testing)
#    GREETING_OS=arch    preview a specific banner (mac / arch)
#    GREETING_SPECS=off  hide the hardware section (CPU/GPU/RAM/disk/display)
# ─────────────────────────────────────────────────────────────────────────────

if [[ "${GREETING:-on}" == "off" ]]; then
  return 0
fi
if [[ "${GREETING_FORCE:-0}" != "1" ]]; then
  [[ -o interactive && -t 1 ]] || return 0
fi

__os_greeting() {
  emulate -L zsh
  setopt extended_glob
  local i line left plain

  local R=$'\e[0m' B=$'\e[1m' I=$'\e[3m'
  local TXT=$'\e[38;2;205;214;244m'
  local SUB=$'\e[38;2;166;173;200m'
  local DIM=$'\e[38;2;108;112;134m'
  local MAUVE=$'\e[38;2;203;166;247m'
  local ARCH_BLUE=$'\e[38;2;23;147;209m'
  local APPLE_GREEN=$'\e[38;2;97;187;70m'
  local APPLE_YELLOW=$'\e[38;2;253;184;39m'
  local APPLE_ORANGE=$'\e[38;2;245;130;31m'
  local APPLE_RED=$'\e[38;2;224;58;62m'
  local APPLE_PURPLE=$'\e[38;2;150;61;151m'
  local APPLE_BLUE=$'\e[38;2;0;157;220m'

  # --- What are we running on? --------------------------------------------
  local os
  case "$(uname -s)" in
    Darwin) os=mac ;;
    Linux)
      if [[ -r /etc/os-release ]] && grep -q '^ID=arch' /etc/os-release 2>/dev/null; then
        os=arch
      else
        os=linux
      fi
      ;;
    *) os=other ;;
  esac
  [[ -n ${GREETING_OS:-} ]] && os=$GREETING_OS

  # --- Little facts about this shell ---------------------------------------
  local user=${USER:-$(id -un)}
  local host=${HOST:-$(hostname)}
  host=${host%%.*}
  local name=${GREETING_NAME:-Anjana}

  local hour=$(date +%H); hour=$(( 10#$hour ))
  local tgreet
  if   (( hour >= 5  && hour < 12 )); then tgreet="Good morning"
  elif (( hour >= 12 && hour < 17 )); then tgreet="Good afternoon"
  elif (( hour >= 17 && hour < 22 )); then tgreet="Good evening"
  else                                     tgreet="Still up"
  fi

  local os_label
  case $os in
    mac)  os_label="macOS $(sw_vers -productVersion 2>/dev/null)" ;;
    arch) os_label="Arch Linux" ;;
    *)    os_label="$(grep -E '^PRETTY_NAME=' /etc/os-release 2>/dev/null | cut -d= -f2- | tr -d '"')" ;;
  esac
  local arch=$(uname -m)
  local kernel=$(uname -r)

  # --- Uptime, cross-platform, no dependencies -----------------------------
  local secs=""
  if [[ $os == mac ]]; then
    local boot=$(sysctl -n kern.boottime 2>/dev/null | sed -E 's/.*[{,] *sec = ([0-9]+).*/\1/')
    [[ $boot == <-> ]] && secs=$(( $(date +%s) - boot ))
  elif [[ -r /proc/uptime ]]; then
    secs=$(awk '{printf "%d", $1}' /proc/uptime 2>/dev/null)
  fi

  local up="—"
  if [[ $secs == <-> ]]; then
    local d=$(( secs / 86400 ))
    local h=$(( (secs % 86400) / 3600 ))
    local m=$(( (secs % 3600) / 60 ))
    up=""
    (( d > 0 )) && up+="${d}d "
    (( h > 0 )) && up+="${h}h "
    up+="${m}m"
  fi

  local term_label
  if [[ -n $TMUX ]]; then
    term_label="tmux $(tmux -V 2>/dev/null | awk '{print $2}')"
  elif [[ -n $TERM_PROGRAM ]]; then
    term_label=$TERM_PROGRAM
  else
    term_label=${TERM:-terminal}
  fi

  local now=$(date '+%a %d %b %Y · %H:%M')

  # --- Hardware & platform details (all best-effort, no hard dependencies) --
  local cpu="" gpu="" mem="" disk="" disp="" model=""

  if [[ "${GREETING_SPECS:-on}" != "off" ]]; then
    local threads cores

    # CPU: model string plus core/thread counts.
    if [[ $os == mac ]]; then
      cpu=$(sysctl -n machdep.cpu.brand_string 2>/dev/null)
      threads=$(sysctl -n hw.logicalcpu 2>/dev/null)
      cores=$(sysctl -n hw.physicalcpu 2>/dev/null)
    else
      cpu=$(awk -F': ' '/^model name/{print $2; exit}' /proc/cpuinfo 2>/dev/null)
      threads=$(getconf _NPROCESSORS_ONLN 2>/dev/null)
      [[ -n $threads ]] || threads=$(nproc 2>/dev/null)
      cores=$(awk -F': ' '/^cpu cores/{print $2; exit}' /proc/cpuinfo 2>/dev/null)
    fi
    if [[ -n $cpu ]]; then
      cpu=${cpu//\(R\)/}
      cpu=${cpu//\(TM\)/}
      cpu=${cpu// CPU @/ @}
      if [[ $cores == <-> && $threads == <-> ]]; then
        if (( cores == threads )); then
          cpu+=" · ${threads}C"
        else
          cpu+=" · ${cores}C/${threads}T"
        fi
      elif [[ $threads == <-> ]]; then
        cpu+=" · ${threads}T"
      fi
    fi

    # RAM: used / total (Linux); total only on macOS to keep startup fast.
    if [[ $os == mac ]]; then
      local bytes=$(sysctl -n hw.memsize 2>/dev/null)
      [[ $bytes == <-> ]] && mem=$(awk -v b=$bytes 'BEGIN{printf "%.0f GiB", b/1073741824}')
    else
      mem=$(awk '/^MemTotal:/{t=$2} /^MemAvailable:/{a=$2}
        END { if (t) printf "%.1f / %.1f GiB (%.0f%%)", (t-a)/1048576, t/1048576, (t-a)*100/t }' /proc/meminfo 2>/dev/null)
    fi

    # GPU: first VGA/3D/display controller via lspci. On macOS fall back to a
    # cached value (system_profiler is far too slow for a startup banner).
    if [[ $os == mac ]]; then
      [[ -r "$HOME/.cache/zsh-greeting-gpu" ]] && gpu=$(<"$HOME/.cache/zsh-greeting-gpu")
    elif (( $+commands[lspci] )); then
      gpu=$(lspci 2>/dev/null | sed -nE '/ (VGA|3D|Display) (compatible )?controller/{s/^[^:]+: //;s/ \(rev [^)]*\)$//;s/^Advanced Micro Devices, Inc\. \[AMD\/ATI\] //;s/^(Intel|NVIDIA|AMD\/ATI) (Corporation |Technologies (Inc\. )?)?//;s/.*\[([^]]+)\].*/\1/;p;q}')
    fi

    # Root filesystem usage (df field order matches on Linux and macOS).
    disk=$(df -h / 2>/dev/null | awk 'NR==2 { print $3 " / " $2 " (" $5 ")" }')

    # Primary display resolution from DRM (Linux only).
    if [[ $os != mac ]]; then
      local mode_file
      for mode_file in /sys/class/drm/card*-*/modes(N); do
        read -r disp < "$mode_file" 2>/dev/null
        [[ -n $disp ]] && break
      done
      [[ $disp == <->x<-> ]] && disp=${disp/x/×}
    fi

    # Machine model: DMI board/product on Linux, hw.model on macOS.
    if [[ $os == mac ]]; then
      model=$(sysctl -n hw.model 2>/dev/null)
    else
      local vendor=""
      [[ -r /sys/class/dmi/id/sys_vendor ]] && vendor=$(</sys/class/dmi/id/sys_vendor)
      [[ -r /sys/class/dmi/id/product_name ]] && model=$(</sys/class/dmi/id/product_name)
      vendor=${vendor%% *}
      model="${vendor} ${model}"
      model=${model# }
      model=${model% }
    fi
  fi

  # --- Wordmark -------------------------------------------------------------
  local -a logo logo_colors

  if [[ $os == mac ]]; then
    logo=(
      "                    'c."
      "                 ,xNMM."
      "               .OMMMMo"
      "               OMMM0,"
      "     .;loddo:' loolloddol;."
      "   cKMMMMMMMMMMNWMMMMMMMMMM0:"
      " .KMMMMMMMMMMMMMMMMMMMMMMMWd."
      " XMMMMMMMMMMMMMMMMMMMMMMMX."
      ";MMMMMMMMMMMMMMMMMMMMMMMM:"
      ":MMMMMMMMMMMMMMMMMMMMMMMM:"
      ".MMMMMMMMMMMMMMMMMMMMMMMMX."
      " kMMMMMMMMMMMMMMMMMMMMMMMMWd."
      " .XMMMMMMMMMMMMMMMMMMMMMMMMMMk"
      "  .XMMMMMMMMMMMMMMMMMMMMMMMMK."
      "    kMMMMMMMMMMMMMMMMMMMMMMd"
      "     ;KMMMMMMMWXXWMMMMMMMk."
      "       .cooc,.    .,coo:."
    )
    logo_colors=(
      "$APPLE_GREEN"  "$APPLE_GREEN"  "$APPLE_GREEN"  "$APPLE_GREEN"
      "$APPLE_GREEN"  "$APPLE_GREEN"
      "$APPLE_YELLOW" "$APPLE_YELLOW"
      "$APPLE_ORANGE" "$APPLE_ORANGE"
      "$APPLE_RED"    "$APPLE_RED"
      "$APPLE_PURPLE" "$APPLE_PURPLE"
      "$APPLE_BLUE"   "$APPLE_BLUE"   "$APPLE_BLUE"
    )
  elif [[ $os == arch ]]; then
    logo=(
      '                   -`'
      '                  .o+`'
      '                 `ooo/'
      '                `+oooo:'
      '               `+oooooo:'
      '               -+oooooo+:'
      '             `/:-:++oooo+:'
      '            `/++++/+++++++:'
      '           `/++++++++++++++:'
      '          `/+++ooooooooooooo/`'
      '         ./ooosssso++osssssso+`'
      '        .oossssso-````/ossssss+`'
      '       -osssssso.      :ssssssso.'
      '      :osssssss/        osssso+++.'
      '     /ossssssss/        +ssssooo/-'
      '   `/ossssso+/:-        -:/+osssso+-'
      '  `+sso+:-`                 `.-/+oso:'
      ' `++:.                           `-/+'
      ' .`                                 `/'
    )
    logo_colors=()
    for (( i = 1; i <= ${#logo[@]}; i++ )); do
      logo_colors+=( "$ARCH_BLUE" )
    done
  else
    logo=()
    logo_colors=()
  fi

  # --- Greeting card --------------------------------------------------------
  local accent quote
  if [[ $os == arch ]]; then
    accent=$ARCH_BLUE
    quote="“Simplicity is prerequisite for reliability.”"
  else
    accent=$MAUVE
    quote="“Think different.”"
  fi

  local -a info
  info=(
    "${B}${TXT}${tgreet}, ${accent}${name}${R}"
    "${DIM}────────────────────────────${R}"
    "${SUB}${user}@${host}${R}"
    "${TXT}${os_label}${DIM} · ${SUB}${arch}${R}"
    "${DIM}kernel ${SUB}${kernel}${R}"
  )
  [[ -n $model ]] && info+=("${DIM}model  ${SUB}${model}${R}")
  info+=(
    "${SUB}zsh ${ZSH_VERSION}${DIM} · ${SUB}${term_label}${R}"
    "${DIM}up ${SUB}${up}${R}"
    "${DIM}${now}${R}"
  )

  if [[ -n $cpu || -n $gpu || -n $mem || -n $disk || -n $disp ]]; then
    info+=("${DIM}────────────────────────────${R}")
    [[ -n $cpu  ]] && info+=("${DIM}cpu ${R} ${SUB}${cpu}${R}")
    [[ -n $gpu  ]] && info+=("${DIM}gpu ${R} ${SUB}${gpu}${R}")
    [[ -n $mem  ]] && info+=("${DIM}ram ${R} ${SUB}${mem}${R}")
    [[ -n $disk ]] && info+=("${DIM}disk${R} ${SUB}${disk}${R}")
    [[ -n $disp ]] && info+=("${DIM}disp${R} ${SUB}${disp}${R}")
  fi

  info+=(
    ""
    "${I}${DIM}${quote}${R}"
  )

  # --- Layout: side-by-side, stacked, or compact ---------------------------
  local cols=${GREETING_COLS:-${COLUMNS:-0}}
  if (( cols == 0 )); then
    cols=$(tput cols 2>/dev/null || print -n 80)
    [[ $cols == <-> ]] || cols=80
  fi

  local w=0
  for line in "${logo[@]}"; do
    (( ${#line} > w )) && w=${#line}
  done

  # Width of the widest visible (ANSI-stripped) detail line, plus indent.
  local info_w=0
  for line in "${info[@]}"; do
    plain=${line//$'\e'\[[0-9;]#m/}
    (( ${#plain} + 2 > info_w )) && info_w=$(( ${#plain} + 2 ))
  done

  local art_rows=${#logo[@]}

  if (( art_rows > 0 && cols >= w + 6 + info_w )); then
    # Full lockup: logo on the left, details on the right. Iterate over the
    # taller of the two so extra detail lines are not truncated.
    local rows=$(( art_rows > ${#info[@]} ? art_rows : ${#info[@]} ))
    for (( i = 1; i <= rows; i++ )); do
      printf -v left '%-*s' $(( w + 6 )) "${logo[$i]}"
      printf '%s%s%s%s\n' "${logo_colors[$i]}" "$left" "$R" "${info[$i]}"
    done
  elif (( art_rows > 0 && cols >= w && cols >= info_w )); then
    # Narrow pane: logo above the card.
    for (( i = 1; i <= art_rows; i++ )); do
      printf '%s%s%s\n' "${logo_colors[$i]}" "${logo[$i]}" "$R"
    done
    print
    for line in "${info[@]}"; do
      if [[ -n $line ]]; then
        printf '  %s\n' "$line"
      else
        print
      fi
    done
  else
    # Tiny pane: one-line greeting with the OS glyph.
    local icon
    if [[ $os == mac ]]; then
      icon=$''
    elif [[ $os == arch ]]; then
      icon=$''
    else
      icon='>'
    fi
    print
    print -r -- "  ${accent}${icon}${R}  ${B}${TXT}${tgreet}, ${accent}${name}${R}"
    print -r -- "  ${SUB}${os_label}${R}  ${DIM}·${R}  ${DIM}up ${up}${R}"
  fi
}

__os_greeting
unfunction __os_greeting
