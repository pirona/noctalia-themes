--!nonstrict
-- SPDX-License-Identifier: GPL-3.0-or-later
-- Level plate: one text in light mode, another in dark mode, inside the theme's frame.

local frame = require("./frame.luau")
local render
local st = frame.style(function() render() end)
local size = noctalia.getConfig("size")
local texts = { [false] = noctalia.getConfig("light_text"), [true] = noctalia.getConfig("dark_text") }
local shownDark = nil

function render()
  shownDark = noctalia.isDarkMode()
  frame.refresh(st) -- the mode may have changed: keep the text readable on a fixed-colour frame
  desktopWidget.render(frame.wrap(st, function(w, h)
    return ui.column({ gap = 0, fill = st.frame and st.fill or nil, width = w, height = h,
      align = "center", justify = "center", padding = st.frame and 0 or 8 },
      { frame.label(st, texts[shownDark], size, true) })
  end))
end

-- No event on a mode change: poll it.
function update()
  if noctalia.isDarkMode() ~= shownDark then render() end
end

noctalia.setUpdateInterval(1000)
render()
