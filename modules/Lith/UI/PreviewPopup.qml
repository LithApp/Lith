// Lith
// Copyright (C) 2020 Martin Bříza
//
// This program is free software; you can redistribute it and/or
// modify it under the terms of the GNU General Public License
// as published by the Free Software Foundation; either version 2
// of the License, or (at your option) any later version.
//
// This program is distributed in the hope that it will be useful,
// but WITHOUT ANY WARRANTY; without even the implied warranty of
// MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
// GNU General Public License for more details.
//
// You should have received a copy of the GNU General Public License
// along with this program; If not, see <http://www.gnu.org/licenses/>.

import QtQuick
import QtQuick.Layouts
import QtMultimedia as Multimedia
//import QtWebView

import Lith.Core
import Lith.Style

Dialog {
    id: root
    modal: true
    width: parent.width
    height: parent.height
    header: null
    footer: null
    margins: 0
    topInset: 0
    topPadding: 0
    topMargin: 0
    bottomInset: 0
    padding: 0
    background: Rectangle {
        color: palette.base
        opacity: 0.5
    }

    function containsImage(url) {
        const currentExtension = Lith.getLinkFileExtension(currentUrl)
        return  currentExtension.endsWith("png") ||
                currentExtension.endsWith("jpg") ||
                currentExtension.endsWith("jpeg")||
                currentExtension.endsWith("webp")||
                currentExtension.endsWith("bmp") ||
                currentExtension.endsWith("svg")
    }
    function containsVideo(url) {
        const currentExtension = Lith.getLinkFileExtension(currentUrl)
        return currentExtension.endsWith("avi") ||
                currentExtension.endsWith("mov") ||
                currentExtension.endsWith("mp4") ||
                currentExtension.endsWith("webm") ||
                currentExtension.endsWith("gif")
    }

    property string currentUrl
    onCurrentUrlChanged: {
        if (currentUrl) {
            if (containsImage(currentUrl)) {
                showImage(currentUrl)
            }
            else if (containsVideo(currentUrl)) {
                showVideo(currentUrl)
            }
        }
    }

    function showImage(url) {
        currentUrl = url
        delegateImage.source = url
        imageWrapper.visible = true
        videoWrapper.visible = false
        root.open()
    }
    function showVideo(url) {
        currentUrl = url
        delegateVideo.source = url
        delegateVideo.infinite = Lith.settings.loopVideosByDefault
        delegateVideo.playedOnce = false
        audio.muted = Lith.settings.muteVideosByDefault
        videoWrapper.visible = true
        imageWrapper.visible = false
        root.open()
    }
    onVisibleChanged: {
        if (!visible) {
            currentUrl = ""
            delegateVideo.stop()
            delegateVideo.source = ""
            delegateImage.source = ""
            controls.opacity = 1.0
            errorMsgText.text = ""
        }
    }

    Item {
        id: videoWrapper
        anchors.fill: parent
        height: delegateVideo.height + 2
        visible: false

        Multimedia.MediaPlayer {
            id: delegateVideo
            property bool infinite: false
            property bool playedOnce: false
            onMediaStatusChanged: {
                if (mediaStatus  == Multimedia.MediaPlayer.EndOfMedia) {
                    if (infinite) {
                        position = 0
                        play()
                    }
                }
                if (mediaStatus == Multimedia.MediaPlayer.LoadedMedia) {
                    if (!playedOnce)
                        play()
                    playedOnce = true
                }
            }
            videoOutput: video
            audioOutput: audio
        }

        Multimedia.VideoOutput {
            id: video
            x: 1
            y: 1
            width: parent.width - 2
            height: parent.height - 2
            anchors.centerIn: parent
            fillMode: Image.PreserveAspectFit
        }

        Multimedia.AudioOutput {
            id: audio
        }

        BusyIndicator {
            anchors.centerIn: parent
            width: parent.width / 4
            height: width
            visible: delegateVideo.bufferProgress < 1.0
        }
        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton
            onClicked: (mouse) => {
                if (mouse.button === Qt.LeftButton) {
                    videoWrapper.visible = false
                    root.visible = false
                }
            }
        }

        RowLayout {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 80
            spacing: 64

            Image {
                id: rewindImage
                Layout.preferredHeight: 40
                Layout.preferredWidth: 40

                opacity: 0.6

                source: delegateVideo.infinite ? "qrc:/navigation/"+WindowHelper.currentThemeName+"/reload.png" :
                                                 "qrc:/navigation/"+WindowHelper.currentThemeName+"/reload-disabled.png"
                Rectangle {
                    z: -1
                    anchors.centerIn: parent
                    width: 64
                    height: 64
                    color: "#44000000"
                    radius: 2
                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            delegateVideo.infinite = !delegateVideo.infinite
                        }
                    }
                }
            }

            Image {
                Layout.preferredHeight: 40
                Layout.preferredWidth: 40

                opacity: 0.6
                source: delegateVideo.playbackState === Multimedia.MediaPlayer.PlayingState ? "qrc:/navigation/"+WindowHelper.currentThemeName+"/pause.png" :
                                                                                              "qrc:/navigation/"+WindowHelper.currentThemeName+"/play.png"
                Rectangle {
                    z: -1
                    anchors.centerIn: parent
                    width: 64
                    height: 64
                    color: "#44000000"
                    radius: 2
                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            if (delegateVideo.playbackState === Multimedia.MediaPlayer.PlayingState) {
                                delegateVideo.pause()
                            }
                            else {
                                if (delegateVideo.playedOnce) {
                                    delegateVideo.position = 0
                                }
                                delegateVideo.play()
                            }
                        }
                    }
                }
            }

            Image {
                Layout.preferredHeight: 40
                Layout.preferredWidth: 40

                opacity: delegateVideo.hasAudio ? 0.6 : 0.0
                source: audio.muted ? "qrc:/navigation/"+WindowHelper.currentThemeName+"/mute.png" : "qrc:/navigation/"+WindowHelper.currentThemeName+"/volume.png"
                asynchronous: true

                Rectangle {
                    z: -1
                    anchors.centerIn: parent
                    width: 64
                    height: 64
                    color: "#44000000"
                    radius: 2
                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            audio.muted = !audio.muted
                        }
                    }
                }
            }
        }
    }

    Rectangle {
        id: imageWrapper
        color: "transparent"
        anchors.fill: parent
        visible: false
        Image {
            id: delegateImage
            x: 1
            y: 1
            onVisibleChanged: {
                x = 1
                y = 1
                rotation = 0
                scale = 1
            }
            opacity: {
                if (delegateImage.scale > 1.0 || y < 100)
                    return 1.0
                else
                    return (200 - y) / 100
            }

            NumberAnimation {
                id: snapBackAnimation
                target: delegateImage
                property: "y"
                to: 1
                duration: 200
                easing.type: Easing.OutQuad
            }
            NumberAnimation {
                id: hideAnimation
                target: delegateImage
                property: "y"
                to: 200
                duration: Math.max(1, 400 - delegateImage.y * 2)
                easing.type: Easing.OutQuad
                onFinished: {
                    imageWrapper.visible = false
                    root.visible = false
                }
            }

            fillMode: Image.PreserveAspectFit
            width: parent.width - 2
            height: parent.height - 2
            Behavior on scale {
                NumberAnimation {
                    duration: 60
                }
            }
        }

        BusyIndicator {
            anchors.centerIn: parent
            visible: delegateImage.status === Image.Loading
            width: parent.width / 4
            height: width
        }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
            onWheel: (wheel) => {
                if (wheel.modifiers & Qt.ShiftModifier) {
                    delegateImage.rotation += (wheel.inverted ? wheel.angleDelta.x : wheel.angleDelta.y) / 12
                }
                else {
                    delegateImage.scale += wheel.angleDelta.y * 0.002
                }
            }
            drag.target: delegateImage
            drag.axis: delegateImage.scale > 1.0 ? Drag.XAndYAxis : Drag.YAxis
            drag.minimumY: delegateImage.scale > 1.0 ? -imageWrapper.height + 32 : -1
            drag.maximumY: delegateImage.scale > 1.0 ? imageWrapper.height - 32 : 200
            drag.minimumX: -imageWrapper.width + 32
            drag.maximumX: imageWrapper.width - 32
            drag.onActiveChanged: {
                if (delegateImage.scale === 1.0 && !drag.active) {
                    if (delegateImage.y < 90)
                        snapBackAnimation.start()
                    else
                        hideAnimation.start()
                }
            }

            onDoubleClicked: {
                if (delegateImage.scale < 1.5) {
                    delegateImage.scale = 2.0
                }
                else {
                    delegateImage.scale = 1.0
                    delegateImage.x = 1
                    delegateImage.y = 1
                }
            }
            onClicked: (mouse) => {
                if (mouse.button == Qt.LeftButton || mouse.button == Qt.RightButton) {
                    controls.toggleVisibility()
                }
                else if (mouse.button == Qt.MiddleButton) {
                    if (mouse.modifiers & Qt.ShiftModifier) {
                        delegateImage.rotation = (Math.floor((delegateImage.rotation + 90) / 90) * 90) % 360
                    }
                    else {
                        delegateImage.scale = 1.0
                        delegateImage.x = 1
                        delegateImage.y = 1
                        delegateImage.rotation = 0
                    }
                }
            }
        }
        PinchHandler {
            target: delegateImage
            rotationAxis.enabled: Lith.settings.enableRotationInPreview
        }
        TapHandler {
            target: delegateImage
            onSingleTapped: {
                imageWrapper.visible = false
                root.visible = false
            }
            onDoubleTapped: {
                if (delegateImage.scale != 2.0)
                    delegateImage.scale = 2.0
                else
                    delegateImage.scale = 1.0
            }
        }

        ColumnLayout {
            visible: delegateImage.status === Image.Error
            anchors.centerIn: delegateImage
            width: parent.width / 3.0 * 2.0
            spacing: 12
            Image {
                Layout.alignment: Qt.AlignHCenter
                width: 32
                height: 32
                source: "qrc:/navigation/"+WindowHelper.currentThemeName+"/dizzy.png"
                asynchronous: true
            }
            Label {
                Layout.alignment: Qt.AlignHCenter
                Layout.fillWidth: true
                wrapMode: Label.Wrap
                color: "red"
                horizontalAlignment: Label.AlignHCenter
                text: delegateImage.status === Image.Error ? qsTr("The picture could not be displayed") : ""
            }
            Label {
                Layout.alignment: Qt.AlignHCenter
                Layout.fillWidth: true
                wrapMode: Label.Wrap
                horizontalAlignment: Label.AlignHCenter
                text: qsTr("<span style='white-space: pre-wrap;'>URL: <a href='%1'>%1</a></span>").arg(delegateImage.source)
                textFormat: Label.RichText
            }
        }
    }

    Item {
        id: controls
        anchors.fill: parent

        function toggleVisibility() {
            if (opacity > 0)
                opacity = 0
            else
                opacity = 1
        }
        Behavior on opacity {
            NumberAnimation {
                duration: 200
                easing.type: Easing.OutQuad
            }
        }

        Rectangle {
            id: topControlBar

            anchors {
                left: parent.left
                right: parent.right
                top: parent.top
            }
            height: 96

            gradient: Gradient {
                GradientStop { position: 0.4; color: "#aa000000" }
                GradientStop { position: 1.0; color: "transparent" }
            }


            Button {
                focusPolicy: Qt.NoFocus
                anchors {
                    right: parent.right
                    margins: 32
                    verticalCenter: parent.verticalCenter
                }
                width: 40
                height: width
                onClicked: {
                    videoWrapper.visible = false
                    imageWrapper.visible = false
                    root.visible = false
                }
                icon.source: "qrc:/navigation/"+WindowHelper.currentThemeName+"/close.png"
                icon.width: 12
                icon.height: 12
            }

        }

        Rectangle {
            id: bottomControlBar

            anchors {
                left: parent.left
                right: parent.right
                bottom: parent.bottom
            }
            height: 96

            gradient: Gradient {
                GradientStop { position: 0.0; color: "transparent" }
                GradientStop { position: 0.6; color: "#aa000000" }
            }

            ColumnLayout {
                anchors {
                    bottom: parent.bottom
                    bottomMargin: 12
                    horizontalCenter: parent.horizontalCenter
                }
                spacing: 12
                Label {
                    id: errorMsgText
                    visible: delegateVideo.errorString.length > 0
                    Layout.alignment: Qt.AlignHCenter
                    color: "red"
                    text: delegateVideo.errorString
                }
                RowLayout {
                    spacing: 24
                    Layout.alignment: Qt.AlignHCenter
                    Button {
                        focusPolicy: Qt.NoFocus
                        Layout.preferredHeight: 40
                        Layout.preferredWidth: height
                        icon.source: "qrc:/navigation/"+WindowHelper.currentThemeName+"/copy.png"
                        ToolTip.text: qsTr("Copy URL")
                        ToolTip.visible: hovered
                        onClicked: {
                            ClipboardProxy.setText(root.currentUrl)
                        }
                    }
                    Button {
                        visible: imageWrapper.visible && delegateImage.status === Image.Ready
                        focusPolicy: Qt.NoFocus
                        Layout.preferredHeight: 40
                        Layout.preferredWidth: height
                        ToolTip.text: qsTr("Copy image")
                        ToolTip.visible: hovered
                        onClicked: {
                            const size = delegateImage.sourceSize.width > 0 && delegateImage.sourceSize.height > 0
                                         ? delegateImage.sourceSize
                                         : Qt.size(delegateImage.width, delegateImage.height)
                            delegateImage.grabToImage(function(result) {
                                ClipboardProxy.setImage(result.image)
                            }, size)
                        }


                        Image {
                            source: "qrc:/navigation/" + WindowHelper.currentThemeName + "/copy.png"
                            asynchronous: true
                            width: 16
                            height: 16
                            anchors.left: parent.left
                            anchors.top: parent.top
                            anchors.margins: 8
                        }
                        
                        Image {
                            source: "qrc:/navigation/" + WindowHelper.currentThemeName + "/image-gallery.png"
                            asynchronous: true
                            width: 16
                            height: 16
                            anchors.right: parent.right
                            anchors.bottom: parent.bottom
                            anchors.margins: 8
                        }
                    }
                    Button {
                        focusPolicy: Qt.NoFocus
                        Layout.preferredHeight: 40
                        Layout.preferredWidth: height
                        onClicked: {
                            Qt.openUrlExternally(root.currentUrl)
                        }
                        icon.source: "qrc:/navigation/"+WindowHelper.currentThemeName+"/resize.png"
                    }
                }
            }
        }
    }

    /*
    MouseArea {
        anchors.fill: parent
        onClicked: {
            //imageWrapper.visible = false
            //previewDialog.visible = false
        }
    }
    */

    /*
    Rectangle {
        id: webWrapper
        color: LithPalette.regular.text
        Layout.fillWidth: true
        height: delegateWeb.height + 2
        Layout.preferredHeight: delegateWeb.height
        visible: false
        WebView {
            id: delegateWeb
            x: 1
            y: 1
            width: parent.width - 2
            height: width
        }
    }
    */
}
