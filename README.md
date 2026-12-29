# Screen Rotation for KDE Plasma 6

A small set of tools for controlling screen rotation on KDE Plasma 6, with a dedicated rotation suggestion button for devices with an orientation sensor.

The project contains three independent components:

- **`rotation`** — a command-line utility for changing the automatic rotation policy and screen orientation.
- **Screen Rotation** — a Plasma 6 widget that exposes the rotation policy and manual orientation controls.
- **Rotation suggestion button** — a small on-screen button that appears when automatic rotation is disabled and the physical device orientation changes. Its interaction is inspired by the rotation suggestion button shown by Android when auto-rotate is turned off.

The components can be installed separately or together.

>[!NOTE]  
> The 3 components mentioned above are independent of one another and do not require each other to be installed.  

## Important: tested environment and compatibility

This project has been tested by its author on one machine only:

| Item | Tested configuration |
|---|---|
| Device | Lenovo ThinkPad X1 Yoga Gen 7 |
| Distribution | KDE neon User Edition 24.04 (Ubuntu 24.04 Noble base) |
| Architecture | amd64 / x86_64 |
| Desktop | KDE Plasma 6.8.4 |
| Session | Wayland |
| Qt | 6.12.0 |
| Python | 3.12.3 |
| PyQt6 | 6.12.0 |
| Internal display | `eDP-1`, 1920 × 1200 at 60.03 Hz |
| Orientation sensor service | `iio-sensor-proxy` 3.5 |

>[!WARNING]  
> **This is not a claim of universal compatibility.**  
> I have not tested this project on other distributions, devices, desktop environments, display configurations, or with other hardware sensors.  
> Your results may vary.  

>[!NOTE]  
> The installers check several important environment properties. If they detect differences from the tested environment, they display a prominent warning and ask whether you want to continue. Continuing does not mean that compatibility is guaranteed.  

>[!WARNING]  
> Please inspect the source code before running an installer.** The installers may request administrator privileges to install system packages and files under `/usr/bin` and `/usr/share`. Read the scripts and understand the changes before approving those operations.  

## Features

### Command-line utility

![Command and notification example](./some-screenshots/command_and_notification.png)

The `rotation` command can:

- cycle through the three automatic rotation policies;
- enable rotation only in tablet mode;
- disable automatic rotation;
- enable automatic rotation at all times;
- set the display to one of four orientations;
- display the current policy and orientation.

>[!TIP]  
> An interesting and certainly useful addition would be a keyboard shortcut that executes `rotation next` (or similar commands) to make switching between display modes easier.  

### Plasma widget

![Plasmoid Tray Icon Menu](./some-screenshots/panel_menu.png)

The **Screen Rotation** widget provides:

- Tablet mode only, Disabled, and Always enabled policies;
- manual Landscape, Portrait left, Landscape flipped, and Portrait right controls;
- a status display for the current policy and orientation.

### Rotation suggestion button

![Rotation button example](./some-screenshots/button_rotate.png)

The button handler monitors the automatic rotation policy. It starts `monitor-sensor` only while the policy is set to `never` (automatic rotation disabled), and stops the sensor process when that policy changes.

When the device is turned to a different physical orientation, the overlay presents a button for five seconds. Pressing it applies the suggested screen orientation. If the suggestion is not selected, the overlay disappears.

The handler runs as a user-level systemd service attached to `graphical-session.target`.

Two handler variants are available:

- **Standard** — uses `/usr/bin/python3`.
- **Glass-compatible** — uses a dedicated interpreter executable named `/usr/bin/rotation-handler-python`, allowing Glass Force Blur rules to target this handler without matching ordinary Python applications.

>[!NOTE]  
> The script intelligently checks the current orientation and tilt/rotation direction of the screen to ensure the button is always displayed in the bottom-left corner.  

## Installation

>[!NOTE]  
> If you aren’t proficient in reading Python or Bash scripts, I recommend using an **AI chat** to help you.  
> I tested that by feeding it into ChatGPT, and it knew exactly what to do with it and how to check for compatibility.  

