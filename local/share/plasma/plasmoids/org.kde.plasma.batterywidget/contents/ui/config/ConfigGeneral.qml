import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

Item {
    id: root
    
    property alias cfg_fontSize: fontSize.value
    property alias cfg_fontWeight: fontWeight.currentText
    property alias cfg_updateInterval: updateInterval.value
    property alias cfg_customColors: customColors.checked
    
    width: childrenRect.width
    height: childrenRect.height

    ColumnLayout {
        anchors.fill: parent
        spacing: Kirigami.Units.largeSpacing
        
        Kirigami.FormLayout {
            Layout.fillWidth: true
            
            QQC2.SpinBox {
                id: fontSize
                Kirigami.FormData.label: "Font size:"
                from: 60
                to: 200
                stepSize: 5
                value: 110
                textFromValue: function(value, locale) {
                    return value + "%"
                }
            }

            QQC2.ComboBox {
                id: fontWeight
                Kirigami.FormData.label: "Font weight:"
                model: ["Light", "Normal", "Medium", "SemiBold", "Bold", "ExtraBold"]
                currentIndex: 2
            }

            QQC2.SpinBox {
                id: updateInterval
                Kirigami.FormData.label: "Update interval:"
                from: 1
                to: 60
                stepSize: 1
                value: 5
                textFromValue: function(value, locale) {
                    return value + "s"
                }
            }

            Item {
                Kirigami.FormData.isSection: true
            }

            QQC2.CheckBox {
                id: customColors
                Kirigami.FormData.label: "Colors:"
                text: "Use custom colors"
            }
        }
    }
}
