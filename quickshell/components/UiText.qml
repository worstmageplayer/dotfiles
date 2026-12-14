import QtQuick
import qs

Text {
    property bool tnum: false

    color: Theme.colFg
    font {
        family: Theme.fontFamily
        pixelSize: Theme.textSize
        features: tnum ? ({ "tnum": 1 }) : ({})
    }
}
