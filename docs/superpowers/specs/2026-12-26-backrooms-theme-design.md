# Backrooms / liminal theme — design

Date: 2026-12-26. Status: spikes done, waiting for Antoine's approval.

## Intent

A sixth Noctalia theme on the backrooms / liminal-space aesthetic. Antoine wants **all three registers** (soft
unease, calm nostalgia, administrative absurdity), **light / dark / auto**, and **every desktop widget that makes
sense**. Default criterion: an unbridled, memorable concept (CLAUDE.md §12b), not a tidy decorative theme.

**Core metaphor (chosen: approach A).** The desktop is a level you have noclipped into; the display mode decides
which level:

| Mode | Level | Register | Light |
|------|-------|----------|-------|
| Light | **Level 0**: endless yellow corridors, damp carpet, buzzing fluorescent tubes | unease | flat, sickly, shadowless |
| Dark | **Level 37, the Poolrooms at night**: turquoise tiles, still water | nostalgia | underwater glow |
| Auto | sunset turns the tubes off and you "fall" into the pool; sunrise takes you back | the switch itself is part of the theme | — |

The absurdist register lives in the widgets: facility signage that never helps.

## Goals

- One theme folder, `themes/<name>/`, built the same way as the existing ones (`theme.toml`, `noctalia.toml`,
  `palette.json` with `light` + `dark`, `preview.webp`, `wallpapers/`, `stickers/`).
- Real light and dark palettes, each with contrast ≥ 4.5:1 for text (≥ 3 for widget roles on fixed-colour frames).
- Wallpapers per mode: Level 0 in the light set, Poolrooms in the dark set, plus a few "empty mall / office"
  scenes split across both, so the third register also shows on screen.
- Every desktop widget type mapped to an in-world object (table below), each one under its own app switch
  (`[widget_groups]`).
- English + French (`[locale.fr]`, `po/fr.po` if new app strings).

## Non-goals

- No change to the app's import whitelist or security rules.
- No multi-monitor layout (same limit as the other themes).
- No public prompts if they describe a protected work (none expected: see Rights).

## Anti-goals (a failure even if it works)

- Looking like a copy of the 2019 "Backrooms" photo or Kane Pixels' series (both protected): everything is
  described and original, never referenced by name in prompts.
- Ceilings made of tangled thin lines: Flux tangles repeated fine lines (`tools/prompts/vaporwave/RULES.md`).
  Ceiling grids must be soft-focus, painted wide, or out of frame.
- A theme whose jokes make the desktop unusable: the glitches stay rare and every one can be turned off.
- Gore or horror creatures: unease comes from emptiness and small wrong details, never from a monster.

## Rights

"Liminal space" is a free genre. The theme borrows only generic ideas (yellow corridors, empty pools); names such
as "Level 0" and "Poolrooms" come from a collaborative online fiction. They are short generic words, used here as
labels without any of that fiction's text. Wallpapers: Flux.2 renders from original prompts. Font: an OFL font.

## Widgets — every type, in-world role

| Widget | In-world object | Default | Notes |
|--------|-----------------|---------|-------|
| `:clock` (plugin) | facility wall clock in a metal frame | on | **glitch**: now and then shows the wrong minute for ~1 s (new opt-in plugin setting, off for other themes) |
| `:plate` (new plugin widget) | level plate "LEVEL 0" / "LEVEL 37" | on | text from `noctalia.isDarkMode()`, read in `update()` |
| `sticker` | "YOU ARE HERE" evacuation map whose dot is off the map | on | |
| `:exit` (new plugin widget) | green **EXIT** sign | on | click (`ui` node `onClick`) → `noctalia.notify` "No exit found." A native `button` is ruled out: themes may not carry a `command` key (docs/THEMES.md) |
| `:player` (plugin) | ceiling speaker, "elevator music" | on | existing plugin widget, new frame |
| `label` (was `welcome`, absent from Noctalia 5.8) | reception desk card "Welcome back. / You have been here before." | on | no name: a label cannot read it |
| `sysmon` | "Humidity" / "Tube voltage" gauges = CPU / RAM | on | gauge display |
| `volume` | "Hum level" knob | on | |
| `weather` | "Outside: unknown" window sticker + weather widget | **off** | needs `[weather] enabled`; the theme does not turn services on |
| `calendar` | "Attendance register" | **off** | needs calendar accounts |
| `fancy_audio_visualizer` | ripples on the pool (rings mode), dark mode | **off** | the visualizer runs ~1.6 s ahead on the AirPlay output (known since Vaporwave) |
| `audio_visualizer` | tube flicker bar | **off** | same latency |
| `clock` (native) | not used | — | the plugin clock already covers it |

