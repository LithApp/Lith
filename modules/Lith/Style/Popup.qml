import QtQuick
import QtQuick.Templates as T

T.Popup {
    id: control
    height: 430

    background: Rectangle {
        implicitWidth: 200
        implicitHeight: 200
        color: control.palette.window
        border.color: control.palette.light
    }
    contentItem: Column {}
}
