if [ -n "${BASH_VERSION:-}" ] && [ -r "${CONDA_PREFIX:-}/share/bash-completion/completions/varigraph" ]; then
    . "$CONDA_PREFIX/share/bash-completion/completions/varigraph"
fi
