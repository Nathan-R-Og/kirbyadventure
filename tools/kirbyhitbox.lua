-- Catador
local SCREEN_X        = 0x00DD
local SCREEN_Y        = 0x00E0

local ATKBOX_TYPE     = 0x0501
local ATKBOX_X        = 0x0502
local ATKBOX_Y        = 0x0504
local ATKBOX_W        = 0x0506
local ATKBOX_H        = 0x0507
local ATKBOX_DMG      = 0x0508


function showHitbox()
  local type = emu.read(ATKBOX_TYPE, emu.memType.nesDebug)
  
  if type ~= 0xFF then
    local screenX = emu.readWord(SCREEN_X, emu.memType.nesDebug)
    local screenY = emu.readWord(SCREEN_Y, emu.memType.nesDebug)

    local x = emu.readWord(ATKBOX_X, emu.memType.nesDebug) - screenX
    local y = emu.readWord(ATKBOX_Y, emu.memType.nesDebug) - screenY
    local w = emu.read(ATKBOX_W, emu.memType.nesDebug)
    local h = emu.read(ATKBOX_H, emu.memType.nesDebug)

    local dmg = emu.read(ATKBOX_DMG, emu.memType.nesDebug)

    emu.drawRectangle(x-w, y-h, w*2, h*2, 0x40FF0000, true, 1)
  
    emu.drawString(8, 8,  string.format("TYPE: %02d", type))
    emu.drawString(8, 16, string.format("DAMAGE: %d", dmg))
  end
end

emu.addEventCallback(showHitbox, emu.eventType.endFrame);