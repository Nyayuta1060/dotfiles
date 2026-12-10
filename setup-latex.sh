#!/usr/bin/env bash
set -euo pipefail

apt_packages=(latexmk texlive-latex-recommended texlive-luatex texlive-lang-japanese)

usage() {
  printf '%s\n' 'Usage: ./setup-latex.sh [--dry-run]' \
    'Install LuaLaTeX, latexmk, and Japanese TeX support on Ubuntu 26.04.'
}

if (($# > 1)); then
  usage >&2
  exit 2
fi

case "${1-}" in
  "") ;;
  --dry-run)
    printf '%s\n' 'sudo apt-get update'
    printf 'sudo apt-get install --no-install-recommends -y %s\n' "${apt_packages[*]}"
    exit 0
    ;;
  -h|--help)
    usage
    exit 0
    ;;
  *)
    usage >&2
    exit 2
    ;;
esac

. /etc/os-release
if [[ "${ID:-}:${VERSION_ID:-}" != ubuntu:26.04 ]]; then
  printf '%s\n' 'LaTeX package setup requires Ubuntu 26.04.' >&2
  exit 1
fi

sudo apt-get update
sudo apt-get install --no-install-recommends -y "${apt_packages[@]}"
