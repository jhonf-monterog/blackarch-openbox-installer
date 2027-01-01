# shellcheck shell=bash
#
# gtk.sh - the settings of the GTK 4 applications and the fonts (not run on its own).

update_gtk() {
  local profile=/etc/dconf/profile/user
  msg "GTK and fonts"
  # the profile that reads /etc/dconf/db/local.d, where blackarch-config-gtk has its settings
  sudo mkdir -p "${profile%/*}"
  [ -f "$profile" ] || echo 'user-db:user' | sudo tee "$profile" >/dev/null
  grep -q '^system-db:local$' "$profile" || echo 'system-db:local' | sudo tee -a "$profile" >/dev/null
  sudo dconf update
  result "Settings of the GTK 4 applications (dconf)"
  sudo fc-cache -f >/dev/null
  result "Font cache"
}
