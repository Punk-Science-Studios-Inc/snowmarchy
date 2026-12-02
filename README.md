# Snowmarchy

Snowmarchy adds click-through snowfall to every connected monitor on Omarchy. Flakes collect in uneven piles up to five pixels deep. Every 30 seconds the bottom layer melts and the snow settles by one pixel. Piles clear when the snowfall ends.

## Install

Requires Omarchy 4.5 or newer with the Quattro shell. Weather mode uses `/usr/bin/curl` (8.4 or newer). Snow anyway and the manual preview work without curl.

For a Git-hosted copy, run `omarchy plugin add <repository-url> --enable`, replacing `<repository-url>` with the plugin repository URL. To try a local checkout, run these commands from its root.

```sh
plugin=io.github.punk-science-studios-inc.snowmarchy
destination="$HOME/.config/omarchy/plugins/$plugin"
mkdir -p "$destination"
cp manifest.json Service.qml Overlay.qml SettingsWindow.qml Snowfall.qml Snow.js "$destination/"
cp -R i18n "$destination/"
omarchy-shell shell rescanPlugins
omarchy plugin enable "$plugin"
```

After copying an update over a local installation, run `omarchy restart shell` to clear cached QML components.

## Use

Open settings or preview 30 seconds of snowfall from a terminal.

```sh
plugin=io.github.punk-science-studios-inc.snowmarchy
omarchy-shell shell summon "$plugin" '{"settings":true}'
omarchy-shell shell summon "$plugin" '{}'
```

For a menu shortcut, add this entry inside `~/.config/omarchy/extensions/omarchy-menu.jsonc`. It opens the settings window from **Setup → Plugins → Snowmarchy**.

```jsonc
"setup.plugin.snowmarchy": {
  "icon": "",
  "label": "Snowmarchy",
  "action": "omarchy-shell shell summon io.github.punk-science-studios-inc.snowmarchy '{\"settings\":true}'"
}
```

- **Weather mode** checks as soon as both coordinates are set and then hourly. Below 5 °C, each check rolls the configured snow chance. Leave either coordinate blank to pause weather checks.
- **Snow anyway** rolls the same chance after a fresh, uniformly random interval of 30–90 minutes, with zero weather or location requests.
- **Snow chance** defaults to 50%. Set it to 0% to pause automatic snowfall. Successful rolls pick a duration of 2–10 minutes and one of three densities.

To end a snowfall early, run `omarchy-shell shell hide io.github.punk-science-studios-inc.snowmarchy`.

## Data and network

Snowmarchy stores the settings and any entered coordinates in `$XDG_CONFIG_HOME/snowmarchy.json`, defaulting to `~/.config/snowmarchy.json`. Weather mode rounds the coordinates to two decimal places and sends them to `https://api.open-meteo.com/v1/forecast` for the current temperature. The plugin invokes curl directly with HTTPS, a 10-second timeout and an 8 KiB response limit. It does not follow redirects.

## Remove

Run `omarchy plugin remove io.github.punk-science-studios-inc.snowmarchy`. Delete the settings file described above if you also want to erase saved preferences and coordinates.

## License

MIT. See [LICENSE](LICENSE).
