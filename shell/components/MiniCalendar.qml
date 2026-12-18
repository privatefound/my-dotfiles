import QtQuick
import QtQuick.Layouts
import qs.config
import qs.services

// Calendario mensile compatto per scegliere un giorno. `selected` e `picked` usano "yyyy-MM-dd".
ColumnLayout {
    id: root

    property string selected: ""
    signal picked(string iso)

    property int monthOffset: 0
    readonly property date base: {
        const p = selected.split("-");
        return selected ? new Date(+p[0], +p[1] - 1, 1) : new Date(Time.now.getFullYear(), Time.now.getMonth(), 1);
    }
    readonly property date shown: new Date(base.getFullYear(), base.getMonth() + monthOffset, 1)
    readonly property string todayIso: Qt.formatDate(Time.now, "yyyy-MM-dd")

    // 6 settimane × 7 giorni, a partire da lunedì
    readonly property var cells: {
        const startDow = (shown.getDay() + 6) % 7;
        const out = [];
        for (let i = 0; i < 42; i++) {
            const d = new Date(shown.getFullYear(), shown.getMonth(), 1 - startDow + i);
            out.push({ day: d.getDate(), iso: Qt.formatDate(d, "yyyy-MM-dd"), inMonth: d.getMonth() === shown.getMonth() });
        }
        return out;
    }

    spacing: 4

    RowLayout {
        Layout.fillWidth: true
        IconButton {
            size: 24
            icon: Icons.chevronLeft
            onClicked: root.monthOffset--
        }
        StyledText {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            text: I18n.locale.toString(root.shown, "MMMM yyyy")
            font.capitalization: Font.Capitalize
            font.weight: Font.DemiBold
            font.pixelSize: Theme.font.small
        }
        IconButton {
            size: 24
            icon: Icons.chevronRight
            onClicked: root.monthOffset++
        }
    }

    GridLayout {
        columns: 7
        rowSpacing: 1
        columnSpacing: 1

        Repeater {
            model: [1, 2, 3, 4, 5, 6, 0].map(d => I18n.locale.dayName(d, Locale.ShortFormat).slice(0, 2).toLowerCase())
            delegate: StyledText {
                required property string modelData
                Layout.preferredWidth: 26
                horizontalAlignment: Text.AlignHCenter
                text: modelData
                font.pixelSize: Theme.font.tiny
                color: Theme.textFaint
            }
        }

        Repeater {
            model: root.cells
            delegate: StyledRect {
                id: cell
                required property var modelData
                readonly property bool isSel: modelData.iso === root.selected
                readonly property bool isToday: modelData.iso === root.todayIso
                implicitWidth: 26
                implicitHeight: 24
                radius: 12
                color: isSel ? Theme.primaryFillStrong : "transparent"
                border.width: isToday ? 1 : 0
                border.color: Theme.primary

                StyledText {
                    anchors.centerIn: parent
                    text: cell.modelData.day
                    font.family: Theme.font.mono
                    font.pixelSize: Theme.font.tiny
                    font.weight: cell.isSel ? Font.Bold : Font.Normal
                    color: cell.isSel || cell.isToday ? Theme.primary : Theme.text
                    opacity: cell.modelData.inMonth ? 1 : 0.35
                }
                StateLayer {
                    radius: 12
                    onClicked: root.picked(cell.modelData.iso)
                }
            }
        }
    }
}
