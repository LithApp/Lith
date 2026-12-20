import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts

import Lith.Core
import Lith.Style as LithStyle

import "util"

Item {
    id: mainView

    width: parent.width
    height: parent.height

    implicitWidth: LithPlatform.mobile ? 480 : 1024
    implicitHeight: 800

    Component.onCompleted: {
        WindowHelper.connectToWindow(Window.window)
    }

    property real topMargin: {
        if (LithPlatform.mobile) {
            if (Qt.inputMethod && Qt.inputMethod.keyboardRectangle && Qt.inputMethod.visible && Window.activeFocusItem) {
                let keyboardTopBoundary = Window.height - Qt.inputMethod.keyboardRectangle.height
                let focusItemBottomBoundary = Window.activeFocusItem.mapToGlobal(0, Window.activeFocusItem.height).y
                if (focusItemBottomBoundary > keyboardTopBoundary) {
                    return Qt.inputMethod.keyboardRectangle.height + parent.SafeArea.margins.top
                }
            }
        }
        return parent.SafeArea.margins.top
    }
    property real bottomMargin:{
        if (LithPlatform.mobile) {
            let keyboardTopBoundary = Window.height - Qt.inputMethod.keyboardRectangle.height
            let focusItemBottomBoundary = Window.activeFocusItem ? Window.activeFocusItem.mapToGlobal(0, Window.activeFocusItem.height).y : 0
            if (Qt.inputMethod && Qt.inputMethod.keyboardRectangle && Qt.inputMethod.visible && Window.activeFocusItem) {
                if (focusItemBottomBoundary <= keyboardTopBoundary)
                    return Qt.inputMethod.keyboardRectangle.height
                else
                    return 0
            }
        }
        return parent.SafeArea.margins.bottom
    }
    property real leftMargin: parent.SafeArea.margins.left
    property real rightMargin: parent.SafeArea.margins.right

    Behavior on topMargin { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
    Behavior on bottomMargin { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
    Behavior on leftMargin { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
    Behavior on rightMargin { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }

    readonly property real contentAreaWidth: mainView.width - leftMargin - rightMargin
    readonly property real contentAreaHeight: mainView.height - topMargin - topMargin

    property bool safeAreaBoundaryCovers: true

    Item {
        z: 1
        id: errorMessageWrapper
        anchors {
            left: mainViewContents.left
            right: mainViewContents.right
            top: parent.top
            topMargin: mainView.topMargin + errorMessage.y
        }
        readonly property real errorMessageOffset: errorMessage.height + errorMessage.y
        ErrorMessage {
            id: errorMessage
            anchors {
                left: parent.left
                right: parent.right
            }
        }
    }

    Rectangle {
        id: mainViewContents
        color: LithStyle.LithPalette.regular.window
        anchors {
            fill: parent
            leftMargin: mainView.leftMargin
            rightMargin: mainView.rightMargin
            bottomMargin: mainView.bottomMargin
            topMargin: mainView.topMargin + errorMessageWrapper.errorMessageOffset
        }

        ChannelView {
            id: channelView
            enabled: {
                if (!nickDrawer.drawerIsClosed)
                    return false
                if (!window.WindowHelper.landscapeMode && !bufferDrawer.drawerIsClosed)
                    return false
                return true
            }
            anchors {
                left: WindowHelper.landscapeMode ? bufferDrawer.right : parent.left
                right: parent.right
                top: statusBar.bottom
                bottom: parent.bottom
            }
        }

        StatusBar {
            id: statusBar
            anchors {
                left: channelView.left
                right: parent.right
                top: parent.top
            }
        }

        DynamicDrawer {
            id: bufferDrawer
            height: parent.height
            dragOutHandleTopMargin: channelView.messageArea.y
            dragOutHandleBottomMargin: height - channelView.messageArea.y - channelView.messageArea.height
            Component.onCompleted: {
                if (Lith.settings.showBufferListOnStartup)
                    lastState = DynamicDrawer.State.Open
                else
                    lastState = DynamicDrawer.State.Closed
            }

            onDrawerIsClosedChanged: {
                bufferList.currentIndex = Lith.mappedSelectedBufferIndex

                if (!drawerIsClosed) {
                    bufferList.clear()
                }
            }

            function enforceFocus() {
                bufferList.enforceFocus()
            }

            BufferList {
                id: bufferList
                anchors.fill: parent
                channelHeaderRowContentHeight: channelView.headerImplicitContentHeight
                channelInputBarContentHeight: channelView.inputBarImplicitContentHeight
                onLeave: (close) => {
                    if (!WindowHelper.landscapeMode || close)
                        bufferDrawer.hide()
                    if (channelView.textInput.visible)
                        channelView.textInput.forceActiveFocus()
                    else if (channelView.searchTextInput.visible)
                        channelView.searchTextInput.forceActiveFocus()
                }
            }
        }

        NickList {
            id: nickDrawer
            edge: Qt.RightEdge
            dragMargin: rightPadding + 64
            //y: drawerIsClosed ? mainView.y + channelView.messageArea.y : mainView.y
            //height: drawerIsClosed ? channelView.scrollToBottomButtonPosition : parent.height
            width: Math.min(0.66 * parent.width, 400)
            topPadding: mainView.topMargin
            bottomPadding: mainView.bottomMargin
            rightPadding: mainView.rightMargin
            height: parent.height
            onRequestSearchBar: {
                channelView.showSearchBar()
            }
        }

        NickListActionMenu {
            id: nickListActionMenu
        }

        Loader {
            id: settingsDialogLoader
            width: parent.width
            height: parent.height
            anchors.centerIn: parent

            function loadOrOpen() {
                if (settingsDialogLoader.source === Qt.url("")) {
                    setSource("SettingsDialog.qml", { "visible": true })
                }
                else {
                    settingsDialogLoader.item.visible = true
                }
            }
        }

        Loader {
            id: previewPopupLoader

            width: parent.width
            height: parent.height
            anchors.centerIn: parent

            asynchronous: true

            function showUrl(url) {
                if (previewPopupLoader.source === Qt.url("")) {
                    setSource("PreviewPopup.qml", {"currentUrl": url})
                }
                else if (previewPopupLoader.item) {
                    previewPopupLoader.item.currentUrl = url
                }
            }

            Connections {
                target: previewPopupLoader.item

                function onVisibleChanged() {
                    if (previewPopupLoader.item.visible) {
                        Qt.inputMethod.hide()
                    }
                    else {
                        channelView.textInput.forceActiveFocus()
                        Qt.inputMethod.hide()
                    }
                }
            }
        }
    }

    // These rectangles are painted over the safe areas to hide stuff that's not clipped
    Rectangle {
        id: safeAreaCoverLeft
        visible: mainView.safeAreaBoundaryCovers
        z: 9999
        anchors {
            top: parent.top
            bottom: parent.bottom
            left: parent.left
        }
        width: mainView.leftMargin
        color: LithStyle.LithPalette.regular.base
    }

    Rectangle {
        id: safeAreaCoverRight
        visible: mainView.safeAreaBoundaryCovers
        z: 9999
        anchors {
            top: parent.top
            bottom: parent.bottom
            right: parent.right
        }
        width: mainView.rightMargin
        color: LithStyle.LithPalette.regular.base
    }

    Rectangle {
        id: safeAreaCoverTop
        visible: mainView.safeAreaBoundaryCovers
        z: 9999
        anchors {
            top: parent.top
            left: parent.left
            right: parent.right
        }
        height: mainView.topMargin
        color: LithStyle.LithPalette.regular.base
    }

    Rectangle {
        id: safeAreaCoverBottom
        visible: mainView.safeAreaBoundaryCovers
        z: 9999
        anchors {
            bottom: parent.bottom
            left: parent.left
            right: parent.right
        }
        height: mainView.bottomMargin
        color: LithStyle.LithPalette.regular.base
    }

    // TODO make this a component and fix this
    LithStyle.Dialog {
        id: linkHandler
        z: 99999999
        width: channelView.width
        height: linkHandlerLayout.height + 12
        // Dialog doesn't allow anchors.verticalCenter, so we need to position it manually
        x: leftMargin - parent.mapToItem(channelView, 0, 0).x
        y: parent.height / 2 - height / 2
        visible: false
        padding: 0
        topPadding: 0

        property string currentLink
        property string currentExtension: Lith.getLinkFileExtension(currentLink)
        property bool containsImage: currentExtension.endsWith("png") ||
                                     currentExtension.endsWith("jpg") ||
                                     currentExtension.endsWith("jpeg")||
                                     currentExtension.endsWith("webp")||
                                     currentExtension.endsWith("bmp") ||
                                     currentExtension.endsWith("svg")
        property bool containsVideo: currentExtension.endsWith("avi") ||
                                     currentExtension.endsWith("mov") ||
                                     currentExtension.endsWith("mp4") ||
                                     currentExtension.endsWith("webm") ||
                                     currentExtension.endsWith("gif")

        onVisibleChanged: {
            if (!visible)
                parent = mainView
        }

        function show(link, item) {
            if (Lith.settings.openLinksDirectly) {
                currentLink = link
                openCurrentLink(!Lith.settings.openLinksDirectlyInBrowser)
            }
            else {
                if (item === null)
                    parent = mainView
                else
                    parent = item
                currentLink = link
                visible = true
            }
        }

        function openCurrentLink(openPreview) {
            if (linkHandler.containsImage && openPreview)
                previewPopupLoader.showUrl(linkHandler.currentLink)
            else if (linkHandler.containsVideo && openPreview)
                previewPopupLoader.showUrl(linkHandler.currentLink)
            else
                Qt.openUrlExternally(linkHandler.currentLink)
        }

        RowLayout {
            id: linkHandlerLayout
            y: 6
            x: 6
            width: channelView.width - 12
            spacing: 9
            LithStyle.Label {
                id: linkText
                Layout.fillWidth: true
                wrapMode: Text.WrapAtWordBoundaryOrAnywhere
                horizontalAlignment: Text.AlignHCenter
                textFormat: Text.RichText
                text: "<a href=\""+linkHandler.currentLink+"\">"+linkHandler.currentLink+"</a>"
            }
            LithStyle.Button {
                focusPolicy: Qt.NoFocus
                Layout.preferredHeight: 36
                Layout.preferredWidth: height
                icon.source: "qrc:/navigation/"+WindowHelper.currentThemeName+"/copy.png"
                onClicked: {
                    ClipboardProxy.setText(linkHandler.currentLink)
                    linkHandler.visible = false
                }
            }
            LithStyle.Button {
                focusPolicy: Qt.NoFocus
                Layout.preferredHeight: 36
                Layout.preferredWidth: height
                onClicked: {
                    linkHandler.openCurrentLink(false)
                    linkHandler.visible = false
                }
                icon.source: "qrc:/navigation/"+WindowHelper.currentThemeName+"/resize.png"
            }
            LithStyle.Button {
                visible: linkHandler.containsImage || linkHandler.containsVideo
                focusPolicy: Qt.NoFocus
                icon.source: "qrc:/navigation/"+WindowHelper.currentThemeName+"/image.png"
                Layout.preferredHeight: 36
                Layout.preferredWidth: height
                onClicked: {
                    linkHandler.openCurrentLink(true)
                    linkHandler.visible = false
                }
            }
        }
    }

    Loader {
        id: debugWindowLoader
        source: Lith.showDebugWindow ? "util/DebugWindow.qml" : ""
    }
}
