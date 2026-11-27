SHELL := /bin/sh

DOTFILES_DIR := $(CURDIR)
OS := $(shell uname -s)

BACKUP_DIR ?= $(HOME)/.dotfiles_backup

ALIAS_SRC := $(DOTFILES_DIR)/alias.sh
ALIAS_DEST ?= $(HOME)/.zsh_aliases

OH_MY_ZSH_DIR ?= $(HOME)/.oh-my-zsh
ZSHRC_SRC := $(DOTFILES_DIR)/.zshrc
ZSHRC_DEST ?= $(HOME)/.zshrc

TMUX_CONF_SRC := $(DOTFILES_DIR)/.tmux.conf
TMUX_CONF_DEST ?= $(HOME)/.tmux.conf
TMUX_DIR_SRC := $(DOTFILES_DIR)/.tmux
TMUX_DIR_DEST ?= $(HOME)/.tmux
TPM_DIR ?= $(TMUX_DIR_DEST)/plugins/tpm

NVIM_DIR_SRC := $(DOTFILES_DIR)/.config/nvim
NVIM_DIR_DEST ?= $(HOME)/.config/nvim

GIT_IGNORE_SRC := $(DOTFILES_DIR)/.config/git/ignore
GIT_IGNORE_DEST ?= $(HOME)/.config/git/ignore
GIT_USER_NAME ?= Anil Gurses

# Minimal core CLI packages required for dotfiles and Neovim.
BREW_CORE_PACKAGES := git curl tmux neovim ripgrep fzf fd unzip
DNF_CORE_PACKAGES := git curl zsh tmux neovim ripgrep fzf fd-find unzip gcc make
APT_CORE_PACKAGES := git curl zsh tmux neovim ripgrep fzf fd-find unzip gcc make

# Optional LaTeX packages (installed only via `make install-latex`).
DNF_LATEX_PACKAGES := texlive-scheme-basic texlive-collection-latexextra latexmk
APT_LATEX_PACKAGES := texlive-latex-base texlive-latex-recommended texlive-latex-extra latexmk

CHARM_APT_KEYRING := /etc/apt/keyrings/charm.gpg
CHARM_APT_LIST := /etc/apt/sources.list.d/charm.list
CHARM_YUM_REPO := /etc/yum.repos.d/charm.repo

PYTHON_BIN ?= python3
VENV_DIR ?= $(HOME)/.venvs/dotfiles

# Back up an existing non-symlink destination and create/update the symlink.
define link_file
	@if [ -e "$(2)" ] && [ ! -L "$(2)" ]; then \
		mkdir -p "$(BACKUP_DIR)"; \
		ts=$$(date +%Y%m%d%H%M%S); \
		mv "$(2)" "$(BACKUP_DIR)/$$(basename "$(2)").$${ts}.bak"; \
		printf 'Backed up %s -> %s\n' "$(2)" "$(BACKUP_DIR)"; \
	fi
	@mkdir -p "$(dir $(2))"
	@ln -sfn "$(1)" "$(2)"
	@printf 'Linked %s -> %s\n' "$(1)" "$(2)"
endef

define unlink_file
	@if [ -L "$(1)" ]; then \
		rm -f "$(1)"; \
		printf 'Removed %s\n' "$(1)"; \
	else \
		printf 'Skipped %s (not a symlink)\n' "$(1)"; \
	fi
endef

.PHONY: help install install-aliases install-oh-my-zsh install-zshrc install-tmux install-tpm \
	install-nvim install-git-config \
	uninstall uninstall-aliases uninstall-zshrc uninstall-tmux uninstall-nvim uninstall-git-config \
	install-deps install-deps-brew install-deps-dnf install-deps-apt \
	install-glow install-glow-brew install-glow-dnf install-glow-apt \
	install-latex install-pyenv create-venv

help:
	@printf '%s\n' \
		'Core dotfiles targets:' \
		'  install             Link all dotfiles (aliases, zsh, tmux, nvim, git)' \
		'  install-aliases     Link shell aliases -> $(ALIAS_DEST)' \
		'  install-oh-my-zsh   Clone Oh My Zsh to $(OH_MY_ZSH_DIR) if missing' \
		'  install-zshrc       Link .zshrc -> $(ZSHRC_DEST)' \
		'  install-tmux        Link tmux config and ensure tpm is installed' \
		'  install-tpm         Clone tmux plugin manager to $(TPM_DIR) if missing' \
		'  install-nvim        Link Neovim config -> $(NVIM_DIR_DEST)' \
		'  install-git-config  Link global gitignore and set git config' \
		'' \
		'Dependency targets (minimal core by default):' \
		'  install-deps        Install minimal core CLI packages for $(OS)' \
		'  install-deps-brew   Install core packages with Homebrew (macOS)' \
		'  install-deps-dnf    Install core packages with dnf' \
		'  install-deps-apt    Install core packages with apt-get' \
		'' \
		'Optional extras (not installed by install-deps):' \
		'  install-glow        Install glow markdown viewer' \
		'  install-latex       Install LaTeX toolchain (basictex / texlive + latexmk)' \
		'  install-pyenv       Install pyenv' \
		'  create-venv         Create Python venv at $(VENV_DIR)' \
		'' \
		'Uninstall targets:' \
		'  uninstall           Remove all dotfiles symlinks' \
		'  uninstall-aliases   Remove $(ALIAS_DEST) symlink' \
		'  uninstall-zshrc     Remove $(ZSHRC_DEST) symlink' \
		'  uninstall-tmux      Remove tmux symlinks' \
		'  uninstall-nvim      Remove Neovim symlink' \
		'  uninstall-git-config Remove git ignore symlink'

