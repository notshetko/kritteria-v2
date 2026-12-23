pragma ComponentBehavior: Bound

import QtQuick
import qs.config
import qs.services

// Pestaña Calendario funcional de la Dynamic Island.
Item {
    id: root

    property int viewYear: new Date().getFullYear()
    property int viewMonth: new Date().getMonth()
    property date selectedDate: new Date()

    readonly property var today: new Date()
    readonly property var monthNames: ["Enero", "Febrero", "Marzo", "Abril", "Mayo", "Junio",
        "Julio", "Agosto", "Septiembre", "Octubre", "Noviembre", "Diciembre"]
    readonly property var dayNames: ["L", "M", "X", "J", "V", "S", "D"]
    readonly property var cells: root.buildCells(root.viewYear, root.viewMonth)

    implicitHeight: content.implicitHeight

    function buildCells(year, month) {
        const out = []
        const first = new Date(year, month, 1)
        const offset = (first.getDay() + 6) % 7 // lunes = 0
        const days = new Date(year, month + 1, 0).getDate()
        const prevDays = new Date(year, month, 0).getDate()
        for (let i = 0; i < 42; i++) {
            const dayIndex = i - offset
            let day, m = month, y = year, current = true
            if (dayIndex < 0) {
                day = prevDays + dayIndex + 1
                m = month - 1
                if (m < 0) { m = 11; y -= 1 }
                current = false
            } else if (dayIndex >= days) {
                day = dayIndex - days + 1
                m = month + 1
                if (m > 11) { m = 0; y += 1 }
                current = false
            } else {
                day = dayIndex + 1
            }
            out.push({ day: day, month: m, year: y, current: current })
        }
        return out
    }

    function sameDay(a, b) {
        return a.getFullYear() === b.getFullYear()
            && a.getMonth() === b.getMonth()
            && a.getDate() === b.getDate()
    }

    function changeMonth(delta) {
        let m = root.viewMonth + delta
        let y = root.viewYear
        if (m < 0) { m = 11; y -= 1 }
        if (m > 11) { m = 0; y += 1 }
        root.viewMonth = m
        root.viewYear = y
    }

    function goToday() {
        const now = new Date()
        root.viewYear = now.getFullYear()
        root.viewMonth = now.getMonth()
        root.selectedDate = now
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
                text: "calendar_month"
                font.family: Config.options.appearance.iconFontFamily
                font.pixelSize: 17
                color: Theme.mint
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - 150
                text: root.monthNames[root.viewMonth] + " " + root.viewYear
                color: Theme.glassText
                font.family: Config.options.appearance.fontFamily
                font.pixelSize: 14
                font.weight: Font.DemiBold
                elide: Text.ElideRight
            }
            Rectangle {
                width: 26
                height: 26
                radius: 9
                color: prevArea.containsMouse ? Theme.glassCardHover : Theme.glassCard
                Text {
                    anchors.centerIn: parent
                    text: "chevron_left"
                    font.family: Config.options.appearance.iconFontFamily
                    font.pixelSize: 17
                    color: Theme.glassText
                }
                MouseArea {
                    id: prevArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.changeMonth(-1)
                }
            }
            Rectangle {
                width: 26
                height: 26
                radius: 9
                color: nextArea.containsMouse ? Theme.glassCardHover : Theme.glassCard
                Text {
                    anchors.centerIn: parent
                    text: "chevron_right"
                    font.family: Config.options.appearance.iconFontFamily
                    font.pixelSize: 17
                    color: Theme.glassText
                }
                MouseArea {
                    id: nextArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.changeMonth(1)
                }
            }
            Rectangle {
                width: todayText.implicitWidth + 14
                height: 26
                radius: 9
                color: todayArea.containsMouse ? Theme.mint : Theme.glassCard
                Text {
                    id: todayText
                    anchors.centerIn: parent
                    text: "Hoy"
                    color: todayArea.containsMouse ? Theme.mintText : Theme.glassTextSecondary
                    font.family: Config.options.appearance.fontFamily
                    font.pixelSize: 9
                    font.weight: Font.DemiBold
                }
                MouseArea {
                    id: todayArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.goToday()
                }
            }
        }

        Row {
            width: parent.width
            spacing: 3
            Repeater {
                model: root.dayNames
                delegate: Text {
                    required property string modelData
                    width: (content.width - 18) / 7
                    horizontalAlignment: Text.AlignHCenter
                    text: modelData
                    color: Theme.glassTextMuted
                    font.family: Config.options.appearance.fontFamily
                    font.pixelSize: 9
                    font.weight: Font.DemiBold
                }
            }
        }

        Grid {
            id: daysGrid
            width: parent.width
            columns: 7
            spacing: 3

            Repeater {
                model: 42
                delegate: Rectangle {
                    id: dayCell
                    required property int index
                    readonly property var cell: root.cells[index] ?? null
                    readonly property bool isToday: {
                        if (!dayCell.cell)
                            return false
                        return root.sameDay(new Date(dayCell.cell.year, dayCell.cell.month, dayCell.cell.day), root.today)
                    }
                    readonly property bool isSelected: {
                        if (!dayCell.cell)
                            return false
                        return root.sameDay(new Date(dayCell.cell.year, dayCell.cell.month, dayCell.cell.day), root.selectedDate)
                    }

                    width: (daysGrid.width - daysGrid.spacing * 6) / 7
                    height: 28
                    radius: 9
                    color: dayCell.isToday ? Theme.mint
                        : dayCell.isSelected ? Theme.mintSoft
                        : dayArea.containsMouse ? Theme.glassCardHover : "transparent"
                    border.width: dayCell.isSelected && !dayCell.isToday ? 1 : 0
                    border.color: Theme.mint

                    Behavior on color { ColorAnimation { duration: 100 } }

                    Text {
                        anchors.centerIn: parent
                        text: dayCell.cell ? dayCell.cell.day : ""
                        color: dayCell.isToday ? Theme.mintText
                            : (dayCell.cell && dayCell.cell.current ? Theme.glassText : Theme.glassTextMuted)
                        opacity: dayCell.cell && dayCell.cell.current ? 1 : 0.45
                        font.family: Config.options.appearance.fontFamily
                        font.pixelSize: 10
                        font.weight: dayCell.isToday || dayCell.isSelected ? Font.Bold : Font.Normal
                    }

                    MouseArea {
                        id: dayArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (!dayCell.cell)
                                return
                            root.selectedDate = new Date(dayCell.cell.year, dayCell.cell.month, dayCell.cell.day)
                            if (!dayCell.cell.current) {
                                root.viewYear = dayCell.cell.year
                                root.viewMonth = dayCell.cell.month
                            }
                        }
                    }
                }
            }
        }

        Rectangle {
            width: parent.width
            height: 1
            color: Theme.glassBorder
        }

        Text {
            width: parent.width
            text: "Seleccionado: " + Qt.formatDate(root.selectedDate, "dddd, d 'de' MMMM 'de' yyyy")
            color: Theme.glassTextSecondary
            font.family: Config.options.appearance.fontFamily
            font.pixelSize: 10
            elide: Text.ElideRight
        }
    }
}
