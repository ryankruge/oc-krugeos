component = require("component")
computer = require("computer")
kwm = require("kwm")

local UPPER_CHARGE_BOUND = 95
local LOWER_CHARGE_BOUND = 85

local BEEP = true

local capacitors = component.list("ie_hv_capacitor")
local generators = component.list("ie_diesel_generator")

local average_capacity = 0
local generators_enabled = false

function CalculateAverageCapacity(_list)
  local total_capacity = 0
  local total_max = 0

  for k, _ in pairs(_list) do
    total_capacity = total_capacity + component.invoke(k, "getEnergyStored")
    total_max = total_max + component.invoke(k, "getMaxEnergyStored")
  end

  return math.floor(total_capacity / total_max * 100)
end

function ConfigureGenerators(_list)
  for k, _ in pairs(_list) do
    component.invoke(k, "enableComputerControl", true)
    component.invoke(k, "setEnabled", false)
  end
end

function EnableGenerators(_list, _status)
  for k, _ in pairs(_list) do
    component.invoke(k, "setEnabled", _status)
  end
end

ConfigureGenerators(generators)

kwm.SetScheme(kwm.schemes[0])
kwm.DrawBackground(BEEP)

local taskbar = kwm.CreateTaskbar()
local window = kwm.CreateWindow(8, 5, 35, 15, "diesel_management.exe", true)
local tile = window.tile

while true do
  local event = computer.pullSignal(0)

  if event == "interrupted" then
    kwm.Exit(BEEP)
  end

  kwm.DrawTime(taskbar)
  average_capacity = CalculateAverageCapacity(capacitors)

  kwm.DrawText(tile, 0, 0, "Capacitor Information")
  kwm.DrawText(tile, 0, 1, string.format("[Avg. Capacity] %s%%", average_capacity))
  kwm.DrawText(tile, 0, 2, "")
  kwm.DrawText(tile, 0, 3, "Generator Information")
  kwm.DrawText(tile, 0, 4, string.format("[Activated] %s", component.ie_diesel_generator.isActive()))

  if average_capacity < LOWER_CHARGE_BOUND then EnableGenerators(generators, true) end
  if average_capacity > UPPER_CHARGE_BOUND then EnableGenerators(generators, false) end
end