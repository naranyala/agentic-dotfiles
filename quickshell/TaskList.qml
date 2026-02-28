// ═══════════════════════════════════════════════════════════
// Task List - Shows open windows with proper tracking
// ═══════════════════════════════════════════════════════════

import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Controls.Basic as Basic
import "Config.qml" as ConfigModule

Rectangle {
    id: taskList
    color: "transparent"
    
    // Required properties
    required property var output
    property ConfigModule.Config config: null
    
    // ───────────────────────────────────────────────────────
    // Window Model - Tracks all windows on this output
    // ───────────────────────────────────────────────────────
    
    property var windows: []
    
    // Update windows from Shell windows
    function updateWindows() {
        let outputWindows = []
        
        for (let i = 0; i < Shell.windows.length; i++) {
            let win = Shell.windows[i]
            
            // Filter: only show on current output and skip hidden/minimized
            if (win.output === output && !win.minimized) {
                outputWindows.push({
                    window: win,
                    title: win.title || "Untitled",
                    appId: win.appId || "unknown",
                    activated: win.activated || false
                })
            }
        }
        
        windows = outputWindows
    }
    
    // Listen for window changes
    Connections {
        target: Shell
        
        function onWindowAdded(window) {
            Qt.callLater(updateWindows)
        }
        
        function onWindowRemoved(window) {
            Qt.callLater(updateWindows)
        }
    }
    
    Component.onCompleted: {
        updateWindows()
    }
    
    // ───────────────────────────────────────────────────────
    // Task Items Layout
    // ───────────────────────────────────────────────────────
    
    RowLayout {
        anchors.fill: parent
        spacing: config ? config.padding / 2 : 4
        
        Repeater {
            id: windowRepeater
            model: taskList.windows
            
            delegate: TaskButton {
                windowData: modelData
                config: taskList.config
                Layout.preferredWidth: calculateWidth()
                Layout.fillHeight: true
                
                function calculateWidth() {
                    let count = taskList.windows.length
                    if (count === 0) return 120
                    
                    let availableWidth = taskList.width - (count - 1) * (config ? config.padding / 2 : 4)
                    let idealWidth = availableWidth / count
                    return Math.max(120, Math.min(200, idealWidth))
                }
            }
        }
        
        // Empty state message
        Text {
            visible: taskList.windows.length === 0
            text: "No open windows"
            color: config ? config.textMuted : "#aaaaaa"
            font.pixelSize: 13
            anchors.centerIn: parent
        }
    }
}

// ───────────────────────────────────────────────────────────
// Individual Task Button
// ───────────────────────────────────────────────────────────

component TaskButton {
    BasicButton {
        id: taskBtn
        property var windowData: null
        property bool isActive: windowData ? windowData.activated : false
        property ConfigModule.Config config: null
        
        contentItem: RowLayout {
            spacing: config ? config.padding : 8
            
            // Window Icon
            Rectangle {
                Layout.preferredWidth: config ? config.iconSize : 24
                Layout.preferredHeight: config ? config.iconSize : 24
                color: "transparent"
                
                Image {
                    anchors.fill: parent
                    source: windowData ? "image://icon/" + windowData.appId : ""
                    fillMode: Image.PreserveAspectFit
                    smooth: true
                    visible: status === Image.Ready
                    
                    // Fallback
                    Rectangle {
                        anchors.fill: parent
                        color: config ? config.bgActive : "#4a4a4a"
                        radius: config ? config.cornerRadius : 8
                        visible: parent.status !== Image.Ready
                        
                        Text {
                            anchors.centerIn: parent
                            text: windowData ? windowData.title.charAt(0).toUpperCase() : "?"
                            color: config ? config.textColor : "#ffffff"
                            font.pixelSize: 14
                        }
                    }
                }
            }
            
            // Window Title
            Text {
                Layout.fillWidth: true
                text: windowData ? windowData.title : "Unknown"
                color: taskBtn.isActive 
                    ? (config ? config.accentColor : "#4a9eff") 
                    : (config ? config.textColor : "#ffffff")
                font.pixelSize: 13
                elide: Text.ElideMiddle
                horizontalAlignment: Text.AlignLeft
            }
        }
        
        background: Rectangle {
            color: {
                if (taskBtn.isActive) return config ? config.bgActive : "#4a4a4a"
                if (taskBtn.hovered) return config ? config.bgHover : "#3a3a3a"
                return "transparent"
            }
            radius: config ? config.cornerRadius : 8
            
            // Active indicator (bottom border)
            Rectangle {
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                height: taskBtn.isActive ? 3 : 0
                color: config ? config.accentColor : "#4a9eff"
                radius: 2
                
                Behavior on height {
                    NumberAnimation { duration: 150 }
                }
            }
            
            Behavior on color {
                ColorAnimation { duration: 150 }
            }
        }
        
        onClicked: {
            if (windowData && windowData.window) {
                // Activate the window - use proper Wayland API
                windowData.window.setActivated(true)
            }
        }
        
        // Context Menu
        Menu {
            id: taskMenu
            parent: taskBtn
            
            MenuItem {
                text: "Close"
                onTriggered: {
                    if (windowData && windowData.window) {
                        windowData.window.close()
                    }
                }
            }
            MenuItem {
                text: "Minimize"
                onTriggered: {
                    if (windowData && windowData.window) {
                        windowData.window.setMinimized(true)
                    }
                }
            }
            MenuItem {
                text: "Maximize"
                onTriggered: {
                    if (windowData && windowData.window) {
                        windowData.window.setMaximized(!windowData.window.maximized)
                    }
                }
            }
        }
        
        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.RightButton
            onClicked: taskMenu.popup()
        }
        
        // Middle-click to close
        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.MiddleButton
            onClicked: {
                if (windowData && windowData.window) {
                    windowData.window.close()
                }
            }
        }
    }
}
