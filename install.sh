#!/usr/bin/env bash
#
# install.sh - the Openbox layer: Openbox with the BlackArch configuration on Arch Linux.
#
# The configurations are the forks of BlackArch's, submodules in configs/. Each one has its
# files as they go in the system, and adding one needs no change here:
#   etc/, usr/    to the same path
#   etc/skel/     also to the home of this user (Arch copies it to the one of each new user)
#   home/         only to the home of this user
# What is not copying a file is in steps/, a script for each program.
#
# blackarch-bootstrap runs it, as your user, after blackarch-packages-installer: the packages
# it configures (Openbox, LXDM, urxvt...) and the tools the menu opens (/opt/apps) come from
# there. It can be run again: that is how it is updated. The files it installs are replaced
# with the current ones.

set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIGS="$SCRIPT_DIR/configs"
# shellcheck source=/dev/null
. "${COMMON:?Run blackarch-bootstrap, which runs this module}"
. "$SCRIPT_DIR/steps/files.sh"
. "$SCRIPT_DIR/steps/openbox.sh"
. "$SCRIPT_DIR/steps/gtk.sh"
. "$SCRIPT_DIR/steps/pcmanfm.sh"
. "$SCRIPT_DIR/steps/lxdm.sh"
. "$SCRIPT_DIR/steps/bash.sh"
. "$SCRIPT_DIR/steps/vim.sh"

check_what_it_needs() {
  local config
  if ! pacman -Q openbox lxdm >/dev/null 2>&1 || [ ! -f /opt/apps/.lib/catalog.tsv ]; then
    die "Run blackarch-bootstrap: blackarch-packages-installer, which goes before, installs Openbox, LXDM and the tools the menu opens"
  fi
  for config in "$CONFIGS"/*; do
    [ -f "$config/README.md" ] || die "$config is empty: git -C $SCRIPT_DIR submodule update --init"
  done
}

check_what_it_needs
for config in "$CONFIGS"/*; do put_configuration "$config"; done
make_menu
update_gtk
set_pcmanfm
enable_lxdm
configure_root_bash
install_vim_plugins
reload_openbox
[ "$FAILED" -eq 0 ] || exit 2
