# Windows で NixOS の AI 開発 VM を作る

Hyper-V が有効な Windows と OpenSSH クライアントを使う。第 2 世代、4 vCPU、固定 8 GiB RAM、可変 128 GiB VHDX が既定。ゲストの Secure Boot だけを無効化する。Windows のフォルダーは共有しない。外部への通信は可能で、LAN やインターネットへのアクセス制限は別途必要。

## 1. Windows で起動

リポジトリから再作成する場合は Mac で `bash scripts/package-ai-vm.sh` を実行する。Windows に `result-ai-vm.zip` を転送して展開し、[公式ダウンロード](https://nixos.org/download/) から NixOS 26.11 Minimal ISO の x86_64 版を取得する。公開 SHA-256 と `Get-FileHash` の結果を照合してから、ISO を展開先に `nixos.iso` として置く。

展開先で管理者の Windows PowerShell を開く。

```powershell
.\create-ai-vm.ps1 -Iso .\nixos.iso
```

必要なら初回に `-Cpu 6 -MemoryGB 16 -DiskGB 200` などを指定する。既定のスイッチが見つからない場合は `Get-VMSwitch` で確認し、`-SwitchName '名前'` を指定する。インストール中は外部 LAN に直接公開しない。途中で VM が作成済みになった場合は Hyper-V マネージャーで状態を確認する。

## 2. インストーラーに転送

VM 内で Minimal ISO のシェルを開き、nixos ユーザーに一時的な強いパスワードを設定する。このアカウントはインストール中に sudo が使える。

```bash
passwd
ip -4 -br addr
ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub
```

Windows の通常ユーザーで展開先から実行する。既存の鍵は上書きしない。SSH の初回接続では VM に表示された指紋と照合する。

```powershell
$ip = Read-Host 'VM IPv4'
$key = "$HOME\.ssh\ai-vm"
New-Item -ItemType Directory -Force "$HOME\.ssh" | Out-Null
if (!(Test-Path $key)) { ssh-keygen -t ed25519 -f $key }
ssh-keygen -lf "$key.pub"
scp -o HostKeyAlias=ai-vm-installer -o HostKeyAlgorithms=ssh-ed25519 .\guest.tar.gz "$key.pub" "nixos@${ip}:"
```

## 3. VM のコンソールでインストール

```bash
mkdir guest
tar -xzf guest.tar.gz -C guest
sudo bash guest/scripts/install-ai-vm.sh "$HOME/ai-vm.pub"
```

表示された公開鍵の指紋と新規ディスクの容量を確認する。**新規の空の VHDX の場合のみ** `INSTALL /dev/sda` と入力する。GPT、EFI 1 GiB、残りを ext4 として初期化する。パーティションや既知の署名がある場合は停止する。最後にコンソール管理用の root パスワードを設定する。

ダウンロード失敗等で中断し、同じライブ環境で /mnt と /mnt/boot がマウント済みなら、`findmnt -R /mnt` で確認し `sudo nixos-install --flake /mnt/etc/nixos#ai-vm` から再開する。

成功したら VM で `sudo poweroff` を実行し、停止後に管理者 PowerShell で ISO を外す。

```powershell
Get-VMDvdDrive -VMName ai-vm | Set-VMDvdDrive -Path $null
Start-VM ai-vm
```

## 4. 接続と検証

VM コンソールで root としてログインし、再度 `ip -4 -br addr` と `ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub` を確認してログアウトする。通常の PowerShell で新しい指紋を照合して接続する。

```powershell
$ip = Read-Host 'VM IPv4'
ssh -o HostKeyAlias=ai-vm -o HostKeyAlgorithms=ssh-ed25519 -o IdentitiesOnly=yes -i "$HOME\.ssh\ai-vm" "agent@$ip"
```

```bash
id
codex --version
git --version
nix --version
mkdir -p ~/Works
cd ~/Works
```

agent に wheel 権限は付けない。SSH は公開鍵のみで転送を無効化。鍵の更新はコンソールから root で /etc/ai-vm/agent.pub を差し替える。Codex の認証は agent で行う。API キーや秘密鍵を flake に書かない。各プロジェクトは VM 内で clone し、内容を確認してから nix develop や direnv allow を使う。

## 更新

/etc/nixos はゲスト用ファイルのスナップショット。管理者が変更点を確認し、VM コンソールで root として `nixos-rebuild switch --flake /etc/nixos#ai-vm` を実行する。agent の作業ツリーを root で直接適用しない。失敗時は起動メニューから前世代を選べる。
