pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.Pam

Singleton {
    id: root

    property bool locked: false
    property string password: ""
    property bool unlocking: false
    property bool failed: false

    readonly property string userName: Quickshell.env("USER") ?? "user"

    function lock() {
        if (root.locked)
            return
        root.password = ""
        root.failed = false
        root.unlocking = false
        root.locked = true
    }

    function unlockNow() {
        root.password = ""
        root.failed = false
        root.unlocking = false
        root.locked = false
    }

    function tryUnlock() {
        if (root.unlocking || root.password.length === 0)
            return
        root.failed = false
        root.unlocking = true
        pam.start()
    }

    PamContext {
        id: pam

        onPamMessage: {
            if (this.responseRequired)
                this.respond(root.password)
        }

        onCompleted: result => {
            root.unlocking = false
            if (result === PamResult.Success)
                root.unlockNow()
            else {
                root.password = ""
                root.failed = true
            }
        }
    }
}
