// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick

// The four calculators, in a black pill as a small Waldrich Island.
Rectangle {
    id: pill
    required property Calc calc
    readonly property var modes: [
        { id: "basic", glyph: "dialpad", name: qsTr("Basic") },
        { id: "scientific", glyph: "function", name: qsTr("Scientific") },
        { id: "programmer", glyph: "code", name: qsTr("Programmer") },
        { id: "converter", glyph: "straighten", name: qsTr("Converter") }]
    readonly property int current: modes.findIndex(m => m.id === calc.mode)
    readonly property int step: Theme.px(33)
    width: 4 * step + 4
    height: Theme.px(30)
    radius: height / 2
    color: Theme.dark ? "#0b0b0d" : Qt.rgba(0, 0, 0, 0.075)

    Rectangle {
        x: 2 + pill.current * pill.step
        y: 2
        width: pill.step
        height: parent.height - 4
        radius: height / 2
        color: Theme.dark ? "#34343a" : "#ffffff"
        Behavior on x { NumberAnimation { duration: 180 * Theme.pace; easing.type: Easing.OutCubic } }
    }
    Repeater {
        model: pill.modes
        Item {
            id: mode
            required property int index
            required property var modelData
            x: 2 + index * pill.step
            width: pill.step
            height: pill.height
            Accessible.role: Accessible.RadioButton
            Accessible.name: modelData.name
            Accessible.checked: index === pill.current
            Accessible.onPressAction: pill.calc.mode = modelData.id
            Glyph {
                anchors.centerIn: parent
                name: mode.modelData.glyph
                size: Theme.px(16)
                color: mode.index === pill.current ? Theme.accent : area.containsMouse ? Theme.text : Theme.dim
            }
            MouseArea {
                id: area
                anchors.fill: parent
                hoverEnabled: true
                onClicked: pill.calc.mode = mode.modelData.id
            }
        }
    }
}
