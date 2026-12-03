#!/bin/sh
set -eu

case "${1:-}" in
    -h|--help)
        printf '%s\n' 'Usage: install-python.sh [PYTHON_VERSION ...]' \
            'Install Python versions with uv, bootstrapping uv if needed.' \
            'Defaults to Python 3.12. Example: install-python.sh 3.12 3.13'
        exit 0
        ;;
esac
if [ "$#" -eq 0 ]; then
    set -- 3.12
fi

uv_path="${UV_INSTALL_DIR:-"$HOME/.local/bin"}/uv"
if [ ! -x "$uv_path" ]; then
    if command -v uv >/dev/null 2>&1; then
        uv_path=$(command -v uv)
    else
        script_dir=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
        "$script_dir/install-uv.sh"
    fi
fi

export UV_SYSTEM_CERTS="${UV_SYSTEM_CERTS:-true}"
exec "$uv_path" python install -- "$@"
