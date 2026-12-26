--!nonstrict
-- SPDX-License-Identifier: GPL-3.0-or-later
-- Exit sign: a click only says there is no way out. A theme may not run commands, so the joke stays in the plugin.

local frame = require("./frame.luau")
local render
local st = frame.style(function() render() end)
local size = noctalia.getConfig("size")
local text = noctalia.getConfig("text")

function onExitClick() -- by name, like the player's buttons
  noctalia.notify(noctalia.tr("ui.exit_title"), noctalia.tr("ui.exit_body"))
end

local shownDark = nil

function render()
  shownDark = noctalia.isDarkMode()
  frame.refresh(st) -- the mode may have changed: keep the text readable on a fixed-colour frame
  desktopWidget.render(frame.wrap(st, function(w, h)
    return ui.column({ gap = 0, fill = st.frame and st.fill or nil, width = w, height = h, onClick = "onExitClick",
      align = "center", justify = "center", padding = st.frame and 0 or 8 }, { frame.label(st, text, size, true) })
  end))
end

-- Redraw on a mode change only: the text colour may have to change on the fixed-colour frame.
function update()
  if noctalia.isDarkMode() ~= shownDark then render() end
end

noctalia.setUpdateInterval(1000)
render()
