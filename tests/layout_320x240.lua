-- Run from the repository root: lua tests/layout_320x240.lua (Lua 5.3).
-- Font metrics are stubs; this checks layout geometry, not hardware legibility.
LCD_W, LCD_H = 320, 240
SMLSIZE, STDSIZE, MIDSIZE, DBLSIZE, BOLD = 256, 0, 512, 768, 1024
lcd = { sizeText = function(text, font)
  local height = (font == MIDSIZE) and 20 or 14
  return #text * ((font == MIDSIZE) and 9 or 6), height
end }

local widget = dofile('WIDGETS/GPSQR/main.lua')
local function upvalue(fn, wanted)
  for i = 1, math.huge do
    local name, value = debug.getupvalue(fn, i)
    assert(name, 'Missing upvalue: ' .. wanted)
    if name == wanted then return value end
  end
end

local profileFor = upvalue(widget.refresh, 'profileFor')
local computeLayout = upvalue(upvalue(widget.refresh, 'getLayout'), 'computeLayout')
assert(profileFor(320, 240).name == '320x240')
-- Panel detection must still work when screen chrome reduces the widget zone.
assert(profileFor(320, 180).name == '320x240')
local layout = computeLayout({x = 0, y = 0, w = 320, h = 240})
assert(layout.ok, 'Full-screen V12 layout was rejected')
for _, rect in ipairs({layout.header, layout.strip, layout.qr, layout.coord,
                      table.unpack(layout.cards)}) do
  assert(rect[1] >= 0 and rect[2] >= 0 and rect[3] > 0 and rect[4] > 0)
  assert(rect[1] + rect[3] <= 320 and rect[2] + rect[4] <= 240)
end
assert(layout.qms == 3, 'Expected three pixels per QR module')
assert(layout.qrX >= layout.qr[1] and layout.qrY >= layout.qr[2])
assert(layout.qrX + 29 * layout.qms <= layout.qr[1] + layout.qr[3])
assert(layout.qrY + 29 * layout.qms <= layout.qr[2] + layout.qr[4])
assert(not computeLayout({x = 0, y = 0, w = 320, h = 160}).ok)
LCD_W, LCD_H = 320, 480
assert(profileFor(320, 240) == nil, 'Portrait panel must not use V12 layout')
print('320x240 layout checks passed (stub font metrics)')
