#!/bin/bash
# dotfiles のシンボリックリンクを作成する。何度実行しても同じ結果になる。
#   - 既に正しいリンクがあれば何もしない
#   - 別のファイルやリンクがあれば ~/.dotfiles_backup/<日時>/ に退避してからリンクする
set -euo pipefail

# このスクリプトが置かれている場所を dotfiles のルートとする(~/dotfiles 以外に clone しても動く)
DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
BACKUP_DIR="${HOME}/.dotfiles_backup/$(date +%Y%m%d-%H%M%S)"

link() {
    local src="${DOTFILES}/$1"
    local dst="$2"

    if [ ! -e "${src}" ]; then
        echo "[ERROR] ${src} が見つかりません" >&2
        exit 1
    fi

    # 実体が同じなら何もしない(正しいリンク済み、または親ディレクトリごとリンク済み)
    if [ -e "${dst}" ] && [ "$(realpath "${dst}")" = "$(realpath "${src}")" ]; then
        echo "[SKIP]   ${dst}"
        return
    fi

    # 既存のファイル・ディレクトリ・壊れたリンクは退避する
    if [ -e "${dst}" ] || [ -L "${dst}" ]; then
        mkdir -p "${BACKUP_DIR}"
        mv "${dst}" "${BACKUP_DIR}/"
        echo "[BACKUP] ${dst} -> ${BACKUP_DIR}/"
    fi

    mkdir -p "$(dirname "${dst}")"
    ln -s "${src}" "${dst}"
    echo "[LINK]   ${dst} -> ${src}"
}

# ~/.gitconfig はリンクせず、各マシンの実ファイルから git/gitconfig を [include] する。
# リンクにすると `git config --global` の書き込みがリポジトリ内のファイルに入ってしまうため。
setup_gitconfig() {
    local src="${DOTFILES}/git/gitconfig"
    local dst="${HOME}/.gitconfig"

    # include の有無を git で調べるため、git がなければ触らない
    if ! command -v git >/dev/null 2>&1; then
        echo "[SKIP]   ${dst} (git がありません。git を入れたら再実行してください)"
        return
    fi

    # 旧方式のリンク(リポジトリの gitconfig を指すもの)は外す。それ以外のリンクは退避する
    if [ -L "${dst}" ]; then
        if [ -e "${dst}" ] && [ "$(realpath "${dst}")" = "$(realpath "${src}")" ]; then
            rm "${dst}"
            echo "[UNLINK] ${dst}"
        else
            mkdir -p "${BACKUP_DIR}"
            mv "${dst}" "${BACKUP_DIR}/"
            echo "[BACKUP] ${dst} -> ${BACKUP_DIR}/"
        fi
    fi

    if [ -f "${dst}" ] && grep -qxF "${src}" < <(git config -f "${dst}" --get-all include.path); then
        echo "[SKIP]   ${dst}"
        return
    fi

    # 先頭に include を置き、後ろに書いたマシンごとの設定で上書きできるようにする
    local tmp
    tmp="$(mktemp)"
    printf '[include]\n\tpath = %s\n' "${src}" > "${tmp}"
    if [ -f "${dst}" ]; then cat "${dst}" >> "${tmp}"; fi
    mv "${tmp}" "${dst}"
    echo "[INCLUDE] ${dst} <- ${src}"
}

# macOS 標準の ls に色を付けるための端末定義をコンパイルする (tic は macOS に標準で入っている)
setup_ls_terminfo() {
    local src="${DOTFILES}/zsh/bliss-ls.terminfo"
    local dst="${HOME}/.zsh/bliss-ls.terminfo"

    # コンパイル元の写しを一緒に置き、変わっていなければ何もしない
    if cmp -s "${src}" "${dst}/source"; then
        echo "[SKIP]   ${dst}"
        return
    fi

    mkdir -p "${dst}"
    /usr/bin/tic -o "${dst}" "${src}"
    cp "${src}" "${dst}/source"
    echo "[TIC]    ${dst} <- ${src}"
}

# 旧スクリプトが作ってしまった ~/.config/nvim/nvim を掃除する
old_nvim_link="${HOME}/.config/nvim/nvim"
if [ -L "${old_nvim_link}" ] && [ "$(realpath "${old_nvim_link}")" = "${DOTFILES}/nvim" ]; then
    rm "${old_nvim_link}"
    echo "[CLEAN]  ${old_nvim_link}"
fi

link vim/vimrc     "${HOME}/.vimrc"
link nvim/init.lua "${HOME}/.config/nvim/init.lua"
link zsh/zprofile  "${HOME}/.zprofile"
link zsh/zshrc     "${HOME}/.zshrc"
setup_gitconfig
if [ "$(uname -s)" = "Darwin" ]; then setup_ls_terminfo; fi
