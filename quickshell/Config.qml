// ═══════════════════════════════════════════════════════════
// Config Singleton - Global configuration with error handling
// ═══════════════════════════════════════════════════════════

import QtQuick

QtObject {
    id: config
    
    // ───────────────────────────────────────────────────────
    // Error Handling State
    // ───────────────────────────────────────────────────────
    
    property bool hasError: false
    property string errorMessage: ""
    property var errorHandler: null
    
    // Report an error
    function reportError(message) {
        hasError = true
        errorMessage = message
        console.error("[Config Error]", message)
        
        if (errorHandler && typeof errorHandler === 'function') {
            errorHandler(message)
        }
    }
    
    // Clear errors
    function clearError() {
        hasError = false
        errorMessage = ""
    }
    
    // Safe property getter with fallback
    function safeGet(value, fallback) {
        if (value === undefined || value === null) {
            return fallback
        }
        return value
    }
    
    // ───────────────────────────────────────────────────────
    // Colors (Windows 11 Dark Theme)
    // Fallback values included
    // ───────────────────────────────────────────────────────
    
    readonly property color bgColor:     tryGetColor(configData.bgColor, "#202020")
    readonly property color bgHover:     tryGetColor(configData.bgHover, "#3a3a3a")
    readonly property color bgActive:    tryGetColor(configData.bgActive, "#4a4a4a")
    readonly property color accentColor: tryGetColor(configData.accentColor, "#4a9eff")
    readonly property color textColor:   tryGetColor(configData.textColor, "#ffffff")
    readonly property color textMuted:   tryGetColor(configData.textMuted, "#aaaaaa")
    readonly property color borderColor: tryGetColor(configData.borderColor, "#404040")
    
    function tryGetColor(value, fallback) {
        if (!value || value === "") return fallback
        // Basic color validation
        if (typeof value === 'string' && (value.startsWith('#') || value.startsWith('rgba'))) {
            return value
        }
        return fallback
    }
    
    // ───────────────────────────────────────────────────────
    // Dimensions with validation
    // ───────────────────────────────────────────────────────
    
    readonly property int barHeight: tryGetInt(configData.barHeight, 48, 20, 200)
    readonly property int iconSize: tryGetInt(configData.iconSize, 24, 8, 64)
    readonly property int cornerRadius: tryGetInt(configData.cornerRadius, 8, 0, 24)
    readonly property int padding: tryGetInt(configData.padding, 8, 0, 48)
    
    function tryGetInt(value, defaultValue, minValue, maxValue) {
        if (value === undefined || value === null || isNaN(value)) {
            return defaultValue
        }
        const num = Number(value)
        if (num < minValue) return minValue
        if (num > maxValue) return maxValue
        return num
    }
    
    // ───────────────────────────────────────────────────────
    // Behavior
    // ───────────────────────────────────────────────────────
    
    readonly property bool showWorkspaceIndicator: safeGet(configData.showWorkspaceIndicator, true)
    readonly property bool groupSimilarWindows: safeGet(configData.groupSimilarWindows, false)
    readonly property int clockFormat: safeGet(configData.clockFormat, 0)  // 0 = 12h, 1 = 24h
    
    // ───────────────────────────────────────────────────────
    // External Data (can be set from main.qml)
    // ───────────────────────────────────────────────────────
    
    property var configData: ({})
    
    // Set configuration from external source
    function setConfig(data) {
        if (data && typeof data === 'object') {
            configData = Object.assign({}, configData, data)
        }
    }
    
    // ───────────────────────────────────────────────────────
    // Spawn Function (set by main.qml)
    // ───────────────────────────────────────────────────────
    
    property var spawnFunction: null
    
    function spawn(command, args) {
        if (hasError) {
            console.warn("[Config] Cannot spawn while in error state")
            return
        }
        
        if (!command || typeof command !== 'string') {
            reportError("Invalid command: " + command)
            return
        }
        
        if (spawnFunction && typeof spawnFunction === 'function') {
            try {
                spawnFunction(command, args || [])
            } catch (e) {
                reportError("Spawn failed: " + e.message)
            }
        } else {
            console.warn("[Config] No spawn function set, command:", command)
        }
    }
    
    // ───────────────────────────────────────────────────────
    // Utility Functions
    // ───────────────────────────────────────────────────────
    
    // Format time with error handling
    function formatTime(date, format24h) {
        if (!date || !(date instanceof Date) || isNaN(date.getTime())) {
            return "--:--"
        }
        
        try {
            return format24h 
                ? Qt.formatTime(date, "HH:mm")
                : Qt.formatTime(date, "h:mm AP")
        } catch (e) {
            console.error("[Config] Format time error:", e)
            return "--:--"
        }
    }
    
    // Format date with error handling
    function formatDate(date) {
        if (!date || !(date instanceof Date) || isNaN(date.getTime())) {
            return "--/--/----"
        }
        
        try {
            return Qt.formatDate(date, "M/d/yyyy")
        } catch (e) {
            console.error("[Config] Format date error:", e)
            return "--/--/----"
        }
    }
    
    // Get volume icon with validation
    function getVolumeIcon(volume, muted) {
        if (muted) return "🔇"
        if (volume === undefined || volume === null || isNaN(volume)) return "🔈"
        if (volume > 0.66) return "🔊"
        if (volume > 0.33) return "🔉"
        return "🔈"
    }
    
    // ───────────────────────────────────────────────────────
    // Component Lifecycle
    // ───────────────────────────────────────────────────────
    
    Component.onCompleted: {
        console.log("[Config] Initialized")
        console.log("[Config] barHeight:", barHeight)
        console.log("[Config] iconSize:", iconSize)
        console.log("[Config] accentColor:", accentColor)
    }
    
    Component.onDestruction: {
        console.log("[Config] Destroyed")
    }
}
