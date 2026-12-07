#!/bin/bash -xeu
# zsh 本体をインストールする (Ubuntu/Debian: apt, macOS: Homebrew)
if type zsh >/dev/null 2>&1; then
    echo "zsh is already installed: $(zsh --version)"
    exit 0
fi

case "$(uname -s)" in
    Linux)
        sudo apt-get update
        sudo apt-get -y install zsh
        ;;
    Darwin)
        brew install zsh
        ;;
    *)
        echo "[ERROR] unsupported OS: $(uname -s)"
        exit 1
        ;;
esac
