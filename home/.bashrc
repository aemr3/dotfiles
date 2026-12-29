# Enable Homebrew prefix (works with standalone mise brew: packages and full Homebrew)
if [[ "$OSTYPE" == "darwin"* ]]; then
  export HOMEBREW_PATH="/opt/homebrew"
elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
  export HOMEBREW_PATH="/home/linuxbrew/.linuxbrew"
fi
if [[ -n "${HOMEBREW_PATH:-}" ]]; then
  if [[ -x "$HOMEBREW_PATH/bin/brew" ]]; then
    eval "$("$HOMEBREW_PATH/bin/brew" shellenv)"
  elif [[ -d "$HOMEBREW_PATH/bin" ]]; then
    export PATH="$HOMEBREW_PATH/bin:$HOMEBREW_PATH/sbin:$PATH"
  fi
fi

export PATH="$HOME/.local/bin:$PATH"

# Hand off interactive login bash shells (e.g. non-sudo Linux logins) to zsh.
if [[ $- == *i* ]] && shopt -q login_shell && [[ -z "${ZSH_VERSION:-}" ]] && command -v zsh &>/dev/null; then
  exec zsh -l
fi

# Activate mise when staying in bash (non-interactive shells use shims)
if command -v mise &>/dev/null; then
  if [[ $- == *i* ]]; then
    eval "$(mise activate bash)"
  else
    eval "$(mise activate bash --shims)"
  fi
fi
