#!/bin/bash -xeu
# rustup で Rust ツールチェーンをインストールする (Linux / macOS 共通)
curl https://sh.rustup.rs -sSf | sh -s -- -y
"$HOME/.cargo/bin/cargo" --version
