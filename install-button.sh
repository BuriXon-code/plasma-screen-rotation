#!/usr/bin/env bash
#
# File: install-button.sh
# Description: Installation script for the Plasma Screen Rotation project.
# Author: Kamil BuriXon Burek
# Copyright (C) 2026 Kamil BuriXon Burek
# License: GPL-3.0-or-later
#
# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation, either version 3 of the License, or
# (at your option) any later version.

set -Eeuo pipefail
source "$(dirname -- "$0")/installer-common.sh"

confirm_environment

printf '\nChoose the rotation suggestion button variant:\n'
printf '  1) Standard - uses the system Python interpreter.\n'
printf '  2) Glass-compatible - uses a dedicated Python executable name for Glass Force Blur.\n'
read -r -p "Select [1/2]: " variant

case "$variant" in
	1) HANDLER_SOURCE="$ROOT_DIR/rotation-button/rotation-handler"; GLASS=0 ;;
	2) HANDLER_SOURCE="$ROOT_DIR/rotation-button/rotation-handler-GlassFix"; GLASS=1 ;;
	*) printf 'Invalid selection. Installation cancelled.\n'; exit 1 ;;
esac

if [[ ! -f "$HANDLER_SOURCE" || ! -f "$ROOT_DIR/rotation-button/overlay.qml" || ! -f "$ROOT_DIR/rotation-button/rotation-handler.service" ]]; then
	printf '%sButton source files are incomplete.%s\n' "$RED" "$RESET"
	exit 1
fi

install_packages libkf6screen-bin python3-pyqt6 iio-sensor-proxy layer-shell-qt kf6-kirigami qt6-declarative

if [[ "$GLASS" -eq 1 ]]; then
	PYTHON_BIN="$(readlink -f "$(command -v python3)")"
	if [[ ! -x "$PYTHON_BIN" ]]; then
		printf '%sUnable to locate the active Python interpreter binary.%s\n' "$RED" "$RESET"
		exit 1
	fi
	say "Creating the dedicated interpreter /usr/bin/rotation-handler-python."
	require_sudo
	sudo install -m 0755 "$PYTHON_BIN" /usr/bin/rotation-handler-python
fi

say "Installing the rotation suggestion button and its QML overlay."
require_sudo
sudo install -D -m 0755 "$HANDLER_SOURCE" /usr/bin/rotation-handler
sudo install -D -m 0644 "$ROOT_DIR/rotation-button/overlay.qml" /usr/share/rotation-handler/overlay.qml

say "Installing the user-level systemd service."
install -D -m 0644 "$ROOT_DIR/rotation-button/rotation-handler.service" "$HOME/.config/systemd/user/rotation-handler.service"

say "Reloading systemd and starting the handler."
systemctl --user daemon-reload
systemctl --user enable --now rotation-handler.service

success "The rotation suggestion button is installed and its user service is running."
printf '\nThe button appears when automatic rotation is disabled and the physical orientation changes.\n'
printf 'It is inspired by the rotation suggestion button shown by Android when auto-rotate is turned off.\n'

if [[ "$GLASS" -eq 1 ]]; then
	printf '\n%sGlass compatibility setup:%s\n' "$YELLOW" "$RESET"
	printf 'Open System Settings -> Appearance -> Window Decorations -> Glass -> Force Blur.\n'
	printf 'In the "Classes of windows to blur decorations" section, choose the exclusion mode\n'
	printf '("Blur all except matching") and add this exact class/name:\n\n'
	printf '  rotation-handler-python\n\n'
	printf 'The dedicated interpreter prevents the exclusion from affecting other Python applications.\n'
else
	printf '\nStandard variant selected. No custom Glass Force Blur exclusion is required.\n'
fi

printf '\nService status:\n'
systemctl --user --no-pager --full status rotation-handler.service || true
