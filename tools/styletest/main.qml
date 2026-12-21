import QtQuick
import QtQuick.Controls
import Lith.Style

ApplicationWindow {
    id: window
    visible: true
    width: 1120
    height: 920
    title: "LithStyle Component Test"

    Binding {
        target: window
        property: "width"
        value: Screen.width
        when: Screen.name.startsWith("VNC-")
    }
    Binding {
        target: window
        property: "height"
        value: Screen.height
        when: Screen.name.startsWith("VNC-")
    }

    background: Loader {
        id: galleryLoader
        anchors.fill: parent
        source: "qrc:/qt/qml/StyleTest/Gallery.qml"
    }

    function reloadGallery() {
        galleryLoader.active = false
        galleryLoader.source = ""
        galleryLoader.source = "qrc:/qt/qml/StyleTest/Gallery.qml?t=" + Date.now()
        galleryLoader.active = true
    }
}
