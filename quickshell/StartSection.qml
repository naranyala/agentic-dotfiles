// ═══════════════════════════════════════════════════════════
// Start Section - Start Button & Pinned Applications
// ═══════════════════════════════════════════════════════════

import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Controls.Basic as Basic
import "Config.qml" as ConfigModule

Rectangle {
    id: startSection
    color: "transparent"
    implicitWidth: startRow.implicitWidth + 16
    
    // Required config property
    property ConfigModule.Config config: null
    
    RowLayout {
        id: startRow
        anchors.centerIn: parent
        spacing: 4
        
        // ───────────────────────────────────────────────────
        // Start Button
        // ───────────────────────────────────────────────────
        
        AppButton {
            icon: "view-grid-symbolic"
            tooltip: "Application Launcher"
            isStartButton: true
            config: startSection.config
            
            onClicked: {
                if (config) config.spawn("launch.sh", ["apps"])
            }
        }
        
        // ───────────────────────────────────────────────────
        // Pinned Applications
        // ───────────────────────────────────────────────────
        
        Repeater {
            model: pinnedAppsModel
            
            delegate: AppButton {
                icon: model.icon
                tooltip: model.name
                command: model.command
                config: startSection.config
                
                onClicked: {
                    if (config && command) config.spawn(command, [])
                }
            }
        }
    }
}

// ───────────────────────────────────────────────────────────
// Pinned Apps Model - Configure your favorite apps here
// ───────────────────────────────────────────────────────────

ListModel {
    id: pinnedAppsModel
    
    // Format: {name: "Display Name", icon: "icon-name", command: "executable"}
    // Icons are looked up from the system icon theme
    
    ListElement {
        name: "Files"
        icon: "org.gnome.Nautilus"
        command: "nautilus"
    }
    
    ListElement {
        name: "Terminal"
        icon: "org.kde.kitty"
        command: "kitty"
    }
    
    ListElement {
        name: "Firefox"
        icon: "firefox"
        command: "firefox"
    }
    
    ListElement {
        name: "Settings"
        icon: "preferences-system"
        command: "gnome-control-center"
    }
}

// ───────────────────────────────────────────────────────────
// Reusable App Button Component
// ───────────────────────────────────────────────────────────

component AppButton {
    BasicButton {
        id: appButton
        
        property string icon: ""
        property string tooltip: ""
        property string command: ""
        property bool isStartButton: false
        property bool isActive: false
        property ConfigModule.Config config: null
        
        ToolTip.visible: hovered && tooltip !== ""
        ToolTip.text: tooltip
        ToolTip.delay: 400
        
        contentItem: Item {
            width: (config ? config.iconSize : 24) + 8
            height: (config ? config.iconSize : 24) + 8
            
            // Icon
            Image {
                id: buttonIcon
                anchors.centerIn: parent
                width: config ? config.iconSize : 24
                height: config ? config.iconSize : 24
                source: "image://icon/" + icon
                fillMode: Image.PreserveAspectFit
                smooth: true
                visible: status === Image.Ready
                
                // Fallback: colored rectangle with first letter
                Rectangle {
                    anchors.fill: parent
                    color: config ? config.accentColor : "#4a9eff"
                    radius: 4
                    visible: parent.status !== Image.Ready
                    
                    Text {
                        anchors.centerIn: parent
                        text: icon.charAt(0).toUpperCase()
                        color: "white"
                        font.pixelSize: 16
                        font.bold: true
                    }
                }
            }
            
            // Start button special styling (Windows logo)
            Rectangle {
                anchors.centerIn: parent
                width: config ? config.iconSize : 24
                height: config ? config.iconSize : 24
                color: "transparent"
                visible: isStartButton
                
                Grid {
                    anchors.centerIn: parent
                    columns: 2
                    spacing: 2
                    
                    Repeater {
                        model: 4
                        Rectangle {
                            width: 8
                            height: 8
                            color: appButton.hovered ? "#ffffff" : (config ? config.accentColor : "#4a9eff")
                            radius: 1
                        }
                    }
                }
            }
            
            // Active indicator (running apps)
            Rectangle {
                anchors.bottom: parent.bottom
                anchors.horizontalCenter: parent.horizontalCenter
                width: isActive ? 16 : 4
                height: 3
                radius: 2
                color: config ? config.accentColor : "#4a9eff"
                
                Behavior on width {
                    NumberAnimation { duration: 150 }
                }
            }
        }
        
        background: Rectangle {
            color: {
                if (appButton.isActive) return Qt.rgba(0.29, 0.29, 0.29, 1)
                if (appButton.hovered) return Qt.rgba(0.23, 0.23, 0.23, 1)
                return "transparent"
            }
            radius: config ? config.cornerRadius : 8
            
            Behavior on color {
                ColorAnimation { duration: 150 }
            }
        }
    }
}
