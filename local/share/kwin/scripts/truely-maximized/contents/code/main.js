/**
 * KWin Script: Panel Edge Activator (Multi-Edge, Multi-Panel Version)
 *
 * This script activates different panels based on edge location:
 * - Top edges/corners → Panel ID 95
 * - Bottom edges/corners → Panel ID 200
 * - Side edges → Panel ID 95 (default)
 *
 * Configured in System Settings → Workspace Behavior → Screen Edges.
 *
 * D-Bus Call:
 * qdbus org.kde.kglobalaccel /component/plasmashell org.kde.kglobalaccel.Component.invokeShortcut "activate widget [ID]"
 */

// Track registered edges so we can unregister on config changes
var registeredBorders = [];
var lastScreenEdge = 0;

// Define edge constants based on KWin ElectricBorder enum
var EdgeConstants = {
    ElectricTop: 0,
    ElectricTopRight: 1,
    ElectricBottom: 2,
    ElectricBottomRight: 3,
    ElectricLeft: 4,
    ElectricBottomLeft: 5,
    ElectricRight: 6,
    ElectricTopLeft: 7
};

// Define which edges are top vs bottom
var TopEdges = [EdgeConstants.ElectricTop, EdgeConstants.ElectricTopRight, EdgeConstants.ElectricTopLeft];
var BottomEdges = [EdgeConstants.ElectricBottom, EdgeConstants.ElectricBottomRight, EdgeConstants.ElectricBottomLeft];

/**
 * Determine which panel to activate based on edge type
 */
function getPanelIdForEdge(border) {
    if (TopEdges.indexOf(border) !== -1) {
        return "95";  // Top edges activate panel 95
    } else if (BottomEdges.indexOf(border) !== -1) {
        return "200"; // Bottom edges activate panel 200
    } else {
        return "95";  // Side edges default to panel 95
    }
}

/**
 * Get edge name for logging
 */
function getEdgeName(border) {
    switch(border) {
        case EdgeConstants.ElectricTop: return "Top";
        case EdgeConstants.ElectricTopRight: return "TopRight";
        case EdgeConstants.ElectricBottom: return "Bottom";
        case EdgeConstants.ElectricBottomRight: return "BottomRight";
        case EdgeConstants.ElectricLeft: return "Left";
        case EdgeConstants.ElectricBottomLeft: return "BottomLeft";
        case EdgeConstants.ElectricRight: return "Right";
        case EdgeConstants.ElectricTopLeft: return "TopLeft";
        default: return "Unknown(" + border + ")";
    }
}

/**
 * Activate the specified panel via D-Bus
 */
function activatePanel(panelId, edgeName) {
    print("Panel Edge Script: Activating panel " + panelId + " via KGlobalAccel (triggered by " + edgeName + " edge)...");
    try {
        callDBus(
            "org.kde.kglobalaccel",
            "/component/plasmashell",
            "org.kde.kglobalaccel.Component",
            "invokeShortcut",
            "activate widget " + panelId,
            function(result) {
                print("Panel Edge Script: Panel " + panelId + " activated successfully. Result: " + result);
            }
        );
        print("Panel Edge Script: D-Bus call sent successfully for panel " + panelId);
    } catch (error) {
        print("Panel Edge Script: Error calling D-Bus method for panel " + panelId + ": " + error);
        print("Panel Edge Script: Check if KGlobalAccel is running and the shortcut exists for panel " + panelId + ".");
    }
}

/**
 * Create edge-specific callback that knows which edge was triggered
 */
function createEdgeCallback(border) {
    return function() {
        if (Date.now() - lastScreenEdge < 200) {
            // Prevent double-trigger bug in KWin (enforce 200ms cooldown)
            return;
        }
        lastScreenEdge = Date.now();

        var edgeName = getEdgeName(border);
        var panelId = getPanelIdForEdge(border);

        print("Panel Edge Script: " + edgeName + " edge triggered!");
        activatePanel(panelId, edgeName);
    };
}

/**
 * Register all screen edges chosen by the user in System Settings
 */
function registerEdges() {
    // Unregister old edges first
    for (var i in registeredBorders) {
        unregisterScreenEdge(registeredBorders[i]);
    }
    registeredBorders = [];

    var borders = readConfig("BorderActivate", "").toString().split(",");
    print("Panel Edge Script: Found configured borders: " + borders);

    for (var i in borders) {
        var border = parseInt(borders[i]);
        if (isFinite(border)) {
            var callback = createEdgeCallback(border);
            var success = registerScreenEdge(border, callback);
            if (success) {
                registeredBorders.push(border);
                var edgeName = getEdgeName(border);
                var panelId = getPanelIdForEdge(border);
                print("Panel Edge Script: ✓ Registered " + edgeName + " edge (" + border + ") → Panel " + panelId);
            } else {
                print("Panel Edge Script: ✗ Failed to register edge: " + border + " (already in use?)");
            }
        }
    }

    if (registeredBorders.length === 0) {
        print("Panel Edge Script: No screen edges configured.");
    }
}

/**
 * Re-register edges when config changes
 */
function onConfigurationChanged() {
    print("Panel Edge Script: Config changed → re-registering edges...");
    registerEdges();
}

/**
 * Initialize the script
 */
function initializeScript() {
    print("Panel Edge Script: Panel Edge Activator v2.0 - Multi-Panel Version Starting...");
    print("Panel Edge Script: Top edges (Top/TopLeft/TopRight) → Panel 95");
    print("Panel Edge Script: Bottom edges (Bottom/BottomLeft/BottomRight) → Panel 200");
    print("Panel Edge Script: Side edges (Left/Right) → Panel 95 (default)");

    registerEdges();

    try {
        options.configChanged.connect(onConfigurationChanged);
        print("Panel Edge Script: ✓ Connected to configuration change events");
    } catch (e) {
        print("Panel Edge Script: Could not connect to config changes: " + e);
    }

    if (registeredBorders.length > 0) {
        print("Panel Edge Script: ✓ Script initialized with " + registeredBorders.length + " edge(s)!");
    } else {
        print("Panel Edge Script: ✗ No edges registered. Configure them in System Settings → Screen Edges.");
    }
}

// Start the script
initializeScript();


