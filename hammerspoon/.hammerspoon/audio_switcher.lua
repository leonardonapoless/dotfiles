local HEADPHONE_VOL_SOUNDID_ON = 65
local HEADPHONE_VOL_SOUNDID_OFF = 0
local SOUNDID_DEFAULT_VOL = 50
local HP_NAME = "External Headphones"
local SID_NAME = "SoundID Reference"

local function findHeadphones()
  -- Try direct lookup first
  local hp = hs.audiodevice.findOutputByName(HP_NAME)
  if hp then return hp end

  -- Fallback: iterate all output devices
  for _, dev in ipairs(hs.audiodevice.allOutputDevices()) do
    if dev:name() == HP_NAME then
      return dev
    end
  end

  -- Log what we actually see
  local names = {}
  for _, dev in ipairs(hs.audiodevice.allOutputDevices()) do
    table.insert(names, dev:name() .. "=" .. tostring(dev:volume()))
  end
  print("[audio_switcher] External Headphones NOT found. Devices: " .. table.concat(names, ", "))
  return nil
end

local function setSoundIDVolume(vol)
  local sid = hs.audiodevice.findOutputByName(SID_NAME)
    or hs.audiodevice.findDeviceByName(SID_NAME)
  if sid then
    sid:setVolume(vol)
    print("[audio_switcher] Set " .. SID_NAME .. " volume -> " .. vol)
  end
end

local function setHeadphoneVolume(vol)
  local hp = findHeadphones()
  if hp then
    hp:setVolume(vol)
    print("[audio_switcher] Set " .. HP_NAME .. " volume -> " .. vol)
  else
    print("[audio_switcher] Cannot set volume, device not found")
  end
end

-- Repeatedly set volume to beat SoundID's own init which resets it
local function forceHeadphoneVolume(vol, attempts, interval)
  attempts = attempts or 5
  interval = interval or 1
  for i = 0, attempts - 1 do
    hs.timer.doAfter(i * interval, function()
      setHeadphoneVolume(vol)
    end)
  end
end

local function checkAudioDeviceState()
  local hp = findHeadphones()

  if hp then
    local out = hs.audiodevice.defaultOutputDevice()
    if out and out:name() == HP_NAME then
      hs.application.launchOrFocus("SoundID Reference")

      local sid = hs.audiodevice.findOutputByName("SoundID Reference")
        or hs.audiodevice.findDeviceByName("SoundID Reference")
      if sid then
        sid:setDefaultOutputDevice()
        sid:setVolume(SOUNDID_DEFAULT_VOL)
      end

      -- Set headphone volume after SoundID takes over
      forceHeadphoneVolume(HEADPHONE_VOL_SOUNDID_ON)
    end
  else
    local sidApp = hs.application.find("SoundID Reference")
    if sidApp then
      sidApp:kill9()
    else
      hs.execute("pkill -f 'SoundID Reference.app'")
    end
  end
end

-- Watch SoundID app launch/terminate to control headphone volume
local soundidWatcher = hs.application.watcher.new(function(appName, event, app)
  if appName == "SoundID Reference" then
    if event == hs.application.watcher.launched then
      forceHeadphoneVolume(HEADPHONE_VOL_SOUNDID_ON, 8, 1)
      hs.timer.doAfter(3, function() setSoundIDVolume(SOUNDID_DEFAULT_VOL) end)
    elseif event == hs.application.watcher.terminated then
      setHeadphoneVolume(HEADPHONE_VOL_SOUNDID_OFF)
    end
  end
end)

-- Set initial headphone volume based on current SoundID state
local function initHeadphoneVolume()
  local sidApp = hs.application.find("SoundID Reference")
  if sidApp then
    forceHeadphoneVolume(HEADPHONE_VOL_SOUNDID_ON)
    setSoundIDVolume(SOUNDID_DEFAULT_VOL)
  else
    setHeadphoneVolume(HEADPHONE_VOL_SOUNDID_OFF)
  end
end

local function audioDeviceChanged(event)
  if event == "dev#" then
    hs.timer.doAfter(1, checkAudioDeviceState)
  end
end

checkAudioDeviceState()
initHeadphoneVolume()

hs.audiodevice.watcher.setCallback(audioDeviceChanged)
hs.audiodevice.watcher.start()
soundidWatcher:start()

print("[audio_switcher] Loaded. Listing output devices:")
for _, dev in ipairs(hs.audiodevice.allOutputDevices()) do
  print("  -> " .. dev:name() .. " vol=" .. tostring(dev:volume()))
end
