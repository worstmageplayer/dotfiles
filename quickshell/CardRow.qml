import QtQuick

Item {
    required property var card
    property int vi: 0

    width: card.cardW - 32
    opacity: card.lineOpacity(vi)
    transform: Translate {
        y: card.lineShift(vi)
    }
}
