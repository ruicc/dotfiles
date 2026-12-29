# dotfiles

Apple Silicon Mac の設定を nix-darwin と Home Manager で管理する。対象は ruicc の MacBook Pro。既存の公式 Nix と nix-darwin を利用する。

ホストの構成名は `macbook-pro`。macOS のコンピュータ名や LocalHostName には依存しない。旧構成から更新する場合は最初に `make switch` を実行する。適用後は `sudo darwin-rebuild switch` でも同じ構成を参照する。明示した `--flake` はそのまま使われる。

## 初回の切り替え

```sh
cd ~/Works/config/dotfiles
make check
make install
```

通常ユーザーで実行する。make install は Home Manager の予行演習後にビルドし、sudo でこのリポジトリの構成を適用する。成功した場合だけ /etc/nix-darwin の flake.nix と flake.lock を before-dotfiles.* に保存し、この作業ツリーへのリンクに切り替える。リポジトリの移動や flake のないブランチへの切り替えには注意する。

既存の設定と競合する場合は Home Manager が .before-home-manager を付けて退避する。退避先がすでにある場合は中身を確認し、必要なら別名で保存する。Git の氏名とメールは初回に ~/.gitconfig.local へ引き継ぐ。このファイルがすでにあれば変更しない。個別設定は ~/.gitconfig.local と ~/.localrc に置き、認証情報を Nix 式や Git に入れない。

新しいターミナルを開いて確認する。

```sh
nix --version
vim --version | head -3
type -a git vim tmux direnv fzf
git config --get user.email
direnv status
```

既存の ~/.vim/plugged はそのまま使う。新しい Mac では Vim で :PlugInstall を実行する。vim-plug 自体は Nix で管理する。~/.oh-my-zsh は削除せず Nix の Oh My Zsh を使う。旧 nix profile のパッケージも残し、Zsh では /etc/profiles/per-user/ruicc/bin を優先する。

## 変更と検証

| コマンド | 内容 |
| --- | --- |
| make check | flake とシステムのビルド、生成リンクとユーザー設定のテスト |
| make preview | 現在のホームに対する適用内容を変更なしで表示 |
| make build | システムをビルドし result にリンク |
| make switch | このリポジトリの設定を適用 |
| make update | flake.lock を更新。差分確認後に make check と make switch |

新しいファイルはビルド前に git add する。Makefile は通常のユーザー設定を使う。

- hosts/macbook-pro/default.nix でユーザー、ホスト、Home Manager の統合を定義する。
- darwin/nix.nix で公式 Nix 2.36.1+1 を検証する。Nix 本体だけ更新する場合は nix flake update nixpkgs-nix を実行し、選んだパッケージと version を合わせる。ほかのツールは 26.11 系の nixpkgs を使う。
- home/ で CLI と各プログラムを設定する。Vim は CVE-2026-160591 に対応した 9.2.1617 に固定している。更新時は home/vim.nix の version と hash を一緒に変更する。
- config/ に Git、Vim、tmux、Zsh の設定を置く。ホームに生成されたリンク先は直接編集しない。
- legacy/ は旧手順の記録。Homebrew、macOS の設定変更、旧パッケージ削除は今回の対象外。

## Nix のユーザー設定

キャッシュは darwin/nix.nix で管理する。nix-darwin 標準の cache.nixos.org に加え、[IOG のキャッシュ](https://github.com/input-output-hk/haskell.nix/blob/master/docs/tutorials/getting-started.md) とその公開鍵だけを追加する。署名検証は有効のまま、trusted-users は root のみにする。ビルドの並列数、出力の保持、ログ行数は既定値を使う。

home/nix.nix が生成する ~/.config/nix/nix.conf は、同じディレクトリに secrets.conf があれば読み込む。以前の caches.conf とユーザーの netrc は読み込まない。認証情報は Git や Nix ストアに入れない。

公開 flake の取得にトークンは必須ではない。必要なときだけ次の手順でユーザー専用ファイルを用意する。

```sh
(umask 077 && touch ~/.config/nix/secrets.conf)
chmod 600 ~/.config/nix/secrets.conf
vim -n -i NONE -u NONE ~/.config/nix/secrets.conf
```

エディタ内で `access-tokens = github.com=<token>` を指定する。実際の値をシェルのコマンドや Nix 式に書かない。ユーザー設定は sudo で動作する root の設定とは別になる。

## 戻す場合

初回適用後に以前の世代へ戻すには sudo darwin-rebuild --rollback を使う。初回移行を取り消す場合は /etc/nix-darwin のリンクを確認し、初回に表示された before-dotfiles.* の flake.nix と flake.lock でリンクを置き換える。Home Manager が退避したファイルは自動復元されないため、必要な .before-home-manager ファイルを確認し、対応するホームのパスに戻す。~/.gitconfig.local はローカルに残る。
