# Deep Analysis: Panel Edge Activator

## 1. Overview
**Panel Edge Activator** is a KWin Script for KDE Plasma that allows users to activate specific Plasma panels by moving the mouse cursor to screen edges. It is designed to mimic the behavior of "waiting for screen edge" to unhide auto-hidden panels, but implemented via a script that triggers global shortcuts.

**Key Feature**: It distinguishes between **Top** and **Bottom** edges to activate different panels (Panel 95 vs Panel 200), allowing for a multi-panel setup.

## 2. File Structure
The project follows the standard KPackage structure for KWin scripts:

*   **[metadata.json](file://__HOME__/.local/share/kwin/scripts/panelEdgeActivator/metadata.json)**: Plugin metadata. Defines the ID `panelEdgeActivator`, entry point [code/main.js](file://__HOME__/.local/share/kwin/scripts/panelEdgeActivator/contents/code/main.js), and explicitly enables `X-KWin-Border-Activate` (though the script also manually handles registration).
*   **[contents/code/main.js](file://__HOME__/.local/share/kwin/scripts/panelEdgeActivator/contents/code/main.js)**: The core logic script (JavaScript/QtScript).
*   **[contents/config/main.xml](file://__HOME__/.local/share/kwin/scripts/panelEdgeActivator/contents/config/main.xml)**: Configuration interface definition (KConfigXT).

## 3. Code Logic Analysis ([main.js](file://__HOME__/.local/share/kwin/scripts/panelEdgeActivator/contents/code/main.js))

The script is versioned as "v2.0 - Multi-Panel Version".

### Core Components
1.  **Edge Constants**: Maps KWin's `ElectricBorder` enums (0-7 for edges/corners) to readable names.
2.  **Panel Mapping**:
    *   **Top Edges** (0, 1, 7): Mapped to **Panel ID 95**.
    *   **Bottom Edges** (3, 4, 5): Mapped to **Panel ID 200**.
    *   **Side Edges** (2, 6): Default to **Panel ID 95**.
3.  **Activation Mechanism**:
    *   Instead of using KWin's internal panel hiding API (which might not be exposed to scripts), it uses **D-Bus** to call `org.kde.kglobalaccel`.
    *   Command: `invokeShortcut("activate widget [ID]")`.
    *   This effectively simulates the user pressing the keyboard shortcut assigned to that panel.

### Execution Flow
1.  **[initializeScript()](file://__HOME__/.local/share/kwin/scripts/panelEdgeActivator/contents/code/main.js#140-164)**: Entry point. Prints version info and calls [registerEdges()](file://__HOME__/.local/share/kwin/scripts/panelEdgeActivator/contents/code/main.js#98-131). Connects to `options.configChanged` signal.
2.  **[registerEdges()](file://__HOME__/.local/share/kwin/scripts/panelEdgeActivator/contents/code/main.js#98-131)**:
    *   Reads configuration: `readConfig("BorderActivate", "")`.
    *   Splits the comma-separated string of border IDs.
    *   Iterates and registers functionality for each border using `registerScreenEdge()`.
3.  **[createEdgeCallback(border)](file://__HOME__/.local/share/kwin/scripts/panelEdgeActivator/contents/code/main.js#79-97)**:
    *   Returns a closure function specific to that edge.
    *   **Debounce**: Checks `Date.now() - lastScreenEdge < 200` to prevent double-triggering (a known KWin issue).
    *   Resolves the Panel ID based on the triggered border using [getPanelIdForEdge()](file://__HOME__/.local/share/kwin/scripts/panelEdgeActivator/contents/code/main.js#35-47).
    *   Calls [activatePanel()](file://__HOME__/.local/share/kwin/scripts/panelEdgeActivator/contents/code/main.js#65-78).

## 4. Configuration Discrepancy (Potential Bug)

There is a mismatch between the configuration definition and the script usage:

*   **[contents/config/main.xml](file://__HOME__/.local/share/kwin/scripts/panelEdgeActivator/contents/config/main.xml)**: Defines a config entry named **`screenEdge`** (Type: Int).
    ```xml
    <entry name="screenEdge" type="Int"> ... </entry>
    ```
*   **[contents/code/main.js](file://__HOME__/.local/share/kwin/scripts/panelEdgeActivator/contents/code/main.js)**: Reads a config entry named **`BorderActivate`**.
    ```javascript
    var borders = readConfig("BorderActivate", "").toString().split(",");
    ```

**Implication**: If the user uses the generic configuration UI generated from [main.xml](file://__HOME__/.local/share/kwin/scripts/panelEdgeActivator/contents/config/main.xml), it will save the setting to the `screenEdge` key in `kwinrc`. However, the script looks for `BorderActivate`. Unless `X-KWin-Border-Activate: true` in [metadata.json](file://__HOME__/.local/share/kwin/scripts/panelEdgeActivator/metadata.json) magically maps the KCM output to a "BorderActivate" key (which it sometimes does for specific KCMs), custom configuration might fail to load.

## 5. Critique & Limitations

### 1. Hardcoded Panel IDs (Critical)
The script strictly uses Panel IDs **95** and **200**.
*   **Problem**: Panel IDs in KDE Plasma are assigned dynamically when panels are created. They are not consistent across different user installations or even re-installations.
*   **Result**: This script will **fail silently** for almost any user except the original author, unless they happen to have panels with exactly these IDs.
*   **Fix**: The Panel IDs must be configurable, or the script needs a way to discover panels (difficult from KWin script sandbox).

### 2. D-Bus Dependency
Relies on `org.kde.kglobalaccel`. If KDE changes the D-Bus interface or the shortcut name format ("activate widget [ID]"), the script will break.

### 3. Limited "Side" Support
Side edges default to Panel 95 (Top). There is no logic for a vertical panel on the left/right or a specific "Side Panel" ID.

## 6. Recommendations
1.  **Make Panel IDs Configurable**: Add inputs in [main.xml](file://__HOME__/.local/share/kwin/scripts/panelEdgeActivator/contents/config/main.xml) for "Top Panel ID" and "Bottom Panel ID".
2.  **Fix Config Key Mismatch**: Align [main.xml](file://__HOME__/.local/share/kwin/scripts/panelEdgeActivator/contents/config/main.xml) and [main.js](file://__HOME__/.local/share/kwin/scripts/panelEdgeActivator/contents/code/main.js) variable names.
3.  **Dynamic Discovery**: If possible, enumerate available panels to let the user select them in settings, rather than typing IDs.
