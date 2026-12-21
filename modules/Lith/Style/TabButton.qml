import QtQuick
import QtQuick.Controls.impl
import QtQuick.Templates as T

import Lith.Core
import Lith.Style

import "util"

T.TabButton {
    id: control

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    horizontalPadding: 24
    verticalPadding: 12
    spacing: 6

    icon.width: 28
    icon.height: 28

    font.pixelSize: FontSizes.regular

    contentItem: IconLabel {
        spacing: control.spacing
        mirrored: control.mirrored
        display: control.display

        icon: control.icon
        text: control.text
        font: control.font
        color: control.checked ? control.palette.windowText : ColorUtils.mixColors(control.palette.windowText, control.palette.window, 0.75)

    }

    background: Rectangle {
        color: {
            void(ControlProperties.themeRevision)
            if (control.flat)
                return "transparent"
            if (!control.enabled)
                return ControlProperties.tabButtonDisabledFill(control.palette)
            if (control.pressed)
                return ControlProperties.tabButtonPressedFill(control.palette)
            if (control.hovered)
                return ControlProperties.tabButtonHoverFill(control.palette)
            return ControlProperties.tabButtonFill(control.palette)
        }
        radius: 2
        border.width: (control.enabled && control.visualFocus) ? ControlProperties.focusRingWidth : 0
        border.color: control.palette.accent

        Rectangle {
            anchors {
                left: parent.left
                right: parent.right
                bottom: parent.bottom
            }
            height: 4
            color: {
                void(ControlProperties.themeRevision)
                if (control.checked)
                    return control.palette.highlight
                return control.enabled ? ControlProperties.tabButtonUnderline(control.palette) : ControlProperties.tabButtonDisabledUnderline(control.palette)
            }
        }
    }
}
