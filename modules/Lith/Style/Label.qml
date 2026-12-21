import QtQuick
import QtQuick.Templates as T

import Lith.Core
import Lith.Style

T.Label {
    id: control
    color: { void(ControlProperties.themeRevision); return enabled ? control.palette.windowText : ControlProperties.disabledText(control.palette) }
    font.pixelSize: FontSizes.regular
}
