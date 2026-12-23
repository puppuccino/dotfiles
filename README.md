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
./init/install_neovim.sh  # neovim (apt / brew)
./init/install_rust.sh    # rustup
```

`zshrc` は `~/.zsh/pure` を `fpath` に追加して pure を読み込みます。pure が未導入でもエラーにはならず、zsh 標準のプロンプトになります。Homebrew で `brew install pure` した場合もそのまま読み込まれます。

`ls` の色は [bliss-dircolors](https://github.com/joshjon/bliss-dircolors) (MIT License) を `zsh/vendor/` に同梱して使います。追加のインストールやネットワーク接続は不要です。256 色対応で背景が暗い端末を前提にしたテーマです。macOS でも標準の `ls` のまま使えますが、`ls` の仕様により拡張子ごとの色 (画像、圧縮ファイルなど) は付かず、種類ごとの色 (ディレクトリ、リンク、実行ファイルなど) だけになります。補完候補には拡張子ごとの色も付きます。

### 3. 設定ファイルをリンク

```sh
./make_link.sh
```

何度実行しても同じ結果になります。既存のファイルは `~/.dotfiles_backup/<日時>/` に退避してからリンクします。

`~/.gitconfig` だけはリンクせず、先頭に `git/gitconfig` を `[include]` した実ファイルにします(既存の設定は残ります)。`user.name` や `user.email` などマシンごとの設定は `git config --global` でそのまま書けば `~/.gitconfig` に入り、このリポジトリは変更されません。

#### 2 画面 diff

`git dt` で、変更のあったファイルをまとめて 1 つの vim に開き、左右 2 画面で比べます (1 ファイル 1 タブ)。引数は `git diff` と同じです (`git dt --cached`、`git dt HEAD~1` など)。

| キー | 動作 |
| --- | --- |
| `gt` / `gT` | 次 / 前のファイル |
| `]c` / `[c` | 次 / 前の変更箇所 |
| `:qa` | 終了 |

作業中のファイルとの比較では、右側をそのまま編集して保存できます。vim がないか、diff 機能のない最小構成の場合は、`diff` コマンドの左右 2 列表示になります。

マージの競合は `git mergetool` で、自分の変更・結果・相手の変更を 3 列に並べて解消します (diff 機能付きの vim が必要)。中央の列で `:diffget 1` (左の自分の変更) か `:diffget 3` (右の相手の変更) で取り込むか、直接編集し、`n` で次の競合へ進み、`:wqa` で保存します。`:cq` なら中止します。

### 4. ログインシェルを zsh にする

```sh
chsh -s "$(command -v zsh)"
```
