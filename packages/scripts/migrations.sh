#!/bin/bash

# dhms:summary=Run the pending migrations at the end of the install
# dhms:requires-sudo=true

DOTFILES_DIR="${DOTFILES_DIR:-$HOME/.dhmsDots}"
export PATH="$DOTFILES_DIR/bin:$PATH"

migrate-run
