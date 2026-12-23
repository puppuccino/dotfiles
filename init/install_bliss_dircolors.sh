#!/bin/bash -xeu
# ls の色テーマ bliss-dircolors (https://github.com/joshjon/bliss-dircolors) をインストールする
# zshrc は ~/.zsh/bliss-dircolors があれば読み込み、ls と補完候補の色に使う
BLISS_DIR="$HOME/.zsh/bliss-dircolors"

# macOS 標準の ls は LS_COLORS に対応していないので、GNU 版 (gls, gdircolors) を入れる
if [ "$(uname -s)" = "Darwin" ] && ! type gdircolors >/dev/null 2>&1; then
    brew install coreutils
fi

if [ -d "$BLISS_DIR/.git" ]; then
    git -C "$BLISS_DIR" pull --ff-only
else
    mkdir -p "$HOME/.zsh"
    git clone https://github.com/joshjon/bliss-dircolors.git "$BLISS_DIR"
fi
