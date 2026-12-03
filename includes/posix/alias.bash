#!/usr/bin/env bash

function find() {
    local distribution
    distribution=$(lsb_release --short -i) || return

    case "$distribution" in
        Fedora) fd "$@" ;;
        Ubuntu) fdfind "$@" ;;
        *) printf 'Unsupported distribution: %s\n' "$distribution" >&2; return 1 ;;
    esac
}

function cat() {
    local distribution
    distribution=$(lsb_release --short -i) || return

    case "$distribution" in
        Fedora) bat --theme="Monokai Extended Light" "$@" ;;
        Ubuntu) batcat --theme="Monokai Extended Light" "$@" ;;
        *) printf 'Unsupported distribution: %s\n' "$distribution" >&2; return 1 ;;
    esac
}

function lechat() {
    vibe "$@"
}