Download or clone the repository, then open a terminal in the project directory.

```bash
git clone https://github.com/BuriXon-code/plasma-screen-rotation.git
cd plasma-screen-rotation
```

Make sure the installers are executable if necessary:

```bash
chmod +x install.sh install-command.sh install-plasmoid.sh install-button.sh
```

### Install everything

```bash
./install.sh
```

The complete installer runs the three component installers in sequence. The button installer asks you to choose the Standard or Glass-compatible variant.

### Install individual components

```bash
./install-command.sh
```

Installs the command-line utility and its dependencies.

```bash
./install-plasmoid.sh
```

Installs the command backend required by the widget, the Plasma widget, and its dependencies.

```bash
./install-button.sh
```

Installs the rotation suggestion button, its dependencies, and the user-level systemd service. You will be asked to choose the Standard or Glass-compatible handler.

### Administrator privileges

The installers request `sudo` authentication when administrator privileges are needed. System packages and files in system directories require elevated privileges; the Plasma widget and user systemd service are installed for the current user.

>[!CAUTION]  
> Do not run the installers as root. Run them from your normal desktop user session so that the widget and user service are installed for the correct account.  

The installers use APT for automatic dependency installation. Automatic dependency installation is therefore intended for APT-based systems. Other distributions may require manual dependency installation and adjustments.

## Adding the widget to the panel or desktop

After installing the Plasma widget:

1. Right-click the panel or desktop.
2. Enter **Edit Mode**.
3. Select **Add Widgets**.
4. Search for **Screen Rotation**.
5. Add the widget to the panel or desktop.

### Always show the icon in the System Tray

To keep the widget icon visible in the tray:

1. Right-click the **System Tray** area.
2. Select **Configure System Tray…**.
3. Open the **Entries** tab.
4. Find **Screen Rotation**.
5. Set its visibility to **Always shown**.

The icon should now remain visible next to the other tray icons.

## Glass-compatible button setup

Choose the **Glass-compatible** variant during `install-button.sh` if you use the Glass window decoration/effect and need a separate window class for the rotation overlay.

The installer copies the active Python interpreter executable to:

```text
/usr/bin/rotation-handler-python
```

The handler is then launched through that dedicated executable. This gives the overlay a distinct application/resource class instead of sharing the generic Python class.

After installation, configure Glass:

1. Open **System Settings**.
2. Navigate to the Glass configuration and open **Force Blur**.
3. Find **Classes of windows to force blur**.
4. Select **Blur all except matching**.
5. Add the following exact class name to the exclusion list:

```text
rotation-handler-python
```

This keeps the Force Blur exclusion specific to the rotation handler instead of excluding every Python application.

The Glass-compatible interpreter is only needed for the Glass variant. The Standard variant does not create it.

## Command reference

The command is installed at `/usr/bin/rotation`.

| Command | Action |
|---|---|
| `rotation` | Cycle to the next automatic rotation policy |
| `rotation next` | Same as `rotation` |
| `rotation status` | Print the current policy and orientation |
| `rotation tablet` | Rotate automatically only in tablet mode |
| `rotation off` | Disable automatic rotation |
| `rotation always` | Always enable automatic rotation |
| `rotation normal` | Set Landscape orientation |
| `rotation left` | Set Portrait (left) orientation |
| `rotation inverted` | Set Landscape (flipped) orientation |
| `rotation right` | Set Portrait (right) orientation |
| `rotation orientation NAME` | Set an orientation by name |

## Service management

The rotation suggestion button is managed by the current user's systemd instance.

Check its status:

```bash
systemctl --user status rotation-handler.service
```

Restart it:

```bash
systemctl --user restart rotation-handler.service
```

Stop it:

```bash
systemctl --user stop rotation-handler.service
```

Start it:

```bash
systemctl --user start rotation-handler.service
```

Disable automatic startup:

```bash
systemctl --user disable rotation-handler.service
```

View recent service logs:

