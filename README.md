# dotfiles

Windows 上の [Hyper-V + NixOS の AI 開発 VM](hosts/ai-vm/README.md) と Mac で Home Manager の共通設定を共有する。VM の導入には下記の Mac 用 make ターゲットを使わない。

## macOS

Apple Silicon Mac の設定を nix-darwin と Home Manager で管理する。既存の公式 Nix と nix-darwin を利用する。

ホストの構成名は `macbook-pro`。macOS のコンピュータ名や LocalHostName には依存しない。ユーザー名とホームディレクトリはローカルで自動生成する。

## 初回の切り替え・旧構成からの更新

```sh
cd ~/Works/config/dotfiles
make check
make install
```

通常ユーザーで実行する。既存の公式 Nix、nix-darwin、Xcode Command Line Tools の Python 3 を使用する。初回は `make install` が Home Manager の予行演習と適用を行い、成功後に /etc/nix-darwin の flake.nix と flake.lock を before-dotfiles.* に保存して作業ツリーへのリンクに切り替える。すでにリンク済みの場合はそのまま `make switch` を実行する。リポジトリの移動や flake のないブランチへの切り替えには注意する。

適用後は任意のディレクトリから `sudo darwin-rebuild switch` が使える。引数を省略すると /etc/nix-darwin のリンクからこのリポジトリを選び、適用時に記録したユーザー設定のパスを渡す。root の HOME には依存しない。明示的な `--flake` にはこの処理を行わない。

### ユーザー設定

`make install`、`make check`、`make preview`、`make build`、`make switch` は最初に `make prepare` でログインユーザーの情報を確認する。`~/.config/dotfiles/user/user.json` がなければ username と homeDirectory を生成する。既存の値がアカウントと異なる場合は上書きせず停止する。アカウント変更時は古いファイルをディレクトリ外に退避して `make install` を実行する。

公開する defaults/user/user.json は空のオブジェクトで、設定の指定を忘れたときには評価を停止する。直接評価する場合の例を示す。

```sh
make prepare
nix eval --raw --override-input user-config "path:$HOME/.config/dotfiles/user" \
  '.#darwinConfigurations.macbook-pro.config.system.primaryUser'
```

`--override-input` のため `not writing modified lock file` と表示されることがある。ローカルのパスは flake.lock に保存されない。入力ディレクトリ全体が Nix ストアに入るため、user.json 以外のファイルや秘密情報は置かない。

### Home Manager の初回適用

既存の設定と競合する場合は Home Manager が .before-home-manager を付けて退避する。退避先がすでにある場合は中身を確認し、必要なら別名で保存する。Git の氏名とメールは初回に ~/.gitconfig.local へ引き継ぐ。このファイルがすでにあれば変更しない。個別設定は ~/.gitconfig.local と ~/.localrc に置き、認証情報を Nix 式や Git に入れない。

新しいターミナルを開いて確認する。

```sh
nix --version
vim --version | head -3
type -a git vim tmux direnv fzf
git config --get user.email
direnv status
```

## ほかのマシンの flake から使う

固有の input やパッケージが必要なマシンでは、`make install` を使わずに `/etc/nix-darwin/flake.nix` を残し、このリポジトリを input として読み込む。`make install` はこのファイルをリンクに置き換えるので、そのマシンでは実行しない。

```nix
{
  inputs.dotfiles.url = "github:ruicc/dotfiles";

  outputs = { self, dotfiles }: {
    darwinConfigurations."<LocalHostName>" = dotfiles.lib.mkDarwin {
      username = "<username>";
      modules = [
        dotfiles.darwinModules.homebrew # 任意。Homebrew 本体も管理する
        { system.stateVersion = 6; }    # 既存のマシンでは今の値のまま変えない
      ];
      homeModules = [
        ({ config, ... }: {
          # Vim の ,ve で開くチェックアウト
          home.sessionVariables.DOTFILES = "${config.home.homeDirectory}/ghq/github.com/ruicc/dotfiles";
          dotfiles.lean.enable = false; # Lean と Neovim が不要な場合
        })
      ];
    };
  };
}
```

- `modules` はシステム側、`homeModules` は Home Manager 側に追加する。値がぶつかる項目は `lib.mkForce` で上書きする。
- nixpkgs、nix-darwin、Home Manager はこのリポジトリの版を使う。別の module が nixpkgs を指定していても `mkDarwin` がこちらに揃える。
- `darwin/nix.nix`（Nix 本体の版とキャッシュ）は `macbook-pro` だけが読み込む。必要なマシンでは自分の module で指定する。
- `darwinModules.homebrew` は Homebrew 本体とデフォルトの iTerm2、MacVim を管理する。一覧にない formula や cask があると、削除せず switch を止める。既存の Homebrew は自動移行しないため、下記の新規導入手順を参照する。

