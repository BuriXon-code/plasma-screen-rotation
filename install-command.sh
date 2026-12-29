#!/usr/bin/env bash
#
# File: install-command.sh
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

say "Preparing the Screen Rotation command-line utility."
install_packages libkf6screen-bin libnotify-bin libglib2.0-bin

if [[ ! -f "$ROOT_DIR/rotation-command/rotation" ]]; then
	printf '%sSource file rotation-command/rotation was not found.%s\n' "$RED" "$RESET"
	exit 1
fi

say "Installing /usr/bin/rotation (administrator permission required)."
sudo install -D -m 0755 "$ROOT_DIR/rotation-command/rotation" /usr/bin/rotation
success "The rotation command is installed at /usr/bin/rotation."
printf '\nUsage examples:\n'
printf '  rotation status\n  rotation next\n  rotation tablet\n  rotation off\n  rotation always\n  rotation normal\n  rotation left\n  rotation inverted\n  rotation right\n'
