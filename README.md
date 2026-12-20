<h1 align="center">UWU</h1>

<p align="center">A side-panel-based Quickshell config for niri</p>

<p align="center"><sub>Work in progress</sub></p>

<p align="center"><img src="assets/screenshots/5.png" alt="uwu with both panels and the notch open"></p>

<table>
  <tr>
    <td><img src="assets/screenshots/1.png" alt="Idle notch"></td>
    <td><img src="assets/screenshots/2.png" alt="Music in the notch"></td>
  </tr>
  <tr>
    <td><img src="assets/screenshots/3.png" alt="Right panel"></td>
    <td><img src="assets/screenshots/4.png" alt="Left panel and Today"></td>
  </tr>
</table>

## Dependencies

| Package | Used for |
|---|---|
| `quickshell` | Runs the shell |
| `niri` | Compositor, workspaces, screenshots, color picker |
| `pipewire`, `wireplumber` | Volume, microphone, audio devices |
| `networkmanager` | Wi-Fi |
| `bluez`, `bluez-utils` | Bluetooth |
| `brightnessctl` | Brightness |
| `upower` | Battery warnings |
| `power-profiles-daemon`, `python-gobject` | Power saver |
| `pacman-contrib` | Update count |
| `cava` | Equalizer |
| `curl` | Weather |
| `wl-clipboard` | Copying picked colors |
| `wf-recorder` | Screen recording |
| `awww` | Lock screen wallpaper |

## niri

Add to `~/.config/niri/config.kdl`:

```kdl
spawn-at-startup "quickshell" "-c" "uwu"

binds {
    Mod+Shift+1 { spawn "quickshell" "-c" "uwu" "ipc" "call" "panels" "toggleLeft"; }
    Mod+Shift+2 { spawn "quickshell" "-c" "uwu" "ipc" "call" "panels" "toggleRight"; }
    Mod+Space { spawn "quickshell" "-c" "uwu" "ipc" "call" "launcher" "toggle"; }
    Mod+Alt+L { spawn "quickshell" "-c" "uwu" "ipc" "call" "lock" "lock"; }
}
```
