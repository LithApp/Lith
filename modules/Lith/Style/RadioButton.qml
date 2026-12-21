import QtQuick
import QtQuick.Templates as T

import Lith.Core
import Lith.Style

import "util"

T.RadioButton {
    id: control
    checked: true
    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            Math.max(implicitContentWidth, indicator.width) + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding,
                             implicitIndicatorHeight + topPadding + bottomPadding)

    spacing: ControlProperties.controlSpacing
    padding: 0

    background: Item {}

    indicator: Item {
        x: control.leftPadding
        y: (control.height - height) / 2
        implicitWidth: ControlProperties.indicatorSize
        implicitHeight: ControlProperties.indicatorSize

        ButtonBackground {
            id: backgroundRect
            control: control
            anchors.fill: parent
            radius: width / 2

            Rectangle {
                id: indicatorCircle
                anchors.centerIn: parent
                width: 8
                height: 8
                radius: width / 2
                color: {
                    void(ControlProperties.themeRevision)
                    return control.enabled ? control.palette.highlightedText : ControlProperties.disabledText(control.palette)
                }
                opacity: control.checked ? 1.0 : 0.0
                scale: opacity
                Behavior on opacity { NumberAnimation { duration: ControlProperties.mediumAnimationDuration } }
                Behavior on scale { NumberAnimation { duration: ControlProperties.toggleAnimationDuration; easing.type: Easing.OutCubic } }
            }
        }
    }

    contentItem: Label {
        id: label
        leftPadding: visible && control.indicator && !control.mirrored ? control.indicator.width + control.spacing : 0
        rightPadding: visible && control.indicator && control.mirrored ? control.indicator.width + control.spacing : 0
        visible: text.length > 0
        text: control.text
        font: control.font
        color: { void(ControlProperties.themeRevision); return enabled ? control.palette.windowText : ControlProperties.disabledText(control.palette) }
        verticalAlignment: Text.AlignVCenter
    }
}
