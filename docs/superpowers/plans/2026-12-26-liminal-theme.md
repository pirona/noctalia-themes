# Liminal theme Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Ship `themes/liminal/`, a backrooms / liminal theme where light mode is Level 0 (yellow corridors), dark
mode is the Poolrooms at night, and the wallpaper follows the mode.

**Architecture:** The theme folder follows the existing format (theme.toml, palette.json, noctalia.toml, wallpapers,
stickers, fonts). Wallpapers are stored in `wallpapers/light/` and `wallpapers/dark/`. A headless service in the
bundled plugin `billisdead/theme-widgets` keeps the wallpaper inside the folder of the current mode. Two new
plugin widgets (`:plate`, `:exit`) and a clock option (`glitch`) carry the in-world jokes. The app learns two
small things: wallpaper subfolders, and widgets that a theme ships switched off.

**Tech Stack:** Python 3 (GTK4/libadwaita app, stdlib tests), Luau (Noctalia plugin API 43), Noctalia 5.8,
ComfyUI Flux.2 Dev via `tools/comfy_generate.py`, Pillow.

**Spec:** `docs/superpowers/specs/2026-12-26-backrooms-theme-design.md`

## Global Constraints

- Theme name `Liminal`, folder `liminal`, palette file `liminal`, widget ids prefixed `lm-`.
- License GPL-3.0-or-later, `SPDX-License-Identifier` header in every new source file. Font: Overpass (OFL) with
  its `OFL-Overpass.txt`, downloaded from the official Overpass project or Google Fonts only.
- Every text/background palette pair ≥ 4.5:1 (`python3 app/palette.py`). On fixed-colour frames, roles ≥ 3:1.
- The theme passes `python3 app/package.py check themes/liminal` (no `command`/`exec`/`hook` keys, paths only
  `@THEME_DIR@/…` or `billisdead/theme-widgets:*`).
- Wallpapers: soft analog photo style, 1920×1088 rendered → 1920×1080, seed family `20261226`, no LoRA, original
  prompts. Do not name the 2019 photo, Kane Pixels or any artist. "deserted, pristine", no people, no text.
- ComfyUI: one Claude job queued at a time, `/free` between jobs (the script does it), never cancel a job.
  Copy the prompts outside the repo before a series (branch switches break the script).
- Images: Antoine views the renders; Claude shows them in the chat only when Antoine asks for a specific image
  (CLAUDE.md 13.17).
- Comments in English, short, the why only. Commits in English, imperative. No commit on `main`: branch
  `feature/backrooms-theme`, PR on Gitea, code review before merge, no tag until Antoine says so.
- Validation in real conditions: `./install.sh`, then the installed app or `installer.py` CLI. Never via
  `python -c` on the installer.

## Review Focus

1. **Another theme is active** while `theme-widgets` stays enabled: the `:levels` service must never touch the
   wallpaper. → Task 3, verification step "switch mode under Nocturne".
2. **Mode `auto`**: Noctalia's picker may fall back to `wallpaper.directory`, so `wallpaper-random` could pick a
   personal photo. The service must pick a file itself from the level folder. → Task 3, verification
   "auto mode".
3. **A wallpaper the user picked themselves** (outside `liminal/wallpapers/`) must survive a login: at startup the
   service only fixes a Liminal wallpaper of the wrong level; on a real mode change it switches. → Task 3, verification
   "own wallpaper survives restart".
4. **Paths with spaces or quotes** in `$HOME`: the folder goes to `sh` as a positional argument, never pasted into
   the script. → Task 3, code step.
5. **A default-off widget turned on, then the theme re-applied**: it stays on; turning it off again hides it. →
   Task 2, test `test_default_off_widget`.

---

### Task 1: Wallpaper subfolders (light/dark)

**Files:**
- Modify: `app/installer.py:269-273` (`wallpapers`), `app/installer.py:347-351` (`login_wallpaper`)
- Modify: `app/package.py:92-94` (login_wallpaper check)
- Modify: `tools/promote_wallpaper.py` (`promote`, CLI)
- Test: `tests/test_installer.py`, `tests/test_package.py`
- Docs: `docs/THEMES.md` (rows `stickers/, wallpapers/` and `login_wallpaper`)

