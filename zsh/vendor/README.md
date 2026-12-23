# 同梱している外部のファイル

ネットワークのない環境でも使えるよう、外部のファイルを変更せずに同梱しています。

| ディレクトリ | 出典 | コミット | ライセンス |
| --- | --- | --- | --- |
| `bliss-dircolors/` | [joshjon/bliss-dircolors](https://github.com/joshjon/bliss-dircolors) (`bliss.dircolors` のみ) | `a8963a1bd6ea2cf8f267ac168a3530fccd7b1519` | MIT ([LICENSE.md](bliss-dircolors/LICENSE.md)) |
| `pure/` | [sindresorhus/pure](https://github.com/sindresorhus/pure) (`pure.zsh` と `async.zsh`) | `d88d3653f578f8223b6ab28ce23b90440af87a88` (v1.28.5) | MIT ([license](pure/license)) |

`pure/` は、zsh の autoload で読めるように `pure.zsh` を `prompt_pure_setup`、`async.zsh` を `async` という名前で置いています (内容は同じです)。zip の展開方法によってはシンボリックリンクが壊れるため、リンクは使わず実ファイルで置きます。

更新するときは、出典から同じファイルをコピーし直して、表のコミットを書き換えます。
