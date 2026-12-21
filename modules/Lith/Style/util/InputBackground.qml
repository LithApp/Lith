import QtQuick

import Lith.Style
import Lith.UI
import Lith.Core

Rectangle {
    id: inputBackground

    property var control: null

    readonly property int themeRev: ControlProperties.themeRevision
    property color backgroundColor: {
        void(themeRev)
        if (inputBackground.control?.backgroundColor)
            return inputBackground.control.backgroundColor
        return enabled ? inputBackground.palette.base : ControlProperties.disabledInputFill(inputBackground.palette)
    }
    property color borderColor: inputBackground.control?.borderColor || "transparent"

    radius: ControlProperties.buttonRadius

    readonly property color actualBorderColor: {
        void(themeRev)
        if (inputBackground.borderColor != Qt.color("transparent"))
            return control.borderColor
        if (!enabled)
            return ControlProperties.disabledInputBorder(inputBackground.palette)
        if (inputBackground.control?.activeFocus || inputBackground.activeFocus)
            return inputBackground.palette.accent
        if (inputBackground.control?.hovered)
            return ControlProperties.inputHoverBorder(inputBackground.palette)
        return ControlProperties.inputBorder(inputBackground.palette)
    }

    border {
        color: inputBackground.actualBorderColor
        width: (enabled && (inputBackground.control?.activeFocus || inputBackground.activeFocus)) ? ControlProperties.focusRingWidth : ControlProperties.borderWidth
    }

    color: inputBackground.backgroundColor
}
