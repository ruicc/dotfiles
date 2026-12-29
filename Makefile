HOST ?= macbook-pro
SYSTEM := .\#darwinConfigurations.$(HOST).system

USER_FLAGS = --override-input user-config "path:$$HOME/.config/dotfiles/user"

.PHONY: check build preview switch update prepare install
check build preview install: prepare

check:
	nix flake check --no-write-lock-file $(USER_FLAGS)
	bash scripts/check.sh $(USER_FLAGS)

build:
	nix build --no-write-lock-file $(USER_FLAGS) '$(SYSTEM)'

preview:
	@home=$$(nix build --no-write-lock-file $(USER_FLAGS) --no-link --print-out-paths '.#home') && \
	  HOME_MANAGER_BACKUP_EXT=before-home-manager DRY_RUN=1 "$$home/activate" --driver-version 1

switch: build
	sudo /run/current-system/sw/bin/darwin-rebuild switch --flake '.#$(HOST)' $(USER_FLAGS)

update:
	nix flake update

prepare:
	/usr/bin/python3 scripts/prepare-user.py

install:
	bash scripts/install.sh
