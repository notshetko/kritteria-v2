pragma Singleton

import QtQuick
import Quickshell

Singleton {
    id: root

    property bool open: false
    property string requestedPage: ""

    function openPage(page) {
        root.requestedPage = page || ""
        root.open = true
    }

    function show() {
        root.open = true
    }

    function close() {
        root.open = false
    }

    function toggle() {
        root.open = !root.open
    }
}