```bash
journalctl --user -u rotation-handler.service -b
```

## Manual installation

Manual installation is provided for users who prefer to inspect each operation and install files themselves. Install the dependencies for the components you intend to use before proceeding.

### Dependencies on the tested APT-based environment

The following package names were identified on the author's KDE neon 24.04 system:

**Command and widget backend:**

```bash
sudo apt install libkf6screen-bin libnotify-bin libglib2.0-bin
```

**Plasma widget:**

```bash
sudo apt install kf6-kpackage libplasma6 plasma5support qt6-declarative
```

**Rotation suggestion button:**

```bash
sudo apt install python3-pyqt6 iio-sensor-proxy layer-shell-qt kf6-kirigami qt6-declarative
```

Package names can differ on other distributions or release versions.

### Install the command manually

```bash
sudo install -D -m 0755 rotation-command/rotation /usr/bin/rotation
```

Test it:

```bash
rotation status
```

### Install the Plasma widget manually

The widget uses `/usr/bin/rotation`, so install the command first using the instructions above.

Install the package for the current user:

```bash
kpackagetool6 --type Plasma/Applet --install rotation-plasmoid/package
```

If the widget is already installed and you are updating it:

```bash
kpackagetool6 --type Plasma/Applet --upgrade rotation-plasmoid/package
```

Then add **Screen Rotation** through the Plasma widget browser. To keep its icon visible in the System Tray, set its entry to **Always shown** under **Configure System Tray… → Entries**.

### Install the rotation suggestion button manually

Install the QML overlay and select one handler variant.

For the Standard variant:

```bash
sudo install -D -m 0755 rotation-button/rotation-handler /usr/bin/rotation-handler
```

For the Glass-compatible variant:

```bash
sudo install -m 0755 "$(readlink -f "$(command -v python3)")" /usr/bin/rotation-handler-python
sudo install -D -m 0755 rotation-button/rotation-handler-GlassFix /usr/bin/rotation-handler
```

Install the overlay:

```bash
sudo install -D -m 0644 rotation-button/overlay.qml /usr/share/rotation-handler/overlay.qml
```

Install and enable the user service:

```bash
install -D -m 0644 rotation-button/rotation-handler.service "$HOME/.config/systemd/user/rotation-handler.service"
systemctl --user daemon-reload
systemctl --user enable --now rotation-handler.service
```

For the Glass-compatible variant, complete the Force Blur exclusion setup described above.

## Troubleshooting

### The button does not appear

- Confirm that the session is running under Wayland.
- Confirm that the automatic rotation policy is set to Disabled (`never`).
- Check that the device exposes an orientation sensor supported by `iio-sensor-proxy`.
- Check the service status and logs using the commands in the Service management section.

### The widget does not appear in the widget browser

- Confirm that `kpackagetool6` completed successfully.
- Try logging out and back in if Plasma has not refreshed its widget list.
- Check that the widget package is installed for the current user.

### The rotation command cannot read or change the display state

- Confirm that `kscreen-doctor` is available.
- Confirm that the internal display is named `eDP-1` on your system.
- This project currently targets the `eDP-1` output. Systems with a different output name may require editing the `OUTPUT` constant in the Python sources.

### Inspect service logs

```bash
journalctl --user -u rotation-handler.service -b --no-pager
```

### Nothing helps...

If you run into any problems, ask the AI :)

 The project is dead simple, but its compatibility is unverified.

## License

This project is licensed under **GNU General Public License v3.0 or later**. See [LICENSE](LICENSE) for the full license text.

## Support

### Contact me:

For any issues, suggestions, or questions, reach out via:

- *Email:* support@burixon.dev  
- *Contact form:* [Click here](https://burixon.dev/contact/)
- *Bug reports:* [Click here](https://burixon.dev/bugreport/#plasma-screen-rotation)

### Support me:
If you find this script useful, consider supporting my work by making a donation:

[**Donations**](https://burixon.dev/donate/)

Your contributions help in developing new projects and improving existing tools!
