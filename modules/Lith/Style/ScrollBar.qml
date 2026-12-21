// Copyright (C) 2017 The Qt Company Ltd.
// SPDX-License-Identifier: LicenseRef-Qt-Commercial OR LGPL-3.0-only OR GPL-2.0-only OR GPL-3.0-only

import QtQuick
import QtQuick.Controls.impl
import QtQuick.Templates as T

import Lith.Core

T.ScrollBar {
    id: control

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    padding: 2
    visible: control.policy !== T.ScrollBar.AlwaysOff
    minimumSize: orientation === Qt.Horizontal ? height / width : width / height
    hoverEnabled: true
    policy: Lith.settings.scrollbarsOverlayContents ? ScrollBar.AsNeeded : ScrollBar.AlwaysOn

    contentItem: Rectangle {
        implicitWidth: control.interactive ? Lith.settings.scrollbarsOverlayContents ? 6 : 8 : 2
        implicitHeight: control.interactive ? Lith.settings.scrollbarsOverlayContents  ? 6 : 8 : 2

        radius: width / 2
        color: control.pressed ? control.palette.dark : control.palette.mid
        opacity: 0.0

        states: State {
            name: "active"
            when: control.policy === T.ScrollBar.AlwaysOn || (control.active && control.size < 1.0)
            PropertyChanges { control.contentItem.opacity: 0.75 }
        }

        transitions: Transition {
            from: "active"
            SequentialAnimation {
                PauseAnimation { duration: ControlProperties.scrollBarFadeDelay }
                NumberAnimation { target: control.contentItem; duration: ControlProperties.scrollBarFadeDuration; property: "opacity"; to: 0.0 }
            }
        }
    }
}
