import QtQuick

QtObject {
    // Bar placement: "top", "bottom", "left" or "right".
    property string edge: "top"
    property int thickness: 56
    property bool reserveSpace: true
    property bool hideOnFullscreen: true

    // Module order/configuration lives here so shell.qml stays a small entry point.
    property var leftModules: ["workspaces", "activeWindow"]
    property var centerModules: ["clock", "media"]
    property var rightModules: ["keyboard", "utilities"]
}
