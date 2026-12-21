import QtQuick
import QtQuick.Templates as T

T.BusyIndicator {
    id: control

    contentItem: Item {
        id: container
        implicitWidth: 32
        implicitHeight: 32

        Item {
            id: spinner
            anchors.centerIn: parent
            width: Math.min(container.width, container.height)
            height: width

            readonly property int dotCount: 8
            readonly property real dotSize: Math.max(3, width * 0.14)
            readonly property real ringRadius: (width - dotSize) * 0.42

            Repeater {
                model: spinner.dotCount
                delegate: Rectangle {
                    required property int index
                    readonly property real angle: (index / spinner.dotCount) * Math.PI * 2
                    width: spinner.dotSize
                    height: spinner.dotSize
                    radius: width / 2
                    x: spinner.width / 2 + Math.cos(angle) * spinner.ringRadius - width / 2
                    y: spinner.height / 2 + Math.sin(angle) * spinner.ringRadius - height / 2
                    color: control.palette.windowText
                    opacity: 0.15 + 0.85 * ((index + 1) / spinner.dotCount)
                }
            }

            RotationAnimator on rotation {
                from: 0
                to: 360
                duration: ControlProperties.busyIndicatorPeriod
                loops: Animation.Infinite
                running: control.running && control.visible
            }
        }
    }
}
