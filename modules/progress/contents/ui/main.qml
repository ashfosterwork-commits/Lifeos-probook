import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasma5support as P5
import "Clock.js" as Clock

PlasmoidItem {
    id: root
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation
    readonly property string location: Plasmoid.configuration.weatherEnabled
        ? Plasmoid.configuration.coordinates.trim() : ""
    property string forecast: ""
    property string charge: ""
    property var pending: null
    toolTipMainText: "STILL. Progress"
    toolTipSubText: location ? "Weather by Open-Meteo · " + location : "Local time"
    P5.DataSource {
        engine: "executable"
        interval: 30000
        connectedSources: ["for b in /sys/class/power_supply/BAT*; do [ -r $b/capacity ] || continue; read n < $b/capacity; read s < $b/status; [ \"$s\" = Charging ] && printf '+'; echo $n%; break; done"]
        onNewData: (source, data) => { root.charge = (data.stdout || "").trim() }
    }
    function refresh() {
        if (pending) pending.abort()
        pending = null
        forecast = ""
        if (!location) return
        const parts = location.split(",")
        const lat = Number(parts[0]), lon = Number(parts[1])
        if (parts.length !== 2 || parts.some(s => !s.trim()) || !isFinite(lat)
            || !isFinite(lon) || Math.abs(lat) > 90 || Math.abs(lon) > 180) {
            forecast = "Check location"
            return
        }
        const req = new XMLHttpRequest()
        pending = req
        req.onreadystatechange = function() {
            if (req.readyState !== XMLHttpRequest.DONE || root.pending !== req) return
            root.pending = null
            root.forecast = "Weather offline"
            if (req.status !== 200) return
            try {
                const obs = JSON.parse(req.responseText).current
                if (typeof obs.temperature_2m === "number" && typeof obs.weather_code === "number")
                    root.forecast = Math.round(obs.temperature_2m) + "°C " + Clock.sky(obs.weather_code)
            } catch (err) { /* Keep offline label for invalid replies. */ }
        }
        req.open("GET", "https://api.open-meteo.com/v1/forecast?latitude=" + lat
                 + "&longitude=" + lon + "&current=temperature_2m,weather_code")
        req.send()
    }
    Timer {
        id: schedule
        interval: 1800000
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }
    Component.onCompleted: schedule.start()
    onLocationChanged: if (schedule.running) schedule.restart()
    fullRepresentation: Face {
        id: view
        Layout.minimumWidth: 230
        Layout.minimumHeight: 205
        Layout.preferredWidth: 380
        Layout.preferredHeight: 340
        battery: root.charge
        weather: root.forecast
        Timer {
            interval: 10000
            repeat: true
            running: true
            triggeredOnStart: true
            onTriggered: view.now = new Date()
        }
    }
}
