import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.plasma5support as Plasma5Support
import org.kde.plasma.components as PlasmaComponents3
import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore

PlasmoidItem {
    id: root
    
    property string batteryPercentage: "N/A"
    property bool isCharging: false
    property string batteryStatus: "Unknown"
    
    // Configuration properties - Simplified
    property int fontSize: plasmoid.configuration.fontSize || 110
    property string fontWeight: plasmoid.configuration.fontWeight || "Medium"
    property int updateInterval: plasmoid.configuration.updateInterval || 5
    property bool customColors: plasmoid.configuration.customColors || false
    property color lowBatteryColor: plasmoid.configuration.lowBatteryColor || "#ff4444"
    property color mediumBatteryColor: plasmoid.configuration.mediumBatteryColor || "#ffaa00"
    property color normalBatteryColor: plasmoid.configuration.normalBatteryColor || "#ffffff"
    
    // System tray compatibility
    property bool inSystemTray: (plasmoid.containmentType === "SystemTray")
    
    // Status for system tray
    Plasmoid.status: {
        var percentage = parseInt(batteryPercentage.replace('%', ''))
        if (isNaN(percentage)) return PlasmaCore.Types.ActiveStatus
        if (percentage <= 15) return PlasmaCore.Types.NeedsAttentionStatus
        return PlasmaCore.Types.ActiveStatus
    }
    
    preferredRepresentation: compactRepresentation
    
    // No background for clean look
    Plasmoid.backgroundHints: "NoBackground"
    
    // Data source for battery information
    Plasma5Support.DataSource {
        id: batteryDataSource
        engine: "powermanagement"
        connectedSources: ["Battery0", "AC Adapter", "Battery"]
        interval: updateInterval * 1000
        
        onNewData: function(sourceName, data) {
            if (sourceName === "Battery0" || sourceName === "Battery") {
                if (data["Percent"] !== undefined) {
                    root.batteryPercentage = Math.round(data["Percent"]) + "%"
                }
                if (data["State"] !== undefined) {
                    root.isCharging = (data["State"] === "Charging")
                    root.batteryStatus = data["State"]
                }
            }
        }
    }
    
    // Function to get enhanced font weight
    function getFontWeight() {
        switch(fontWeight) {
            case "Light": return Font.Light
            case "Normal": return Font.Normal
            case "Medium": return Font.Medium
            case "SemiBold": return Font.DemiBold
            case "Bold": return Font.Bold
            case "ExtraBold": return Font.ExtraBold
            default: return Font.Medium
        }
    }
    
    // Function to get color based on fixed thresholds
    function getTextColor() {
        var percentage = parseInt(batteryPercentage.replace('%', ''))
        if (isNaN(percentage)) return customColors ? normalBatteryColor : Kirigami.Theme.textColor
        
        if (customColors) {
            if (percentage <= 15) return lowBatteryColor
            if (percentage <= 30) return mediumBatteryColor
            return normalBatteryColor
        } else {
            if (percentage <= 15) return Kirigami.Theme.negativeTextColor
            if (percentage <= 30) return Kirigami.Theme.neutralTextColor
            return Kirigami.Theme.textColor
        }
    }
    
    // Compact representation with absolute centering
    compactRepresentation: Rectangle {
        color: "transparent"
        
        // Calculate size based on text dimensions
        Layout.preferredWidth: Math.max(batteryText.contentWidth + 8, 30)
        Layout.preferredHeight: Math.max(batteryText.contentHeight + 4, 20)
        Layout.minimumWidth: batteryText.contentWidth
        Layout.minimumHeight: batteryText.contentHeight
        
        MouseArea {
            id: mouseArea
            anchors.fill: parent
            hoverEnabled: true
            
            onClicked: {
                plasmoid.expanded = !plasmoid.expanded
            }
        }
        
        Text {
            id: batteryText
            
            // Absolute center positioning
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter: parent.verticalCenter
            
            // Always show percentage with % sign
            text: root.batteryPercentage
            
            // Text properties for perfect centering
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            
            // Enhanced typography
            font.family: Kirigami.Theme.defaultFont.family
            font.pixelSize: Math.max(Kirigami.Theme.defaultFont.pixelSize * (fontSize / 100.0), 10)
            font.weight: getFontWeight()
            
            // Color based on battery level
            color: getTextColor()
            
            // Perfect text rendering
            renderType: Text.NativeRendering
            antialiasing: true
            
            // Subtle hover effect
            opacity: mouseArea.containsMouse ? 0.8 : 1.0
            
            Behavior on opacity {
                NumberAnimation { duration: 150 }
            }
        }
    }
    
    // Full representation (tooltip/popup)
    fullRepresentation: Item {
        Layout.preferredWidth: Kirigami.Units.gridUnit * 12
        Layout.preferredHeight: Kirigami.Units.gridUnit * 6
        
        ColumnLayout {
            anchors.centerIn: parent
            spacing: Kirigami.Units.largeSpacing
            
            Kirigami.Icon {
                Layout.alignment: Qt.AlignHCenter
                width: Kirigami.Units.iconSizes.large
                height: width
                source: {
                    var percentage = parseInt(root.batteryPercentage.replace('%', ''))
                    if (isNaN(percentage)) return "battery-missing"
                    if (root.isCharging) return "battery-charging"
                    if (percentage >= 90) return "battery-100"
                    if (percentage >= 80) return "battery-080"
                    if (percentage >= 60) return "battery-060"
                    if (percentage >= 40) return "battery-040"
                    if (percentage >= 20) return "battery-020"
                    return "battery-caution"
                }
            }
            
            PlasmaComponents3.Label {
                Layout.alignment: Qt.AlignHCenter
                text: root.batteryPercentage
                font.pixelSize: Kirigami.Theme.defaultFont.pixelSize * 2
                font.bold: true
                color: {
                    var percentage = parseInt(root.batteryPercentage.replace('%', ''))
                    if (isNaN(percentage)) return Kirigami.Theme.textColor
                    if (percentage <= 15) return Kirigami.Theme.negativeTextColor
                    if (percentage <= 30) return Kirigami.Theme.neutralTextColor
                    return Kirigami.Theme.textColor
                }
            }
            
            PlasmaComponents3.Label {
                Layout.alignment: Qt.AlignHCenter
                text: root.batteryStatus + (root.isCharging ? " ⚡" : "")
                font.pixelSize: Kirigami.Theme.defaultFont.pixelSize * 0.9
                opacity: 0.8
            }
        }
    }
    
    Component.onCompleted: {
        // Initial data request
        batteryDataSource.connectSource("Battery0")
        batteryDataSource.connectSource("Battery")
        batteryDataSource.connectSource("AC Adapter")
    }
}
