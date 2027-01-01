# shellcheck shell=bash
#
# files.sh - the files of a configuration (not run on its own).

# copies each file of SRC to the same path in DST. A theme is a single thing: its directory is
# replaced whole, so nothing of an older version stays
put_tree() {   # SRC DST
  local path
  [ -d "$1" ] || return 0
  while read -r path; do
    if [ -d "$1/$path" ]; then
      sudo mkdir -p "$(dirname "$2/$path")"
      sudo rm -rf "${2:?}/$path"
      sudo cp -dR "$1/$path" "$2/$path" || die "Directory $2/$path: it could not be copied"
      result "Directory $2/$path"
    else
      put "$1/$path" "$2/$path"
    fi
  done < <(find "$1" \( -path '*/themes/*' -o -path '*/icons/*' \) -prune -printf '%P\n' -o -type f -printf '%P\n' | sort)
}

put_configuration() {   # DIRECTORY
  msg "$(basename "$1")"
  put_tree "$1/etc" /etc
  put_tree "$1/usr" /usr
  put_tree "$1/etc/skel" "$HOME"
  put_tree "$1/home" "$HOME"
}
