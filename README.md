<h1 align="center">COSTASIELLA</h1>

<p align="center">A side-panel-based Quickshell config for niri</p>

<p align="center"><sub>Named after <i>Costasiella kuroshimae</i>, the leaf sheep sea slug</sub></p>

<p align="center"><sub>Work in progress</sub></p>

<p align="center"><img src="assets/screenshots/5.png" alt="costasiella with both panels and the notch open"></p>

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
| `awww` | Wallpaper switcher, lock screen wallpaper |
| `fd` | File search in the launcher |

## niri

Add to `~/.config/niri/config.kdl`:

```kdl
spawn-at-startup "quickshell" "-c" "costasiella"

binds {
    Mod+Shift+1 { spawn "quickshell" "-c" "costasiella" "ipc" "call" "panels" "toggleLeft"; }
    Mod+Shift+2 { spawn "quickshell" "-c" "costasiella" "ipc" "call" "panels" "toggleRight"; }
    Mod+Space { spawn "quickshell" "-c" "costasiella" "ipc" "call" "launcher" "toggle"; }
    Mod+Alt+L { spawn "quickshell" "-c" "costasiella" "ipc" "call" "lock" "lock"; }
}
```

## Launcher

Type to search apps, ranked by match and how often you open them. Start with `>` for commands.
Tab or Enter completes a command.

| Command | Does |
|---|---|
| `>wallpaper` | Carousel of your wallpapers, ← → to browse, Enter to set it with `awww` |
| `>web <text>` | Searches the web and focuses the browser |
| `>win <text>` | Lists open windows, Enter focuses one |
| `>kill <text>` | Lists your processes by memory, hold Enter or click to end one |
| `>files <text>` | Searches files in your home folder, Enter opens one and focuses it |

Wallpapers are read from `~/Bilder/Wallpapers`, the search engine is Ecosia.
Both can be changed in `services/WallpaperService.qml` and `services/LauncherService.qml`.
