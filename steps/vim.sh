# shellcheck shell=bash
#
# vim.sh - the plugins of vim (not run on its own).

install_vim_plugins() {
  local plugin
  msg "Downloading the vim plugins (vim-plug)"
  # vim-plug downloads in parallel with jobs, which do not progress in ex mode
  # (vim -es): run normal vim inside a pseudo-terminal (script, from util-linux)
  (cd "$HOME" && timeout 900 env --unset=DISPLAY TERM=xterm-256color \
      script -qefc "vim -N -i NONE -u '$HOME/.vimrc' +PlugInstall +qall" /dev/null </dev/null >/dev/null 2>&1) ||
    fail "Vim-plug: it did not finish (open vim and run :PlugInstall)"
  while read -r plugin; do
    if [ -n "$(ls "$HOME/.vim/bundle/$plugin" 2>/dev/null)" ]; then
      result "Vim plugin $plugin"
    else
      fail "Vim plugin $plugin: it could not be downloaded (open vim and run :PlugInstall)"
    fi
  done < <(sed -n "s|^Plug '[^/]*/\([^']*\)'.*|\1|p" "$HOME/.vimrc")
}
