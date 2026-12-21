import QtQuick
import QtQuick.Templates as T

import Lith.Core
import Lith.Style
import Lith.UI

T.Switch {
    id: control

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(28,
                             Math.max(implicitBackgroundHeight + topInset + bottomInset,
                                      implicitContentHeight + topPadding + bottomPadding,
                                      implicitIndicatorHeight + topPadding + bottomPadding))

    padding: 0
    spacing: ControlProperties.controlSpacing

    property color onColor: control.palette.accent
    property color offColor: ColorUtils.mixColors(control.palette.base, control.palette.window, 0.6)

    font.pixelSize: FontSizes.regular

    indicator: Rectangle {
        id: track
        property bool hovered: control.hovered
        readonly property int inset: ControlProperties.switchInset

        x: control.leftPadding
        y: (control.height - height) / 2
        implicitWidth: ControlProperties.switchWidth
        implicitHeight: ControlProperties.indicatorSize
        radius: height / 2

        color: {
            const base = control.checked ? control.onColor : control.offColor
            if (!control.enabled)
                return ControlProperties.desaturate(ColorUtils.mixColors(base, control.palette.window, ControlProperties.disabledButtonFillMix))
            if (track.hovered)
                return ColorUtils.mixColors(control.palette.windowText, base, 0.10)
            return base
        }
        border.width: ControlProperties.borderWidth
        border.color: {
            if (!control.enabled) {
                const rawBorder = control.checked
                                  ? ColorUtils.mixColors(control.onColor, control.palette.window, ControlProperties.disabledButtonFillMix)
                                  : ColorUtils.mixColors(control.palette.windowText, control.palette.window, ControlProperties.buttonBorderNormalMix)
                return ControlProperties.desaturate(rawBorder)
            }
            if (control.checked)
                return ColorUtils.mixColors(control.onColor, control.palette.windowText, 0.85)
            return ColorUtils.mixColors(control.palette.windowText, control.palette.window, track.hovered ? 0.45 : 0.30)
        }

        Behavior on color { ColorAnimation { duration: ControlProperties.toggleAnimationDuration } }
        Behavior on border.color { ColorAnimation { duration: ControlProperties.toggleAnimationDuration } }

        Rectangle {
            anchors.fill: parent
            anchors.margins: -ControlProperties.focusRingOffset
            radius: height / 2
            color: "transparent"
            border.width: ControlProperties.focusRingWidth
            border.color: control.palette.accent
            visible: control.enabled && control.visualFocus
        }

        Rectangle {
            id: thumb
            readonly property int diameter: track.height - 2 * track.inset
            width: diameter
            height: diameter
            radius: diameter / 2
            y: track.inset
            x: control.checked ? track.width - width - track.inset : track.inset

            color: {
                if (control.checked)
                    return control.enabled
                           ? control.palette.highlightedText
                           : ColorUtils.mixColors(control.palette.highlightedText, control.palette.window, 0.55)
                return control.enabled
                       ? control.palette.windowText
                       : ColorUtils.mixColors(control.palette.windowText, control.palette.window, 0.45)
            }
            opacity: control.checked ? 1.0 : (control.enabled ? 0.85 : 0.55)

            Behavior on x { NumberAnimation { duration: ControlProperties.switchThumbAnimationDuration; easing.type: Easing.OutCubic } }
            Behavior on color { ColorAnimation { duration: ControlProperties.toggleAnimationDuration } }
        }
    }

    contentItem: Label {
        id: label
        text: control.text
        font: control.font
        color: ColorUtils.mixColors(control.palette.windowText, control.palette.window, control.enabled ? 1.0 : 0.55)
        verticalAlignment: Text.AlignVCenter
        leftPadding: control.indicator.width + (control.text ? control.spacing : 0)
    }
}
