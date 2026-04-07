import QtQuick 2.8

Item {
    id: root

    property color textColor: "white"
    property int datePixelSize: 22
    property int clockPixelSize: 48

    width: 400
    height: 120

    Column {
        id: dateTimeColumn
        spacing: 10
        width: parent.width
        anchors.horizontalCenter: parent.horizontalCenter

        Text {
            id: dateText
            width: parent.width
            font.pixelSize: root.datePixelSize
            color: root.textColor
            horizontalAlignment: Text.AlignHCenter
            text: Qt.formatDate(new Date(), "dddd, dd MMMM yyyy")
            Timer {
                interval: 60000
                running: true
                repeat: true
                onTriggered: dateText.text = Qt.formatDate(new Date(), "dddd, dd MMMM yyyy")
            }
        }

        Text {
            id: clockText
            width: parent.width
            font.pixelSize: root.clockPixelSize
            font.bold: true
            color: root.textColor
            horizontalAlignment: Text.AlignHCenter
            text: Qt.formatTime(new Date(), "hh:mm AP")
            Timer {
                interval: 60000
                running: true
                repeat: true
                onTriggered: clockText.text = Qt.formatTime(new Date(), "hh:mm AP")
            }
        }
    }
}