**Interfaces:**
- Produces: `wallpapers(theme_dir) -> list[Path]` now includes files one level down (`wallpapers/*/*`);
  `login_wallpaper` accepts `"dark/wall_x.webp"` (relative path under `wallpapers/`, no `..`, no absolute);
  `promote(src, name, theme, ink=None, sub=None)` writes to `themes/<theme>/wallpapers/<sub>/wall_<name>.webp` and
  copies to `<user_dir>/<sub>/`; CLI flag `--sub light|dark` (`[a-z0-9-]+`). `SOURCES.md` stays in `wallpapers/`,
  entries titled `## <sub>/wall_<name>.webp`.

- [ ] **Step 1: Write the failing tests**
  - `test_wallpapers_in_subfolders` (test_installer): a sandbox theme with `wallpapers/light/a.webp` and
    `wallpapers/dark/b.webp` → `wallpapers(d)` returns both, sorted.
  - `test_login_wallpaper_subpath` (test_package): `login_wallpaper = "dark/b.webp"` passes `check`;
    `"../b.webp"`, `"/etc/b.webp"` and `"dark/missing.webp"` each produce the error
    `"theme.toml: login_wallpaper '…' is not a file of wallpapers/"`.
- [ ] **Step 2: Run, expect FAIL** — `python3 tests/test_installer.py && python3 tests/test_package.py`
- [ ] **Step 3: Implement** — `rglob` limited to depth 2 (`glob("*")` + `glob("*/*")`); login check:
  `PurePosixPath(login)` has no `..`, is not absolute, and `(d / "wallpapers" / login).is_file()`. Same rule in
  `installer.login_wallpaper`. `promote` + `--sub`.
- [ ] **Step 4: Run all suites, expect PASS** — the README test block + `pipx run ruff==0.12.0 check .`
- [ ] **Step 5: Commit** — `Support wallpaper subfolders and a login wallpaper inside one`

### Task 2: Widgets a theme ships switched off

**Files:**
- Modify: `app/options.py` (`DEFAULTS`, `VALID`, new `is_hidden`, the injection at `:126-136`, self-check at `:171`)
- Modify: `app/preferences.py:164-171, 203-206`
- Test: `tests/test_installer.py`
- Docs: `docs/THEMES.md` (one line: `enabled = false` on a widget = shipped off, the user can turn it on)

**Interfaces:**
- Produces: pref `"shown_widgets": []` (list of str, same validator as `hidden_widgets`);
  `options.is_hidden(wid: str, widget: dict, opts: dict) -> bool` = `wid in hidden_widgets` or
  (`widget.get("enabled") is False` and `wid not in shown_widgets`). Injection: hidden ids leave `widget_order` and
  get `enabled = false`; a default-off id that is shown gets `enabled = true`. Switch on → remove from hidden,
  add to shown; switch off → the reverse.

- [ ] **Step 1: Write the failing test** `test_default_off_widget`: fragment with widgets `a` (normal) and `w`
  (`enabled = false`), both in `widget_order`.
  - default opts → injected `widget_order == ["a"]`, `w` enabled False;
  - `shown_widgets=["w"]` → `widget_order == ["a", "w"]`, `widget.w.enabled is True`;
  - `shown_widgets=["w"], hidden_widgets=["w"]` → hidden wins (`"w"` not in order).
- [ ] **Step 2: Run, expect FAIL** — `python3 tests/test_installer.py`
- [ ] **Step 3: Implement** `is_hidden`, the pref, the injection, the switch (`active=not any(is_hidden(…))`).
- [ ] **Step 4: Run all suites + ruff, expect PASS**; then `./install.sh`, open Preferences on Nocturne: the
  two switches still show on and still hide their widgets.
- [ ] **Step 5: Commit** — `Let a theme ship widgets switched off`

### Task 3: Plugin — `:levels` service, `:plate`, `:exit`, clock `glitch`

**Files:**
- Create: `plugins/theme-widgets/levels.luau`, `plate.luau`, `exit.luau`
- Modify: `plugins/theme-widgets/plugin.toml` (version `0.5.0`, entries, settings), `clock.luau`,
  `translations/en.json`, `translations/fr.json`
- Docs: `docs/THEMES.md` (player/clock row → add `:plate`, `:exit`, `glitch`, and the `:levels` behaviour)

