import QtMultimedia 5.13
import QtQuick 2.8
import QtQuick.Controls 2.1
import QtGraphicalEffects 1.15
import QtQuick.Layouts 1.2
import QtQuick.Controls.Styles 1.4
import "components"

Rectangle {
    width: 640
    height: 480
    LayoutMirroring.enabled: Qt.locale().textDirection === Qt.RightToLeft
    LayoutMirroring.childrenInherit: true
    property int sizeAvatar: 80
    property int longitudMasLarga: 0
    property int imageFadeIn: 200
    property int imageFadeOut: 200
    property bool softwareRendering: false
    property bool enableVideo: String(config.enableVideo || "true").toLowerCase() === "true"
    property bool enableBlur: String(config.enableBlur || "true").toLowerCase() === "true"
    property real blurRadius: Number(config.blurRadius || 16)
    property var configuredVideos: String(config.videoFiles || "COD01.mp4,4MC130.mp4,Jpn01.mp4").split(",")
    property int selectedVideoIndex: configuredVideos.length > 0 ? Math.floor(Math.random() * configuredVideos.length) : -1
    property int triedVideoCount: 0
    TextConstants {
        id: textConstants
    }

    /*Loader {
        id: inputPanel
        property bool keyboardActive: false
        source: "components/VirtualKeyboard.qml"
    }*/
    FontLoader {
        id: fontbold
        source: "fonts/SFUIText-Semibold.otf"
    }
    Connections {
        target: sddm
        function onLoginSucceeded() {}
        function onLoginFailed() {
            password.placeholderText = textConstants.loginFailed
            password.placeholderTextColor = "white"
            password.text = ""
            password.focus = false
            errorMsgContainer.visible = true
        }
    }

    function resolveVideoAt(index) {
        if (index < 0 || index >= configuredVideos.length)
            return ""
        var value = String(configuredVideos[index]).trim()
        if (!value.length)
            return ""
        return Qt.resolvedUrl(value)
    }

    function selectNextVideo() {
        if (configuredVideos.length === 0)
            return ""
        selectedVideoIndex = (selectedVideoIndex + 1) % configuredVideos.length
        triedVideoCount = triedVideoCount + 1
        return resolveVideoAt(selectedVideoIndex)
    }

    // Fallback static image
    Image {
        id: fallbackImage
        anchors.fill: parent
        fillMode: Image.PreserveAspectCrop
        source: config.background || "qrc:/images/fallback.jpg"
        visible: !enableVideo || videoPlayer.playbackState !== MediaPlayer.PlayingState
        z: 0
        asynchronous: true
        cache: true
    }

    // Video background with random selection
    VideoOutput {
        id: videoOutput
        anchors.fill: parent
        fillMode: Image.PreserveAspectCrop
        z: 0
        visible: enableVideo
        source: MediaPlayer {
            id: videoPlayer
            source: resolveVideoAt(selectedVideoIndex)
            autoPlay: enableVideo
            muted: true // Audio disabled as requested
            loops: MediaPlayer.Infinite
            onError: {
                console.log("Video MediaPlayer error:", error, errorString)
                if (triedVideoCount < configuredVideos.length - 1) {
                    var nextSource = selectNextVideo()
                    if (nextSource.length > 0) {
                        source = nextSource
                        play()
                    } else {
                        enableVideo = false
                    }
                } else {
                    enableVideo = false
                }
            }
            onStatusChanged: console.log("Video MediaPlayer status:", status)
            onPlaybackStateChanged: console.log("Video MediaPlayer playback state:", playbackState)
            Component.onCompleted: console.log("Selected video:", source)
        }
    }

    BrightnessContrast {
        anchors.fill: parent
        source: videoOutput
        brightness: 0
        contrast: 0.2
        // layer.enabled: true
        // layer.effect: OpacityMask { maskSource: identclock }
    }
    FastBlur {
        anchors.fill: parent
        source: videoOutput
        radius: blurRadius
        visible: listuser.visible ? false : true
        enabled: enableBlur
        layer.enabled: true
        layer.effect: OpacityMask {
            maskSource: maskOfBlur
        }
    }
    Rectangle {
        id: maskOfBlur
        anchors.fill: parent
        color: "transparent"
        visible: false
        Rectangle {
            implicitWidth: 250
            implicitHeight: 32
            color: "#000"
            radius: 15
            anchors.bottom: parent.bottom
            anchors.bottomMargin: baseOfUserDialog.anchors.bottomMargin + password.anchors.bottomMargin
            anchors.horizontalCenter: parent.horizontalCenter
        }
    }

    // Top-right controls container
    Item {
        id: topRightContainer
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.margins: 20

        Column {
            id: controlsColumn
            spacing: 12
            anchors.right: parent.right

            Row {
                spacing: 10
                anchors.right: parent.right

                Text {
                    text: "Session:"
                    color: "white"
                    font.pointSize: 12
                }

                ComboBox {
                    id: session
                    height: 22
                    width: 150
                    model: sessionModel
                    textRole: "name"
                    displayText: currentText
                    currentIndex: sessionModel.lastIndex
                    background: Rectangle {
                        implicitWidth: parent.width
                        implicitHeight: parent.height
                        color: "#50000000"
                        radius: 5
                    }
                    contentItem: Text {
                        text: session.displayText
                        color: "white"
                        font.pointSize: 12
                        horizontalAlignment: Text.AlignLeft
                        verticalAlignment: Text.AlignVCenter
                        elide: Text.ElideRight
                    }
                    delegate: MenuItem {
                        width: parent.width
                        text: model.name
                        highlighted: session.highlightedIndex === index
                        hoverEnabled: session.hoverEnabled
                        onClicked: {
                            ava.source = "/var/lib/AccountsService/icons/" + user.currentText
                            session.currentIndex = index
                            session.popup.close()
                        }
                    }
                    indicator: Rectangle {
                        anchors.right: parent.right
                        anchors.rightMargin: 9
                        height: parent.height
                        width: 22
                        color: "transparent"
                        Image {
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width
                            height: width
                            fillMode: Image.PreserveAspectFit
                            source: "images/conf.svg"
                        }
                    }
                    popup: Popup {
                        width: parent.width
                        implicitHeight: contentItem.implicitHeight
                        contentItem: ListView {
                            id: slistview
                            clip: true
                            model: session.model
                            spacing: 0
                            highlightFollowsCurrentItem: true
                            currentIndex: session.highlightedIndex
                            delegate: session.delegate
                        }
                    }
                }

                Text {
                    id: kb
                    color: "#eff0f1"
                    text: (keyboard.layouts && keyboard.layouts.length > keyboard.currentLayout) ?
                              keyboard.layouts[keyboard.currentLayout].shortName : ""
                    font.pointSize: 12
                    font.weight: Font.DemiBold
                }
            }

            PowerActionsRow {
                id: actionRow
                anchors.right: parent.right
                onPowerOffRequested: sddm.powerOff()
                onRebootRequested: sddm.reboot()
                onSuspendRequested: sddm.suspend()
                onQuitRequested: Qt.quit()
            }
        }
    }

    // Date and Time Display
    DateTimeDisplay {
        id: dateTimeBlock
        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.topMargin: 100
        textColor: "white"
    }

    // User Login Section
    Rectangle {
        id: baseOfUserDialog
        width: listuser.visible ? listuser.width > password.width ? listuser.width + (listuser.spacing*userModel.count) : password.width : password.width
        height: listuser.visible ? listuser.height + password.height + greetingLabel.height + password.height + password.anchors.bottomMargin + 10 : sizeAvatar + password.height + greetingLabel.height + password.height + password.anchors.bottomMargin +10
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 40
        color: "transparent"
        Item {
            height: parent.height
            width: parent.width
            ListView {
                id: listuser
                model: userModel
                height: userModel.count*(sizeAvatar*.9)
                verticalLayoutDirection: ListView.TopToBottom
                orientation: ListView.Vertical
                currentIndex: userModel.lastIndex
                anchors.left: parent.left
                anchors.leftMargin: baseOfUserDialog.width/2 - sizeAvatar/2
                anchors.bottom: parent.bottom
                anchors.bottomMargin: password.height + greetingLabel.height + password.height + password.anchors.bottomMargin + 10
                spacing: 10
                visible: false
                delegate: Item {
                    id: delegate_
                    width: sizeAvatar*.9
                    height: sizeAvatar*.9
                    Image {
                        source: model.icon
                        anchors.fill: parent
                        fillMode: Image.PreserveAspectFit
                        layer.enabled: true
                        layer.effect: OpacityMask {
                            maskSource: Rectangle {
                                width: sizeAvatar
                                height: sizeAvatar
                                radius: height/2
                            }
                        }
                    }
                    Rectangle {
                        id: resalt
                        color: "#ff991c"
                        width: delegate_.width/3.5
                        height: width
                        radius: width/2
                        border.color: "white"
                        border.width: width/14
                        visible: index === userModel.lastIndex
                        anchors.bottom: parent.bottom
                        anchors.right: parent.right
                        Image {
                            id: palomita
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: parent.width*.6
                            height: width
                            source: "images/palomita.svg"
                            sourceSize: Qt.size(width, width)
                            fillMode: Image.PreserveAspectFit
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                    Text {
                        text: model.name
                        color: "white"
                        font.bold: true
                        font.pixelSize: sizeAvatar/6
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        anchors.leftMargin: delegate_.width+10
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            user.currentIndex = index
                            ava.source = "/var/lib/AccountsService/icons/" + user.currentText
                            listuser.visible = false
                            ava.visible = true
                            userModel.lastIndex = index
                        }
                    }
                }
            }

            Rectangle {
                id: mask
                width: sizeAvatar
                height: sizeAvatar
                radius: sizeAvatar/2
                visible: false
            }

            DropShadow {
                anchors.fill: ava
                width: mask.width - 4
                height: mask.height - 4
                anchors.horizontalCenter: parent.horizontalCenter
                horizontalOffset: 0
                verticalOffset: 0
                radius: 15.0
                samples: 15
                color: "#50000000"
                source: mask
                visible: listuser.visible ? false : true
            }
            Image {
                id: ava
                width: sizeAvatar
                height: sizeAvatar
                visible: true
                fillMode: Image.PreserveAspectCrop
                anchors.horizontalCenter: parent.horizontalCenter
                layer.enabled: true
                layer.effect: OpacityMask {
                    maskSource: mask
                }
                source: "/var/lib/AccountsService/icons/" + user.currentText
                onStatusChanged: {
                    if (status == Image.Error)
                        return source = "images/avatar-fallback.svg"
                }
                MouseArea {
                    anchors.fill: ava
                    onClicked: {
                        listuser.visible = true
                        ava.visible = false
                    }
                }
            }

            ComboBox {
                id: user
                height: 40
                width: 226
                textRole: "name"
                currentIndex: userModel.lastIndex
                model: userModel
                visible: false
            }
            Text {
                id: usernametext
                text: user.currentText
                anchors.top: parent.top
                anchors.topMargin: listuser.visible ? listuser.height + 20 : sizeAvatar + 20
                anchors.horizontalCenter: parent.horizontalCenter
                font.pixelSize: 20
                font.family: fontbold.name
                font.capitalization: Font.Capitalize
                font.weight: Font.DemiBold
                visible: listuser.visible ? false : true
                color: "white"
                layer.enabled: true
                layer.effect: DropShadow {
                    horizontalOffset: 1
                    verticalOffset: 1
                    radius: 10
                    samples: 25
                    color: "#26000000"
                }
            }
            TextField {
                id: password
                anchors.bottom: parent.bottom
                anchors.bottomMargin: greetingLabel.height*2
                height: 32
                width: 250
                color: "#fff"
                echoMode: TextInput.Password
                focus: true
                placeholderText: textConstants.password
                visible: listuser.visible ? false : true
                onAccepted: sddm.login(user.currentText, password.text, session.currentIndex)
                background: Rectangle {
                    implicitWidth: parent.width
                    implicitHeight: parent.height
                    color: "#fff"
                    opacity: 0.2
                    radius: 15
                }
                Image {
                    id: caps
                    width: 24
                    height: 24
                    opacity: 0
                    state: keyboard.capsLock ? "activated" : ""
                    anchors.right: password.right
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.rightMargin: 10
                    fillMode: Image.PreserveAspectFit
                    source: "images/capslock.svg"
                    sourceSize.width: 24
                    sourceSize.height: 24
                    states: [
                        State {
                            name: "activated"
                            PropertyChanges { target: caps; opacity: 1 }
                        },
                        State {
                            name: ""
                            PropertyChanges { target: caps; opacity: 0 }
                        }
                    ]
                    transitions: [
                        Transition {
                            to: "activated"
                            NumberAnimation {
                                target: caps
                                property: "opacity"
                                from: 0
                                to: 1
                                duration: imageFadeIn
                            }
                        },
                        Transition {
                            to: ""
                            NumberAnimation {
                                target: caps
                                property: "opacity"
                                from: 1
                                to: 0
                                duration: imageFadeOut
                            }
                        }
                    ]
                }
                Keys.onPressed: {
                    if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                        sddm.login(user.currentText, password.text, session.currentIndex)
                        event.accepted = true
                    }
                }
            }
            Label {
                id: greetingLabel
                text: "Enter Password"
                color: "#fff"
                style: Text.Normal
                visible: listuser.visible ? false : true
                font.pointSize: 8
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                font.family: config.font || "Noto Sans"
                font.bold: true
            }
        }
    }
}
