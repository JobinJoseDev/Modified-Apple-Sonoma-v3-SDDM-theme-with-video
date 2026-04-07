import QtQuick 2.8
import QtQuick.Controls 2.1

Row {
    id: root

    signal powerOffRequested()
    signal rebootRequested()
    signal suspendRequested()
    signal quitRequested()

    property color itemColor: "#80000000"
    property int itemSize: 32
    property int iconSize: 24
    spacing: 20

    Repeater {
        model: ListModel {
            ListElement { iconBase: "system-shutdown"; tooltip: "Shutdown"; action: "powerOff" }
            ListElement { iconBase: "system-reboot"; tooltip: "Reboot"; action: "reboot" }
            ListElement { iconBase: "system-suspend"; tooltip: "Suspend"; action: "suspend" }
            ListElement { iconBase: "conf"; tooltip: "Settings"; action: "quit" }
        }

        Rectangle {
            width: root.itemSize
            height: root.itemSize
            color: root.itemColor
            radius: 5
            scale: mouseArea.containsMouse ? 1.06 : 1.0
            Behavior on scale {
                NumberAnimation { duration: 120; easing.type: Easing.OutQuad }
            }

            Image {
                id: icon
                width: root.iconSize
                height: root.iconSize
                source: "../images/" + model.iconBase + ".svg"
                fillMode: Image.PreserveAspectFit
                anchors.centerIn: parent
            }

            MouseArea {
                id: mouseArea
                anchors.fill: parent
                hoverEnabled: true
                onEntered: icon.source = "../images/" + model.iconBase + "-hover.svg"
                onExited: icon.source = "../images/" + model.iconBase + ".svg"
                onClicked: {
                    icon.source = "../images/" + model.iconBase + "-pressed.svg"
                    if (model.action === "powerOff") root.powerOffRequested()
                    else if (model.action === "reboot") root.rebootRequested()
                    else if (model.action === "suspend") root.suspendRequested()
                    else if (model.action === "quit") root.quitRequested()
                }
            }

            ToolTip {
                text: model.tooltip
                visible: mouseArea.containsMouse
                delay: 500
            }
        }
    }
}
