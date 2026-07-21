/**
 * KWin Script: Panel Edge Activator (Multi-Edge, Multi-Panel Version)
 *
 * This script activates different panels based on edge location:
 * - Top edges/corners → Configurable Top Shortcut
 * - Bottom edges/corners → Configurable Bottom Shortcut
 *
 * Configured in System Settings → Workspace Behavior → Screen Edges.
 */

// Track registered edges so we can unregister on config changes
var registeredBorders = [];
var lastScreenEdge = 0;
var configChangeTimer = null;
var CONFIG_DEBOUNCE_MS = 500;  // Debounce config changes to avoid oscillation

// Settings cache
var settings = {
    topShortcut: "activate widget 95",
    bottomShortcut: "activate widget 200"
};

// Define edge constants based on KWin ElectricBorder enum (KWin 6.x)
var EdgeConstants = {
    ElectricTop: 0,
    ElectricTopRight: 1,
    ElectricRight: 2,
    ElectricBottomRight: 3,
    ElectricBottom: 4,
    ElectricBottomLeft: 5,
    ElectricLeft: 6,
    ElectricTopLeft: 7
};

// Define which edges are top vs bottom
var TopEdges = [EdgeConstants.ElectricTop, EdgeConstants.ElectricTopRight, EdgeConstants.ElectricTopLeft];
var BottomEdges = [EdgeConstants.ElectricBottom, EdgeConstants.ElectricBottomRight, EdgeConstants.ElectricBottomLeft];

/**
 * Determine which shortcut to trigger based on edge type
 */
function getShortcutForEdge(border) {
    if (TopEdges.indexOf(border) !== -1) {
        return settings.topShortcut;
    } else if (BottomEdges.indexOf(border) !== -1) {
        return settings.bottomShortcut;
    } else {
        return settings.topShortcut; // Side edges default to top
    }
}

/**
 * Get edge name for logging
 */
function getEdgeName(border) {
    switch (border) {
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
 * Activate the shortcut via D-Bus
 */
function triggerShortcut(shortcutName, edgeName) {
    print("Panel Edge Script: Triggering shortcut '" + shortcutName + "' (" + edgeName + ")");
    callDBus(
        "org.kde.kglobalaccel",
        "/component/plasmashell",
        "org.kde.kglobalaccel.Component",
        "invokeShortcut",
        shortcutName
    );
}

/**
 * Create edge-specific callback that knows which edge was triggered
 */
function createEdgeCallback(border) {
    return function () {
        var now = Date.now();
        if (now - lastScreenEdge < 300) {
            // Prevent double-trigger bug in KWin (enforce 300ms cooldown)
            return;
        }
        lastScreenEdge = now;

        var edgeName = getEdgeName(border);
        var shortcutName = getShortcutForEdge(border);

        print("Panel Edge Script: " + edgeName + " edge triggered!");
        triggerShortcut(shortcutName, edgeName);
    };
}

/**
 * Parse BorderActivate config value and return valid border integers
 */
function parseBorders(configValue) {
    var result = [];
    if (!configValue || configValue.toString().trim() === "") {
        return result;
    }
    var parts = configValue.toString().split(",");
    for (var i = 0; i < parts.length; i++) {
        var border = parseInt(parts[i].trim());
        if (isFinite(border) && border >= 0 && border <= 7) {
            result.push(border);
        }
    }
    return result;
}

/**
 * Check if two border arrays are equal
 */
function bordersEqual(a, b) {
    if (a.length !== b.length) return false;
    var sortedA = a.slice().sort();
    var sortedB = b.slice().sort();
    for (var i = 0; i < sortedA.length; i++) {
        if (sortedA[i] !== sortedB[i]) return false;
    }
    return true;
}

/**
 * Load shortcuts from configuration
 */
function loadSettings() {
    settings.topShortcut = readConfig("topShortcut", "activate widget 95");
    settings.bottomShortcut = readConfig("bottomShortcut", "activate widget 200");
    print("Panel Edge Script: Settings loaded — Top: " + settings.topShortcut + ", Bottom: " + settings.bottomShortcut);
}

/**
 * Register all screen edges chosen by the user in System Settings
 */
function registerEdges() {
    loadSettings();

    var configValue = readConfig("BorderActivate", "");
    var newBorders = parseBorders(configValue);

    print("Panel Edge Script: Config read — BorderActivate = '" + configValue + "' → parsed " + newBorders.length + " border(s)");

    // Ignore empty config if we already have edges registered (spurious oscillation)
    if (newBorders.length === 0 && registeredBorders.length > 0) {
        print("Panel Edge Script: Ignoring empty config (keeping " + registeredBorders.length + " existing edge(s) registered)");
        return;
    }

    // Unregister old edges
    for (var i = 0; i < registeredBorders.length; i++) {
        unregisterScreenEdge(registeredBorders[i]);
    }
    registeredBorders = [];

    // Register new edges
    for (var i = 0; i < newBorders.length; i++) {
        var border = newBorders[i];
        var callback = createEdgeCallback(border);
        var success = registerScreenEdge(border, callback);
        if (success) {
            registeredBorders.push(border);
            var edgeName = getEdgeName(border);
            var shortcutName = getShortcutForEdge(border);
            print("Panel Edge Script: ✓ Registered " + edgeName + " edge (" + border + ") → Shortcut " + shortcutName);
        } else {
            print("Panel Edge Script: ✗ Failed to register edge: " + border + " (already in use?)");
        }
    }

    if (registeredBorders.length === 0) {
        print("Panel Edge Script: No screen edges configured.");
    } else {
        print("Panel Edge Script: ✓ " + registeredBorders.length + " edge(s) active");
    }
}

/**
 * Re-register edges when config changes
 */
function onConfigurationChanged() {
    print("Panel Edge Script: Config change detected, updating...");
    registerEdges();
}

/**
 * Initialize the script
 */
function initializeScript() {
    print("Panel Edge Script: Panel Edge Activator v4.0 - Shortcut Integrated Starting...");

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
