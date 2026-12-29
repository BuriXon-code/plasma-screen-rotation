/*
 * File: overlay.qml
 * Project: Plasma Screen Rotation
 *
 * Description:
 *   Displays the on-screen rotation suggestion button.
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
import QtQuick.Window
import QtQuick.Shapes
import org.kde.layershell 1.0 as LayerShell
import org.kde.kirigami as Kirigami

Window {
	id: overlay

	readonly property real buttonSize: Math.min(Screen.width, Screen.height) * 0.0667
	readonly property real marginX: Screen.width * 0.03
	readonly property real marginY: Screen.height * 0.03
	readonly property real stroke: 5

	property real progress: 1
	property string targetRotation: "normal"

	property int relativeRotation: 0

	width: buttonSize + marginX * 2 + stroke * 2
	height: buttonSize + marginY * 2 + stroke * 2

	color: "transparent"
	flags: Qt.FramelessWindowHint | Qt.NoDropShadowWindowHint
	visible: false

	LayerShell.Window.layer: LayerShell.Window.LayerOverlay
	LayerShell.Window.anchors: {
		if (relativeRotation === 1)
			return LayerShell.Window.AnchorLeft | LayerShell.Window.AnchorTop
		if (relativeRotation === 2)
			return LayerShell.Window.AnchorRight | LayerShell.Window.AnchorTop
		if (relativeRotation === 3)
			return LayerShell.Window.AnchorRight | LayerShell.Window.AnchorBottom
		return LayerShell.Window.AnchorLeft | LayerShell.Window.AnchorBottom
	}
	LayerShell.Window.margins: {
		if (targetRotation === "right")
			return Qt.rect(marginX, marginY, 0, 0)
		if (targetRotation === "inverted")
			return Qt.rect(marginX, marginY, 0, 0)
		if (targetRotation === "left")
			return Qt.rect(marginX, marginY, 0, 0)
		return Qt.rect(marginX, marginY, 0, 0)
	}
	LayerShell.Window.exclusionZone: -1
	LayerShell.Window.keyboardInteractivity: LayerShell.Window.KeyboardInteractivityNone
	
	function present(rotation, current) {
		targetRotation = rotation
	
		var order = ["normal", "right", "inverted", "left"]
		var targetIndex = order.indexOf(rotation)
		var currentIndex = order.indexOf(current)
	
		relativeRotation = (targetIndex - currentIndex + 4) % 4
	
		visible = true
		progressAnimation.stop()
		progress = 1
		countdown.restart()
		progressAnimation.start()
	}

	function dismiss() {
		countdown.stop()
		progressAnimation.stop()
		visible = false
	}

	Timer {
		id: countdown
		interval: 5000
		onTriggered: {
			handler.expired()
			overlay.dismiss()
		}
	}

	NumberAnimation {
		id: progressAnimation
		target: overlay
		property: "progress"
		from: 1
		to: 0
		duration: 5000
		easing.type: Easing.Linear
	}

	Rectangle {
		x: overlay.stroke
		y: overlay.stroke
		width: overlay.buttonSize
		height: overlay.buttonSize
		radius: width * 0.25
		color: "#303030"

		Kirigami.Icon {
			anchors.centerIn: parent
			width: parent.width * 0.6
			height: parent.height * 0.6
			source: "object-rotate-right"
		
			rotation: overlay.relativeRotation * 90
		
			Behavior on rotation {
				NumberAnimation {
					duration: 150
					easing.type: Easing.OutCubic
				}
			}
		}

		MouseArea {
			anchors.fill: parent
			onClicked: handler.activate()
		}
	}

	
	
	Shape {
		x: overlay.stroke
		y: overlay.stroke
		width: overlay.buttonSize
		height: overlay.buttonSize
	
		ShapePath {
			strokeColor: "#75CFFF"
			strokeWidth: overlay.stroke
			fillColor: "transparent"
			capStyle: ShapePath.RoundCap
			joinStyle: ShapePath.RoundJoin
	
			startX: overlay.buttonSize * 0.25
			startY: 0
	
			PathLine {
				x: overlay.buttonSize * 0.75
				y: 0
			}
			PathArc {
				x: overlay.buttonSize
				y: overlay.buttonSize * 0.25
				radiusX: overlay.buttonSize * 0.25
				radiusY: overlay.buttonSize * 0.25
			}
			PathLine {
				x: overlay.buttonSize
				y: overlay.buttonSize * 0.75
			}
			PathArc {
				x: overlay.buttonSize * 0.75
				y: overlay.buttonSize
				radiusX: overlay.buttonSize * 0.25
				radiusY: overlay.buttonSize * 0.25
			}
			PathLine {
				x: overlay.buttonSize * 0.25
				y: overlay.buttonSize
			}
			PathArc {
				x: 0
				y: overlay.buttonSize * 0.75
				radiusX: overlay.buttonSize * 0.25
				radiusY: overlay.buttonSize * 0.25
			}
			PathLine {
				x: 0
				y: overlay.buttonSize * 0.25
			}
			PathArc {
				x: overlay.buttonSize * 0.25
				y: 0
				radiusX: overlay.buttonSize * 0.25
				radiusY: overlay.buttonSize * 0.25
			}
	
			trim {
				start: 0
				end: overlay.progress
			}
		}
	}

	Connections {
		target: handler

		function onShowRequested(rotation, current) {
			overlay.present(rotation, current)
		}

		function onHideRequested() {
			overlay.dismiss()
		}
	}
}
