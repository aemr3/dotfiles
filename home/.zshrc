# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi


# Enable Homebrew prefix (works with standalone mise brew: packages and full Homebrew)
if [[ "$OSTYPE" == "darwin"* ]]; then
  OS="macos"
  export HOMEBREW_PATH="/opt/homebrew"
elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
  OS="linux"
  export HOMEBREW_PATH="/home/linuxbrew/.linuxbrew"
fi
export HOMEBREW_CASK_OPTS="--appdir=/Applications"
if [[ -x "$HOMEBREW_PATH/bin/brew" ]]; then
  eval "$("$HOMEBREW_PATH/bin/brew" shellenv)"
elif [[ -d "$HOMEBREW_PATH/bin" ]]; then
  export PATH="$HOMEBREW_PATH/bin:$HOMEBREW_PATH/sbin:$PATH"
fi

# Ensure ~/.local/bin is on PATH before activating mise (default curl installer location)
export PATH="$HOME/.local/bin:$PATH"

# Activate oh-my-zsh
if [[ -o interactive ]]; then
  export ZSH=$HOME/.oh-my-zsh
  ZSH_THEME="powerlevel10k/powerlevel10k"
  plugins=(git macos docker docker-compose kubectl ssh zsh-autosuggestions zsh-syntax-highlighting)
  source $ZSH/oh-my-zsh.sh
  [[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh
fi

# Include cargo-installed binaries if present
[[ -d "$HOME/.cargo/bin" ]] && export PATH="$HOME/.cargo/bin:$PATH"

# Pnpm setup
export PNPM_HOME=~/.pnpm
export PATH=$PATH:~/.pnpm

# bun completions
[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"

# Activate gcloud sdk completions if installed under Homebrew prefix
if [ -f "$HOMEBREW_PATH/share/google-cloud-sdk/path.zsh.inc" ]; then
  . "$HOMEBREW_PATH/share/google-cloud-sdk/path.zsh.inc"
fi
if [ -f "$HOMEBREW_PATH/share/google-cloud-sdk/completion.zsh.inc" ]; then
  . "$HOMEBREW_PATH/share/google-cloud-sdk/completion.zsh.inc"
fi

# Aliases
alias vnc='function __vnc() { socat TCP-LISTEN:$1,reuseaddr EXEC:"ssh -p3422 root@$2 \"sudo socat STDIO UNIX-CONNECT:/run/vnc/$3.sock\""; unset -f __vnc; }; __vnc'
alias forward-local='function __forwardLocal() { ssh -N -L $1:127.0.0.1:$2 $3 `[ -n"$4" ] && echo $4`; unset -f __forwardLocal; }; __forwardLocal'
alias forward-remote='function __forwardRemote() { ssh -N -R $1:127.0.0.1:$2 $3 `[ -n"$4" ] && echo $4`; unset -f __forwardRemote; }; __forwardRemote'
alias k='kubectl'
alias kt='kubetail'
alias vim='nvim'
alias v='nvim'

# Functions
transfer() {
  if [ $# -eq 0 ]; then echo -e "No arguments specified. Usage:\necho transfer /tmp/test.md\ncat /tmp/test.md | transfer test.md"; return 1; fi
  tmpfile=$( mktemp -t transferXXX ); if tty -s; then basefile=$(basename "$1" | sed -e 's/[^a-zA-Z0-9._-]/-/g'); curl --progress-bar --upload-file "$1" "https://transfer.sh/$basefile" >> $tmpfile; else curl --progress-bar --upload-file "-" "https://transfer.sh/$1" >> $tmpfile ; fi; cat $tmpfile; rm -f $tmpfile;
}
nsenter() {
  if [ $# -eq 0 ]; then echo -e "No arguments specified. Usage:\nnsenter <host-name> <namespace> <container-name>"; return 1; fi
  if [ $# -eq 1 ]; then
    set -- "$1" default nsenter
  fi
  kubectl run $3 --restart=Never -n $2 --rm -it --image overriden --overrides "{
    \"spec\": {
      \"hostPID\": true,
      \"hostNetwork\": true,
      \"nodeSelector\": { \"kubernetes.io/hostname\": \"$1\" },
      \"tolerations\": [{
          \"operator\": \"Exists\"
      }],
      \"containers\": [
        {
          \"name\": \"nsenter\",
          \"image\": \"alexeiled/nsenter\",
          \"command\": [
            \"/nsenter\", \"--all\", \"--target=1\", \"--\", \"su\", \"-\"
          ],
          \"stdin\": true,
          \"tty\": true,
          \"securityContext\": {
            \"privileged\": true
          },
          \"resources\": {
            \"requests\": {
              \"cpu\": \"10m\"
            }
          }
        }
      ]
    }
  }" --attach "$@"
}

# zsh history
unsetopt share_history
setopt inc_append_history
setopt no_share_history
setopt hist_find_no_dups
setopt hist_ignore_all_dups
export HISTSIZE=999999999
export SAVEHIST=$HISTSIZE

# Custom exports
export LANG=en_US.UTF-8
export LC_ALL=en_US.UTF-8
export EDITOR=nvim
export PATH=$HOME/.bun/bin:$PATH
export PATH=${KREW_ROOT:-$HOME/.krew}/bin:$PATH
export PATH=$PATH:$HOME/.docker/bin
export PATH=$PATH:$HOME/.lmstudio/bin
export GOBIN=$HOME/.local/bin
if [ -d ~/Library ]; then
  export PATH=$PATH:~/Library/Android/sdk/platform-tools
  export ANDROID_HOME=~/Library/Android/sdk
  export ANDROID_SDK_ROOT=~/Library/Android/sdk
fi
if [ -d $HOME/superset ]; then
  export PATH="$HOME/superset/bin:$PATH"
fi
if [ -d $HOME/.opencode ]; then
  export PATH="$HOME/.opencode/bin:$PATH"
fi
export NODE_OPTIONS="--experimental-sqlite"

# Key bindings
bindkey -e
bindkey '^[[1;3C' forward-word
bindkey '^[[1;3D' backward-word

# Load mise last so mise-managed tool paths take precedence over other PATH entries
if command -v mise &>/dev/null; then
  if [[ -o interactive ]]; then
    eval "$(mise activate zsh)"
  else
    eval "$(mise activate zsh --shims)"
  fi
fi
