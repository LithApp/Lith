import QtQuick
import QtQuick.Templates as T

import Lith.Style
import Lith.Core

import "util"

T.SpinBox {
    id: control

    editable: true

    readonly property real buttonWidth: ControlProperties.spinBoxButtonWidth
    readonly property int themeRev: ControlProperties.themeRevision
    readonly property color borderColor: {
        void(themeRev)
        if (!control.enabled)
            return ControlProperties.disabledInputBorder(control.palette)
        if (control.activeFocus || tf.activeFocus)
            return control.palette.accent
        if (control.hovered)
            return ControlProperties.inputHoverBorder(control.palette)
        return ControlProperties.inputBorder(control.palette)
    }

    function buttonFillColor(canStep, isHovered, isPressed) {
        void(themeRev)
        if (!canStep)
            return ControlProperties.disabledButtonFill(control.palette)
        if (isPressed)
            return ControlProperties.buttonPressedFill(control.palette)
        if (isHovered)
            return ControlProperties.buttonHoverFill(control.palette)
        return control.palette.button
    }

    function buttonBorderColor(canStep, isHovered, isPressed) {
        void(themeRev)
        if (!canStep)
            return ControlProperties.disabledButtonBorder(control.palette)
        if (isPressed)
            return ControlProperties.buttonPressedBorder(control.palette)
        if (isHovered)
            return ControlProperties.buttonHoverBorder(control.palette)
        return ControlProperties.buttonBorder(control.palette)
    }

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            contentItem.implicitWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(ControlProperties.spinBoxHeight,
                             implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    leftPadding: control.mirrored ? (up.indicator ? up.indicator.width : 0) : (down.indicator ? down.indicator.width : 0)
    rightPadding: control.mirrored ? (down.indicator ? down.indicator.width : 0) : (up.indicator ? up.indicator.width : 0)
    topPadding: 0
    bottomPadding: 0
    spacing: 0

    font.pixelSize: FontSizes.regular

    function increase() {
        control.value = Math.min(control.to, control.value + control.stepSize)
    }
    function decrease() {
        control.value = Math.max(control.from, control.value - control.stepSize)
    }

    validator: IntValidator {
        locale: control.locale.name
        bottom: Math.min(control.from, control.to)
        top: Math.max(control.from, control.to)
    }

    contentItem: TextInput {
        id: tf
        text: control.displayText
        clip: true
        leftPadding: 6
        rightPadding: 6
        topPadding: 0
        bottomPadding: 0

        font: control.font
        color: control.enabled
               ? control.palette.text
               : ColorUtils.mixColors(control.palette.windowText, control.palette.window, 0.55)
        selectionColor: control.palette.highlight
        selectedTextColor: control.palette.highlightedText
        horizontalAlignment: Qt.AlignHCenter
        verticalAlignment: Qt.AlignVCenter

        readOnly: !control.editable
        selectByMouse: true
        validator: control.validator
        inputMethodHints: control.inputMethodHints
    }

    down.indicator: Rectangle {
        id: db
        x: control.mirrored ? control.width - width : 0
        y: 0
        width: control.buttonWidth
        height: control.height
        implicitWidth: control.buttonWidth
        implicitHeight: 32
        radius: ControlProperties.buttonRadius

        readonly property bool canStep: control.enabled && control.value > control.from
        color: control.buttonFillColor(canStep, control.down.hovered, control.down.pressed)
        border.width: 1
        border.color: control.buttonBorderColor(canStep, control.down.hovered, control.down.pressed)
        Behavior on color { ColorAnimation { duration: ControlProperties.stateAnimationDuration } }
        Behavior on border.color { ColorAnimation { duration: ControlProperties.stateAnimationDuration } }

        // Square off the inner edge meeting the divider
        Rectangle {
            anchors.top: parent.top
            anchors.topMargin: 1
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 1
            anchors.right: control.mirrored ? undefined : parent.right
            anchors.left: control.mirrored ? parent.left : undefined
            anchors.rightMargin: control.mirrored ? 0 : 1
            anchors.leftMargin: control.mirrored ? 1 : 0
            width: parent.radius
            color: parent.color
        }
        Rectangle {
            anchors.top: parent.top
            anchors.right: control.mirrored ? undefined : parent.right
            anchors.left: control.mirrored ? parent.left : undefined
            width: parent.radius
            height: 1
            color: parent.border.color
        }
        Rectangle {
            anchors.bottom: parent.bottom
            anchors.right: control.mirrored ? undefined : parent.right
            anchors.left: control.mirrored ? parent.left : undefined
            width: parent.radius
            height: 1
            color: parent.border.color
        }

        // Minus glyph
        Rectangle {
            anchors.centerIn: parent
            width: 10
            height: 2
            radius: 1
            color: db.canStep
                   ? control.palette.windowText
                   : ColorUtils.mixColors(control.palette.windowText, control.palette.window, 0.32)
        }

        // Full-height divider
        Rectangle {
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.right: control.mirrored ? undefined : parent.right
            anchors.left: control.mirrored ? parent.left : undefined
            width: 1
            color: parent.border.color
        }
    }

    up.indicator: Rectangle {
        id: ub
        x: control.mirrored ? 0 : control.width - width
        y: 0
        width: control.buttonWidth
        height: control.height
        implicitWidth: control.buttonWidth
        implicitHeight: 32
        radius: ControlProperties.buttonRadius

        readonly property bool canStep: control.enabled && control.value < control.to
        color: control.buttonFillColor(canStep, control.up.hovered, control.up.pressed)
        border.width: 1
        border.color: control.buttonBorderColor(canStep, control.up.hovered, control.up.pressed)
        Behavior on color { ColorAnimation { duration: ControlProperties.stateAnimationDuration } }
        Behavior on border.color { ColorAnimation { duration: ControlProperties.stateAnimationDuration } }

        // Square off the inner edge meeting the divider
        Rectangle {
            anchors.top: parent.top
            anchors.topMargin: 1
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 1
            anchors.left: control.mirrored ? undefined : parent.left
            anchors.right: control.mirrored ? parent.right : undefined
            anchors.leftMargin: control.mirrored ? 0 : 1
            anchors.rightMargin: control.mirrored ? 1 : 0
            width: parent.radius
            color: parent.color
        }
        Rectangle {
            anchors.top: parent.top
            anchors.left: control.mirrored ? undefined : parent.left
            anchors.right: control.mirrored ? parent.right : undefined
            width: parent.radius
            height: 1
            color: parent.border.color
        }
        Rectangle {
            anchors.bottom: parent.bottom
            anchors.left: control.mirrored ? undefined : parent.left
            anchors.right: control.mirrored ? parent.right : undefined
            width: parent.radius
            height: 1
            color: parent.border.color
        }

        // Plus glyph
        Item {
            anchors.centerIn: parent
            width: 10
            height: 10
            readonly property color glyphColor: ub.canStep
                                                ? control.palette.windowText
                                                : ColorUtils.mixColors(control.palette.windowText, control.palette.window, 0.32)
            Rectangle {
                anchors.centerIn: parent
                width: 10
                height: 2
                radius: 1
                color: parent.glyphColor
            }
            Rectangle {
                anchors.centerIn: parent
                width: 2
                height: 10
                radius: 1
                color: parent.glyphColor
            }
        }

        // Full-height divider
        Rectangle {
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.left: control.mirrored ? undefined : parent.left
            anchors.right: control.mirrored ? parent.right : undefined
            width: 1
            color: parent.border.color
        }
    }

    background: Rectangle {
        id: background
        implicitWidth: 120
        implicitHeight: ControlProperties.spinBoxHeight
        radius: ControlProperties.buttonRadius
        color: { void(control.themeRev); return control.enabled ? control.palette.base : ControlProperties.disabledInputFill(control.palette) }
        border.color: control.borderColor
        border.width: ControlProperties.borderWidth
        Behavior on border.color { ColorAnimation { duration: ControlProperties.stateAnimationDuration } }
    }

    Rectangle {
        z: 10
        anchors.fill: parent
        radius: ControlProperties.buttonRadius
        color: "transparent"
        border.width: ControlProperties.focusRingWidth
        border.color: control.palette.accent
        visible: control.enabled && (control.activeFocus || tf.activeFocus)
    }
}
