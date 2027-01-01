# shellcheck shell=bash
#
# pcmanfm.sh - the file manager (not run on its own).

# set KEY=VALUE in [SECTION] of an ini file, which is created if missing; the
# other keys and sections stay as they are
ini_set() {   # FILE SECTION KEY VALUE
  local file=$1 section=$2 key=$3 value=$4 tmp
  tmp="$(mktemp)"
  if [ -f "$file" ]; then
    awk -v sec="[$section]" -v k="$key" -v v="$value" '
      # blank lines inside the section wait, so the key goes before them
      function flush() { while (blank > 0) { print ""; blank-- } }
      /^[ \t]*$/ && insec { blank++; next }
      /^[ \t]*\[.*\][ \t]*$/ {
        if (insec && !done) { print k "=" v; done = 1 }
        flush(); insec = ($1 == sec); print; next
      }
      insec && $0 ~ ("^[ \t]*" k "[ \t]*=") { flush(); if (!done) { print k "=" v; done = 1 }; next }
      { flush(); print }
      END {
        if (!done) { if (!insec) print "\n" sec; print k "=" v }
        flush()
      }' "$file" > "$tmp"
  else
    printf '[%s]\n%s=%s\n' "$section" "$key" "$value" > "$tmp"
  fi
  put "$tmp" "$file"
  rm -f "$tmp"
}

# pcmanfm opens folders in the detailed list view. Its defaults in /etc/xdg/pcmanfm
# come with the package and are replaced on every upgrade, so the setting goes to
# the user's pcmanfm.conf, which overrides them (and to /etc/skel for new users)
set_pcmanfm() {
  local home
  msg "pcmanfm"
  for home in /etc/skel "$HOME"; do
    ini_set "$home/.config/pcmanfm/default/pcmanfm.conf" ui view_mode list
  done
}
