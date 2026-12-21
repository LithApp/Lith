import QtQuick
import QtQuick.Templates as T

import Lith.Core
import Lith.Style

import "util"

T.TextField {
    id: control

    property real minimumWidth: 48
    implicitWidth: Math.max(minimumWidth,
                            Math.max(implicitBackgroundWidth + leftInset + rightInset,
                                     contentWidth + leftPadding + rightPadding))
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             contentHeight + topPadding + bottomPadding)

    padding: ControlProperties.inputPadding
    topPadding: ControlProperties.inputPadding
    bottomPadding: ControlProperties.inputPadding
    color: { void(ControlProperties.themeRevision); return control.enabled ? control.palette.text : ControlProperties.disabledText(control.palette) }
    selectionColor: control.palette.highlight
    placeholderTextColor: ColorUtils.mixColors(control.palette.text, control.palette.base, 0.45)
    verticalAlignment: Text.AlignVCenter

    font.pixelSize: FontSizes.regular

    property color borderColor: "transparent"
    property color backgroundColor: { void(ControlProperties.themeRevision); return control.enabled ? control.palette.base : ControlProperties.disabledInputFill(control.palette) }

    background: InputBackground {
        control: control
        width: control.width
        implicitWidth: Math.max(64, backgroundLabel.implicitWidth)
        implicitHeight: ControlProperties.inputHeight

        Label {
            id: backgroundLabel
            visible: control.text.length === 0 && !control.activeFocus
            width: parent.width
            height: parent.height
            elide: Text.ElideRight
            verticalAlignment: control.verticalAlignment
            horizontalAlignment: control.horizontalAlignment
            leftPadding: control.leftPadding
            rightPadding: control.rightPadding
            font.pixelSize: control.font.pixelSize
            color: control.placeholderTextColor
            text: control.placeholderText
        }
    }
}
