import QtQuick
import QtQuick.Controls as Controls
import org.kde.kirigami as Kirigami

Kirigami.FormLayout {
    property alias cfg_weatherEnabled: enabledBox.checked
    property alias cfg_coordinates: coords.text
    Controls.CheckBox {
        id: enabledBox
        text: "Request weather from Open-Meteo every 30 minutes"
    }
    Controls.TextField {
        id: coords
        Kirigami.FormData.label: "Latitude, longitude"
        placeholderText: "10.04,105.79"
    }
    Controls.Label { text: "Use city coordinates. The default is Cần Thơ." }
    Controls.Label {
        text: "Coordinates are sent to <a href='https://open-meteo.com/'>Open-Meteo</a> when enabled."
        onLinkActivated: link => Qt.openUrlExternally(link)
    }
}
