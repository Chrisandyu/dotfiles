# zsh: oh-my-zsh plugins, starship prompt, pfetch on open

export EDITOR=micro
HISTFILE=~/.zsh_history

ZSH=~/.oh-my-zsh
plugins=(git sudo zsh-256color zsh-autosuggestions zsh-syntax-highlighting)
source $ZSH/oh-my-zsh.sh

export STARSHIP_CONFIG=~/.config/starship/starship.toml # one-line prompt
eval "$(starship init zsh)"

# ctrl+arrows jump words, home/end/delete
bindkey "^[[1;5C" forward-word
bindkey "^[[1;5D" backward-word
bindkey '\e[H' beginning-of-line
bindkey '\e[F' end-of-line
bindkey "^[[3~" delete-char

alias c=clear
alias fastfetch='fastfetch --logo-type kitty'

pfetch
