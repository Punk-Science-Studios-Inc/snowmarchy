import QtQuick
import Quickshell
import Quickshell.Io
import "Snow.js" as Snow

Item {
  id: root

  property var shell: null
  property var manifest: null

  property var settings: null
  property var pendingSettings: null
  property string requestedUrl: ""
  readonly property bool ready: shell !== null && manifest !== null
  readonly property bool localMode: ready && !!settings && settings.snowAnyway && settings.probability > 0
  readonly property string weatherUrl: ready ? Snow.weatherUrl(settings) : ""
  readonly property string configHome: Quickshell.env("XDG_CONFIG_HOME")
    || Quickshell.env("HOME") + "/.config"
  property string settingsPath: configHome + "/snowmarchy.json"

  signal settingsSaved
  signal settingsSaveFailed

  function saveSettings(candidate) {
    if (pendingSettings)
      return

    const next = Snow.settings(JSON.stringify(candidate))
    if (!next) {
      settingsSaveFailed()
      return
    }

    const serialized = JSON.stringify(next, null, 2) + "\n"
    if (preferences.text() === serialized) {
      settingsSaved()
      return
    }

    pendingSettings = next
    preferences.setText(serialized)
  }

  function checkWeather() {
    if (!weatherUrl || weather.running)
      return

    requestedUrl = weatherUrl
    weather.running = true
  }

  function rollForSnow() {
    if (!ready || !settings || shell.isPluginOpen(manifest.id))
      return

    const event = Snow.snowfall(settings.probability, Math.random)
    if (event)
      shell.summon(manifest.id, JSON.stringify(event))
  }

  function scheduleLocalSnow() {
    if (localMode) {
      localSchedule.interval = Snow.localDelay(Math.random)
      localSchedule.restart()
    } else {
      localSchedule.stop()
    }
  }

  onWeatherUrlChanged: {
    if (weatherUrl) {
      weatherSchedule.restart()
    } else {
      weatherSchedule.stop()
      weather.running = false
    }
  }

  onLocalModeChanged: scheduleLocalSnow()

  FileView {
    id: preferences

    path: root.settingsPath
    watchChanges: true
    printErrors: false
    atomicWrites: true
    onLoaded: root.settings = Snow.settings(text())
    onLoadFailed: root.settings = null
    onFileChanged: {
      if (!root.pendingSettings)
        reload()
    }
    onSaved: {
      root.settings = root.pendingSettings
      root.pendingSettings = null
      root.settingsSaved()
    }
    onSaveFailed: {
      root.pendingSettings = null
      root.settingsSaveFailed()
    }
  }

  Timer {
    id: weatherSchedule
    interval: 60 * 60 * 1000
    repeat: true
    triggeredOnStart: true
    onTriggered: root.checkWeather()
  }

  Timer {
    id: localSchedule
    onTriggered: {
      if (root.localMode)
        root.rollForSnow()
      root.scheduleLocalSnow()
    }
  }

  Process {
    id: weather
    command: [
      "/usr/bin/curl", "--disable", "--silent", "--fail", "--proto", "=https",
      "--connect-timeout", "5", "--max-time", "10", "--max-filesize", "8192",
      "--write-out", "\n%{http_code}", "--url", root.requestedUrl
    ]
    stdout: StdioCollector { id: response }

    onExited: function(exitCode, exitStatus) {
      if (root.requestedUrl !== root.weatherUrl) {
        Qt.callLater(root.checkWeather)
        return
      }

      if (exitCode === 0 && exitStatus === 0 && root.weatherUrl
          && Snow.isCold(Snow.temperature(response.text)))
        root.rollForSnow()
    }
  }
}
