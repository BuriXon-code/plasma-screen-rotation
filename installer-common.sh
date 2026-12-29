#!/usr/bin/env bash
#
# File: installer-common.sh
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

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
LOG_FILE="${TMPDIR:-/tmp}/screen-rotation-install-$(date +%Y%m%d-%H%M%S).log"
SPINNER_PID=""

RED=$'\033[1;31;40m'
RESET=$'\033[0m'
CYAN=$'\033[1;36m'
GREEN=$'\033[1;32m'
YELLOW=$'\033[1;33m'

cleanup() {
	if [[ -n "${SPINNER_PID:-}" ]]; then
		kill "$SPINNER_PID" 2>/dev/null || true
		wait "$SPINNER_PID" 2>/dev/null || true
	fi
}

on_error() {
	local code=$?
	printf '\n%sInstallation stopped because a command failed.%s\n' "$RED" "$RESET"
	printf 'Command: %s\n' "${BASH_COMMAND:-unknown}"
	printf 'Exit code: %s\n' "$code"
	printf 'Log file: %s\n' "$LOG_FILE"
	exit "$code"
}

trap cleanup EXIT
trap on_error ERR

say() {
	printf '\n%s==>%s %s\n' "$CYAN" "$RESET" "$*"
}

success() {
	printf '%s[OK]%s %s\n' "$GREEN" "$RESET" "$*"
}

warn() {
	printf '%s[WARNING]%s %s\n' "$YELLOW" "$RESET" "$*"
}

require_sudo() {
	if ! command -v sudo >/dev/null 2>&1; then
		printf '%sThis installer needs sudo, but sudo was not found.%s\n' "$RED" "$RESET"
		exit 1
	fi

	say "Requesting administrator authentication for system-wide installation..."
	sudo -v
}

confirm_environment() {
	if [[ "${SCREEN_ROTATION_ENV_CONFIRMED:-0}" == "1" ]]; then
		return
	fi

	local os_id os_like arch session desktop plasma
	os_id=$(. /etc/os-release && printf '%s' "${ID:-unknown}")
	os_like=$(. /etc/os-release && printf '%s' "${ID_LIKE:-}")
	arch="$(dpkg --print-architecture 2>/dev/null || uname -m)"
	session="${XDG_SESSION_TYPE:-unknown}"
	desktop="${XDG_CURRENT_DESKTOP:-unknown}"
	plasma="$(plasmashell --version 2>/dev/null | grep -oE '[0-9]+\.[0-9]+' | head -n1 || true)"

	local issues=()
	[[ "$arch" == "amd64" || "$arch" == "x86_64" ]] || issues+=("Architecture: $arch (tested: amd64/x86_64)")
	[[ "$os_id" == "neon" || "$os_id" == "ubuntu" || " $os_like " == *" ubuntu "* || " $os_like " == *" debian "* ]] || issues+=("Distribution: $os_id $os_like (tested: KDE neon 24.04 / Ubuntu Noble)")
	[[ "$session" == "wayland" ]] || issues+=("Session: $session (tested: Wayland)")
	[[ "$desktop" == *KDE* ]] || issues+=("Desktop: $desktop (tested: KDE Plasma)")
	[[ "$plasma" == 6.* ]] || issues+=("Plasma version: ${plasma:-unknown} (tested: Plasma 6.8.4)")

	if ((${#issues[@]})); then
		printf '\n\033[1;31;40m'
		printf '  ENVIRONMENT DIFFERENCE DETECTED\n'
		printf '  This project was tested only on the author'\''s own system:\n'
		printf '  KDE neon 24.04, KDE Plasma 6.8.4, Wayland, amd64.\n\n'

		for issue in "${issues[@]}"; do
			printf '  - %s\n' "$issue"
		done

		printf '\n  Compatibility is not guaranteed. Please inspect the source code\n'
		printf '  before continuing. The installer may fail or require adjustments.\n'
		printf '\033[0m\n'

		read -r -p "Continue anyway? [y/N] " answer

		[[ "$answer" =~ ^[Yy]$ ]] || {
			printf 'Installation cancelled.\n'
			exit 0
		}
	fi

	if ! command -v apt-get >/dev/null 2>&1; then
		printf '%sAPT was not found. Automatic dependency installation is supported only on APT-based systems.%s\n' "$RED" "$RESET"
		exit 1
	fi

	export SCREEN_ROTATION_ENV_CONFIRMED=1
}

run_with_spinner() {
	local message="$1"
	shift
	local frames=('⡿' '⣟' '⣯' '⣷' '⣾' '⣽' '⣻' '⢿')
	local i=0
	local status=0

	"$@" >"$LOG_FILE" 2>&1 &
	SPINNER_PID=$!

	while kill -0 "$SPINNER_PID" 2>/dev/null; do
		printf '\r\e[1;36m%s\e[0m %s\e[K' "${frames[i++%${#frames[@]}]}" "$message"
		sleep 0.1
	done

	wait "$SPINNER_PID" || status=$?
	SPINNER_PID=""

	if ((status != 0)); then
		printf '\r\e[1;31m✗\e[0m %s FAILED\e[K\n' "$message"
		printf '\n%sThe operation failed. The relevant output is shown below.%s\n' "$RED" "$RESET"
		cat "$LOG_FILE"
		printf '\nFull log: %s\n' "$LOG_FILE"
		return "$status"
	fi

	printf '\r\e[1;32m✓\e[0m %s done\e[K\n' "$message"
}

install_packages() {
	local packages=("$@")

	require_sudo
	say "Installing required system packages: ${packages[*]}"
	run_with_spinner "APT package installation" sudo apt-get install -y "${packages[@]}"
	success "Required packages are installed."
}
