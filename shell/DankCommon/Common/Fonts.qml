pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

Singleton {
    // Per i plugin DMS: gli stessi font della shell (i font inclusi in DMS non sono nel repo,
    // Material Symbols è installato a livello di sistema).
    readonly property string sans: "Adwaita Sans"
    readonly property string mono: "JetBrainsMono Nerd Font"
    readonly property string icons: "Material Symbols Rounded"
    readonly property string nerd: "JetBrainsMono Nerd Font"
    readonly property string display: dmSerifDisplayFont.name || "DM Serif Display"
    readonly property string notable: notableFont.name || "Notable"
    readonly property var bundledFamilies: [display, notable]

    FontLoader {
        id: dmSerifDisplayFont
        source: Qt.resolvedUrl("../assets/fonts/dm-serif-display/DMSerifDisplay-Regular.ttf")
    }

    FontLoader {
        id: notableFont
        source: Qt.resolvedUrl("../assets/fonts/notable/Notable-Regular.ttf")
    }
}
