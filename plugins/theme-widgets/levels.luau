--!nonstrict
-- SPDX-License-Identifier: GPL-3.0-or-later
-- Keeps the wallpaper in the folder of the current mode (wallpaper.directory_light / directory_dark).
-- Noctalia 5.8 picks from those folders but never swaps the wallpaper on screen when the mode changes.
-- Only for the Liminal theme: the plugin stays enabled under other themes, which must keep their wallpaper.

-- $1 = level folder, $2 = "switch" (mode changed) or "start" (startup, theme applied).
-- On start, a wallpaper from outside the theme (picked by the user) is kept.
local SCRIPT = [[
w=$(noctalia msg wallpaper-get) || exit 0
case "$w" in "$1"/*) exit 0 ;; esac
if [ "$2" = start ]; then case "$w" in "${1%/*}"/*) ;; *) exit 0 ;; esac; fi
f=$(ls -1 "$1"/*.webp 2>/dev/null | shuf -n 1)
[ -n "$f" ] && noctalia msg wallpaper-set "$f"
]]

-- Noctalia reloads this script whenever a setting it reads changes (theme applied): state starts over as "start".
local lastDark, lastRoot = nil, nil

function update()
  local dark = noctalia.isDarkMode()
  local dir = noctalia.getSetting(dark and "wallpaper.directory_dark" or "wallpaper.directory_light") or ""
  local root = string.match(dir, "^(.*)/[^/]*$") or dir -- the level folder changes with the mode, its parent does not
  local why = (root ~= lastRoot and "start") or (dark ~= lastDark and "switch") or nil
  lastDark, lastRoot = dark, root
  if why and string.find(dir, "/liminal/wallpapers/", 1, true) then
    noctalia.runAsync({ "sh", "-c", SCRIPT, "sh", dir, why })
  end
end

noctalia.setUpdateInterval(1000)
