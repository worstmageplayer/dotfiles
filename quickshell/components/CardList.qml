import QtQuick
import qs

Column {
    property real indent: Theme.cardListIndent
    x: indent
    width: parent ? parent.width - indent : 0
    topPadding: 2
    bottomPadding: 4
    spacing: 2
}