## Homebrew

`nix-homebrew` で Homebrew 本体を管理し、nix-darwin の `homebrew` モジュールで formula と cask を管理する。`autoMigrate = false` にして、既存の Homebrew を引き継がず新規導入する。Rosetta 用の別の Homebrew は作らない。`mutableTaps = false` にして手動での tap の追加を禁止し、公式 formula と cask は Homebrew API から取得する。Homebrew 本体のバージョンは flake.lock によって固定されるが、formula と cask のバージョンまでは固定されない。

`macbook-pro` は `hosts/macbook-pro/default.nix` で iTerm2 (`iterm2`) と MacVim (`macvim-app`) を cask として管理する。`brews` は空にしている。旧 Homebrew の `menumeters` と `stats` は記録だけが残りアプリ本体が存在しなかったため、管理対象に含めない。MacVim の GUI と Home Manager が管理する CLI Vim は別のパッケージとして扱う。

導入後、以下のコマンドで Homebrew の管理対象を確認する。

```sh
brew list --formula
brew list --cask
brew tap
brew bundle dump --file=/tmp/dotfiles-Brewfile
```

`hosts/macbook-pro/default.nix` の `homebrew.brews` と `homebrew.casks` に管理対象を記述する。追加の tap が必要な場合は `flake.nix` の input と `nix-homebrew.taps` で宣言する。`homebrew.taps` はその設定から生成する。手動で導入した GUI アプリは cask と競合する場合がある。iTerm2 と MacVim を Homebrew 管理へ切り替える初回は、両アプリを終了し、既存の `/Applications/iTerm.app` と `/Applications/MacVim.app` を別のディレクトリへ退避してから `make switch` する。ユーザー設定は削除しない。

初回の導入時は新しい input を lock してから、まずビルドを確認する。

```sh
nix flake lock
make check
```

