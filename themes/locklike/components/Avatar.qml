import QtQuick 2.15
import Qt5Compat.GraphicalEffects

Rectangle {
    id: root

    radius: root.height / 2
    color: "black"
    clip: true

    Image {
        id: avatarImage

        property var avatarCandidates: ["../assets/avatar.jpg", "../assets/avatar.png", "../assets/avatar.jpeg", "../assets/avatar.webp", "../assets/avatar.gif"]
        property int avatarCandidateIndex: 0

        Timer {
            id: retryTimer
            interval: 0
            onTriggered: avatarImage.loadNextAvatar()
        }

        function loadNextAvatar() {
            if (avatarCandidateIndex < avatarCandidates.length) {
                source = avatarCandidates[avatarCandidateIndex];
                avatarCandidateIndex++;
            }
        }

        mipmap: true
        smooth: true

        anchors.fill: parent
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        layer.enabled: true
        layer.effect: OpacityMask {
            maskSource: parent
        }

        onStatusChanged: {
            if (status === Image.Error)
                retryTimer.start();
        }

        Component.onCompleted: loadNextAvatar()
    }
}
