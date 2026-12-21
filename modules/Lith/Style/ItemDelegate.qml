import QtQuick
import QtQuick.Templates as T

import Lith.Core
import Lith.Style

T.ItemDelegate {
    id: control

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding,
                             implicitIndicatorHeight + topPadding + bottomPadding)

    verticalPadding: 12
    horizontalPadding: 12
    spacing: 9

    icon.width: 24
    icon.height: 24
    icon.color: control.palette.text

    font.pixelSize: FontSizes.regular

    property alias textFormat: label.textFormat

    contentItem: Label {
        id: label
        verticalAlignment: Label.AlignVCenter
        text: control.text
        font: control.font
        color: control.palette.text
        elide: Label.ElideRight
    }

    background: Rectangle {
        implicitWidth: 64
        implicitHeight: 32
        radius: Math.sqrt(Lith.settings.uiMargins, 0.9)
        border.width: (control.enabled && control.visualFocus) ? ControlProperties.focusRingWidth : (control.highlighted || (control.enabled && control.hovered)) ? ControlProperties.borderWidth : 0
        border.color: (control.enabled && control.visualFocus)
                      ? control.palette.accent
                      : (control.highlighted || (control.enabled && control.hovered))
                        ? ColorUtils.mixColors(control.palette.text, control.palette.window, 0.5)
                        : "transparent"
        Behavior on border.color {
            ColorAnimation {
                duration: ControlProperties.fastAnimationDuration
            }
        }
        color: (control.enabled && control.pressed) ? ColorUtils.mixColors(control.palette.highlight, control.palette.base, 0.35) :
               control.checked                      ? ColorUtils.mixColors(control.palette.highlight, control.palette.base, 0.25) :
                                                      control.palette.base
        Behavior on color {
            ColorAnimation {
                duration: ControlProperties.mediumAnimationDuration
                easing.type: Easing.OutExpo
            }
        }
    }
}