既存の Homebrew がある場合は、[公式アンインストーラー](https://github.com/Homebrew/install/blob/main/uninstall.sh) で対象の prefix を指定して dry run を行い、内容を確認してから削除する。`/usr/local` 全体を削除しない。既存の `/opt/homebrew` を整理した後、設定を適用する。

```sh
make switch
brew --version
brew --prefix
```

`homebrew.onActivation.cleanup = "check"` にして、未宣言のパッケージが存在する場合は適用を停止する。`"uninstall"` は未宣言のパッケージを削除し、`"zap"` は関連データも削除する場合があるので使用しない。

Homebrew 本体は `flake.nix` の `homebrew-brew` input で、2027-01-02 時点の最新安定版 7.0.25 に固定している。nix-homebrew 側の既定バージョンを使用しない。Nix 管理下では Homebrew が Git タグからバージョンを取得できないため、`darwin/homebrew.nix` で `/etc/homebrew/brew.env` を生成し、`nix-homebrew.package.version` を `HOMEBREW_VERSION` として設定する。`brew --version` には固定したバージョンが表示される。将来 Homebrew 本体を更新するときは `homebrew-brew` のタグと `nix-homebrew.package.version` を同じバージョンに変更し、`nix flake update homebrew-brew nix-homebrew` を実行する。Homebrew パッケージは通常の switch で自動更新しない方針にしている。必要に応じて `homebrew.onActivation.upgrade` を有効化するか、明示的に `brew upgrade` する。Homebrew のパッケージは Nix ストアの外にインストールされるため、Nix の世代をロールバックしてもパッケージのバージョンは元に戻らない。

## Zsh

Home Manager が補完、入力候補、構文強調、fzf、履歴を設定する。旧 `~/.oh-my-zsh` は残して読み込まない。旧 nix profile のパッケージも残し、Zsh では `/etc/profiles/per-user/$USER/bin` を優先する。補完キャッシュは `~/.cache/zsh/zcompdump-$ZSH_VERSION` に保存する。

- `home/zsh.nix` の `programs.starship` で2行のプロンプトを設定する。ディレクトリ、Git の状態、開発環境、実行時間を表示する。専用フォントは不要。
- `programs.starship.enable` を `false` にして `make switch` を実行すると、従来の `config/zsh/prompt.zsh` に戻る。Starship が初期化されない端末でもこの設定を使う。
- `config/zsh/zshrc` にエイリアスとキー設定を置く。`gr` は git grep、`s` と `gst` は git status。上下キーで入力済みの文字列から始まる履歴を検索する。
- Ctrl-R で履歴検索、Ctrl-T でファイル挿入、Esc に続けて c でディレクトリ移動。`vif` でファイルを選んで編集し、`repo` で ghq のリポジトリに移動する。

## 変更と検証

| コマンド | 内容 |
| --- | --- |
| make check | flake とシステムのビルド、生成リンクとユーザー設定のテスト |
| make preview | 現在のホームに対する適用内容を変更なしで表示 |
| make build | システムをビルドし result にリンク |
| make switch | このリポジトリの設定を適用 |
| make update | flake.lock を更新。差分確認後に make check と make switch |

新しいファイルはビルド前に git add する。Makefile は通常のユーザー設定を使う。

- flake.nix の `lib.mkDarwin` で共通のシステム設定、ユーザー、Home Manager の統合を定義する。
- hosts/macbook-pro/default.nix でこのホスト固有の設定を定義する。
- darwin/nix.nix で公式 Nix 2.36.1+1 を検証する。Nix 本体だけ更新する場合は nix flake update nixpkgs-nix を実行し、選んだパッケージと version を合わせる。ほかのツールは 26.11 系の nixpkgs を使う。
- home/ で CLI と各プログラムを設定する。Vim は CVE-2026-160591 に対応した 9.2.1617 に固定している。更新時は home/vim/package.nix の version と hash を一緒に変更する。
- config/ に Git、Vim、tmux、Zsh の設定を置く。ホームに生成されたリンク先は直接編集しない。
- legacy/ は旧手順の記録。macOS の設定変更と旧パッケージ削除は対象外。

## Vim 9.2

Home Manager の `programs.vim` で本体とプラグインを管理する。追加・削除は `home/vim/plugins.nix`、外部コマンドは `home/vim/default.nix` を編集し、`make check`、`make preview`、`make switch` の順で適用する。適用後に Vim を起動し直す。旧 `~/.vim/plugged` と `~/.vim/bundle` は読み込まず、ロールバック用に残す。旧 vim-plug のインストール操作は不要。

設定の入口は `config/vim/vimrc`。共通設定は `conf/options.vim`、キーは `conf/keymaps.vim` と `conf/lsp.vim`、整形は `conf/format.vim`、言語別設定は `after/ftplugin/` に置く。Undo、スワップ、書き込み中のバックアップは `~/.local/state/vim/` を使用する。永続 Undo には編集履歴が残る。

| 操作 | キー |
| --- | --- |
| ファイル、全文、カーソル位置の単語を検索 | `Space f`、`Space g`、`Space /` |
| バッファ、履歴、現在のファイル内の行 | `Space b` または F4、`Space h`、`Space l` |
| Git の状態、差分、blame | `Space Gs`、`Space Gd`、`Space Gb` |
| 定義、型、実装、参照、ドキュメント | `gd`、`gy`、`gi`、`gr`、`K` |
| 診断一覧、前後の診断、アウトライン | `Space a`、`[g`、`]g`、`Space o` |
| リネーム、コードアクション、修正候補 | `Space rn`、`Space ca`、`Space qf` |
| 補完、候補移動、確定 | Ctrl-Space、Tab / Shift-Tab、Enter |
| 整形（保存時は実行しない） | `Space F` または `:Format`。選択範囲は LSP 対応時のみ |
| 選択範囲をクリップボードにコピー、貼り付け | `Space y`、`Space p` |
| ファイル一覧、ターミナル、Quickfix 移動 | `,f`、`,s`、`[q`、`]q` |
| リポジトリの vimrc を編集、適用済み設定を再読込 | `,ve`、`,vs`。別の flake から使うときは `DOTFILES` にチェックアウトの場所を設定 |

coc.nvim は `config/vim/coc-settings.json` で Nix、TypeScript / JavaScript、Python、シェル、JSON、YAML、Rust、Scala、Haskell のサーバーを設定する。状態は `:CocInfo` と `:CocList services` で確認する。Haskell はプロジェクトの GHC に合う `haskell-language-server-wrapper`、Rust は Cargo と rustc をプロジェクト環境または既存のツールチェーンから利用する。必要な場合は direnv や `nix develop` で環境を有効にしてから Vim を起動する。

プロジェクトに開発環境がなく、標準の GHC と HLS のバージョンが合わない場合は、プロジェクトのディレクトリから次を実行する。固定済みの nixpkgs の GHC と HLS をこの Vim セッション用に用意する。初回は容量の大きいダウンロードが発生する。プロジェクトで特定の GHC を要求する場合はそちらを優先する。

```sh
nix develop "$HOME/Works/config/dotfiles#haskell" -c vim
```

整形は nixfmt、Prettier、Ruff、shfmt、rustfmt、Scalafmt、Fourmolu を使用する。Scala の設定はプロジェクトの `.scalafmt.conf` に従う。プラグインと LSP の変更時は `make check` で隔離したホームでの起動、JSON サーバー、整形、再読み込み、ファイルタイプの切り替えを確認できる。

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
