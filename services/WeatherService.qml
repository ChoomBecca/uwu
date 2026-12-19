pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.style

Singleton {
    id: root

    property bool ready: false
    property int temp: 0
    property int high: 0
    property int low: 0
    property int code: 0
    property bool day: true

    readonly property var kind: {
        const c = root.code;
        if (c <= 1)
            return { text: c === 0 ? "Clear" : "Mostly clear", icon: root.day ? "weather-sun" : "weather-moon" };
        if (c === 2)
            return { text: "Partly cloudy", icon: root.day ? "weather-cloud-sun" : "weather-cloud-moon" };
        if (c === 3)
            return { text: "Cloudy", icon: "weather-cloud" };
        if (c <= 48)
            return { text: "Fog", icon: "weather-fog" };
        if (c <= 57)
            return { text: "Drizzle", icon: "weather-drizzle" };
        if (c === 66 || c === 67)
            return { text: "Freezing rain", icon: "weather-rain" };
        if (c <= 65)
            return { text: "Rain", icon: "weather-rain" };
        if (c <= 77)
            return { text: "Snow", icon: "weather-snow" };
        if (c <= 82)
            return { text: "Showers", icon: "weather-rain" };
        if (c <= 86)
            return { text: "Snow showers", icon: "weather-snow" };
        return { text: "Thunderstorm", icon: "weather-storm" };
    }

    Process {
        id: fetch
        command: [Quickshell.shellDir + "/scripts/weather.sh"]
        onExited: code => {
            if (code !== 0)
                retry.restart();
        }
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const d = JSON.parse(text);
                    root.temp = Math.round(d.current.temperature_2m);
                    root.code = d.current.weather_code;
                    root.day = d.current.is_day === 1;
                    root.high = Math.round(d.daily.temperature_2m_max[0]);
                    root.low = Math.round(d.daily.temperature_2m_min[0]);
                    root.ready = true;
                } catch (e) {}
            }
        }
    }

    Timer {
        id: retry
        interval: Theme.notch.weatherRetryMs
        onTriggered: fetch.running = true
    }

    Timer {
        interval: Theme.notch.weatherMs
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: fetch.running = true
    }
}
