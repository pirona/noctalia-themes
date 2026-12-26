--!nonstrict
-- SPDX-License-Identifier: GPL-3.0-or-later
-- Player: follows the MPRIS player picked by playerctl, inside the theme's frame.

local SEP = "\t"
local FORMAT = table.concat({
  "{{playerInstance}}", "{{status}}", "{{artist}}", "{{title}}", "{{mpris:artUrl}}",
}, SEP)
local CACHE = noctalia.pluginDataDir() .. "/covers"
noctalia.mkdirAll(CACHE)
for _, name in noctalia.listDir(CACHE) or {} do -- one cover on disk at a time: drop leftovers
  noctalia.removeFile(CACHE .. "/" .. name)
end

local frame = require("./frame.luau")
local hideWhenIdle = noctalia.getConfig("hide_when_idle")
local render -- defined below; the style calls it back once the theme font is loaded
local st = frame.style(function() render() end)

local track = { player = "", status = "", artist = "", title = "", art = "" }
local shownDark = nil
local noPlayerctl = not noctalia.commandExists("playerctl") -- say so instead of "nothing playing" forever
local cover = nil -- cached cover path, nil while none

local function control(action)
  if track.player ~= "" then noctalia.runAsync({ "playerctl", "-p", track.player, action }) end
end
function onPrevious() control("previous") end
function onPlayPause() control("play-pause") end
function onNext() control("next") end

local function content(w, h)
  local pad = 8
  local side = h - 2 * pad
  local img = cover and ui.image({ path = cover, width = side, height = side, fit = "cover" })
    or ui.box({ fill = st.fill, border = st.color, borderWidth = 1, width = side, height = side })
  local playing = track.status == "Playing"
  -- Glyphs, not ui.button: a button takes the palette's colours, which may match the frame's ink.
  local btn = function(glyph, cb)
    return ui.row({ padding = 4, onClick = cb }, { ui.glyph({ name = glyph, size = 18, color = st.color }) })
  end
  return ui.row({ gap = 10, padding = pad, fill = st.fill, width = w, height = h, align = "center" }, {
    img,
    ui.column({ gap = 2, flexGrow = 1 }, {
      frame.label(st, noPlayerctl and noctalia.tr("ui.no_playerctl")
        or track.title ~= "" and track.title or noctalia.tr("ui.nothing"), 14, true),
      frame.label(st, track.artist, 12),
      ui.row({ gap = 2 }, {
        btn("player-skip-back", "onPrevious"),
        btn(playing and "player-pause" or "player-play", "onPlayPause"),
        btn("player-skip-forward", "onNext"),
      }),
    }),
  })
end

function render()
  if hideWhenIdle and not noPlayerctl and (track.title == "" or track.status == "Stopped") then
    desktopWidget.render(ui.column({}, {}))
    return
  end
  shownDark = noctalia.isDarkMode()
  frame.refresh(st) -- the mode may have changed: keep the text readable on a fixed-colour frame
  desktopWidget.render(frame.wrap(st, function(w, h) return content(w or 320, h or 112) end))
end

-- No event on a mode change, and a paused track sends none either: poll it.
function update()
  if noctalia.isDarkMode() ~= shownDark then render() end
end

-- Cached copy named after the track: the image loader caches by path.
local function cacheName(s)
  local h = 5381
  for i = 1, #s do h = (h * 33 + string.byte(s, i)) % 4294967296 end
  return string.format("%s/%08x", CACHE, h)
end

local wanted = nil -- cache path of the current track's cover

local function setCover(path, forDest)
  if forDest ~= wanted then return end -- a newer track took over while this one was fetched
  if cover and cover ~= path then noctalia.removeFile(cover) end
  cover = path
  render()
end

-- Sandboxed players write art into a private /tmp: try the host, the bus owner's root, then each
-- Flatpak sandbox root (the bus owner of a Flatpak app is its xdg-dbus-proxy, which lives on the host).
local FIND_ART = [[
pid=$(busctl --user call org.freedesktop.DBus /org/freedesktop/DBus org.freedesktop.DBus \
  GetConnectionUnixProcessID s "org.mpris.MediaPlayer2.$3" 2>/dev/null | cut -d' ' -f2)
for r in "" "/proc/$pid/root" $(flatpak ps --columns=child-pid 2>/dev/null | sed 's|.*|/proc/&/root|'); do
  [ -f "$r$1" ] && exec cp -f "$r$1" "$2"
done
exit 1]]
local function copyLocal(src, dest)
  noctalia.runAsync({ "sh", "-c", FIND_ART, "sh", src, dest, track.player },
    function(c) setCover(c.exitCode == 0 and dest or nil, dest) end)
end

local function resolveCover()
  local url = track.art
  wanted = url ~= "" and cacheName(url .. track.title .. track.artist) or nil
  local dest = wanted
  if not dest then return setCover(nil, nil) end
  if noctalia.fileExists(dest) then return setCover(dest, dest) end
  local localPath = string.match(url, "^file://(.+)$")
  if localPath then
    copyLocal(noctalia.string.urlDecode(localPath), dest)
  elseif string.match(url, "^https?://") then
    noctalia.download(url, dest, function(ok) setCover(ok and dest or nil, dest) end)
  else
    setCover(nil, dest)
  end
end

-- playerctl prints an empty line when the last player goes away.
local function onLine(line)
  local f = line == "" and {} or string.split(line, SEP)
  local prevArt, prevTitle = track.art, track.title
  track.player, track.status, track.artist, track.title, track.art =
    f[1] or "", f[2] or "", f[3] or "", f[4] or "", f[5] or ""
  if track.art ~= prevArt or track.title ~= prevTitle then resolveCover() else render() end
end

noctalia.setUpdateInterval(1000)
if not noPlayerctl then
  noPlayerctl = not noctalia.runStream("playerctl --follow metadata --format '" .. FORMAT .. "'", onLine)
end
render()
