"""Prepare the single non-secret file passed to Nix as user-config."""
import json
import os
import pwd
from pathlib import Path

account = pwd.getpwuid(os.getuid())
home = Path.home()
if account.pw_uid == 0 or str(home) != account.pw_dir:
    raise SystemExit("ログインユーザーの HOME で sudo を付けずに実行してください。")

os.umask(0o077)
directory = home / ".config/dotfiles/user"
directory.mkdir(parents=True, exist_ok=True)
target = directory / "user.json"
expected = {"username": account.pw_name, "homeDirectory": str(home)}
if directory.is_symlink() or target.is_symlink() or set(directory.iterdir()) - {target}:
    raise SystemExit(f"{directory} には通常ファイル user.json だけを置いてください。")
if target.exists():
    if not target.is_file() or json.loads(target.read_text()) != expected:
        raise SystemExit(f"{target} が現在のアカウントと一致しません。内容を確認してください。")
else:
    with target.open("x") as output:
        json.dump(expected, output, indent=2)
        output.write("\n")
    print(f"{target} を生成しました。")
