#!/usr/bin/env -S zsh -f
# zshrc を読み込み、キーバインドと ls・補完候補の色を検証する。
# init/install_bliss_dircolors.sh の実行後に使う。
DOTFILES=${0:A:h:h}
export TERM=xterm-ghostty # テーマの対応端末リストにない端末でも色が付くこと
unset LS_COLORS

tmp=$(mktemp -d) || exit 1
trap 'rm -rf -- "$tmp"' EXIT
mkdir $tmp/dir $tmp/empty_home

fail() { print -u2 "[FAIL] $*"; exit 1 }

source $DOTFILES/zsh/zshrc

[[ $(bindkey '^R') == *history-incremental-search-backward ]] || fail "Ctrl-R が履歴検索ではない: $(bindkey '^R')"

[[ :$LS_COLORS: == *':di=38;5;218;01:'* ]] || fail "LS_COLORS が bliss-dircolors ではない: $LS_COLORS"
zstyle -a ':completion:*' list-colors colors
(( $colors[(Ie)di=38;5;218;01] )) || fail "補完候補の色が ls と揃っていない"

# 実際に alias 経由の ls がディレクトリをテーマの色で表示すること
output=$(eval "ls --color=always $tmp")
[[ $output == *'38;5;218;01mdir'* ]] || fail "ls がテーマの色で表示されない: ${(V)output}"

# テーマが未導入でもエラーを出さずに読み込めること
# CI の runner では補完ディレクトリの権限のせいで compinit 自体が警告を出すので、
# 素の compinit の出力と比べ、zshrc が増やした出力だけを見る
baseline=$(HOME=$tmp/empty_home zsh -fc "autoload -Uz compinit; compinit" 2>&1)
output=$(HOME=$tmp/empty_home LS_COLORS= zsh -fc "source $DOTFILES/zsh/zshrc" 2>&1)
code=$?
[[ $code == 0 && $output == $baseline ]] || fail "未導入の環境でエラーになる: $output"

print "[OK] すべてのテストに成功"
