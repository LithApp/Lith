import QtQuick
import QtQuick.Controls.impl
import QtQuick.Templates as T

import Lith.Core
import Lith.Style

import "util"

T.Button {
    id: control

    property real minimumWidth: text.length > 0 ? 80 : implicitHeight
    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding,
                            minimumWidth)
    property real minimumHeight: ControlProperties.buttonMinHeight
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding,
                             minimumHeight)

    verticalPadding: ControlProperties.buttonVerticalPadding
    horizontalPadding: ControlProperties.buttonHorizontalPadding
    spacing: ControlProperties.buttonSpacing

    icon.width: ControlProperties.buttonIconSize
    icon.height: ControlProperties.buttonIconSize

    font.pixelSize: FontSizes.regular
    property alias textHorizontalAlignment: buttonLabel.horizontalAlignment
    property alias textVerticalAlignment: buttonLabel.verticalAlignment

    contentItem: Item {
        readonly property bool hasIcon: control.icon.source.toString().length > 0

        implicitHeight: {
            const iconHeight = control.icon.height
            const labelHeight = buttonLabel.implicitHeight
            return Math.max(iconHeight, labelHeight)
        }
        implicitWidth: (hasIcon ? control.icon.width + (control.text.length > 0 ? control.spacing : 0) : 0) + buttonLabel.implicitWidth

        Image {
            id: buttonIcon
            source: control.icon.source
            asynchronous: true

            x: control.text.length > 0 ? 0 : (parent.width - width) / 2
            height: Math.min(control.height - 14, control.icon.height)
            width: Math.min(control.height - 14, control.icon.width)
            anchors.verticalCenter: parent.verticalCenter
            opacity: control.enabled ? 1.0 : 0.25
        }

        Label {
            id: buttonLabel

            padding: 3
            x: parent.hasIcon ? buttonIcon.x + buttonIcon.width + control.spacing : 0
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - x
            horizontalAlignment: parent.hasIcon ? Label.AlignLeft : Label.AlignHCenter
            wrapMode: Label.WrapAtWordBoundaryOrAnywhere
            elide: Label.ElideRight
            maximumLineCount: 4

            text: control.text
            font: control.font
            color: {
                void(ControlProperties.themeRevision)
                if (!control.enabled)
                    return ControlProperties.disabledButtonText(control.palette)
                if (control.checked || control.highlighted)
                    return control.palette.highlightedText
                if (control.flat && !control.down) {
                    if (control.visualFocus)
                        return control.palette.highlight
                    else
                        return control.palette.windowText
                }
                return control.palette.buttonText
            }
        }
    }

    background: ButtonBackground {
        control: control
    }
}
