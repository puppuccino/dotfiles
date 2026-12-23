# dotfiles
![init script test](https://github.com/puppuccino/dotfiles/actions/workflows/init-test.yml/badge.svg)

## セットアップ

Ubuntu/Debian と macOS (Homebrew) を想定しています。

### 1. リポジトリを取得

```sh
git clone https://github.com/puppuccino/dotfiles.git ~/dotfiles
cd ~/dotfiles
```

### 2. 前提ツールをインストール

```sh
./init/install_zsh.sh     # zsh 本体 (apt / brew)
./init/install_pure.sh    # pure プロンプトを ~/.zsh/pure に clone (再実行で更新)
./init/install_bliss_dircolors.sh  # ls と補完候補の色テーマを ~/.zsh/bliss-dircolors に clone (再実行で更新)
./init/install_neovim.sh  # neovim (apt / brew)
./init/install_rust.sh    # rustup
```

`zshrc` は `~/.zsh/pure` を `fpath` に追加して pure を読み込みます。pure が未導入でもエラーにはならず、zsh 標準のプロンプトになります。Homebrew で `brew install pure` した場合もそのまま読み込まれます。

`ls` の色は [bliss-dircolors](https://github.com/joshjon/bliss-dircolors) を使います。未導入の場合は OS 標準の色になります。256 色対応で背景が暗い端末を前提にしたテーマです。macOS でも標準の `ls` のまま使えますが、`ls` の仕様により拡張子ごとの色 (画像、圧縮ファイルなど) は付かず、種類ごとの色 (ディレクトリ、リンク、実行ファイルなど) だけになります。補完候補には拡張子ごとの色も付きます。

### 3. 設定ファイルをリンク

```sh
./make_link.sh
```

何度実行しても同じ結果になります。既存のファイルは `~/.dotfiles_backup/<日時>/` に退避してからリンクします。

`~/.gitconfig` だけはリンクせず、先頭に `git/gitconfig` を `[include]` した実ファイルにします(既存の設定は残ります)。`user.name` や `user.email` などマシンごとの設定は `git config --global` でそのまま書けば `~/.gitconfig` に入り、このリポジトリは変更されません。

### 4. ログインシェルを zsh にする

```sh
chsh -s "$(command -v zsh)"
```
