#!/usr/bin/env bash
#
# File: install-plasmoid.sh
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

say "Preparing the Screen Rotation Plasma widget."
install_packages libkf6screen-bin libnotify-bin libglib2.0-bin kf6-kpackage libplasma6 plasma5support qt6-declarative

PACKAGE_DIR="$ROOT_DIR/rotation-plasmoid/package"
if [[ ! -f "$PACKAGE_DIR/metadata.json" || ! -f "$PACKAGE_DIR/contents/ui/main.qml" ]]; then
	printf '%sThe Plasma widget source files are incomplete.%s\n' "$RED" "$RESET"
	exit 1
fi

if ! command -v kpackagetool6 >/dev/null 2>&1; then
	printf '%sThe kpackagetool6 command is unavailable after dependency installation.%s\n' "$RED" "$RESET"
	exit 1
fi

say "Installing the command backend required by the widget."
sudo install -D -m 0755 "$ROOT_DIR/rotation-command/rotation" /usr/bin/rotation

say "Installing or updating the Screen Rotation Plasma widget for the current user."
if kpackagetool6 --type Plasma/Applet --upgrade "$PACKAGE_DIR" >>"$LOG_FILE" 2>&1; then
	success "The existing widget has been updated."
else
	if kpackagetool6 --type Plasma/Applet --install "$PACKAGE_DIR" >>"$LOG_FILE" 2>&1; then
		success "The widget has been installed."
	else
		printf '%sPlasma package installation failed.%s\n' "$RED" "$RESET"
		cat "$LOG_FILE"
		exit 1
	fi
fi

printf '\n%sThe widget is ready.%s\n' "$GREEN" "$RESET"
printf 'Add it to the panel or desktop using the Plasma widget browser:\n'
printf '  Right-click the panel or desktop -> Enter Edit Mode -> Add Widgets\n'
printf '  Search for "Screen Rotation" and add it.\n'
printf '\nTo show its icon permanently in the System Tray:\n'
printf '  Right-click the System Tray -> Configure System Tray... -> Entries\n'
printf '  Find "Screen Rotation" and set its visibility to "Always shown".\n'