install: install-aliases install-oh-my-zsh install-zshrc install-tmux install-nvim install-git-config

install-aliases:
	$(call link_file,$(ALIAS_SRC),$(ALIAS_DEST))

install-oh-my-zsh:
	@if [ ! -d "$(OH_MY_ZSH_DIR)" ]; then \
		command -v git >/dev/null 2>&1 || { printf 'git not found; cannot install Oh My Zsh\n'; exit 1; }; \
		git clone --depth=1 https://github.com/ohmyzsh/ohmyzsh.git "$(OH_MY_ZSH_DIR)"; \
		printf 'Installed Oh My Zsh to %s\n' "$(OH_MY_ZSH_DIR)"; \
	elif [ -d "$(OH_MY_ZSH_DIR)/.git" ]; then \
		printf 'Oh My Zsh already installed at %s\n' "$(OH_MY_ZSH_DIR)"; \
	else \
		printf '%s exists and is not an Oh My Zsh git checkout; refusing to overwrite\n' "$(OH_MY_ZSH_DIR)"; \
		exit 1; \
	fi

install-zshrc:
	$(call link_file,$(ZSHRC_SRC),$(ZSHRC_DEST))

install-tmux:
	$(call link_file,$(TMUX_CONF_SRC),$(TMUX_CONF_DEST))
	$(call link_file,$(TMUX_DIR_SRC),$(TMUX_DIR_DEST))
	@$(MAKE) --no-print-directory install-tpm

install-tpm:
	@if [ ! -d "$(TPM_DIR)/.git" ]; then \
		command -v git >/dev/null 2>&1 || { printf 'git not found; cannot install tmux plugin manager\n'; exit 1; }; \
		mkdir -p "$(dir $(TPM_DIR))"; \
		git clone --depth=1 https://github.com/tmux-plugins/tpm "$(TPM_DIR)"; \
		printf 'Installed tmux plugin manager at %s\n' "$(TPM_DIR)"; \
	else \
		printf 'tmux plugin manager already installed at %s\n' "$(TPM_DIR)"; \
	fi

install-nvim:
	$(call link_file,$(NVIM_DIR_SRC),$(NVIM_DIR_DEST))

install-git-config:
	$(call link_file,$(GIT_IGNORE_SRC),$(GIT_IGNORE_DEST))
	@if command -v git >/dev/null 2>&1; then \
		git config --global user.name "$(GIT_USER_NAME)"; \
		git config --global core.excludesfile "$(GIT_IGNORE_DEST)"; \
		printf 'Configured git user.name=%s and core.excludesfile=%s\n' "$(GIT_USER_NAME)" "$(GIT_IGNORE_DEST)"; \
	else \
		printf 'git not found; skipped git config updates\n'; \
	fi

install-deps:
	@if [ "$(OS)" = "Darwin" ]; then \
		$(MAKE) --no-print-directory install-deps-brew; \
	elif [ "$(OS)" = "Linux" ]; then \
		if command -v dnf >/dev/null 2>&1; then \
			$(MAKE) --no-print-directory install-deps-dnf; \
		elif command -v apt-get >/dev/null 2>&1; then \
			$(MAKE) --no-print-directory install-deps-apt; \
		else \
			printf 'No supported package manager found (dnf/apt-get)\n'; \
			exit 1; \
		fi; \
	else \
		printf 'Unsupported OS: %s\n' "$(OS)"; \
		exit 1; \
	fi

install-deps-brew:
	@[ "$(OS)" = "Darwin" ] || { printf 'install-deps-brew is only supported on macOS\n'; exit 1; }
	@command -v brew >/dev/null 2>&1 || { printf 'Homebrew not found\n'; exit 1; }
	@brew install $(BREW_CORE_PACKAGES)
	@printf 'Installed core dependencies with Homebrew\n'

install-deps-dnf:
	@command -v dnf >/dev/null 2>&1 || { printf 'dnf not found\n'; exit 1; }
	@pkgs="$(DNF_CORE_PACKAGES)"; \
	if [ -n "$$WAYLAND_DISPLAY" ]; then pkgs="$$pkgs wl-clipboard"; \
	elif [ -n "$$DISPLAY" ]; then pkgs="$$pkgs xclip"; fi; \
	sudo dnf install -y --skip-unavailable $$pkgs
	@printf 'Installed core dependencies with dnf\n'

