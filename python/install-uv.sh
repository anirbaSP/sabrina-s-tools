#!/bin/sh
set -eu

usage() {
    printf '%s\n' 'Usage: install-uv.sh [UV_VERSION]' \
        'Reuse an existing uv or install it from Astral.' \
        'Pass a version such as 0.13.12 to install that exact release.' \
        'Set UV_INSTALL_DIR to override the default $HOME/.local/bin.'
}

case "${1:-}" in
    -h|--help) usage; exit 0 ;;
esac
if [ "$#" -gt 1 ]; then
    usage >&2
    exit 2
fi

version=${1:-}
installer_url=https://astral.sh/uv/install.sh
if [ -n "$version" ]; then
    if ! printf '%s\n' "$version" | grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+$'; then
        printf '%s\n' 'Use a uv version in MAJOR.MINOR.PATCH format.' >&2
        exit 2
    fi
    installer_url="https://astral.sh/uv/$version/install.sh"
fi

install_dir=${UV_INSTALL_DIR:-"$HOME/.local/bin"}
uv_path="$install_dir/uv"
install_needed=true
if [ -x "$uv_path" ]; then
    if [ -z "$version" ]; then
        install_needed=false
    else
        installed_version=$("$uv_path" --version)
        case "$installed_version" in
            "uv $version"|"uv $version "*) install_needed=false ;;
        esac
    fi
elif [ -z "$version" ] && [ -z "${UV_INSTALL_DIR:-}" ] && command -v uv >/dev/null 2>&1; then
    exec uv --version
fi

if [ "$install_needed" = true ]; then
    installer=$(mktemp "${TMPDIR:-/tmp}/uv-install.XXXXXX")
    trap 'rm -f "$installer"' 0
    trap 'exit 1' HUP INT TERM
    curl --proto '=https' --proto-redir '=https' --tlsv1.2 -fsSL "$installer_url" -o "$installer"
    UV_INSTALL_DIR="$install_dir" UV_NO_MODIFY_PATH=1 sh "$installer"
fi

"$uv_path" --version
case ":${PATH:-}:" in
    *":$install_dir:"*)
        if [ "$(command -v uv || true)" != "$uv_path" ]; then
            printf 'Put %s first in PATH to use this copy of uv.\n' "$install_dir" >&2
        fi
        ;;
    *)
        printf '%s is missing from PATH.\n' "$install_dir" >&2
        if [ "$install_dir" = "$HOME/.local/bin" ]; then
            printf '%s\n' 'Run this in your shell or add it to ~/.zshrc:' \
                '  export PATH="$HOME/.local/bin:$PATH"' >&2
        else
            printf 'Put %s first in PATH to use this copy of uv.\n' "$install_dir" >&2
        fi
        ;;
esac
