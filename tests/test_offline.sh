#!/bin/bash
# zip で持ち込んだ状態を再現し、git clone も追加のインストールもなしで動くことを検証する。
# コミット済みの内容 (HEAD) を対象にする。
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
tmp="$(mktemp -d)"
trap 'rm -rf "${tmp}"' EXIT
export HOME="${tmp}/home"
export TERM=xterm-256color
root="${HOME}/dotfiles"
mkdir -p "${root}"

fail() { echo "[FAIL] $*" >&2; exit 1; }

# zip を Windows などで展開するとシンボリックリンクが壊れるので、リポジトリに含めない
links="$(git -C "${DOTFILES}" ls-files -s | grep '^120000' || true)"
[ -z "${links}" ] || fail "シンボリックリンクが含まれている: ${links}"

# .git がなく、実行権限が失われ、グループ書き込みが可能 (umask 002) な状態にする
git -C "${DOTFILES}" archive HEAD | tar -x -C "${root}"
find "${root}" -type f -exec chmod 664 {} +
find "${root}" -type d -exec chmod 775 {} +

echo "== make_link.sh"
bash "${root}/make_link.sh"

echo "== 対話シェルで pure が使え、余計な出力がないこと"
# 補完ディレクトリの権限による警告は環境の問題なので、素の compinit の出力と比べる
# (Ubuntu の /etc/zsh/zshrc も compinit を実行するので、-d で読み込まない)
baseline="$(zsh -fic 'autoload -Uz compinit; compinit' 2>&1 </dev/null)" || true
output="$(zsh -d -ic 'print -r -- "${functions_source[prompt_pure_setup]} $PROMPT"' 2>"${tmp}/err" </dev/null)"

[[ "${output}" == *prompt_pure_state* ]] || fail "pure が有効になっていない"
[ "$(cat "${tmp}/err")" = "${baseline}" ] || fail "zshrc の読み込みで余計な出力がある: $(cat "${tmp}/err")"

echo "== git がなくても make_link.sh が成功し、何度実行しても変わらないこと"
mkdir "${tmp}/bin"
# 標準のコマンドは揃っていて git だけがない PATH を作る
ln -sf /bin/* "${tmp}/bin/"
ln -sf /usr/bin/* "${tmp}/bin/" # 同名を 1 回で渡すと失敗する ln がある
rm -f "${tmp}/bin/git"
export HOME="${tmp}/home_without_git"
mkdir "${HOME}"
PATH="${tmp}/bin" bash "${root}/make_link.sh"
output="$(PATH="${tmp}/bin" bash "${root}/make_link.sh" 2>&1)"
if grep -qv '^\[SKIP\]' <<< "${output}"; then fail "2回目に SKIP 以外の出力があった: ${output}"; fi

echo "[OK] すべてのテストに成功"
