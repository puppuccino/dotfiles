#!/bin/bash
# make_link.sh を一時的な HOME で実行し、リンク先・冪等性・既存ファイルの退避を検証する。
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
HOME="$(mktemp -d)"
export HOME
trap 'rm -rf "${HOME}"' EXIT

fail() { echo "[FAIL] $*" >&2; exit 1; }

check_links() {
    local pair dst src
    for pair in \
        ".vimrc:vim/vimrc" \
        ".config/nvim/init.lua:nvim/init.lua" \
        ".zprofile:zsh/zprofile" \
        ".zshrc:zsh/zshrc"; do
        dst="${HOME}/${pair%%:*}"
        src="${DOTFILES}/${pair#*:}"
        [ -L "${dst}" ] || fail "${dst} がシンボリックリンクではない"
        [ "$(readlink "${dst}")" = "${src}" ] || fail "${dst} -> $(readlink "${dst}") (期待値: ${src})"
    done
    [ ! -e "${HOME}/.config/nvim/nvim" ] || fail "${HOME}/.config/nvim/nvim が存在する"

    # ~/.gitconfig は実ファイルで、リポジトリの gitconfig を include している
    if [ -L "${HOME}/.gitconfig" ] || [ ! -f "${HOME}/.gitconfig" ]; then
        fail "${HOME}/.gitconfig が実ファイルではない"
    fi
    git config --global --get-all include.path | grep -qxF "${DOTFILES}/git/gitconfig" \
        || fail "${HOME}/.gitconfig が git/gitconfig を include していない"
    [ "$(git config --global --includes core.quotepath)" = "false" ] || fail "git/gitconfig の設定が読み込まれていない"
}

echo "== 1回目: 既存ファイルあり(.zshrc)、旧スクリプトの nvim リンク・旧方式の .gitconfig リンクあり"
echo "old zshrc" > "${HOME}/.zshrc"
ln -s "${DOTFILES}/git/gitconfig" "${HOME}/.gitconfig"
mkdir -p "${HOME}/.config/nvim"
ln -s "${DOTFILES}/nvim" "${HOME}/.config/nvim/nvim"
"${DOTFILES}/make_link.sh"
check_links
backup="$(find "${HOME}/.dotfiles_backup" -name .zshrc)"
if [ -z "${backup}" ] || [ "$(cat "${backup}")" != "old zshrc" ]; then
    fail "既存の .zshrc が退避されていない"
fi

echo "== 2回目: 何も変わらないこと"
before="$(find "${HOME}" | sort)"
output="$("${DOTFILES}/make_link.sh")"
echo "${output}"
check_links
[ "${before}" = "$(find "${HOME}" | sort)" ] || fail "2回目の実行でファイル構成が変わった"
if echo "${output}" | grep -qv '^\[SKIP\]'; then fail "2回目に SKIP 以外の操作があった"; fi

echo "== git config --global がリポジトリを書き換えないこと"
repo_before="$(cat "${DOTFILES}/git/gitconfig")"
git config --global user.name "test user"
[ "${repo_before}" = "$(cat "${DOTFILES}/git/gitconfig")" ] || fail "git config --global が git/gitconfig を書き換えた"
[ "$(git config --global user.name)" = "test user" ] || fail "${HOME}/.gitconfig に書き込めていない"
output="$("${DOTFILES}/make_link.sh")"
echo "${output}"
[ "$(git config --global user.name)" = "test user" ] || fail "make_link.sh の再実行で個人設定が消えた"
if echo "${output}" | grep -qv '^\[SKIP\]'; then fail "3回目に SKIP 以外の操作があった"; fi

echo "== 既存の ~/.gitconfig(実ファイル)の設定を残して include を追加すること"
rm "${HOME}/.gitconfig"
printf '[user]\n\tname = existing\n' > "${HOME}/.gitconfig"
"${DOTFILES}/make_link.sh" >/dev/null
check_links
[ "$(git config --global user.name)" = "existing" ] || fail "既存の ${HOME}/.gitconfig の設定が消えた"

echo "[OK] すべてのテストに成功"
