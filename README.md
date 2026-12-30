# KDE Brightness Guard

On some laptops, setting the brightness to 0% in KDE Plasma turns the screen completely black.
This small background service keeps the built-in display at **5% or higher**.

- Reacts as soon as the brightness changes, and also checks every 5 seconds
- Leaves external monitors alone
- Warns you if it can no longer reach Plasma's brightness service
- Runs as your user, without root

## Requirements

- KDE Plasma 6 with the `org.kde.ScreenBrightness` D-Bus service (tested on Plasma 6.6, Kubuntu)
- `qdbus6` (named `qdbus-qt6` on some distributions) and systemd
- Recommended: `dbus-monitor` for instant reaction and `notify-send` for warnings

To check that your system has the service:

```bash
qdbus6 org.kde.ScreenBrightness /org/kde/ScreenBrightness org.kde.ScreenBrightness.DisplaysDBusNames
```

It should print at least one name, such as `display0`.

## Installation

```bash
git clone https://github.com/sardor-io/kde-brightness-guard.git
cd kde-brightness-guard
bash install.sh
```

For a different minimum, pass the percentage: `bash install.sh 10`. Run it again at any time to change the value.

To remove it: `bash uninstall.sh`

## If the screen is already black

Press the brightness up key a few times. If that does not help, open a terminal with
**Ctrl+Alt+T** and type this without seeing it, then press Enter:

```bash
qdbus6 org.kde.Solid.PowerManagement /org/kde/Solid/PowerManagement/Actions/BrightnessControl setBrightness 5000
```

The right number depends on your display's maximum brightness.

## License

GNU GPL v3 (`GPL-3.0-only`), see [LICENSE](LICENSE).
