/*
 * File: main.qml
 * Project: Plasma Screen Rotation
 *
 * Description:
 *   Provides the Screen Rotation Plasma widget interface.
 *
 * Author: Kamil BuriXon Burek
 * Copyright (C) 2026 Kamil BuriXon Burek
 *
 * License: GNU General Public License v3.0 or (at your option) any later version.
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program. If not, see <https://www.gnu.org/licenses/>.
 */

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.plasma.plasmoid
import org.kde.plasma.plasma5support as Plasma5Support

PlasmoidItem {
	id: root

	property string currentIcon: "object-rotate-right"
	property string currentPolicy: ""
	property string currentOrientation: ""

	Plasmoid.title: "Screen Rotation"
	Plasmoid.icon: currentIcon

	toolTipMainText: "Screen Rotation"
	toolTipSubText: currentPolicy

	function refreshState() {
		executable.connectSource("/usr/bin/rotation status")
	}

	function executeCommand(command) {
		executable.connectSource("/usr/bin/rotation " + command)
	}

	function updateState(output) {
		const lines = output.trim().split("\n")
		const policy = lines[0] || ""
		const orientation = (lines[1] || "").replace("Orientation: ", "")

		if (policy === "Tablet mode only") {
			currentPolicy = "tablet"
			currentIcon = "object-rotate-right"
			toolTipSubText = "Tablet mode only"
		} else if (policy === "Disabled") {
			currentPolicy = "off"
			currentIcon = "object-locked"
			toolTipSubText = "Auto-rotation disabled"
		} else if (policy === "Always enabled") {
			currentPolicy = "always"
			currentIcon = "view-refresh"
			toolTipSubText = "Auto-rotation always enabled"
		}

		switch (orientation) {
			case "Landscape":
				currentOrientation = "normal"
				break
			case "Portrait (left)":
				currentOrientation = "left"
				break
			case "Landscape (flipped)":
				currentOrientation = "inverted"
				break
			case "Portrait (right)":
				currentOrientation = "right"
				break
		}
	}

	Plasma5Support.DataSource {
		id: executable

		engine: "executable"
		connectedSources: []

		onNewData: (source, data) => {
			disconnectSource(source)

			if (source === "/usr/bin/rotation status") {
				root.updateState(data["stdout"] || "")
			} else {
				root.refreshState()
			}
		}
	}

	Timer {
		interval: 2000
		repeat: true
		running: true
		triggeredOnStart: true
		onTriggered: root.refreshState()
	}

	
	fullRepresentation: Item {
		Layout.minimumWidth: 360
		Layout.minimumHeight: 290

		ColumnLayout {
			anchors.fill: parent
			anchors.margins: 16
			spacing: 14

			QQC2.Label {
				text: "Auto-rotation"
				font.bold: true
				font.pixelSize: 16
			}

			RowLayout {
				Layout.fillWidth: true
				spacing: 8

				QQC2.Button {
					Layout.fillWidth: true
					Layout.preferredWidth: 1
					Layout.minimumWidth: 0
					Layout.preferredHeight: 44
					text: "Tablet mode"
					icon.name: "object-rotate-right"
					checkable: true
					checked: root.currentPolicy === "tablet"
					onClicked: root.executeCommand("tablet")
				}

				QQC2.Button {
					Layout.fillWidth: true
					Layout.preferredWidth: 1
					Layout.minimumWidth: 0
					Layout.preferredHeight: 44
					text: "Disabled"
					icon.name: "object-locked"
					checkable: true
					checked: root.currentPolicy === "off"
					onClicked: root.executeCommand("off")
				}

				QQC2.Button {
					Layout.fillWidth: true
					Layout.preferredWidth: 1
					Layout.minimumWidth: 0
					Layout.preferredHeight: 44
					text: "Always"
					icon.name: "view-refresh"
					checkable: true
					checked: root.currentPolicy === "always"
					onClicked: root.executeCommand("always")
				}
			}

			Rectangle {
				Layout.fillWidth: true
				height: 1
				color: "#606060"
			}

			RowLayout {
				Layout.fillWidth: true

				QQC2.Label {
					text: "Screen orientation"
					font.bold: true
					font.pixelSize: 16
				}

				Item {
					Layout.fillWidth: true
				}

				QQC2.Label {
					text: root.currentPolicy === "off" ? "Manual" : "Locked"
					opacity: 0.6
					font.pixelSize: 11
				}
			}

			GridLayout {
				Layout.fillWidth: true
				columns: 4
				columnSpacing: 8

				QQC2.ToolButton {
					Layout.fillWidth: true
					Layout.preferredWidth: 1
					Layout.preferredHeight: 64
					icon.name: "view-landscape"
					icon.width: 28
					icon.height: 28
					checkable: true
					checked: root.currentOrientation === "normal"
					enabled: root.currentPolicy === "off"
					onClicked: root.executeCommand("normal")

					QQC2.ToolTip.text: "Landscape"
					QQC2.ToolTip.visible: hovered
					QQC2.ToolTip.delay: 500
				}

				QQC2.ToolButton {
					Layout.fillWidth: true
					Layout.preferredWidth: 1
					Layout.preferredHeight: 64
					icon.name: "object-rotate-left"
					icon.width: 28
					icon.height: 28
					checkable: true
					checked: root.currentOrientation === "left"
					enabled: root.currentPolicy === "off"
					onClicked: root.executeCommand("left")

					QQC2.ToolTip.text: "Portrait left"
					QQC2.ToolTip.visible: hovered
					QQC2.ToolTip.delay: 500
				}

				QQC2.ToolButton {
					Layout.fillWidth: true
					Layout.preferredWidth: 1
					Layout.preferredHeight: 64
					icon.name: "object-flip-vertical"
					icon.width: 28
					icon.height: 28
					checkable: true
					checked: root.currentOrientation === "inverted"
					enabled: root.currentPolicy === "off"
					onClicked: root.executeCommand("inverted")

					QQC2.ToolTip.text: "Landscape flipped"
					QQC2.ToolTip.visible: hovered
					QQC2.ToolTip.delay: 500
				}

				QQC2.ToolButton {
					Layout.fillWidth: true
					Layout.preferredWidth: 1
					Layout.preferredHeight: 64
					icon.name: "object-rotate-right"
					icon.width: 28
					icon.height: 28
					checkable: true
					checked: root.currentOrientation === "right"
					enabled: root.currentPolicy === "off"
					onClicked: root.executeCommand("right")

					QQC2.ToolTip.text: "Portrait right"
					QQC2.ToolTip.visible: hovered
					QQC2.ToolTip.delay: 500
				}
			}

			Item {
				Layout.fillHeight: true
			}

			Rectangle {
				Layout.fillWidth: true
				height: 1
				color: "#606060"
			}

			QQC2.Label {
				Layout.fillWidth: true
				text: "Current mode: " + currentPolicy + " | " + currentOrientation
				opacity: 0.6
				font.pixelSize: 11
				elide: Text.ElideRight
			}
		}
	}
}
