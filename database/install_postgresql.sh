#!/bin/sh
set -eu

if ! command -v brew >/dev/null 2>&1; then
    printf '%s\n' 'Homebrew is required. Install it and make sure brew is on your PATH.' >&2
    exit 1
fi

brew install postgresql@17

postgresql_prefix=$(brew --prefix postgresql@17)
postgresql_bin="$postgresql_prefix/bin"

"$postgresql_bin/initdb" --version
"$postgresql_bin/pg_ctl" --version

zshrc="$HOME/.zshrc"
quoted_bin=$(printf '%s\n' "$postgresql_bin" | sed 's/[\\`"$]/\\&/g')
printf '\nexport PATH="%s:$PATH"\n' "$quoted_bin" >> "$zshrc"
