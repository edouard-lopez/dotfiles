#!/usr/bin/env bash

# Thanks to despian gist
# https://gist.github.com/enpinzolas/7a32ca2765a69f4d96e81eef711f78bc?permalink_comment_id=5876893#gistcomment-5876893
# Toggles a dropdown Alacritty window. Supports KDE (Wayland, kdotool) and X11 desktops such as Cinnamon (xdotool).
window_class="AlacrittyDrop"

# Pick the backend: kdotool on KDE, xdotool on X11 (Cinnamon, ...)
if [[ "${XDG_CURRENT_DESKTOP:-}" == *KDE* ]] && command -v kdotool >/dev/null; then
  backend=kde
elif [[ "${XDG_SESSION_TYPE:-}" == "x11" ]] && command -v xdotool >/dev/null; then
  backend=x11
else
  echo "No supported backend (need kdotool on KDE or xdotool on X11)" >&2
  exit 1
fi

find_window() {
  case "$backend" in
    kde) kdotool search --class "$window_class" 2>/dev/null | head -n1 ;;
    x11) xdotool search --class "$window_class" 2>/dev/null | head -n1 ;;
  esac
}

active_window() {
  case "$backend" in
    kde) kdotool getactivewindow 2>/dev/null | head -n1 ;;
    x11) xdotool getactivewindow 2>/dev/null | head -n1 ;;
  esac
}

window_is_minimized() {
  local target="$1"
  [[ -z "$target" ]] && return 1
  case "$backend" in
    kde) kdotool windowstate --is MINIMIZED "$target" >/dev/null 2>&1 ;;
    x11) xprop -id "$target" _NET_WM_STATE 2>/dev/null | grep -q '_NET_WM_STATE_HIDDEN' ;;
  esac
}

activate_window() {
  case "$backend" in
    kde) kdotool windowactivate "$1" ;;
    x11)
      # a sticky window keeps a "home" desktop and activating it switches back there:
      # re-home it on the current desktop first (this clears sticky, restored below)
      xdotool set_desktop_for_window "$1" "$(xdotool get_desktop)"
      xdotool windowmap "$1" 2>/dev/null
      xdotool windowactivate "$1"
      apply_x11_state "$1" 
      ;;
  esac
}

minimize_window() {
  case "$backend" in
    kde) kdotool windowminimize "$1" ;;
    x11) xdotool windowminimize "$1" ;;
  esac
}

# X11 has no window rules: set the EWMH state on the window instead
apply_x11_state() {
  command -v wmctrl >/dev/null || return 0
  local id
  id=$(printf '0x%08x' "$1")
  # wmctrl -b handles at most two properties per call
  wmctrl -i -r "$id" -b add,fullscreen,sticky
  wmctrl -i -r "$id" -b add,skip_pager,skip_taskbar
}

launch_alacritty() {
  # setsid --fork detaches cleanly so the script can exit immediately
  setsid -f alacritty --class "$window_class" \
    --option 'window.decorations="None"' \
    --option 'window.startup_mode="Fullscreen"' \
    >/dev/null 2>&1

  if [[ "$backend" == x11 ]]; then
    local window_id
    for _ in {1..20}; do
      window_id=$(find_window)
      [[ -n "$window_id" ]] && break
      sleep 0.1
    done
    [[ -n "$window_id" ]] && apply_x11_state "$window_id"
  fi
  return 0
}

toggle() {
  local window_id focused_window
  window_id=$(find_window)
  focused_window=$(active_window)

  if [[ -z "$window_id" ]]; then
    launch_alacritty
  elif window_is_minimized "$window_id"; then
    activate_window "$window_id"
  elif [[ "$window_id" == "$focused_window" ]]; then
    minimize_window "$window_id"
  else
    activate_window "$window_id"
  fi
}

toggle
