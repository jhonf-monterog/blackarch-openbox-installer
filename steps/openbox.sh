# shellcheck shell=bash disable=SC2154  # install.sh has the variables
#
# openbox.sh - the menu of Openbox (not run on its own).

# the menu has the tools of /opt/apps
make_menu() {
  local file menu
  msg "Menu of Openbox"
  menu="$(mktemp)"
  python3 -I "$CONFIGS/blackarch-config-openbox/scripts/menu.py" > "$menu" || die "Menu of Openbox: it could not be made"
  put "$menu" /etc/xdg/openbox/menu.xml
  rm -f "$menu"
  # Openbox reads ~/.config/openbox/rc.xml and menu.xml instead of the ones in
  # /etc/xdg/openbox/ (obconf-qt writes rc.xml there when a setting is changed):
  # they are removed so the BlackArch configuration is the one in use
  for file in rc.xml menu.xml; do
    [ -f "$HOME/.config/openbox/$file" ] || continue
    rm -f "$HOME/.config/openbox/$file"
    result "Removal of $HOME/.config/openbox/$file, which Openbox read instead of /etc/xdg/openbox/$file"
  done
}

# if the user is in an Openbox session, it reads the new menu and theme
reload_openbox() {
  [ -n "${DISPLAY:-}" ] && pgrep -x -u "$(id -u)" openbox >/dev/null 2>&1 || return 0
  if openbox --reconfigure; then result "Reload of the Openbox menu"; fi
}
