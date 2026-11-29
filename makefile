INSTALL_DIR := $(HOME)/.local/bin
INSTALL_NAME := themeux

install:
	@command -v python3 >/dev/null && python3 -c 'import tomllib' 2>/dev/null \
		|| { echo "themeux needs python3 >= 3.11 (for tomllib)" >&2; exit 1; }
	mkdir -p $(INSTALL_DIR)
	sed 's|__THEMEUX_DIR__|$(CURDIR)|g' main.sh > $(INSTALL_DIR)/$(INSTALL_NAME).tmp
	chmod 755 $(INSTALL_DIR)/$(INSTALL_NAME).tmp
	mv -f $(INSTALL_DIR)/$(INSTALL_NAME).tmp $(INSTALL_DIR)/$(INSTALL_NAME)
	# zsh-reload is called by the zsh hook in hooks.toml
	install -m755 zsh-reload.sh $(INSTALL_DIR)/zsh-reload.tmp
	mv -f $(INSTALL_DIR)/zsh-reload.tmp $(INSTALL_DIR)/zsh-reload
	@echo "Installed $(INSTALL_NAME) and zsh-reload to $(INSTALL_DIR)"

uninstall:
	rm -f $(INSTALL_DIR)/$(INSTALL_NAME) $(INSTALL_DIR)/zsh-reload

FIREFOX_DIR ?= /usr/lib/firefox

# Lets Firefox live-reload userChrome.css (runs <profile>/chrome/JS/*.uc.js). Needs root.
firefox-autoconfig:
	sudo install -Dm644 firefox-autoconfig/config.js $(FIREFOX_DIR)/config.js
	sudo install -Dm644 firefox-autoconfig/config-prefs.js $(FIREFOX_DIR)/defaults/pref/config-prefs.js
	@echo "Installed. Restart Firefox once to enable live reloading."

firefox-autoconfig-uninstall:
	sudo rm -f $(FIREFOX_DIR)/config.js $(FIREFOX_DIR)/defaults/pref/config-prefs.js

ZEN_DIR ?= /opt/zen-browser-bin

# Same loader for Zen: runs Nebula.uc.js and live-reloads userChrome.css. Needs root.
zen-autoconfig:
	sudo install -Dm644 firefox-autoconfig/config.js $(ZEN_DIR)/config.js
	sudo install -Dm644 firefox-autoconfig/config-prefs.js $(ZEN_DIR)/defaults/pref/config-prefs.js
	@echo "Installed. Restart Zen once to enable Nebula.uc.js and live reloading."

zen-autoconfig-uninstall:
	sudo rm -f $(ZEN_DIR)/config.js $(ZEN_DIR)/defaults/pref/config-prefs.js

.PHONY: install uninstall firefox-autoconfig firefox-autoconfig-uninstall zen-autoconfig zen-autoconfig-uninstall
