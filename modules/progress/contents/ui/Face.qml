import QtQuick
import "Clock.js" as Clock

Rectangle {
    id: face
    color: "black"
    implicitWidth: 380
    implicitHeight: 340
    property date now: new Date()
    property string battery: ""
    property string weather: ""
    readonly property var clock: Clock.read(now)
    readonly property real unit: Math.min(width / 380, height / 340)

    component Line: Text {
        width: parent.width
        height: 39 * face.unit
        color: "white"
        font.pixelSize: Math.round(27 * face.unit)
        minimumPixelSize: 10
        fontSizeMode: Text.HorizontalFit
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
    component Meter: Column {
        required property string title
        required property real fraction
        width: parent.width
        spacing: 3 * face.unit
        Line { text: parent.title + " in progress " + Math.floor(parent.fraction * 100) + "%" }
        Canvas {
            width: parent.width
            height: 34 * face.unit
            property real fillRatio: parent.fraction
            onFillRatioChanged: requestPaint()
            onWidthChanged: requestPaint()
            onHeightChanged: requestPaint()
            onPaint: {
                const c = getContext("2d")
                c.clearRect(0, 0, width, height)
                const pitch = height / 10
                for (let x = pitch / 2; x < width; x += pitch) {
                    c.fillStyle = x <= width * fillRatio ? "#ffffff" : "#474747"
                    for (let y = pitch / 2; y < height; y += pitch)
                        c.fillRect(x - pitch * 0.38, y - pitch * 0.38, pitch * 0.76, pitch * 0.76)
                }
            }
        }
    }
    Column {
        anchors.centerIn: parent
        width: parent.width - 32 * face.unit
        spacing: 24 * face.unit
        Line { text: face.clock.label }
        Meter { title: "Year"; fraction: face.clock.year }
        Meter { title: "Day"; fraction: face.clock.day }
        Line { text: [face.battery, face.weather].filter(s => s.length > 0).join("   ") }
    }
}
