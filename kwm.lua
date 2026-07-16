gui = require("gui")

local VERSION = "2.1"

local BAR_HEIGHT = 1
local BUTTON_DIALOGUE = " - [] X "

local DEFAULT_FOREGROUND = 0xFFFFFF
local DEFAULT_BACKGROUND = 0x000000

local WIN95_SCHEME = {
  window_bg  = 0xFFFFFF, -- White
  window_fg  = 0x000000, -- Black
  bar_bg     = 0x00007F, -- Dark Blue
  bar_fg     = 0xFFFFFF, -- White
  button_bg  = 0xBFB8BF, -- Light Gray
  button_fg  = 0x000000, -- Black
  desktop_bg = 0x00787F, -- Turquoise
}

local THEMEOFLAURA_SCHEME = {
  window_bg  = 0xF2CCF1, -- Light Pink
  window_fg  = 0x5329BA, -- Dark Blue
  bar_bg     = 0xC196F3, -- Off Pink
  bar_fg     = 0x5329BA, -- Dark Blue
  button_bg  = 0xC196F3, -- Off Pink
  button_fg  = 0x5329BA, -- Dark Blue
  desktop_bg = 0xCBE5FF, -- Light Blue
}

local DEFAULT_SCHEME = WIN95_SCHEME

-- Main Script

local kwm = { current_scheme = DEFAULT_SCHEME }

kwm.schemes = {
	[0] = WIN95_SCHEME,
	[1] = THEMEOFLAURA_SCHEME
}

function kwm.SetScheme(_scheme)
	kwm.current_scheme = _scheme
end

function kwm.GetTime()
	local uptime = computer.uptime()

	local seconds = math.floor(uptime % 60)
	if seconds < 10 then seconds = tostring(string.format("0%s", seconds)) end

	local minutes = math.floor(uptime / 60)
	if minutes < 10 then minutes = tostring(string.format("0%s", minutes)) end

	return string.format("%s:%s", minutes, seconds)
end

function kwm.CreateWindow(_x, _y, _w, _h, _title, _buttons)
	local tile = gui.CreateTile(_x, _y, _w, _h - BAR_HEIGHT, kwm.current_scheme.window_bg, kwm.current_scheme.window_fg)
	local bar = kwm.CreateBar(_x, _y - BAR_HEIGHT, _w, BAR_HEIGHT)

	if _buttons then kwm.DrawButtons(bar) end

	local window = {
		x = _x,
		y = _y,
		width = _w,
		height = _h,
		title = _title,
		tile = tile,
		bar = bar,
	}

	kwm.SetTitle(window, _title)

	return window
end

function kwm.SetTitle(_window, _title)
	_window.title = _title
	_window.bar:DrawText(0, 0, _title, _window.bar.background, _window.bar.foreground)
end

function kwm.CreateBar(_x, _y, _w, _h)
	local bar = gui.CreateTile(_x, _y, _w, _h, kwm.current_scheme.bar_bg, kwm.current_scheme.bar_fg)
	return bar
end

-- Idea:
-- Potentially create a text buffer for the DrawText() function by using a table and indexing by line for the content that is to be written.
-- This way, you have line breaks but also write the entire script at once to minimise bloat and maximise usability for the user-side script.

function kwm.DrawText(_tile, _x, _y, _text)
	_tile:DrawText(_x, _y, _text, _tile.background, _tile.foreground)
end

function kwm.DrawButtons(_bar)
	_bar:DrawText(_bar.width - #BUTTON_DIALOGUE, 0, BUTTON_DIALOGUE, kwm.current_scheme.button_bg, kwm.current_scheme.button_fg)
end

function kwm.DrawBackground(_beep)
	if _beep then computer.beep() end
	gui:ClearScreen(kwm.current_scheme.desktop_bg)
end

function kwm.CreateTaskbar()
	local title = string.format("KrugeOS - v%s", VERSION)
	local bar = kwm.CreateBar(1, 1, gui.screen_width, BAR_HEIGHT)

	kwm.DrawText(bar, 0, 0, title)
	
	return bar
end

function kwm.DrawTime(_bar)
	local time = kwm.GetTime()

	local time_length = #time
	kwm.DrawText(_bar, _bar.width - time_length, 0, time)
end

function kwm.Exit(_beep)
  if _beep then computer.beep() end

  component.gpu.setBackground(DEFAULT_BACKGROUND)
  component.gpu.setForeground(DEFAULT_FOREGROUND)

  term.clear()
  os.exit()
end

return kwm