# ~/.bashrc

[[ $- != *i* ]] && return

source ~/.config/bash/rc

show-logo

# Hermes Agent command
case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) export PATH="$HOME/.local/bin:$PATH" ;; esac
