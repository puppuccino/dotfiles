#!/bin/bash
# git dt / git difftool が vim の左右2画面で、git mergetool が3列で開くこと、vim が使えなければ diff で表示することを検証する。
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
tmp="$(mktemp -d)"
trap 'rm -rf "${tmp}"' EXIT
export HOME="${tmp}/home" TERM=xterm-256color OUT="${tmp}/out"
mkdir -p "${HOME}" "${tmp}/bin" "${tmp}/repo/sub dir"

fail() { echo "[FAIL] $*" >&2; exit 1; }
expect() { [ "$(cat "${OUT}")" = "$1" ] || fail "期待値: $1 / 実際: $(cat "${OUT}")"; }

bash "${DOTFILES}/make_link.sh" >/dev/null
git config --global user.name test
git config --global user.email test@example.com

# 本物の vim を画面なしで動かし、開いたタブとウィンドウを記録する代役
REAL_VIM="$(command -v vim)"
export REAL_VIM
cat > "${tmp}/bin/vim" <<'EOF'
#!/bin/sh
if [ "$1" = --version ]; then exec "$REAL_VIM" --version; fi
exec "$REAL_VIM" -u "$HOME/.vimrc" -es "$@" -S "$HOME/check.vim" </dev/null
EOF
chmod +x "${tmp}/bin/vim"
cat > "${HOME}/check.vim" <<'EOF'
for t in range(1, tabpagenr('$'))
    execute 'tabnext' t
    let line = []
    for w in range(1, winnr('$'))
        execute w . 'wincmd w'
        call add(line, (&diff ? '' : 'NODIFF ') . getline('.'))
    endfor
    call writefile([join(line, '|')], $OUT, 'a')
endfor
if exists('$EDIT')
    call setline(1, $EDIT)
    write
endif
qa!
EOF

cd "${tmp}/repo"
git init -q
printf '1\n2\nold\n' > "sub dir/a b.txt"
echo old > .hidden
echo gone > gone.txt
git add -A
git commit -qm base
printf '1\n2\nnew\n' > "sub dir/a b.txt"
echo new > .hidden
rm gone.txt
echo added > 追加.txt
git add -N 追加.txt

echo "== git dt: 全ファイルが1ファイル1タブ・左右2画面で開くこと"
PATH="${tmp}/bin:${PATH}" git dt
expect $'old|new\ngone|\nold|new\n|added'

echo "== git dt: 右側の編集が作業ツリーに保存されること"
: > "${OUT}"
EDIT=edited PATH="${tmp}/bin:${PATH}" git dt -- .hidden
[ "$(cat .hidden)" = edited ] || fail "作業ツリーに保存されていない: $(cat .hidden)"

echo "== git difftool: 1ファイルずつ左右2画面で開くこと"
: > "${OUT}"
PATH="${tmp}/bin:${PATH}" git difftool -- "sub dir" 追加.txt
expect $'old|new\n|added'

echo "== git mergetool: 3列で開き、中央の結果の列の最初の競合から始まること"
git add -A
git commit -qm theirs
git checkout -qb ours HEAD~1
echo ours > .hidden
git commit -qam ours
if git merge -q - >/dev/null 2>&1; then fail "競合しなかった"; fi
cat > "${HOME}/check.vim" <<'EOF'
call writefile([winnr('$') . ' ' . winnr() . ' ' . getline('.')], $OUT)
" macOS と同じく、バッファ名の大文字小文字を区別しない状態でも取り込めること
set fileignorecase
diffget 3
wqa
EOF
PATH="${tmp}/bin:${PATH}" git mergetool >/dev/null
expect "3 2 <<<<<<< HEAD"
[ "$(cat .hidden)" = edited ] || fail "相手の変更を取り込めていない: $(cat .hidden)"
[ -z "$(git ls-files -u)" ] || fail "競合が解消済みになっていない"
git commit -qm merged
echo changed > .hidden

echo "== vim に diff 機能がなければ diff コマンドで左右に表示すること"
cat > "${tmp}/bin/vim" <<'EOF'
#!/bin/sh
echo "-diff"
EOF
output="$(PATH="${tmp}/bin:${PATH}" git dt)"
grep -Eq '^edited +\| +changed$' <<< "${output}" || fail "左右に表示されていない: ${output}"

echo "[OK] すべてのテストに成功"
