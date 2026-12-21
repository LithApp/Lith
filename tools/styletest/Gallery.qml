import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import Lith.Core
import Lith.Style

Item {
    id: root

    component ControlPane: Rectangle {
        id: pane
        required property string heading
        required property color bgColor
        required property color fgColor
        required property var panePalette

        color: bgColor
        palette.window: panePalette.window
        palette.windowText: panePalette.windowText
        palette.base: panePalette.base
        palette.alternateBase: panePalette.alternateBase
        palette.text: panePalette.text
        palette.button: panePalette.button
        palette.buttonText: panePalette.buttonText
        palette.light: panePalette.light
        palette.dark: panePalette.dark
        palette.mid: panePalette.mid
        palette.accent: panePalette.accent
        palette.highlight: panePalette.highlight
        palette.highlightedText: panePalette.highlightedText

        ScrollView {
            anchors.fill: parent
            contentWidth: availableWidth

            ColumnLayout {
                width: pane.width - 32
                x: 16
                y: 16
                spacing: 14

                Label {
                    text: pane.heading
                    color: pane.fgColor
                    font.pixelSize: FontSizes.header
                    font.bold: true
                }

                Rectangle {
                    Layout.fillWidth: true
                    height: 1
                    color: pane.fgColor
                    opacity: 0.2
                }

                // Labels / typography
                Label { text: "Labels"; color: pane.fgColor; font.bold: true }
                RowLayout {
                    spacing: 12
                    Label { text: "Tiny"; font.pixelSize: FontSizes.tiny; color: pane.fgColor }
                    Label { text: "Small"; font.pixelSize: FontSizes.small; color: pane.fgColor }
                    Label { text: "Regular"; font.pixelSize: FontSizes.regular; color: pane.fgColor }
                    Label { text: "Medium"; font.pixelSize: FontSizes.medium; color: pane.fgColor }
                    Label { text: "Large"; font.pixelSize: FontSizes.large; color: pane.fgColor }
                    Label { text: "Header"; font.pixelSize: FontSizes.header; color: pane.fgColor }
                }

                // Buttons
                Label { text: "Buttons"; color: pane.fgColor; font.bold: true }
                Flow {
                    Layout.fillWidth: true
                    spacing: 8
                    Button { text: "Normal" }
                    Button { text: "Hovered"; Component.onCompleted: background.hovered = true }
                    Button { text: "Pressed"; down: true; Component.onCompleted: background.pressed = true }
                    Button { text: "Checked"; checkable: true; checked: true }
                    Button { text: "Disabled"; enabled: false }
                    Button { text: "Flat"; flat: true }
                    Button { text: "Flat hovered"; flat: true; Component.onCompleted: background.hovered = true }
                    Button { text: "Flat checked"; flat: true; checkable: true; checked: true }
                    Button { text: "Highlighted"; highlighted: true }
                    Button {
                        text: "Icon"
                        icon.source: "qrc:/navigation/" + (pane.heading.indexOf("Dark") >= 0 ? "dark" : "light") + "/cogwheel.png"
                    }
                    Button {
                        icon.source: "qrc:/navigation/" + (pane.heading.indexOf("Dark") >= 0 ? "dark" : "light") + "/copy.png"
                        ToolTip.text: "Icon button tooltip"
                        ToolTip.visible: hovered
                    }
                }

                // CheckBoxes
                Label { text: "CheckBoxes"; color: pane.fgColor; font.bold: true }
                Flow {
                    Layout.fillWidth: true
                    spacing: 12
                    CheckBox { text: "Unchecked"; checked: false }
                    CheckBox { text: "Hovered"; checked: false; Component.onCompleted: indicator.children[0].hovered = true }
                    CheckBox { text: "Checked"; checked: true }
                    CheckBox { text: "Checked hovered"; checked: true; Component.onCompleted: indicator.children[0].hovered = true }
                    CheckBox { text: "Disabled off"; checked: false; enabled: false }
                    CheckBox { text: "Disabled on"; checked: true; enabled: false }
                }

                // RadioButtons
                Label { text: "RadioButtons"; color: pane.fgColor; font.bold: true }
                ButtonGroup { id: radioGroup }
                Flow {
                    Layout.fillWidth: true
                    spacing: 12
                    RadioButton { text: "Unchecked"; checked: false; ButtonGroup.group: radioGroup }
                    RadioButton { text: "Hovered"; checked: false; Component.onCompleted: indicator.children[0].hovered = true }
                    RadioButton { text: "Checked"; checked: true; ButtonGroup.group: radioGroup }
                    RadioButton { text: "Checked hovered"; checked: true; Component.onCompleted: indicator.children[0].hovered = true }
                    RadioButton { text: "Disabled off"; checked: false; enabled: false }
                    RadioButton { text: "Disabled on"; checked: true; enabled: false }
                }

                // Switches
                Label { text: "Switches"; color: pane.fgColor; font.bold: true }
                Flow {
                    Layout.fillWidth: true
                    spacing: 12
                    Switch { text: "Off"; checked: false }
                    Switch { text: "Off hovered"; checked: false; Component.onCompleted: indicator.hovered = true }
                    Switch { text: "On"; checked: true }
                    Switch { text: "On hovered"; checked: true; Component.onCompleted: indicator.hovered = true }
                    Switch { text: "Disabled off"; checked: false; enabled: false }
                    Switch { text: "Disabled on"; checked: true; enabled: false }
                }

                // Sliders
                Label { text: "Sliders"; color: pane.fgColor; font.bold: true }
                Label { text: "Continuous (no stepSize): " + continuousSlider.value.toFixed(2); color: pane.fgColor; font.pixelSize: 11; opacity: 0.7 }
                Slider {
                    id: continuousSlider
                    Layout.fillWidth: true
                    from: 0
                    to: 10
                    value: 4
                }
                Label { text: "Stepped (stepSize: 1, SnapAlways): " + steppedSlider.value; color: pane.fgColor; font.pixelSize: 11; opacity: 0.7 }
                Slider {
                    id: steppedSlider
                    Layout.fillWidth: true
                    from: 0
                    to: 10
                    stepSize: 1
                    snapMode: Slider.SnapAlways
                    value: 4
                }
                Slider {
                    Layout.fillWidth: true
                    from: 0
                    to: 10
                    stepSize: 1
                    snapMode: Slider.SnapAlways
                    value: 6
                    Component.onCompleted: handle.hovered = true
                }
                Slider {
                    Layout.fillWidth: true
                    from: 0
                    to: 10
                    stepSize: 1
                    snapMode: Slider.SnapAlways
                    value: 7
                    enabled: false
                }
                Label { text: "Reversed (from: 10, to: 0, SnapAlways): " + reversedSlider.value; color: pane.fgColor; font.pixelSize: 11; opacity: 0.7 }
                Slider {
                    id: reversedSlider
                    Layout.fillWidth: true
                    from: 10
                    to: 0
                    stepSize: 1
                    snapMode: Slider.SnapAlways
                    value: 4
                }

                // SpinBoxes
                Label { text: "SpinBoxes"; color: pane.fgColor; font.bold: true }
                Flow {
                    Layout.fillWidth: true
                    spacing: 12
                    SpinBox { from: 0; to: 100; value: 42 }
                    SpinBox { from: 0; to: 100; value: 84; Component.onCompleted: background.hovered = true }
                    SpinBox { from: 0; to: 100; value: 12; enabled: false }
                }

                // Text inputs
                Label { text: "TextField & TextArea"; color: pane.fgColor; font.bold: true }
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8
                    TextField { Layout.fillWidth: true; text: "Editable text" }
                    TextField { Layout.fillWidth: true; placeholderText: "Placeholder" }
                    TextField { Layout.fillWidth: true; text: "Disabled"; enabled: false }
                }
                TextArea {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 68
                    text: "Multi-line TextArea\nwith Lith.Style styling"
                }

                // TabButtons & ItemDelegates
                Label { text: "TabButton & ItemDelegate"; color: pane.fgColor; font.bold: true }
                RowLayout {
                    Layout.fillWidth: true
                    TabBar {
                        Layout.fillWidth: true
                        TabButton { text: "Tab 1" }
                        TabButton { text: "Tab 2" }
                        TabButton { text: "Tab 3" }
                    }
                }
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2
                    ItemDelegate { Layout.fillWidth: true; text: "ItemDelegate normal" }
                    ItemDelegate { Layout.fillWidth: true; text: "ItemDelegate highlighted"; highlighted: true }
                }

                // BusyIndicator, ToolTip, Popup & Dialog triggers
                Label { text: "BusyIndicator, Popup, Dialog & ToolTip"; color: pane.fgColor; font.bold: true }
                RowLayout {
                    spacing: 12
                    BusyIndicator { running: true; implicitWidth: 32; implicitHeight: 32 }
                    Button {
                        text: "Show Popup"
                        onClicked: testPopup.open()
                    }
                    Button {
                        text: "Show Dialog"
                        onClicked: testDialog.open()
                    }
                    Button {
                        text: "Hover ToolTip"
                        ToolTip.text: "Styled ToolTip preview"
                        ToolTip.visible: hovered
                    }
                }

                Item { Layout.preferredHeight: 16 }
            }
        }

        Popup {
            id: testPopup
            anchors.centerIn: parent
            width: 240
            height: 110
            modal: true
            palette.window: pane.panePalette.window
            palette.windowText: pane.panePalette.windowText
            palette.base: pane.panePalette.base
            palette.alternateBase: pane.panePalette.alternateBase
            palette.text: pane.panePalette.text
            palette.button: pane.panePalette.button
            palette.buttonText: pane.panePalette.buttonText
            palette.light: pane.panePalette.light
            palette.dark: pane.panePalette.dark
            palette.mid: pane.panePalette.mid
            palette.accent: pane.panePalette.accent
            palette.highlight: pane.panePalette.highlight
            palette.highlightedText: pane.panePalette.highlightedText
            ColumnLayout {
                anchors.centerIn: parent
                spacing: 8
                Label { text: "Popup (" + pane.heading + ")" }
                Button { text: "Close"; onClicked: testPopup.close() }
            }
        }

        Dialog {
            id: testDialog
            anchors.centerIn: parent
            title: "Dialog (" + pane.heading + ")"
            standardButtons: Dialog.Ok | Dialog.Cancel
            palette.window: pane.panePalette.window
            palette.windowText: pane.panePalette.windowText
            palette.base: pane.panePalette.base
            palette.alternateBase: pane.panePalette.alternateBase
            palette.text: pane.panePalette.text
            palette.button: pane.panePalette.button
            palette.buttonText: pane.panePalette.buttonText
            palette.light: pane.panePalette.light
            palette.dark: pane.panePalette.dark
            palette.mid: pane.panePalette.mid
            palette.accent: pane.panePalette.accent
            palette.highlight: pane.panePalette.highlight
            palette.highlightedText: pane.panePalette.highlightedText
            Label { text: "Lith.Style Dialog preview" }
        }
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        // Global LithPalette switcher bar
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: toolbarRow.implicitHeight + 12
            color: LithPalette.regular.window

            RowLayout {
                id: toolbarRow
                anchors.fill: parent
                anchors.margins: 6
                spacing: 8

                Label {
                    text: "LithStyle Component Test  (live reload always on)"
                    font.bold: true
                }
                Item { Layout.fillWidth: true }
                Label { text: "Global LithPalette:" }
                Button {
                    text: "Light"
                    checkable: true
                    checked: Lith.settings.forceLightTheme && !Lith.settings.forceDarkTheme && !Lith.settings.useHighContrastTheme
                    onClicked: {
                        Lith.settings.forceLightTheme = true
                        Lith.settings.forceDarkTheme = false
                        Lith.settings.useHighContrastTheme = false
                    }
                }
                Button {
                    text: "Dark"
                    checkable: true
                    checked: Lith.settings.forceDarkTheme && !Lith.settings.useHighContrastTheme
                    onClicked: {
                        Lith.settings.forceLightTheme = false
                        Lith.settings.forceDarkTheme = true
                        Lith.settings.useHighContrastTheme = false
                    }
                }
                Button {
                    text: "Light HC"
                    checkable: true
                    checked: Lith.settings.forceLightTheme && !Lith.settings.forceDarkTheme && Lith.settings.useHighContrastTheme
                    onClicked: {
                        Lith.settings.forceLightTheme = true
                        Lith.settings.forceDarkTheme = false
                        Lith.settings.useHighContrastTheme = true
                    }
                }
                Button {
                    text: "Dark HC"
                    checkable: true
                    checked: Lith.settings.forceDarkTheme && Lith.settings.useHighContrastTheme
                    onClicked: {
                        Lith.settings.forceLightTheme = false
                        Lith.settings.forceDarkTheme = true
                        Lith.settings.useHighContrastTheme = true
                    }
                }
            }
        }

        ScrollView {
            id: panes
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            contentWidth: Math.max(availableWidth, 4 * 400 + 3)
            contentHeight: availableHeight
            ScrollBar.vertical.policy: ScrollBar.AlwaysOff
            ScrollBar.horizontal.policy: ScrollBar.AsNeeded

            RowLayout {
                width: panes.contentWidth
                height: panes.availableHeight
                spacing: 0

                ControlPane {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    heading: "Light"
                    bgColor: lightThemePalette.window
                    fgColor: lightThemePalette.windowText
                    panePalette: lightThemePalette
                }

                Rectangle {
                    Layout.fillHeight: true
                    Layout.preferredWidth: 1
                    color: LithPalette.regular.mid
                }

                ControlPane {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    heading: "High contrast Light"
                    bgColor: highContrastLightThemePalette.window
                    fgColor: highContrastLightThemePalette.windowText
                    panePalette: highContrastLightThemePalette
                }

                Rectangle {
                    Layout.fillHeight: true
                    Layout.preferredWidth: 1
                    color: LithPalette.regular.mid
                }

                ControlPane {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    heading: "Dark"
                    bgColor: darkThemePalette.window
                    fgColor: darkThemePalette.windowText
                    panePalette: darkThemePalette
                }

                Rectangle {
                    Layout.fillHeight: true
                    Layout.preferredWidth: 1
                    color: LithPalette.regular.mid
                }

                ControlPane {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    heading: "High contrast Dark"
                    bgColor: highContrastDarkThemePalette.window
                    fgColor: highContrastDarkThemePalette.windowText
                    panePalette: highContrastDarkThemePalette
                }
            }
        }
    }
}
