-- audio.lua: Synthesized gentle claw sounds and princess voice bank for Plushie Claw

local AudioLibrary = require("assets.audio.audio_library")
local Audio = {}

local function makeTone(freqStart, freqEnd, duration, amp, harmonic)
  local rate = 44100
  local samples = math.floor(rate * duration)
  local data = love.sound.newSoundData(samples, rate, 16, 1)
  local phase = 0
  local h = harmonic or 0.22
  for i = 0, samples - 1 do
    local t = i / rate
    local p = t / duration
    local freq = freqStart + (freqEnd - freqStart) * p
    phase = phase + 2 * math.pi * freq / rate
    local attack = math.min(1, t / 0.008)
    local env = attack * math.exp(-p * 4.0)
    local wave = (math.sin(phase) + h * math.sin(phase * 2.0)) * amp * env
    data:setSample(i, math.max(-1, math.min(1, wave)))
  end
  return love.audio.newSource(data, "static")
end

local function makeClickSound()
  local rate = 44100
  local duration = 0.08
  local samples = math.floor(rate * duration)
  local data = love.sound.newSoundData(samples, rate, 16, 1)
  for i = 0, samples - 1 do
    local t = i / rate
    local env = math.min(1, t / 0.003) * math.exp(-t * 52)
    local wave = (math.sin(2 * math.pi * 620 * t) * 0.6
      + math.sin(2 * math.pi * 1240 * t) * 0.4) * 0.28 * env
    data:setSample(i, math.max(-1, math.min(1, wave)))
  end
  return love.audio.newSource(data, "static")
end

local function makeWhirrSound()
  -- Soft, gentle music-box motor hum (loopable)
  local rate = 44100
  local duration = 0.25
  local samples = math.floor(rate * duration)
  local data = love.sound.newSoundData(samples, rate, 16, 1)
  for i = 0, samples - 1 do
    local t = i / rate
    local wave = (math.sin(2 * math.pi * 180 * t) * 0.55
      + math.sin(2 * math.pi * 360 * t) * 0.25
      + math.sin(2 * math.pi * 24 * t) * 0.12) * 0.16
    data:setSample(i, math.max(-1, math.min(1, wave)))
  end
  local src = love.audio.newSource(data, "static")
  src:setLooping(true)
  return src
end

local function makeArpeggioSound(notes, duration, decayRate, amp)
  local rate = 44100
  local samples = math.floor(rate * duration)
  local data = love.sound.newSoundData(samples, rate, 16, 1)
  for i = 0, samples - 1 do
    local t = i / rate
    local sample = 0
    for _, n in ipairs(notes) do
      if t >= n.t0 then
        local lt = t - n.t0
        local env = math.min(1, lt / 0.01) * math.exp(-lt * decayRate)
        sample = sample + (math.sin(2 * math.pi * n.freq * t)
          + 0.22 * math.sin(2 * math.pi * n.freq * 2 * t)) * amp * env
      end
    end
    data:setSample(i, math.max(-1, math.min(1, sample)))
  end
  return love.audio.newSource(data, "static")
end

local function loadVoices(paths)
  local list = {}
  for _, p in ipairs(paths) do
    if love.filesystem.getInfo(p) then
      local ok, src = pcall(love.audio.newSource, p, "static")
      if ok and src then
        src:setVolume(1.0)
        table.insert(list, src)
      end
    end
  end
  return list
end

function Audio.load()
  Audio.whirr = makeWhirrSound()
  Audio.whirr:setVolume(0.16)

  Audio.click = makeClickSound()
  Audio.click:setVolume(0.24)

  Audio.lockChime = makeArpeggioSound({
    { freq = 659.25, t0 = 0.00 },
    { freq = 880.00, t0 = 0.07 },
  }, 0.34, 6.0, 0.22)
  Audio.lockChime:setVolume(0.24)

  Audio.dropStart = makeTone(520, 320, 0.20, 0.24, 0.20)
  Audio.dropStart:setVolume(0.22)

  Audio.bloop = makeTone(310, 560, 0.18, 0.26, 0.18)
  Audio.bloop:setVolume(0.24)

  -- Rising pentatonic plushie catch chimes
  local scale = { 523.25, 587.33, 659.25, 783.99, 880.00, 1046.50 }
  Audio.catchNotes = {}
  for _, f in ipairs(scale) do
    local s = makeArpeggioSound({
      { freq = f, t0 = 0.00 },
      { freq = f * 1.25, t0 = 0.07 },
      { freq = f * 1.5, t0 = 0.14 },
    }, 0.45, 5.2, 0.24)
    s:setVolume(0.26)
    table.insert(Audio.catchNotes, s)
  end

  Audio.start = makeArpeggioSound({
    { freq = 523.25, t0 = 0.00 },
    { freq = 659.25, t0 = 0.09 },
    { freq = 783.99, t0 = 0.18 },
    { freq = 1046.50, t0 = 0.27 },
  }, 0.72, 4.0, 0.22)
  Audio.start:setVolume(0.24)

  Audio.fanfare = makeArpeggioSound({
    { freq = 523.25, t0 = 0.00 },
    { freq = 659.25, t0 = 0.10 },
    { freq = 783.99, t0 = 0.20 },
    { freq = 1046.50, t0 = 0.30 },
    { freq = 880.00, t0 = 0.42 },
    { freq = 1046.50, t0 = 0.54 },
  }, 1.15, 3.2, 0.24)
  Audio.fanfare:setVolume(0.26)

  AudioLibrary.load("girl")
  Audio.catchIndex = 0
end

function Audio.play(src)
  if not src then return end
  src:stop()
  src:play()
end

function Audio.setWhirr(active)
  if not Audio.whirr then return end
  if active then
    if not Audio.whirr:isPlaying() then
      Audio.whirr:play()
    end
  else
    if Audio.whirr:isPlaying() then
      Audio.whirr:stop()
    end
  end
end

function Audio.playCatch(audioCatchCount)
  if Audio.catchNotes and #Audio.catchNotes > 0 then
    Audio.catchIndex = ((audioCatchCount or 1) - 1) % #Audio.catchNotes + 1
    Audio.play(Audio.catchNotes[Audio.catchIndex])
  end
  AudioLibrary.play("girl", { "cute", "magic", "action", "giggle" })
end

function Audio.playWin()
  Audio.setWhirr(false)
  Audio.play(Audio.fanfare)
  AudioLibrary.play("girl", "celebration")
end

return Audio
