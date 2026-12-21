import QtQuick

import Lith.Style
import Lith.Core
import Lith.UI

Rectangle {
    id: backgroundRect

    property var control: null

    radius: ControlProperties.buttonRadius

    property bool flat: backgroundRect.control?.flat || false
    property bool down: backgroundRect.control?.down || false
    property bool pressed: backgroundRect.control?.pressed || false
    property bool hovered: backgroundRect.control?.hovered || false
    property bool checked: backgroundRect.control?.checked || false
    property bool highlighted: backgroundRect.control?.highlighted || false
    property bool visualFocus: backgroundRect.control?.visualFocus || false

    readonly property var activePalette: backgroundRect.control ? backgroundRect.control.palette : backgroundRect.palette
    readonly property int themeRev: ControlProperties.themeRevision
    readonly property color baseFill: (checked || highlighted) ? activePalette.accent : activePalette.button
    readonly property color baseBorder: {
        void(themeRev)
        if (checked || highlighted)
            return (pressed || down)
                   ? ColorUtils.mixColors(activePalette.accent, activePalette.windowText, 0.65)
                   : ColorUtils.mixColors(activePalette.accent, activePalette.windowText, 0.85)
        if (pressed || down)
            return ControlProperties.buttonPressedBorder(activePalette)
        if (hovered)
            return ControlProperties.buttonHoverBorder(activePalette)
        return ControlProperties.buttonBorder(activePalette)
    }

    color: {
        void(themeRev)
        if (!enabled)
            return flat ? ColorUtils.setAlpha(ControlProperties.disabledButtonFill(activePalette), 0.0) : ControlProperties.disabledButtonFill(activePalette)
        if (flat && !hovered && !pressed && !down && !checked && !highlighted)
            return ColorUtils.setAlpha(baseFill, 0.0)
        if (pressed || down)
            return (checked || highlighted) ? ColorUtils.mixColors(activePalette.windowText, baseFill, ControlProperties.buttonPressedMix) : ControlProperties.buttonPressedFill(activePalette)
        if (hovered)
            return (checked || highlighted) ? ColorUtils.mixColors(activePalette.windowText, baseFill, ControlProperties.buttonHoverMix) : ControlProperties.buttonHoverFill(activePalette)
        return baseFill
    }
    border.width: ControlProperties.borderWidth
    border.color: {
        void(themeRev)
        if (!enabled)
            return flat ? ColorUtils.setAlpha(ControlProperties.disabledButtonBorder(activePalette), 0.0) : ControlProperties.disabledButtonBorder(activePalette)
        if (flat && !hovered && !pressed && !down && !checked && !highlighted)
            return ColorUtils.setAlpha(baseBorder, 0.0)
        return baseBorder
    }

    Behavior on color {
        ColorAnimation { duration: ControlProperties.stateAnimationDuration }
    }
    Behavior on border.color {
        ColorAnimation { duration: ControlProperties.stateAnimationDuration }
    }

    Rectangle {
        anchors.fill: parent
        anchors.margins: -ControlProperties.focusRingOffset
        radius: backgroundRect.radius + ControlProperties.focusRingOffset
        color: "transparent"
        border.width: ControlProperties.focusRingWidth
        border.color: backgroundRect.activePalette.accent
        visible: backgroundRect.enabled && backgroundRect.visualFocus
    }
}
