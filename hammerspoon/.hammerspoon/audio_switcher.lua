local function checkAudioDeviceState()
  local hp = hs.audiodevice.findDeviceByName("External Headphones")
  
  if hp then
    local out = hs.audiodevice.defaultOutputDevice()
    if out and out:name() == "External Headphones" then
      hs.application.launchOrFocus("SoundID Reference")
      hp:setVolume(75)
      
      local sid = hs.audiodevice.findDeviceByName("SoundID Reference")
      if sid then
        sid:setDefaultOutputDevice()
        sid:setVolume(50)
      end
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

local function audioDeviceChanged(event)
  if event == "dev#" then
    hs.timer.doAfter(1, checkAudioDeviceState)
  end
end

checkAudioDeviceState()

hs.audiodevice.watcher.setCallback(audioDeviceChanged)
hs.audiodevice.watcher.start()
