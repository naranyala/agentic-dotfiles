// ═══════════════════════════════════════════════════════════
// System Tray Section - Clock, Volume, Network, Power
// ═══════════════════════════════════════════════════════════

import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Controls.Basic as Basic
import "Config.qml" as ConfigModule

Rectangle {
    id: systemTraySection
    color: "transparent"
    implicitWidth: systemTrayRow.implicitWidth + 16
    
    // Required config property
    property ConfigModule.Config config: null
    
    RowLayout {
        id: systemTrayRow
        anchors.centerIn: parent
        spacing: config ? config.padding : 8
        
        // ───────────────────────────────────────────────────
        // Volume Control
        // ───────────────────────────────────────────────────
        
        VolumeControl {
            Layout.alignment: Qt.AlignVCenter
            config: systemTraySection.config
        }
        
        // ───────────────────────────────────────────────────
        // Separator
        // ───────────────────────────────────────────────────
        
        Rectangle {
            Layout.preferredWidth: 1
            Layout.preferredHeight: 20
            color: config ? config.borderColor : "#404040"
        }
        
        // ───────────────────────────────────────────────────
        // Clock
        // ───────────────────────────────────────────────────
        
        Clock {
            Layout.alignment: Qt.AlignVCenter
            config: systemTraySection.config
        }
        
        // ───────────────────────────────────────────────────
        // Show Desktop Button (far right)
        // ───────────────────────────────────────────────────
        
        ShowDesktopButton {
            Layout.alignment: Qt.AlignVCenter
            config: systemTraySection.config
        }
    }
}

// ───────────────────────────────────────────────────────────
// Volume Control Component
// ───────────────────────────────────────────────────────────

component VolumeControl {
    BasicButton {
        id: volBtn
        property real volume: 0.7
        property bool muted: false
        property ConfigModule.Config config: null
        
        ToolTip.visible: hovered
        ToolTip.text: muted ? "Muted" : "Volume: " + Math.round(volume * 100) + "%"
        ToolTip.delay: 400
        
        contentItem: RowLayout {
            spacing: 6
            
            Text {
                text: getVolumeIcon()
                font.pixelSize: 18
            }
            
            Text {
                text: Math.round(volBtn.volume * 100) + "%"
                color: config ? config.textColor : "#ffffff"
                font.pixelSize: 12
                visible: volBtn.hovered
            }
        }
        
        background: Rectangle {
            color: volBtn.hovered ? (config ? config.bgHover : "#3a3a3a") : "transparent"
            radius: config ? config.cornerRadius : 8
        }
        
        onClicked: toggleMute()
        
        function getVolumeIcon() {
            if (muted) return "🔇"
            if (volume > 0.66) return "🔊"
            if (volume > 0.33) return "🔉"
            return "🔈"
        }
        
        function toggleMute() {
            muted = !muted
            if (config) {
                config.spawn("wpctl", ["set-mute", "@DEFAULT_AUDIO_SINK@", muted ? "1" : "0"])
            }
        }
        
        // Volume slider popup
        Popup {
            id: volPopup
            parent: volBtn
            anchors.bottom: volBtn.top
            anchors.bottomMargin: 8
            anchors.horizontalCenter: volBtn.horizontalCenter
            
            background: Rectangle {
                color: config ? config.bgColor : "#202020"
                radius: config ? config.cornerRadius : 8
                border.color: config ? config.borderColor : "#404040"
                border.width: 1
            }
            
            contentItem: ColumnLayout {
                spacing: 12
                anchors.margins: 12
                
                Text {
                    text: "Volume"
                    color: config ? config.textColor : "#ffffff"
                    font.pixelSize: 12
                    font.bold: true
                }
                
                Slider {
                    Layout.preferredWidth: 150
                    from: 0
                    to: 1
                    value: volBtn.volume
                    onMoved: {
                        volBtn.volume = value
                        if (config) {
                            config.spawn("wpctl", ["set-volume", "@DEFAULT_AUDIO_SINK@", value.toString()])
                        }
                    }
                    
                    background: Rectangle {
                        x: volPopup.leftPadding
                        y: volPopup.topPadding + volPopup.availableHeight / 2 - height / 2
                        implicitWidth: 150
                        implicitHeight: 4
                        color: config ? config.bgHover : "#3a3a3a"
                        radius: 2
                        
                        Rectangle {
                            width: parent.visualPosition * parent.width
                            height: parent.height
                            color: config ? config.accentColor : "#4a9eff"
                            radius: 2
                        }
                    }
                    
                    handle: Rectangle {
                        x: parent.leftPadding + parent.visualPosition * (parent.availableWidth - width)
                        y: parent.topPadding + parent.availableHeight / 2 - height / 2
                        implicitWidth: 16
                        implicitHeight: 16
                        radius: 8
                        color: config ? config.textColor : "#ffffff"
                        border.color: config ? config.bgHover : "#3a3a3a"
                        border.width: 2
                    }
                }
            }
        }
    }
}

// ───────────────────────────────────────────────────────────
// Clock Component
// ───────────────────────────────────────────────────────────

component Clock {
    BasicButton {
        id: clockBtn
        property string currentTime: ""
        property string currentDate: ""
        property ConfigModule.Config config: null
        
        Timer {
            interval: 1000
            running: true
            repeat: true
            onTriggered: updateTime()
        }
        
        function updateTime() {
            const now = new Date()
            clockBtn.currentTime = (config && config.clockFormat === 1)
                ? Qt.formatTime(now, "HH:mm")
                : Qt.formatTime(now, "h:mm AP")
            clockBtn.currentDate = Qt.formatDate(now, "M/d/yyyy")
        }
        
        Component.onCompleted: updateTime()
        
        contentItem: ColumnLayout {
            spacing: 0
            horizontalAlignment: Qt.AlignHCenter
            
            Text {
                text: clockBtn.currentTime
                color: config ? config.textColor : "#ffffff"
                font.pixelSize: 13
                font.family: "Sans Serif"
                font.bold: true
            }
            
            Text {
                text: clockBtn.currentDate
                color: config ? config.textMuted : "#aaaaaa"
                font.pixelSize: 11
                font.family: "Sans Serif"
            }
        }
        
        background: Rectangle {
            color: clockBtn.hovered ? (config ? config.bgHover : "#3a3a3a") : "transparent"
            radius: config ? config.cornerRadius : 8
        }
        
        onClicked: {
            // Could open calendar popup here
        }
    }
}

// ───────────────────────────────────────────────────────────
// Show Desktop Button
// ───────────────────────────────────────────────────────────

component ShowDesktopButton {
    BasicButton {
        id: showDesktopBtn
        property ConfigModule.Config config: null
        
        ToolTip.visible: hovered
        ToolTip.text: "Show Desktop"
        ToolTip.delay: 400
        
        contentItem: Rectangle {
            width: 12
            height: 24
            color: showDesktopBtn.hovered ? (config ? config.bgHover : "#3a3a3a") : "#303030"
            border.color: showDesktopBtn.hovered ? (config ? config.accentColor : "#4a9eff") : "#505050"
            border.width: 1
            radius: 2
        }
        
        background: Rectangle {
            color: "transparent"
        }
        
        onClicked: {
            // Minimize all windows
            for (let i = 0; i < Shell.windows.length; i++) {
                Shell.windows[i].setMinimized(true)
            }
        }
    }
}