**Interfaces:**
- Consumes: `frame.luau` (`frame.style`, `frame.wrap`, `frame.label`) as `clock.luau` does.
- Produces (used by Task 5's `noctalia.toml`):
  - `[[service]] id = "levels"`: no settings.
  - `billisdead/theme-widgets:plate`: settings `frame`, `fill`, `color`, `font_family`, `size` (int, default 40),
    `light_text` (default `"LEVEL 0"`), `dark_text` (default `"LEVEL 37"`).
  - `billisdead/theme-widgets:exit`: settings `frame`, `fill`, `color`, `font_family`, `size`, `text`
    (default `"EXIT"`); click → `noctalia.notify(tr("exit.title"), tr("exit.body"))`, en `"Exit"` /
    `"No exit found."`, fr `"Sortie"` / `"Aucune sortie trouvée."`.
  - clock setting `glitch` (bool, default false).

- [ ] **Step 1: `levels.luau`.** `setUpdateInterval(1000)`. Each tick: `dark = noctalia.isDarkMode()`,
  `dir = noctalia.getSetting(dark and "wallpaper.directory_dark" or "wallpaper.directory_light")`. Do nothing
  unless `dir` contains `"/liminal/wallpapers/"`. Run the shell check on the first tick (`mode = "start"`) and on
  every change of `dark` (`mode = "switch"`), with
  `noctalia.runAsync({"sh", "-c", SCRIPT, "sh", dir, mode})`. SCRIPT: read `noctalia msg wallpaper-get`. If the
  wallpaper is already in `$1`, exit. In `start` mode, also exit unless the wallpaper is under the parent folder
  (`${1%/*}/`), so a wallpaper the user picked is kept. Otherwise `noctalia msg wallpaper-set` on a random
  `.webp` of `$1` (`ls`/`shuf -n1`).
- [ ] **Step 2: `plate.luau`** — clock's pattern: render text `dark and dark_text or light_text` in the frame,
  redraw in `update()` only when `isDarkMode()` changed (`setUpdateInterval(1000)`).
- [ ] **Step 3: `exit.luau`** — frame + text; the whole `ui.box` carries `onClick = function() noctalia.notify(…) end`.
- [ ] **Step 4: clock `glitch`** — in `update()`, when `glitch` is on: with probability 1/600 per second
  (≈ once every 10 min), show the minute + 1 for that one second (`noctalia.formatTime` of `os.time() + 60`),
  then redraw the true time on the next tick.
- [ ] **Step 5: `plugin.toml` + translations** — `[[service]]`, two `[[desktop_widget]]`, `glitch` setting
  (`settings.glitch.label`: en `"Skip a minute now and then"`, fr `"Sauter une minute de temps en temps"`),
  version `0.5.0`.
- [ ] **Step 6: Real-condition checks** (after Task 5 exists; run them in Task 6 if Task 5 is not done yet):
  `./install.sh`, apply Liminal, then, journal `~/.cache/noctalia/noctalia.log` without plugin errors:
  - `theme-mode-set light` → `wallpaper-get` under `liminal/wallpapers/light/` within 2 s; `dark` → `…/dark/`.
  - **auto mode**: `theme-mode-set auto` with `[location]` custom times around now → still a Liminal file.
  - **under Nocturne** (apply it): toggle the mode twice → `wallpaper-get` unchanged.
  - **own wallpaper survives restart**: under Liminal, `wallpaper-set ~/Images/<one of Antoine's>`, Antoine
    restarts Noctalia (`!` command) → unchanged.
  - plate text switches with the mode; EXIT click shows the notification (Antoine confirms); clock with
    `glitch = true` and probability temporarily 1/5 → the skip is seen, then restore 1/600.
- [ ] **Step 7: Commit** — `Add the levels service, plate and exit widgets, and a clock glitch`

### Task 4: Wallpapers (renders, Antoine's picks, promotion)

**Files:**
- Create: `tools/prompts/liminal/RULES.md`, `tools/prompts/liminal/{light,dark}-NN-<slug>.txt`
- Create: `themes/liminal/wallpapers/{light,dark}/wall_*.webp`, `themes/liminal/wallpapers/SOURCES.md`

**Interfaces:**
- Consumes: Task 1 (`promote … --sub light|dark`).
- Produces: ≈ 5 light + 5 dark kept wallpapers; one dark one named for `login_wallpaper`.

- [ ] **Step 1: `RULES.md`** — copy the spike lessons from the spec (film style wording, ceiling "lost in an
  overexposed glow", door "halfway up the wall, opening onto nothing" without the word "steps", lower-right or
  lower-left quiet zone named as content, one wrong detail per image, no people/text/signature).
- [ ] **Step 2: Prompts** — light: 5 Level 0 + 2 empty mall/office by day; dark: 5 Poolrooms at night + 2 mall/office
  at night. Each has a single wrong detail (high door, pool ladder into dry tile, staircase into the ceiling,
  window onto another corridor, extra door at the end of a pool).
- [ ] **Step 3: Render one by one** (`COMFY_URL=http://192.168.1.2:8188 WALLPAPER_BUFFER=<scratch>/renders
  tools/comfy_generate.py --prompt-file … --seed 20261226 --name … --theme liminal`), ≈ 7 min each; Antoine
  sorts; a retry changes only the prompt or the seed.
- [ ] **Step 4: Promote the kept ones** — `tools/promote_wallpaper.py <render.png> <name> --theme liminal --sub light|dark`.
- [ ] **Step 5: Commit** — `Add Liminal wallpapers`

### Task 5: Objects, palette, font, theme folder

**Files:**
- Create: `themes/liminal/{theme.toml, palette.json, noctalia.toml}`, `themes/liminal/fonts/{Overpass-*.ttf, OFL-Overpass.txt}`
- Create: `themes/liminal/stickers/` — frames sliced by `tools/slice_frame.py` (`clock_frame/`, `plate_frame/`,
  `exit_frame/`, `speaker_frame/`) and `you-are-here.png`, `outside-window.png`
- Modify: `app/main.py` / metainfo / CHANGELOG only in the release PR, not here.

**Interfaces:**
- Consumes: Task 1 (subfolders), Task 2 (`enabled = false`), Task 3 (widget types and settings), Task 4 (files).

- [ ] **Step 1: Objects** — one neutral design for both modes (grey metal, white and green signage). Rendered on
  ComfyUI like the wallpapers (plain flat background, one object per job), cut out with the
  `detourage-triple-controle` skill, drawn at 2× and sliced by `slice_frame.py` for the four frames. Antoine
  validates each object before slicing.
- [ ] **Step 2: Palette** — `light` (Level 0: pale yellowed wallpaper surface, dark brown-olive text, one
  fluorescent accent) and `dark` (Poolrooms: deep teal surface, pale aqua text, warm lifeguard accent), the
  16 roles + `terminal`. `python3 app/palette.py` → no error.
- [ ] **Step 3: `noctalia.toml`** — `[theme] source = "custom"`, `custom_palette = "liminal"`, `mode = "auto"`
  (comment: Noctalia's own choice wins); `[wallpaper] directory_light = "@THEME_DIR@/wallpapers/light"`,
  `directory_dark = "@THEME_DIR@/wallpapers/dark"`, `transition = ["fade"]`, `transition_duration = 2600`;
  `[desktop_widgets]` with every widget of the spec's table, ids `lm-clock` (`:clock`, `glitch = true`),
  `lm-plate`, `lm-exit`, `lm-player`, `lm-map` (sticker), `lm-welcome` (`greeting_text = "Welcome back. You have been here before."`, avatar off), `lm-humidity` + `lm-voltage` (sysmon
  gauges, CPU / RAM), `lm-hum` (volume); off (`enabled = false`): `lm-weather` + `lm-window` (sticker),
  `lm-calendar`, `lm-ripples` (fancy visualizer, rings), `lm-flicker` (audio visualizer). Positions on 1536×864,
  leaving the quiet zone of the wallpapers; `background = false`; `font_family = "Overpass"`.
- [ ] **Step 4: `theme.toml`** — name, description (en + `[locale.fr]`, says the level change needs auto mode set
  up in Noctalia), `login_wallpaper = "dark/<kept file>"`, `preview = "preview.webp"`,
  `[widget_groups]` one label per object (en + fr), `publish_prompts = true`.
- [ ] **Step 5: Checks** — `python3 app/package.py check themes/liminal` → `ok`; all test suites + ruff.
- [ ] **Step 6: Commit** — `Add the Liminal theme`

### Task 6: Real-condition validation, preview, docs, PR

- [ ] **Step 1:** `installer.py save`, `./install.sh`, apply Liminal from the installed app. Run Task 3 Step 6 if
  not done yet. Antoine checks the desktop in light, dark and auto modes, then the login screen after logging out.
  The greeter shows its fallback font, which is expected.
- [ ] **Step 2:** `tools/preview.sh themes/liminal` → `themes/liminal/preview.webp` (Antoine validates).
- [ ] **Step 3:** README theme list, `docs/THEMES.md` (done in Tasks 1-3), CHANGELOG `[Unreleased]` entry,
  `po/fr.po` for any new app string (`--no-wrap`, from the root).
- [ ] **Step 4:** push the branch (`git pull` first), open the PR on Gitea, run `/code-review medium`, report to
  Antoine before any merge. Release and tag only when Antoine asks (one build at a time).
