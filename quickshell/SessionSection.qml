// ═══════════════════════════════════════════════════════════
// Session Section - Power Menu (Lock, Suspend, Logout, Restart, Shutdown)
// ═══════════════════════════════════════════════════════════

import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Controls.Basic as Basic
import "Config.qml" as ConfigModule

Rectangle {
    id: sessionSection
    color: "transparent"
    implicitWidth: sessionRow.implicitWidth + 16
    
    // Required config property
    property ConfigModule.Config config: null
    
    RowLayout {
        id: sessionRow
        anchors.centerIn: parent
        spacing: 4
        
        // ───────────────────────────────────────────────────
        // Power Menu Button
        // ───────────────────────────────────────────────────
        
        PowerMenuButton {
            Layout.alignment: Qt.AlignVCenter
            config: sessionSection.config
        }
    }
}

// ───────────────────────────────────────────────────────────
// Power Menu Button Component
// ───────────────────────────────────────────────────────────

component PowerMenuButton {
    BasicButton {
        id: powerBtn
        property ConfigModule.Config config: null
        
        ToolTip.visible: hovered
        ToolTip.text: "Power Menu"
        ToolTip.delay: 400
        
        contentItem: Rectangle {
            width: 32
            height: 32
            radius: config ? config.cornerRadius : 6
            
            // Power icon
            Image {
                anchors.centerIn: parent
                width: 20
                height: 20
                source: "image://icon/system-shutdown-symbolic"
                fillMode: Image.PreserveAspectFit
                smooth: true
                visible: status === Image.Ready
                
                // Fallback: text icon
                Text {
                    anchors.centerIn: parent
                    text: "⏻"
                    font.pixelSize: 18
                    color: config ? config.textColor : "#ffffff"
                    visible: parent.status !== Image.Ready
                }
            }
        }
        
        background: Rectangle {
            color: {
                if (powerBtn.hovered) return config ? config.bgHover : "#3a3a3a"
                return "transparent"
            }
            radius: config ? config.cornerRadius : 6
            
            Behavior on color {
                ColorAnimation { duration: 150 }
            }
        }
        
        onClicked: togglePowerMenu()
        
        function togglePowerMenu() {
            powerMenuPopup.visible = !powerMenuPopup.visible
        }
        
        // Power Menu Popup
        Popup {
            id: powerMenuPopup
            parent: powerBtn
            anchors.top: powerBtn.bottom
            anchors.topMargin: 8
            anchors.horizontalCenter: powerBtn.horizontalCenter
            
            background: Rectangle {
                color: config ? config.bgColor : "#1e1e1e"
                radius: config ? config.cornerRadius : 8
                border.color: config ? config.borderColor : "#404040"
                border.width: 1
            }
            
            contentItem: ColumnLayout {
                spacing: 4
                anchors.margins: 8
                
                // Header
                Text {
                    text: "Session"
                    color: config ? config.textMuted : "#888888"
                    font.pixelSize: 11
                    font.bold: true
                    leftPadding: 8
                    bottomPadding: 4
                }
                
                // Separator
                Rectangle {
                    Layout.fillWidth: true
                    height: 1
                    color: config ? config.borderColor : "#404040"
                }
                
                // Lock
                SessionButton {
                    icon: "system-lock-screen-symbolic"
                    label: "Lock"
                    shortcut: "Super + L"
                    onTriggered: {
                        if (config) config.spawn("hyprlock", [])
                        powerMenuPopup.visible = false
                    }
                }
                
                // Suspend
                SessionButton {
                    icon: "system-suspend-symbolic"
                    label: "Suspend"
                    shortcut: "Super + S"
                    onTriggered: {
                        if (config) config.spawn("systemctl", ["suspend"])
                        powerMenuPopup.visible = false
                    }
                }
                
                // Logout
                SessionButton {
                    icon: "system-log-out-symbolic"
                    label: "Logout"
                    shortcut: "Super + X"
                    onTriggered: {
                        if (config) config.spawn("wlogout", [])
                        powerMenuPopup.visible = false
                    }
                }
                
                // Restart
                SessionButton {
                    icon: "system-reboot-symbolic"
                    label: "Restart"
                    shortcut: ""
                    onTriggered: {
                        if (config) config.spawn("wlogout", [])
                        powerMenuPopup.visible = false
                    }
                }
                
                // Shutdown
                SessionButton {
                    icon: "system-shutdown-symbolic"
                    label: "Shutdown"
                    shortcut: ""
                    isDestructive: true
                    onTriggered: {
                        if (config) config.spawn("wlogout", [])
                        powerMenuPopup.visible = false
                    }
                }
            }
        }
    }
}

// ───────────────────────────────────────────────────────────
// Session Button Component
// ───────────────────────────────────────────────────────────

component SessionButton {
    BasicButton {
        id: sessionBtn
        
        property string icon: ""
        property string label: ""
        property string shortcut: ""
        property bool isDestructive: false
        property ConfigModule.Config config: null
        signal triggered()
        
        Layout.fillWidth: true
        Layout.preferredHeight: 36
        
        ToolTip.visible: hovered && shortcut !== ""
        ToolTip.text: shortcut
        ToolTip.delay: 400
        
        contentItem: RowLayout {
            spacing: 12
            leftPadding: 8
            rightPadding: 8
            
            // Icon
            Image {
                Layout.preferredWidth: 18
                Layout.preferredHeight: 18
                source: "image://icon/" + icon
                fillMode: Image.PreserveAspectFit
                smooth: true
                
                // Fallback: colored text
                Text {
                    anchors.centerIn: parent
                    text: getIconText()
                    font.pixelSize: 16
                    color: sessionBtn.isDestructive ? "#ff5555" : (config ? config.textColor : "#ffffff")
                    visible: parent.status !== Image.Ready
                }
            }
            
            // Label
            Text {
                Layout.fillWidth: true
                text: sessionBtn.label
                color: sessionBtn.isDestructive ? "#ff5555" : (config ? config.textColor : "#ffffff")
                font.pixelSize: 13
            }
            
            // Shortcut hint
            Text {
                text: sessionBtn.shortcut
                color: config ? config.textMuted : "#888888"
                font.pixelSize: 11
                visible: sessionBtn.shortcut !== ""
            }
        }
        
        background: Rectangle {
            color: {
                if (sessionBtn.hovered) return config ? config.bgHover : "#2a2a2a"
                return "transparent"
            }
            radius: 6
            
            Behavior on color {
                ColorAnimation { duration: 100 }
            }
        }
        
        onClicked: triggered()
        
        function getIconText() {
            switch(icon) {
                case "system-lock-screen-symbolic": return "🔒"
                case "system-suspend-symbolic": return "⏸"
                case "system-log-out-symbolic": return "⎋"
                case "system-reboot-symbolic": return "🔄"
                case "system-shutdown-symbolic": return "⏻"
                default: return "●"
            }
        }
    }
}
