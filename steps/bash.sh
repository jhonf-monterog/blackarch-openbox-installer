# shellcheck shell=bash
#
# bash.sh - bash for root, who does not have a home from /etc/skel (not run on its own).

configure_root_bash() {
  msg "bash for root"
  put /etc/skel/.bashrc /root/.bashrc
  # Arch gives users a .bash_profile that reads .bashrc, but not root
  put /etc/skel/.bash_profile /root/.bash_profile
}
