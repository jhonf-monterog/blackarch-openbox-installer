# shellcheck shell=bash
#
# lxdm.sh - the login screen (not run on its own).

# if another one (gdm, sddm, lightdm...) is enabled, it is disabled and LXDM takes its place
enable_lxdm() {
  local link=/etc/systemd/system/display-manager.service current=""
  msg "LXDM"
  if [ -L "$link" ]; then current="$(basename "$(readlink -f "$link")")"; fi
  if [ -n "$current" ] && [ "$current" != lxdm.service ]; then
    sudo systemctl disable "$current" >/dev/null 2>&1 || sudo rm -f "$link"
    result "Service $current disabled: LXDM replaces it (from the next boot)"
  fi
  if sudo systemctl enable lxdm.service; then
    result "Service lxdm.service"
  else
    fail "Service lxdm.service: systemd could not enable it"
  fi
}
