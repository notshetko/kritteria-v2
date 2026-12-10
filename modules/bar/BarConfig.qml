import QtQuick

QtObject {
    // Bar placement: "top", "bottom", "left" or "right".
    property string edge: "top"
    property int thickness: 48
    property bool reserveSpace: true
    property bool hideOnFullscreen: true

    // Modules are grouped and ordered here for future layout customization.
    property var leftModules: ["workspaces", "activeWindow"]
    property var centerModules: ["dynamicIsland"]
    property var rightModules: ["keyboard", "utilities", "audio", "network", "bluetooth", "power"]
}
