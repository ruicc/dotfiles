HOST ?= macbook-pro
SYSTEM := .\#darwinConfigurations.$(HOST).system
export NIX_USER_CONF_FILES := /dev/null

.PHONY: check build preview switch update
check:
	nix flake check --no-write-lock-file
	bash scripts/check.sh

build:
	nix build --no-write-lock-file '$(SYSTEM)'

preview:
	@home=$$(nix build --no-write-lock-file --no-link --print-out-paths '.#home') && \
	  HOME_MANAGER_BACKUP_EXT=before-home-manager DRY_RUN=1 "$$home/activate" --driver-version 1

switch: build
	sudo /run/current-system/sw/bin/darwin-rebuild switch --flake '.#$(HOST)'

update:
	nix flake update

.PHONY: install
install:
	bash scripts/install.sh
