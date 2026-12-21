import QtQuick
import QtQuick.Templates as T

import Lith.Core
import Lith.Style

import "util"

T.CheckBox {
    id: control
    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            Math.max(implicitContentWidth, indicator.width) + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding,
                             implicitIndicatorHeight + topPadding + bottomPadding)

    spacing: ControlProperties.controlSpacing
    padding: 0

    background: Item {}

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

    indicator: Item {
        x: control.leftPadding
        y: (control.height - height) / 2
        implicitWidth: ControlProperties.indicatorSize
        implicitHeight: ControlProperties.indicatorSize

        ButtonBackground {
            id: backgroundRect
            control: control
            anchors.fill: parent
            radius: ControlProperties.checkBoxRadius

            Canvas {
                id: checkMark
                anchors.fill: parent
                opacity: control.checked ? 1.0 : 0.0
                scale: control.checked ? 1.0 : 0.7
                property color strokeColor: {
                    void(ControlProperties.themeRevision)
                    return control.enabled ? control.palette.highlightedText : ControlProperties.disabledText(control.palette)
                }

                onStrokeColorChanged: requestPaint()
                onWidthChanged: requestPaint()
                onHeightChanged: requestPaint()

                onPaint: {
                    const ctx = getContext("2d")
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = strokeColor
                    ctx.lineWidth = Math.max(2, width * 0.12)
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(width * 0.24, height * 0.52)
                    ctx.lineTo(width * 0.43, height * 0.70)
                    ctx.lineTo(width * 0.77, height * 0.30)
                    ctx.stroke()
                }

                Behavior on opacity { NumberAnimation { duration: ControlProperties.mediumAnimationDuration } }
                Behavior on scale { NumberAnimation { duration: ControlProperties.toggleAnimationDuration; easing.type: Easing.OutCubic } }
            }
        }
    }
}
