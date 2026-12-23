pragma ComponentBehavior: Bound

import QtQuick
import qs.config
import qs.services

// Pestaña de tareas ToDo funcional y persistente (TodoService).
Item {
    id: root

    readonly property var items: TodoService.items
    readonly property int pendingCount: root.items.filter(i => !i.done).length

    implicitHeight: content.implicitHeight

    function submit() {
        const value = newTask.text.trim()
        if (value.length === 0)
            return
        TodoService.add(value)
        newTask.text = ""
    }

    Column {
        id: content
        width: parent.width
        spacing: 9

        Row {
            width: parent.width
            spacing: 6
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "checklist"
                font.family: Config.options.appearance.iconFontFamily
                font.pixelSize: 17
                color: Theme.mint
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - 120
                text: "Tareas · " + root.pendingCount + " pendientes"
                color: Theme.glassText
                font.family: Config.options.appearance.fontFamily
                font.pixelSize: 13
                font.weight: Font.DemiBold
                elide: Text.ElideRight
            }
            Rectangle {
                visible: root.items.some(i => i.done)
                width: clearText.implicitWidth + 14
                height: 24
                radius: 9
                color: clearArea.containsMouse ? Theme.glassCardHover : Theme.glassCard
                Text {
                    id: clearText
                    anchors.centerIn: parent
                    text: "Limpiar hechas"
                    color: Theme.glassTextSecondary
                    font.family: Config.options.appearance.fontFamily
                    font.pixelSize: 9
                }
                MouseArea {
                    id: clearArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        TodoService.clearDone()
                        ToastService.show("Tareas completadas eliminadas", "checklist")
                    }
                }
            }
        }

        Rectangle {
            width: parent.width
            height: 38
            radius: 12
            color: Theme.glassCard
            border.width: 1
            border.color: addInput.activeFocus ? Theme.mint : Theme.glassBorder

            TextInput {
                id: addInput
                anchors.left: parent.left
                anchors.leftMargin: 12
                anchors.right: addButton.left
                anchors.rightMargin: 6
                anchors.verticalCenter: parent.verticalCenter
                color: Theme.glassText
                font.family: Config.options.appearance.fontFamily
                font.pixelSize: 11
                selectionColor: Theme.mint
                selectedTextColor: Theme.mintText
                onAccepted: root.submit()

                Text {
                    anchors.fill: parent
                    verticalAlignment: Text.AlignVCenter
                    visible: addInput.text.length === 0
                    text: "Nueva tarea…"
                    color: Theme.glassTextMuted
                    font.family: Config.options.appearance.fontFamily
                    font.pixelSize: 11
                }
            }

            Rectangle {
                id: addButton
                anchors.right: parent.right
                anchors.rightMargin: 5
                anchors.verticalCenter: parent.verticalCenter
                width: 32
                height: 28
                radius: 10
                color: addBtnArea.containsMouse ? Qt.lighter(Theme.mint, 1.08) : Theme.mint
                Text {
                    anchors.centerIn: parent
                    text: "add"
                    font.family: Config.options.appearance.iconFontFamily
                    font.pixelSize: 18
                    color: Theme.mintText
                }
                MouseArea {
                    id: addBtnArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.submit()
                }
            }
        }

        Text {
            visible: root.items.length === 0
            width: parent.width
            topPadding: 16
            bottomPadding: 16
            horizontalAlignment: Text.AlignHCenter
            text: "No hay tareas todavía. Añade una arriba."
            color: Theme.glassTextMuted
            font.family: Config.options.appearance.fontFamily
            font.pixelSize: 11
        }

        ListView {
            id: taskList
            visible: root.items.length > 0
            width: parent.width
            height: Math.min(220, Math.max(40, root.items.length * 38))
            clip: true
            spacing: 5
            boundsBehavior: Flickable.StopAtBounds
            model: root.items

            delegate: Rectangle {
                id: taskRow
                required property var modelData

                width: taskList.width
                height: 34
                radius: 10
                color: rowArea.containsMouse ? Theme.glassCardHover : Theme.glassCard

                Behavior on color { ColorAnimation { duration: 110 } }

                Rectangle {
                    id: checkBox
                    anchors.left: parent.left
                    anchors.leftMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    width: 20
                    height: 20
                    radius: 7
                    color: taskRow.modelData.done ? Theme.mint : "transparent"
                    border.width: 1
                    border.color: taskRow.modelData.done ? "transparent" : Theme.glassBorderStrong
                    Text {
                        anchors.centerIn: parent
                        visible: taskRow.modelData.done
                        text: "check"
                        font.family: Config.options.appearance.iconFontFamily
                        font.pixelSize: 14
                        color: Theme.mintText
                    }
                }

                Text {
                    anchors.left: checkBox.right
                    anchors.leftMargin: 8
                    anchors.right: deleteBtn.left
                    anchors.rightMargin: 4
                    anchors.verticalCenter: parent.verticalCenter
                    text: taskRow.modelData.text
                    color: taskRow.modelData.done ? Theme.glassTextMuted : Theme.glassText
                    font.family: Config.options.appearance.fontFamily
                    font.pixelSize: 11
                    font.strikeout: taskRow.modelData.done
                    elide: Text.ElideRight
                }

                Rectangle {
                    id: deleteBtn
                    anchors.right: parent.right
                    anchors.rightMargin: 5
                    anchors.verticalCenter: parent.verticalCenter
                    width: 24
                    height: 24
                    radius: 8
                    color: delArea.containsMouse ? Qt.rgba(Theme.danger.r, Theme.danger.g, Theme.danger.b, 0.18) : "transparent"
                    Text {
                        anchors.centerIn: parent
                        text: "close"
                        font.family: Config.options.appearance.iconFontFamily
                        font.pixelSize: 14
                        color: delArea.containsMouse ? Theme.dangerGlass : Theme.glassTextMuted
                    }
                    MouseArea {
                        id: delArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: TodoService.remove(taskRow.modelData.id)
                    }
                }

                MouseArea {
                    id: rowArea
                    anchors.fill: parent
                    anchors.rightMargin: 30
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: TodoService.toggle(taskRow.modelData.id)
                }
            }
        }
    }
}
