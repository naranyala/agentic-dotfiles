// ═══════════════════════════════════════════════════════════
// Quickshell Configuration - Main Entry Point
// Modular Windows-like taskbar for Niri WM
// ═══════════════════════════════════════════════════════════

import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick

ShellRoot {
    id: root
    
    // ───────────────────────────────────────────────────────
    // Global Configuration Singleton
    // ───────────────────────────────────────────────────────
    
    property Config config: Config {
        id: globalConfig
        
        // Set the spawn function
        function spawn(command, args) {
            processLauncher.spawn(command, args || [])
        }
    }
    
    // ───────────────────────────────────────────────────────
    // Process Manager for spawning applications
    // ───────────────────────────────────────────────────────
    
    ProcessLauncher {
        id: processLauncher
    }
    
    // ───────────────────────────────────────────────────────
    // Application Launcher (bemenu integration)
    // ───────────────────────────────────────────────────────
    
    function launchAppLauncher() {
        processLauncher.spawn("launch.sh", ["apps"])
    }
    
    // ───────────────────────────────────────────────────────
    // Utility Functions
    // ───────────────────────────────────────────────────────
    
    function spawn(command, args) {
        processLauncher.spawn(command, args || [])
    }
    
    // ───────────────────────────────────────────────────────
    // Output Management
    // ───────────────────────────────────────────────────────
    
    Component.onCompleted: {
        console.log("Quickshell loaded - Creating bars on all outputs")
        
        // Create bar for each output
        for (let i = 0; i < Shell.outputs.length; i++) {
            createBar(Shell.outputs[i])
        }
    }
    
    Connections {
        target: Shell
        
        function onOutputAdded(output) {
            console.log("Output added:", output.model)
            createBar(output)
        }
        
        function onOutputRemoved(output) {
            console.log("Output removed:", output.model)
        }
    }
    
    Connections {
        target: Shell
        function onWindowAdded(window) {
            // Windows changed - bars will update via their own connections
        }
        function onWindowRemoved(window) {
            // Windows changed - bars will update via their own connections
        }
    }
    
    function createBar(output) {
        barComponent.createObject(root, {output: output})
    }
    
    // ───────────────────────────────────────────────────────
    // Bar Component Definition
    // ───────────────────────────────────────────────────────
    
    component BarComponent: ShellSurface {
        id: barSurface
        required property var output
        
        output: barSurface.output
        anchor: ShellSurface.Anchor.Bottom
        layer: ShellSurface.Layer.Top
        exclusiveZone: globalConfig.barHeight
        
        color: "transparent"
        
        // Pass config to bar container
        BarContainer {
            anchors.fill: parent
            output: barSurface.output
            config: globalConfig
        }
    }
}
