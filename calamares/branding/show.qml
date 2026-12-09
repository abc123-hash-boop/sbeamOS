import QtQuick

Rectangle {
    id: root
    color: "#f4f7fb"

    property bool activatedInCalamares: false

    function onActivate() {
        activatedInCalamares = true
    }

    function onLeave() {
        activatedInCalamares = false
    }

    Column {
        anchors.centerIn: parent
        spacing: 18
        width: parent.width * 0.78

        Text {
            text: qsTr("Welcome to SbeamOS")
            color: "#17243a"
            font.pixelSize: 30
            font.weight: Font.DemiBold
            anchors.horizontalCenter: parent.horizontalCenter
        }

        Rectangle {
            width: 72
            height: 4
            radius: 2
            color: "#3478d4"
            anchors.horizontalCenter: parent.horizontalCenter
        }

        Text {
            text: qsTr("A clean, familiar desktop built on Ubuntu and GNOME.")
            color: "#53647c"
            font.pixelSize: 17
            wrapMode: Text.WordWrap
            horizontalAlignment: Text.AlignHCenter
            anchors.horizontalCenter: parent.horizontalCenter
            width: parent.width
        }

        Text {
            text: qsTr("Preparing your system. Please keep this computer powered on.")
            color: "#74839a"
            font.pixelSize: 14
            wrapMode: Text.WordWrap
            horizontalAlignment: Text.AlignHCenter
            anchors.horizontalCenter: parent.horizontalCenter
            width: parent.width
        }
    }
}
