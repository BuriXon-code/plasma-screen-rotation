#!/usr/bin/env bash
set -Eeuo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/installer-common.sh"
confirm_environment

printf '\nScreen Rotation - complete installation\n'
printf 'This will install the command, Plasma widget, and rotation suggestion button.\n'
printf 'Each component installer will request administrator authentication when needed.\n\n'

for installer in install-command.sh install-plasmoid.sh install-button.sh; do
	if [[ ! -x "$SCRIPT_DIR/$installer" ]]; then
		printf 'Installer not found or not executable: %s\n' "$installer" >&2
		exit 1
	fi
	printf '\n============================================================\n'
	printf 'Starting %s\n' "$installer"
	printf '============================================================\n'
	"$SCRIPT_DIR/$installer"
done

printf '\nAll selected components have been installed.\n'
printf 'Add the Screen Rotation widget to the panel, then set its System Tray entry to Always shown if desired.\n'
