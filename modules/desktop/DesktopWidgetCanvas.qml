pragma ComponentBehavior: Bound

import QtQuick
import qs.services

Item {
    id: root

    Repeater {
        model: DesktopWidgets.widgets
        delegate: DesktopWidgetFrame {
            required property var modelData
            widgetData: modelData
        }
    }
}
