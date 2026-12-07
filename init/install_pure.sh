#!/bin/bash -xeu
# pure プロンプト (https://github.com/sindresorhus/pure) を手動インストールする
# zshrc は ~/.zsh/pure を fpath に追加して読み込む
PURE_DIR="$HOME/.zsh/pure"

if [ -d "$PURE_DIR/.git" ]; then
    git -C "$PURE_DIR" pull --ff-only
else
    mkdir -p "$HOME/.zsh"
    git clone https://github.com/sindresorhus/pure.git "$PURE_DIR"
fi
