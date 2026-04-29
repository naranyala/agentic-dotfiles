// ═══════════════════════════════════════════════════════════
// Bar Container - Main taskbar layout
// ═══════════════════════════════════════════════════════════

import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Controls.Basic as Basic
import "Config.qml" as ConfigModule
import "SessionSection.qml" as SessionModule

Rectangle {
    id: barContainer
    
    // Required properties passed from parent
    required property var output
    required property ConfigModule.Config config
    
    color: Qt.rgba(0.125, 0.125, 0.125, 0.95)
    
    // Top border for subtle separation
    Rectangle {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: 1
        color: Qt.rgba(0.25, 0.25, 0.25, 1)
    }
    
    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: config.padding
        anchors.rightMargin: config.padding
        spacing: config.padding
        
        // ───────────────────────────────────────────────────
        // Left Section - Start Button & Pinned Apps
        // ───────────────────────────────────────────────────
        
        StartSection {
            Layout.alignment: Qt.AlignLeft | Qt.AlignVCenter
            Layout.preferredHeight: parent.height - (config.padding * 2)
            config: barContainer.config
        }
        
        Item {
            Layout.fillWidth: true
        }
        
        // ───────────────────────────────────────────────────
        // Center Section - Task List (Open Windows)
        // ───────────────────────────────────────────────────
        
        TaskList {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignHCenter | Qt.AlignVCenter
            Layout.preferredHeight: parent.height - (config.padding * 2)
            output: barContainer.output
            config: barContainer.config
        }
        
        Item {
            Layout.fillWidth: true
        }
        
        // ───────────────────────────────────────────────────
        // Right Section - System Tray, Clock & Session
        // ───────────────────────────────────────────────────
        
        SystemTraySection {
            Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
            Layout.preferredHeight: parent.height - (config.padding * 2)
            config: barContainer.config
        }
        
        // Separator
        Rectangle {
            Layout.preferredWidth: 1
            Layout.preferredHeight: 20
            color: config.borderColor
        }
        
        // ───────────────────────────────────────────────────
        // Session Section - Power Menu
        // ───────────────────────────────────────────────────
        
        SessionModule.SessionSection {
            Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
            Layout.preferredHeight: parent.height - (config.padding * 2)
            config: barContainer.config
        }
    }
}
