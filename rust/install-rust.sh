#!/bin/sh
set -eu

usage() {
    printf '%s\n' 'Usage: install-rust.sh' \
        'Install the stable Rust toolchain and set it as the rustup default.' \
        'Append the Rust PATH entry to ~/.zshrc on every successful run.'
}

case "$#" in
    0) ;;
    1)
        case "$1" in
            -h|--help) usage; exit 0 ;;
        esac
        usage >&2
        exit 2
        ;;
    *) usage >&2; exit 2 ;;
esac

cargo_home=${CARGO_HOME:-"$HOME/.cargo"}
rustup_path="$cargo_home/bin/rustup"

if [ ! -x "$rustup_path" ]; then
    if command -v rustup >/dev/null 2>&1; then
        rustup_path=$(command -v rustup)
    else
        installer=$(mktemp "${TMPDIR:-/tmp}/rust-install.XXXXXX")
        trap 'rm -f "$installer"' 0
        trap 'exit 1' HUP INT TERM
        curl --proto '=https' --proto-redir '=https' --tlsv1.2 -fsSL \
            https://sh.rustup.rs -o "$installer"
        sh "$installer" -y --default-toolchain none --no-modify-path
    fi
fi

"$rustup_path" default stable
"$rustup_path" run stable rustc --version
"$rustup_path" run stable cargo --version

printf '\n%s\n' 'export PATH="${CARGO_HOME:-$HOME/.cargo}/bin:$PATH"' >> "$HOME/.zshrc"
