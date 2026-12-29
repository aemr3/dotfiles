# Source ~/.bashrc for login shells so PATH, mise, and interactive zsh handoff run on login.
if [ -f "$HOME/.bashrc" ]; then
  . "$HOME/.bashrc"
fi
