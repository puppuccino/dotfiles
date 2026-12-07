#!/bin/bash -xeu
# neovim をインストールする (Ubuntu/Debian: apt, macOS: Homebrew)
case "$(uname -s)" in
    Linux)
        sudo apt-get update
        sudo apt-get -y install neovim
        ;;
    Darwin)
        brew install neovim
        ;;
    *)
        echo "[ERROR] unsupported OS: $(uname -s)"
        exit 1
        ;;
esac
nvim --version | head -n 1
