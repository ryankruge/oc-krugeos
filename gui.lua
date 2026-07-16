component = require("component")
computer = require("computer")
term = require("term")
os = require("os")

local DEFAULT_BACKGROUND = 0x000000
local DEFAULT_FOREGROUND = 0xFFFFFF

local gpu = component.gpu
local gui = {}

gui.screen_width, gui.screen_height = gpu.getResolution()

function gui:ClearScreen(_color)
  gpu.setBackground(_color)
  gpu.fill(1, 1, self.screen_width, self.screen_height, " ")
end

function gui:UpdateResolution()
  self.screen_width, self.screen_height = gpu.getResolution()
  return self.screen_width, self.screen_height
end

function gui.CreateTile(_x, _y, _width, _height, _background, _foreground)
  gpu.setBackground(_background)
  gpu.setForeground(_foreground)
  gpu.fill(_x, _y, _width, _height, " ")

  local tile =
  {
    x = _x,
    y = _y,
    width = _width,
    height = _height,
    foreground = _foreground,
    background = _background,
  }

  function tile:DrawText(_x, _y, _text, _background, _foreground)
    gpu.setForeground(_foreground or DEFAULT_FOREGROUND)
    gpu.setBackground(_background or self.background)

    gpu.set(self.x + _x, self.y + _y, _text)
  end

  return tile
end

return gui