# Powerlevel10k Instant Prompt
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${USER}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${USER}.zsh"
fi

# Framework Initialization Exports
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="powerlevel10k/powerlevel10k"

# Built-in Automation Plugins
plugins=(git docker)

source $ZSH/zsh.sh

# User Development Bindings
export PATH=$HOME/bin:/usr/local/bin:$PATH
alias k="kubectl"
alias ddev="cd $HOME/dev"

# Local Custom Environments Injection Hook
if [ -f "$HOME/.zshrc.local" ]; then
    source "$HOME/.zshrc.local"
fi

# Bind Theme Custom Configuration Block
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh