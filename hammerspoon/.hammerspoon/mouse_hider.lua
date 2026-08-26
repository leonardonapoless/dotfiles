-- mouse_hider.lua
-- Hides the macOS cursor when specified apps are focused.

local CURSOR_HELPER = os.getenv("HOME") .. "/.hammerspoon/cursor_helper"
local MOUSE_IDLE_TIMEOUT = 4.5

local cursorProc = hs.task.new(CURSOR_HELPER, nil, function() return true end)
cursorProc:start()

local mouseTimer, eventTap

local function cursor(cmd)
  if cursorProc and cursorProc:isRunning() then
    cursorProc:setInput(cmd .. "\n")
  else
    cursorProc = hs.task.new(CURSOR_HELPER, nil, function() return true end, { cmd })
    cursorProc:start()
  end
end

local function onMouseMoved()
  cursor("show")
  if mouseTimer then mouseTimer:stop() end
  mouseTimer = hs.timer.doAfter(MOUSE_IDLE_TIMEOUT, function() cursor("hide") end)
end

local function startIdle()
  if not eventTap then
    eventTap = hs.eventtap.new({ hs.eventtap.event.types.mouseMoved }, onMouseMoved)
    eventTap:start()
  end
  cursor("hide")
end

local function startAlways()
  if eventTap then eventTap:stop(); eventTap = nil end
  if mouseTimer then mouseTimer:stop(); mouseTimer = nil end
  cursor("hide")
end

local function stopTracking()
  if eventTap then eventTap:stop(); eventTap = nil end
  if mouseTimer then mouseTimer:stop(); mouseTimer = nil end
  cursor("show")
end

-- Apps where cursor hides after idle (shows briefly on mouse move)
local IDLE_APPS = { "Warp" }
local idleFilter = hs.window.filter.new(false)
for _, app in ipairs(IDLE_APPS) do
  idleFilter:setAppFilter(app)
end
idleFilter:subscribe(hs.window.filter.windowFocused, startIdle)
idleFilter:subscribe(hs.window.filter.windowUnfocused, stopTracking)

local ALWAYS_APPS = {
  "wine64-preloader",
  "watch_dogs",
  "watch_dogs2",
  "Grand Theft Auto V",
  "GTA5.exe",
  "GTA5_Enhanced.exe",
  "GTAVLauncher.exe",
  "PlayGTAV",
  "PlayGTAV.exe",
  "Assassin's Creed IV Black Flag",
  "AC4BFSP.exe",
  "Red Dead Redemption",
  "RDR.exe",
  "RDR2.exe",
  "Cyberpunk2077.exe"
}
local alwaysFilter = hs.window.filter.new(false)
for _, app in ipairs(ALWAYS_APPS) do
  alwaysFilter:setAppFilter(app)
end
alwaysFilter:subscribe(hs.window.filter.windowFocused, startAlways)
alwaysFilter:subscribe(hs.window.filter.windowUnfocused, stopTracking)

hs.shutdownCallback = function()
  if cursorProc then cursorProc:terminate() end
end
