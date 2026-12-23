#!/bin/bash -xeu
# ls の色テーマ bliss-dircolors (https://github.com/joshjon/bliss-dircolors) をインストールする
# zshrc は ~/.zsh/bliss-dircolors があれば読み込み、ls と補完候補の色に使う
DOTFILES="$(cd "$(dirname "$0")/.." && pwd -P)"
BLISS_DIR="$HOME/.zsh/bliss-dircolors"

if [ -d "$BLISS_DIR/.git" ]; then
    git -C "$BLISS_DIR" pull --ff-only
else
    mkdir -p "$HOME/.zsh"
    git clone https://github.com/joshjon/bliss-dircolors.git "$BLISS_DIR"
fi

# macOS 標準の ls は LS_COLORS を見ないので、専用の端末定義で色を出す
if [ "$(uname -s)" = "Darwin" ]; then
    /usr/bin/tic -o "$HOME/.zsh/bliss-ls.terminfo" "$DOTFILES/zsh/bliss-ls.terminfo"
fi
