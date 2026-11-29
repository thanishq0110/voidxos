# VoidX OS - Build System
# ========================

SHELL := /bin/bash
ISO_NAME := voidxos
ISO_VERSION := $(shell date +%Y.%m.%d)
BUILD_DIR := build
OUT_DIR := out

.PHONY: all iso shell clean help

help: ## Show this help
	@echo "VoidX OS Build System"
	@echo "====================="
	@echo ""
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | \
		awk 'BEGIN {FS = ":.*?## "}; {printf "  make %-15s %s\n", $$1, $$2}'

all: iso ## Build everything

iso: ## Build bootable ISO
	@echo ">> Building VoidX OS ISO ($(ISO_VERSION))..."
	@mkdir -p $(OUT_DIR)
	@sudo bash $(BUILD_DIR)/build-iso.sh $(OUT_DIR)
	@echo ">> ISO ready: $(OUT_DIR)/$(ISO_NAME)-$(ISO_VERSION)-x86_64.iso"

shell: ## Build the desktop shell
	@echo ">> Building VoidX Shell..."
	@cd shell && cargo build --release
	@echo ">> Shell binary: shell/target/release/voidx-shell"

shell-dev: ## Run shell in development mode
	@cd shell && cargo run

clean: ## Clean build artifacts
	@echo ">> Cleaning..."
	@rm -rf $(OUT_DIR)
	@rm -rf work/
	@cd shell && cargo clean 2>/dev/null || true
	@echo ">> Clean."

install-deps: ## Install build dependencies (Arch Linux)
	@echo ">> Installing build dependencies..."
	@sudo pacman -S --needed archiso base-devel rust cargo wayland wayland-protocols
	@echo ">> Dependencies installed."