"Off" = shipped and positioned, switched off in the app; Antoine turns on what his setup supports.

## Constraints and known pitfalls (from memo 18.46)

- Widget positions are designed for the 1536×864 logical screen (scale 1.25).
- Widget colours in hex when their frame does not follow the mode; palette roles when it does.
- Stickers are cached by path: rename a file to replace it.
- `rotation` in radians; widgets need `background = false`.
- After a Noctalia restart, `apply` (not `refresh`) to purge widgets absorbed into `settings.toml`.
- A font installed in the home is not visible to the greeter (fallback font on the login screen).
- Validation in real conditions with the installed app (`./install.sh`), never via `python -c` on the installer.

## Spike results (2026-12-26, on Antoine's desktop, config saved first and restored)

1. **The displayed wallpaper does not change** when the mode switches, even with `directory_light` /
   `directory_dark` set (Noctalia 5.8.0). But `noctalia msg wallpaper-random` **does** pick from the folder of the
   current mode. → The switch (Antoine's choice) = a headless `[[service]]` entry `:levels` in
   `billisdead/theme-widgets` that polls `noctalia.isDarkMode()` every second and, on a change, runs
   `noctalia msg wallpaper-random` (`noctalia.runAsync`). Verified with a throwaway service: both switches seen
   within a second, command run each time. The theme sets `wallpaper.directory_light` / `directory_dark` to its two
   subfolders. Note: `config-set` values must be TOML-quoted (`'"/path"'`).
   - The service acts only when the active theme is Liminal (checks that `wallpaper.directory_dark` points inside
     its own folder), so it never touches another theme's wallpaper.
   - `isDarkMode()` follows `shell_mode`; Liminal keeps `shell_mode = "follow"`.
2. **Plugin API** (official docs + real test): `isDarkMode()` (polled, no change event), `noctalia.notify`,
   `onClick` on `ui` nodes, `[[service]]` entries. Mode-aware plate: yes.
3. **Wallpaper style** (Antoine, after two Level 0 sketches, seed 20261226): **soft analog photo** for every
   wallpaper, both levels ("found photo": grain, vignette, mild blur, slight overexposure). The painted sketch read
   as a painting, not as unease. Pitfalls seen: the film style brings back a faint ceiling tile grid (describe the
   ceiling as "lost in an overexposed glow" and check each render); "no steps" still drew steps under the high door
   (negations do not remove a default) → Antoine wants the door **opening onto nothing, halfway up the wall**:
   describe it positively, re-render if needed. Wallpaper pattern appeared despite "no pattern" (film: plain
   texture, fine).

**Mode auto**: Noctalia switches by itself at sunset/sunrise through `[location]` (coordinates or `custom_schedule`
times). The theme sets `mode = "auto"` as a default but never touches `[location]` (personal data); the theme's
description says the level change needs auto to be set up.

## Approaches considered

- **A — Two levels, one per mode (chosen by Antoine).** Light = Level 0, dark = Poolrooms, auto = switch at
  sunset. One theme, the mode change becomes part of the concept.
- B — One level, derived dark palette (like Brume). Simpler, but light and dark are the same place dimmed: the
  "all of it" request is lost.
- C — Three sibling themes (Level 0 / Poolrooms / Mall). Each register pushed fully, but ~3× the work and ~30
  renders, and switching place goes through the app instead of the mode.

## Left to the builder (Claude's calls, to check)

- **Name** (Antoine): `Liminal` (folder `liminal`).
- **Font**: Overpass (OFL, inspired by US highway signage) for the plates and the clock; to be installed
  in the home like Jost.
- **Palettes**: light = pale yellowed wallpaper surface, dark brown-olive text, one fluorescent accent; dark = deep
  teal surface, pale aqua text, warm "lifeguard" accent. Exact values set by measuring contrast.
- **Transition**: a slow `fade`, as the eye adapts to the tubes going out.
- **Wallpaper count**: 5 light + 5 dark (≈ 10 renders kept from ~16, ~7 min 30 each, one job at a time).
- **Login wallpaper**: a Poolrooms one (the greeter is mostly seen in the evening).
- **Prompts**: `tools/prompts/liminal/` + `RULES.md` (no thin repeated lines, "deserted, pristine", one wrong
  detail per image: a door too many, a staircase into the ceiling, a pool ladder going down into dry tile).
