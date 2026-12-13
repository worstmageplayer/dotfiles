import QtQuick
import "./"

Text {
    property bool tnum: false

    color: Theme.colFg
    font {
        family: Theme.fontFamily
        pixelSize: 12
        features: tnum ? ({ "tnum": 1 }) : ({})
    }
}
