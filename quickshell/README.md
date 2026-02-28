# Quickshell Configuration Guide

Modular, composable Windows-like taskbar for Niri window manager.

## 📁 File Structure

```
quickshell/
├── shell.qml              # Entry point (loaded by quickshell)
├── main.qml               # ShellRoot with global config
├── BarContainer.qml       # Main taskbar layout
├── StartSection.qml       # Start button & pinned apps
├── TaskList.qml           # Window task list
├── SystemTraySection.qml  # System tray, volume, clock
└── qmldir                 # Module definition
```

## 🎨 Configuration

### Global Config (main.qml)

Edit the `config` object in `main.qml`:

```qml
property QtObject config: QtObject {
    // Colors
    readonly property color bgColor:     "#202020"
    readonly property color bgHover:     "#3a3a3a"
    readonly property color bgActive:    "#4a4a4a"
    readonly property color accentColor: "#4a9eff"
    readonly property color textColor:   "#ffffff"
    
    // Dimensions
    readonly property int barHeight: 48
    readonly property int iconSize: 24
    readonly property int cornerRadius: 8
    
    // Behavior
    readonly property bool showWorkspaceIndicator: true
    readonly property bool groupSimilarWindows: false
    readonly property int clockFormat: 0  // 0 = 12h, 1 = 24h
}
```

### Pinned Apps (StartSection.qml)

Modify the `pinnedAppsModel` to customize pinned applications:

```qml
ListModel {
    id: pinnedAppsModel
    
    ListElement {
        name: "Files"
        icon: "org.gnome.Nautilus"  // Icon name or filename
        command: "nautilus"          // Command to execute
    }
    
    ListElement {
        name: "Terminal"
        icon: "org.kde.kitty"
        command: "kitty"
    }
    
    // Add your apps here...
}
```

### Finding Icon Names

Icons are looked up from your system icon theme. To find icon names:

```bash
# List all available icons
gdk-pixbuf-query-loaders

# Or browse icon theme directories
ls /usr/share/icons/Papirus-Dark/48x48/apps/
ls /usr/share/icons/Adwaita/scalable/apps/

# Use nemo-icon-browser or similar tools
```

## 🔧 Customization

### Change Bar Position

Edit `BarContainer.qml` in `main.qml`:

```qml
// Change from Bottom to Top
anchor: ShellSurface.Anchor.Top  // or .Bottom
```

### Adjust Bar Height

```qml
// In main.qml config
readonly property int barHeight: 56  // Default: 48
```

### Change Clock Format

```qml
// In main.qml config
readonly property int clockFormat: 1  // 0 = 12h, 1 = 24h
```

### Modify Volume Steps

Edit `SystemTraySection.qml`:

```qml
// In VolumeControl component
onMoved: {
    volBtn.volume = value
    // Change step amount
    root.spawn("wpctl", ["set-volume", "@DEFAULT_AUDIO_SINK@", value.toString()])
}
```

## 🚀 Usage

### Start Quickshell

```bash
quickshell
```

### Reload Configuration

```bash
quickshell reload
```

### Check Status

```bash
pgrep quickshell
journalctl --user -u quickshell
```

## 🧩 Composable Components

### Reusing AppButton

The `AppButton` component in `StartSection.qml` can be reused:

```qml
import "StartSection.qml" as Components

Components.AppButton {
    icon: "firefox"
    tooltip: "Firefox Browser"
    onClicked: root.spawn("firefox")
}
```

### Creating New Sections

Create a new QML file following this pattern:

```qml
// MySection.qml
import Quickshell
import QtQuick
import QtQuick.Layouts

Rectangle {
    id: mySection
    color: "transparent"
    
    RowLayout {
        anchors.fill: parent
        spacing: 4
        
        // Your components here
    }
}
```

Then import in `BarContainer.qml`:

```qml
import "MySection.qml" as MySection

MySection {
    Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
}
```

## 🐛 Troubleshooting

### Bar Not Showing

1. Check if quickshell is running: `pgrep quickshell`
2. View logs: `journalctl --user -f`
3. Try manual start: `quickshell --log-level debug`

### Icons Not Displaying

1. Verify icon theme is installed: `dnf list installed papirus-icon-theme`
2. Check icon name exists: `ls /usr/share/icons/*/apps/ | grep firefox`
3. Try using full path: `icon: "/usr/share/icons/.../firefox.png"`

### Windows Not Tracking

1. Ensure Niri is running with Wayland
2. Check Shell.windows is populated
3. Verify output matching in TaskList

### App Launcher Not Working

1. Ensure bemenu is installed: `dnf install bemenu`
2. Test manually: `bemenu-run`
3. Check PATH includes `~/.local/bin`

## 📝 Tips

### Performance

- Reduce animation durations for better performance
- Limit number of pinned apps
- Use simple icons when possible

### Theming

Match your Niri theme colors:

```qml
// Niri config.kdl
focus-ring {
    color "#4a9eff"  // Match accentColor
}

// Quickshell main.qml
readonly property color accentColor: "#4a9eff"
```

### Multiple Monitors

Quickshell automatically creates bars on all outputs. To customize per-monitor:

```qml
// In main.qml
function createBar(output) {
    barComponent.createObject(root, {
        output: output,
        // Custom settings per output
    })
}
```

## 🔗 Resources

- [Quickshell Documentation](https://github.com/quickshell/quickshell)
- [Qt Quick Documentation](https://doc.qt.io/qt-6/qtquick-index.html)
- [Niri Configuration](https://github.com/YaLTeR/niri/wiki/Configuring-niri)
