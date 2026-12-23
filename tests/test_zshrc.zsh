#!/usr/bin/env -S zsh -f
# zshrc を読み込み、キーバインドと ls・補完候補の色を検証する。
# init/install_bliss_dircolors.sh の実行後に使う。
DOTFILES=${0:A:h:h}
export TERM=xterm-ghostty # テーマの対応端末リストにない端末でも色が付くこと
unset LS_COLORS

tmp=$(mktemp -d) || exit 1
trap 'rm -rf -- "$tmp"' EXIT
mkdir $tmp/empty_home

fail() { print -u2 "[FAIL] $*"; exit 1 }

source $DOTFILES/zsh/zshrc

[[ $(bindkey '^R') == *history-incremental-search-backward ]] || fail "Ctrl-R が履歴検索ではない: $(bindkey '^R')"

[[ :$LS_COLORS: == *':di=38;5;218;01:'* ]] || fail "LS_COLORS が bliss-dircolors ではない: $LS_COLORS"
zstyle -a ':completion:*' list-colors colors
(( $colors[(Ie)di=38;5;218;01] )) || fail "補完候補の色が ls と揃っていない"

# dircolors があれば、その変換結果と一致すること
if (( $+commands[dircolors] )); then
    expected=$(TERM=xterm-256color dircolors -b $HOME/.zsh/bliss-dircolors/bliss.dircolors)
    [[ $expected == "LS_COLORS='$LS_COLORS';"* ]] || fail "LS_COLORS が dircolors の結果と違う"
fi

# 実際に alias 経由の ls が種類ごとにテーマの色で表示すること
mkdir $tmp/files
mkdir -m 777 $tmp/files/open
mkdir -m 1777 $tmp/files/sticky_open
mkdir $tmp/files/dir
ln -s dir $tmp/files/link
touch $tmp/files/{exec,setuid,plain}
chmod 755 $tmp/files/exec
chmod 4755 $tmp/files/setuid
mkfifo $tmp/files/fifo
output=$(eval "ls --color=always $tmp/files")
print -r -- $output
if [[ $OSTYPE == darwin* ]]; then bold=1 ul=4; else bold=01 ul=04; fi
for expected in "38;5;218;${bold}mdir" "38;5;115mlink" "${bold}mexec" "38;5;210;${ul}msetuid" \
    "48;5;137mfifo" "38;5;153;${bold}mopen" "48;5;30msticky_open"; do
    [[ $output == *$expected* ]] || fail "ls の色がテーマと違う: ${(V)expected} がない: ${(V)output}"
done

# テーマが未導入でもエラーを出さずに読み込めること
# CI の runner では補完ディレクトリの権限のせいで compinit 自体が警告を出すので、
# 素の compinit の出力と比べ、zshrc が増やした出力だけを見る
baseline=$(HOME=$tmp/empty_home zsh -fc "autoload -Uz compinit; compinit" 2>&1)
output=$(HOME=$tmp/empty_home LS_COLORS= zsh -fc "source $DOTFILES/zsh/zshrc" 2>&1)
code=$?
[[ $code == 0 && $output == $baseline ]] || fail "未導入の環境でエラーになる: $output"

print "[OK] すべてのテストに成功"
