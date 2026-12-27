#!/data/data/com.termux/files/usr/bin/bash
# Shared UI helpers, colors, banner, loading screens, and animations (v1.1.3)

export RED='\033[0;31m'
export GREEN='\033[0;32m'
export YELLOW='\033[1;33m'
export BLUE='\033[0;34m'
export MAGENTA='\033[0;35m'
export CYAN='\033[0;36m'
export WHITE='\033[1;37m'
export DIM='\033[2m'
export BOLD='\033[1m'
export NC='\033[0m'

print_banner() {
  clear
  echo -e "${CYAN}╔══════════════════════════════════════════════════════╗${NC}"
  echo -e "${CYAN}║${WHITE}          TERMUX SHIZUKU TOOLKIT  v1.1.3             ${CYAN}║${NC}"
  echo -e "${CYAN}║${MAGENTA}      No-Root Android Utility Suite (via rish)       ${CYAN}║${NC}"
  echo -e "${CYAN}╚══════════════════════════════════════════════════════╝${NC}"
  echo -e "${YELLOW}  Author:${NC} johntezali56@gmail.com"
  echo ""
}

log_info()    { echo -e "${CYAN}[INFO]${NC} $1"; }
log_success() { echo -e "${GREEN}[OK]${NC}   $1"; }
log_warn()    { echo -e "${YELLOW}[WARN]${NC} $1"; }
log_error()   { echo -e "${RED}[ERR]${NC}  $1"; }

loading_screen() {
  local label="${1:-Initializing deep cache cleaning through Shizuku rish...}"
  local bars=(
    "${RED}███${NC}${DIM}░░░░░░░░░░░░░░░░░░░░░░░░░${NC}"
    "${YELLOW}███████${NC}${DIM}░░░░░░░░░░░░░░░░░░░░░${NC}"
    "${GREEN}████████████${NC}${DIM}░░░░░░░░░░░░░░░░${NC}"
    "${CYAN}██████████████████${NC}${DIM}░░░░░░░░░░${NC}"
    "${MAGENTA}████████████████████████${NC}${DIM}░░░░${NC}"
    "${GREEN}████████████████████████████${NC}"
  )

  log_info "$label"
  for i in 0 1 2 3 4 5; do
    local pct=$(( (i + 1) * 100 / 6 ))
    local pulse="⚡"
    if [ $((i % 2)) -eq 1 ]; then pulse="✦"; fi
    printf "\r${CYAN}[LOADING]${NC} ${bars[$i]} ${WHITE}%3d%%${NC} ${MAGENTA}%s${NC}" "$pct" "$pulse"
    sleep 0.12
  done
  echo ""
}

# Per-app animated 0% -> 100% progress bar
app_clear_animation() {
  local pkg="$1"
  local idx="$2"
  local tot="$3"
  local frames=('⠋' '⠙' '⠹' '⠸' '⠼' '⠴' '⠦' '⠧' '⠇' '⠏')
  local width=22

  echo -e "${MAGENTA}┌─[${WHITE}${idx}/${tot}${MAGENTA}]${NC} ${CYAN}Initializing:${NC} ${WHITE}${pkg}${NC}"
  for step in 10 25 45 65 82 95 100; do
    local filled=$(( step * width / 100 ))
    local empty=$(( width - filled ))
    local spin="${frames[$(( (step / 10) % 10 ))]}"
    local bar=""
    for ((i=0; i<filled; i++)); do
      if [ "$step" -lt 40 ]; then
        bar+="${RED}▰${NC}"
      elif [ "$step" -lt 80 ]; then
        bar+="${YELLOW}▰${NC}"
      else
        bar+="${GREEN}▰${NC}"
      fi
    done
    for ((i=0; i<empty; i++)); do
      bar+="${DIM}▱${NC}"
    done
    printf "\r${MAGENTA}│${NC} ${CYAN}%s${NC} ${DIM}Clearing cache...${NC} %b ${WHITE}%3d%%${NC}" "$spin" "$bar" "$step"
    sleep 0.04
  done
  echo ""
}

sweep_wave_anim() {
  local pkg="$1"
  local glyphs=("·" "✦" "⚡" "✧" "»" "✓")
  local out=""
  for g in "${glyphs[@]}"; do
    out+="${CYAN}${g}${NC} "
  done
  echo -e "${MAGENTA}[WAVE]${NC} ${out}${DIM}[NEXT APP]${NC} ${WHITE}${pkg}${NC}"
}

pause_prompt() {
  echo ""
  read -rp "$(echo -e "${MAGENTA}Press Enter to continue...${NC}")" _
}
