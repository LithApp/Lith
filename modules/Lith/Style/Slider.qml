import QtQuick
import QtQuick.Templates as T

import Lith.Core
import Lith.Style

T.Slider {
    id: control

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitHandleWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitHandleHeight + topPadding + bottomPadding)

    readonly property real trackThickness: ControlProperties.sliderTrackThickness
    readonly property real handleDiameter: ControlProperties.sliderHandleDiameter
    readonly property real stepCount: control.stepSize > 0 ? Math.floor(Math.abs(control.to - control.from) / control.stepSize) + 1 : 0
    readonly property bool isReversed: control.from > control.to
    readonly property real tickSize: ControlProperties.sliderTickSize
    readonly property real trackExtension: ControlProperties.sliderTrackExtension

    readonly property int themeRev: ControlProperties.themeRevision
    readonly property color activeTrackColor: { void(themeRev); return control.enabled ? control.palette.accent : ControlProperties.sliderDisabledActiveTrack(control.palette) }
    readonly property color inactiveTrackColor: { void(themeRev); return control.enabled ? ControlProperties.sliderInactiveTrack(control.palette) : ControlProperties.sliderDisabledInactiveTrack(control.palette) }
    readonly property color trackBorderColor: { void(themeRev); return control.enabled ? ControlProperties.sliderTrackBorder(control.palette) : ControlProperties.sliderDisabledTrackBorder(control.palette) }

    padding: 4

    background: Item {
        id: bg
        x: control.leftPadding + (control.horizontal ? control.handleDiameter / 2 : (control.availableWidth - width) / 2)
        y: control.topPadding + (control.horizontal ? (control.availableHeight - height) / 2 : control.handleDiameter / 2)
        implicitWidth: control.horizontal ? 180 : control.trackThickness
        implicitHeight: control.horizontal ? control.trackThickness : 180
        width: control.horizontal ? Math.max(0, control.availableWidth - control.handleDiameter) : control.trackThickness
        height: control.horizontal ? control.trackThickness : Math.max(0, control.availableHeight - control.handleDiameter)

        // Inactive track
        Rectangle {
            anchors.fill: parent
            anchors.leftMargin: control.horizontal ? -control.trackExtension : 0
            anchors.rightMargin: control.horizontal ? -control.trackExtension : 0
            anchors.topMargin: control.horizontal ? 0 : -control.trackExtension
            anchors.bottomMargin: control.horizontal ? 0 : -control.trackExtension
            radius: control.trackThickness / 2
            color: control.inactiveTrackColor
        }

        // Active filled track
        Rectangle {
            readonly property real ext: control.trackExtension
            readonly property real fullExt: ext * 2
            x: control.horizontal
               ? (control.isReversed ? control.visualPosition * (parent.width + fullExt) - ext : -ext)
               : 0
            y: control.horizontal
               ? 0
               : (control.isReversed ? -ext : control.visualPosition * (parent.height + fullExt) - ext)
            width: control.horizontal
                   ? (control.isReversed
                      ? (control.visualPosition < 1 ? (1 - control.visualPosition) * (parent.width + fullExt) : 0)
                      : (control.visualPosition > 0 ? control.visualPosition * (parent.width + fullExt) : 0))
                   : parent.width
            height: control.horizontal
                    ? parent.height
                    : (control.isReversed
                       ? (control.visualPosition > 0 ? control.visualPosition * (parent.height + fullExt) : 0)
                       : (control.visualPosition < 1 ? (1 - control.visualPosition) * (parent.height + fullExt) : 0))
            radius: control.trackThickness / 2
            color: control.activeTrackColor
        }

        // Track border drawn above the filled segment
        Rectangle {
            anchors.fill: parent
            anchors.leftMargin: control.horizontal ? -control.trackExtension : 0
            anchors.rightMargin: control.horizontal ? -control.trackExtension : 0
            anchors.topMargin: control.horizontal ? 0 : -control.trackExtension
            anchors.bottomMargin: control.horizontal ? 0 : -control.trackExtension
            radius: control.trackThickness / 2
            color: "transparent"
            border.width: ControlProperties.borderWidth
            border.color: control.trackBorderColor
        }

        // Subtle step ticks when sparse enough to stay legible
        Repeater {
            id: tickRepeater
            model: {
                if (control.stepCount <= 1)
                    return 0
                const span = control.horizontal ? bg.width : bg.height
                return (span / (control.stepCount - 1)) >= 14 ? control.stepCount : 0
            }
            Rectangle {
                required property int index
                readonly property real frac: tickRepeater.count > 1 ? index / (tickRepeater.count - 1) : 0
                readonly property bool isActive: control.horizontal
                                                 ? (control.isReversed ? frac >= control.visualPosition : frac <= control.visualPosition)
                                                 : (control.isReversed ? frac <= control.visualPosition : (1 - frac) <= control.visualPosition)

                width: control.tickSize
                height: control.tickSize
                radius: width / 2
                x: control.horizontal ? frac * bg.width - width / 2 : (bg.width - width) / 2
                y: control.horizontal ? (bg.height - height) / 2 : frac * bg.height - height / 2
                color: {
                    if (isActive)
                        return ColorUtils.setAlpha(control.palette.highlightedText, 0.7)
                    const raw = ColorUtils.mixColors(control.palette.windowText, control.palette.window, 0.45)
                    return control.enabled ? ControlProperties.subtleTint(raw, ControlProperties.enabledSubtleTintMix) : ControlProperties.desaturate(raw)
                }
            }
        }
    }

    handle: Rectangle {
        id: thumb
        property bool hovered: control.hovered
        property bool pressed: control.pressed

        x: control.leftPadding + (control.horizontal
                                  ? control.visualPosition * (control.availableWidth - width)
                                  : (control.availableWidth - width) / 2)
        y: control.topPadding + (control.horizontal
                                 ? (control.availableHeight - height) / 2
                                 : control.visualPosition * (control.availableHeight - height))
        implicitWidth: control.handleDiameter
        implicitHeight: control.handleDiameter
        radius: width / 2

        scale: !control.enabled ? 0.92 : (thumb.pressed ? 0.95 : (thumb.hovered ? 1.10 : 1.0))

        color: control.enabled
               ? control.palette.base
               : ControlProperties.desaturate(ColorUtils.mixColors(control.palette.window, control.palette.base, 0.8))
        border.width: (control.enabled && (control.visualFocus || thumb.hovered || thumb.pressed)) ? 2.5 : ControlProperties.focusRingWidth
        border.color: control.enabled
                      ? (thumb.pressed ? ColorUtils.mixColors(control.palette.windowText, control.palette.accent, 0.2) : control.palette.accent)
                      : ControlProperties.desaturate(ColorUtils.mixColors(control.palette.windowText, control.palette.window, 0.20))
        opacity: control.enabled ? 1.0 : 0.75

        Behavior on scale { NumberAnimation { duration: ControlProperties.mediumAnimationDuration; easing.type: Easing.OutCubic } }
        Behavior on border.color { ColorAnimation { duration: ControlProperties.mediumAnimationDuration } }

        Rectangle {
            anchors.fill: parent
            anchors.margins: -ControlProperties.focusRingOffset
            radius: width / 2
            color: "transparent"
            border.width: ControlProperties.focusRingWidth
            border.color: control.palette.accent
            visible: control.enabled && control.visualFocus
        }
    }
}