install-deps-apt:
	@command -v apt-get >/dev/null 2>&1 || { printf 'apt-get not found\n'; exit 1; }
	@pkgs="$(APT_CORE_PACKAGES)"; \
	if [ -n "$$WAYLAND_DISPLAY" ]; then pkgs="$$pkgs wl-clipboard"; \
	elif [ -n "$$DISPLAY" ]; then pkgs="$$pkgs xclip"; fi; \
	sudo apt-get update && sudo apt-get install -y --no-install-recommends $$pkgs
	@printf 'Installed core dependencies with apt-get\n'

install-glow:
	@if [ "$(OS)" = "Darwin" ]; then \
		$(MAKE) --no-print-directory install-glow-brew; \
	elif [ "$(OS)" = "Linux" ]; then \
		if command -v dnf >/dev/null 2>&1; then \
			$(MAKE) --no-print-directory install-glow-dnf; \
		elif command -v apt-get >/dev/null 2>&1; then \
			$(MAKE) --no-print-directory install-glow-apt; \
		else \
			printf 'No supported package manager found (dnf/apt-get)\n'; \
			exit 1; \
		fi; \
	else \
		printf 'Unsupported OS: %s\n' "$(OS)"; \
		exit 1; \
	fi

install-glow-brew:
	@[ "$(OS)" = "Darwin" ] || { printf 'install-glow-brew is only supported on macOS\n'; exit 1; }
	@command -v brew >/dev/null 2>&1 || { printf 'Homebrew not found\n'; exit 1; }
	@brew install glow
	@printf 'Installed glow with Homebrew\n'

install-glow-dnf:
	@command -v dnf >/dev/null 2>&1 || { printf 'dnf not found\n'; exit 1; }
	@if [ ! -f "$(CHARM_YUM_REPO)" ] || ! grep -q '^baseurl=https://repo.charm.sh/yum/' "$(CHARM_YUM_REPO)" 2>/dev/null; then \
		printf '%s\n' \
			'[charm]' \
			'name=Charm' \
			'baseurl=https://repo.charm.sh/yum/' \
			'enabled=1' \
			'gpgcheck=1' \
			'gpgkey=https://repo.charm.sh/yum/gpg.key' | sudo tee "$(CHARM_YUM_REPO)" >/dev/null; \
	fi
	@sudo dnf install -y glow
	@printf 'Installed glow with dnf\n'

install-glow-apt:
	@command -v apt-get >/dev/null 2>&1 || { printf 'apt-get not found\n'; exit 1; }
	@if ! command -v curl >/dev/null 2>&1 || ! command -v gpg >/dev/null 2>&1; then \
		sudo apt-get update && sudo apt-get install -y --no-install-recommends curl gpg; \
	fi
	@sudo mkdir -p "$(dir $(CHARM_APT_KEYRING))"
	@curl -fsSL https://repo.charm.sh/apt/gpg.key | sudo gpg --dearmor --yes -o "$(CHARM_APT_KEYRING)"
	@printf '%s\n' 'deb [signed-by=$(CHARM_APT_KEYRING)] https://repo.charm.sh/apt/ * *' | sudo tee "$(CHARM_APT_LIST)" >/dev/null
	@sudo apt-get update && sudo apt-get install -y --no-install-recommends glow
	@printf 'Installed glow with apt-get\n'

install-latex:
	@if [ "$(OS)" = "Darwin" ]; then \
		command -v brew >/dev/null 2>&1 || { printf 'Homebrew not found\n'; exit 1; }; \
		brew install --cask basictex; \
	elif command -v dnf >/dev/null 2>&1; then \
		sudo dnf install -y --skip-unavailable $(DNF_LATEX_PACKAGES); \
	elif command -v apt-get >/dev/null 2>&1; then \
		sudo apt-get update && sudo apt-get install -y --no-install-recommends $(APT_LATEX_PACKAGES); \
	else \
		printf 'No supported package manager found\n'; \
		exit 1; \
	fi
	@printf 'Installed LaTeX toolchain\n'

install-pyenv:
	@if command -v pyenv >/dev/null 2>&1; then \
		printf 'pyenv already installed\n'; \
	elif command -v curl >/dev/null 2>&1; then \
		curl -fsSL https://pyenv.run | bash; \
	else \
		printf 'pyenv not installed; curl not found\n'; \
		exit 1; \
	fi

create-venv:
	@mkdir -p "$(dir $(VENV_DIR))"
	@"$(PYTHON_BIN)" -m venv "$(VENV_DIR)"
	@printf 'Created venv at %s\n' "$(VENV_DIR)"

uninstall: uninstall-aliases uninstall-zshrc uninstall-tmux uninstall-nvim uninstall-git-config

uninstall-aliases:
	$(call unlink_file,$(ALIAS_DEST))

uninstall-zshrc:
	$(call unlink_file,$(ZSHRC_DEST))

uninstall-tmux:
	$(call unlink_file,$(TMUX_CONF_DEST))
	$(call unlink_file,$(TMUX_DIR_DEST))

uninstall-nvim:
	$(call unlink_file,$(NVIM_DIR_DEST))

uninstall-git-config:
	$(call unlink_file,$(GIT_IGNORE_DEST))
