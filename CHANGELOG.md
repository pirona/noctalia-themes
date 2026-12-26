# Changelog

All notable changes to this project are documented here. Versions follow [Semantic Versioning](https://semver.org/):
MAJOR breaks a theme package or the app's files, MINOR adds themes or features, PATCH fixes.

## [0.3.0] - 2026-12-26

- New theme **Liminal**: Level 0 (yellow corridors) in light mode, the Poolrooms at night in dark mode; in auto mode
  the level changes at sunset. Found-photo wallpapers, Overpass font, every kind of desktop widget, some shipped off.
- Plugin `theme-widgets` 0.5.0: `levels` service (keeps a theme's wallpaper in the folder of the current mode, which
  Noctalia does not do on a mode change), `:plate` (text per mode) and `:exit` widgets, clock `glitch` option.
- Themes may split their wallpapers in `wallpapers/light/` and `wallpapers/dark/`, and ship widgets switched off
  (`enabled = false`, turned on from the app).
- When a plugin update brings a new service, the app sends a desktop notification asking to restart Noctalia
  (Noctalia starts it only at its next start).

## [0.2.1] - 2026-12-13

- Login screen: the greeter sync could be silently lost and leave the previous theme's login screen (seen with
  Nocturne showing Vaporwave). pkexec refuses to run once its parent process has exited, which happened when the
  app was closed right after applying, or with `installer.py apply`/`refresh`. The helper now runs under its own
  detached shell, and a failed sync is written to `app.log` instead of being discarded.

## [0.2.0] - 2026-12-13

- New theme **Nocturne**: six surrealist night paintings of the countryside (a river leaving a house by the door,
  a made bed in the forest, a parquet sea, a house rooted in its hill, a boat moored in waving wheat, snow inside a
  greenhouse), a serif clock in the sky and a museum label in the calm corner. Dark and light palettes.
- `tools/promote_wallpaper.py`: `publish_prompts = false` in theme.toml keeps the prompts out of SOURCES.md.

## [0.1.6] - 2026-12-13

- Dark, light and auto modes now reach the bar and panels: the shipped themes no longer pin `shell_mode`, so it
  follows the Theme Mode chosen in Noctalia's settings (which already won over the theme's `mode`, now only a
  default). Themes bumped: Vaporwave, Kunstruk Papier, Brume 1.0.1, Kunstruk 1.0.2.
- The app's Mode preference sets `mode` only; creating a theme from the desktop leaves `shell_mode` out.
- README and packaging guide: how the mode is chosen; the `shell_mode` pitfall corrected.

## [0.1.5] - 2026-11-18

- A theme that sets its own mode keeps it: the app's Mode preference no longer turns Kunstruk light system-wide
  (bar, GTK apps, login screen). The preference now only applies to themes that leave the mode open.
- `tools/release.sh`: waits for Gitea to register the tag before creating the release.
- README: link to the launch blog post.

## [0.1.4] - 2026-11-15

- Kunstruk: new preview with the bar at the bottom.
- `tools/preview.sh`: waits 3 s for the empty workspace; 1.5 s could capture the previous one.

## [0.1.3] - 2026-11-15

- Kunstruk: the bar moves to the bottom edge and the square dock to the top; on the right edge the bar collided
  with the desktop widgets.

## [0.1.2] - 2026-11-13

- `theme-widgets`: the clock and player now draw in the theme font right after login (Kunstruk); before, they kept
  the fallback font until the theme was re-applied.

## [0.1.1] - 2026-11-12

- README: screenshots, feature tour, Ko-fi link.
- `tools/release.sh`: one command tags and publishes the Gitea release; the GitHub workflow skips an existing release.

## [0.1.0] - 2026-11-12

First public release.

- Themes: Vaporwave, Brume, Kunstruk, Kunstruk Papier.
- GTK 4 / libadwaita app: apply and remove a theme with a timestamped backup and guaranteed rollback, undo toast,
  saved setups, preferences.
- Theme packages: import a `.zip` by drag and drop, export any theme, create a theme from your desktop.
- `theme-widgets` plugin: music player with cover art (Flatpak players included) and clock.
- Login screen wallpaper follows the theme (Noctalia Greeter).
- English interface with a French translation.
- `install.sh`: per-user install, no `sudo`, `--uninstall`.
