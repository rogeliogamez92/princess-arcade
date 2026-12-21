-- audio.lua: Synthesized gentle sounds and princess voice bank for Royal Cruise

local AudioLibrary = require("assets.audio.audio_library")
local Audio = {}

local function makeHornSound()
  -- Cheerful two-tone "beep-beep!" musical car horn
  local rate = 44100
  local duration = 0.34
  local samples = math.floor(rate * duration)
  local data = love.sound.newSoundData(samples, rate, 16, 1)
  for i = 0, samples - 1 do
    local t = i / rate
    local sample = 0
    -- First beep: 0.00 - 0.12s (G5 + B5 warm chord)
    if t < 0.12 then
      local p = t / 0.12
      local env = math.sin(math.min(1, p / 0.15) * math.pi * 0.5) * math.sin(math.min(1, (1 - p) / 0.2) * math.pi * 0.5)
      local w = math.sin(2 * math.pi * 783.99 * t) * 0.6
        + math.sin(2 * math.pi * 987.77 * t) * 0.35
        + math.sin(2 * math.pi * 1567.98 * t) * 0.12
      sample = sample + w * 0.34 * env
    end
    -- Second beep: 0.16 - 0.32s (C6 + E6 brighter chord)
    if t >= 0.16 and t < 0.32 then
      local lt = t - 0.16
      local p = lt / 0.16
      local env = math.sin(math.min(1, p / 0.15) * math.pi * 0.5) * math.sin(math.min(1, (1 - p) / 0.25) * math.pi * 0.5)
      local w = math.sin(2 * math.pi * 1046.50 * lt) * 0.6
        + math.sin(2 * math.pi * 1318.51 * lt) * 0.35
        + math.sin(2 * math.pi * 2093.00 * lt) * 0.10
      sample = sample + w * 0.36 * env
    end
    data:setSample(i, math.max(-1, math.min(1, sample)))
  end
  return love.audio.newSource(data, "static")
end

local function makeLaneSound()
  -- Soft silky steering whoosh
  local rate = 44100
  local duration = 0.12
  local samples = math.floor(rate * duration)
  local data = love.sound.newSoundData(samples, rate, 16, 1)
  local phase = 0
  for i = 0, samples - 1 do
    local t = i / rate
    local p = t / duration
    local freq = 420 + 210 * p
    phase = phase + 2 * math.pi * freq / rate
    local env = math.sin(p * math.pi) * 0.24
    data:setSample(i, math.max(-1, math.min(1, math.sin(phase) * env)))
  end
  return love.audio.newSource(data, "static")
end

local function makeBoingSound()
  -- Silly soft rubbery boing for no-fail bump
  local rate = 44100
  local duration = 0.28
  local samples = math.floor(rate * duration)
  local data = love.sound.newSoundData(samples, rate, 16, 1)
  local phase = 0
  for i = 0, samples - 1 do
    local t = i / rate
    local p = t / duration
    local freq = 260 + 220 * math.sin(p * math.pi * 2.5) * (1 - p * 0.5) + 120 * p
    phase = phase + 2 * math.pi * freq / rate
    local env = math.min(1, t / 0.01) * math.exp(-p * 3.8)
    local wave = (math.sin(phase) * 0.75 + math.sin(phase * 2) * 0.25) * 0.32 * env
    data:setSample(i, math.max(-1, math.min(1, wave)))
  end
  return love.audio.newSource(data, "static")
end

local function makeCollectNote(freq)
  -- Sparkling pentatonic chime for collectibles 1..10
  local rate = 44100
  local duration = 0.36
  local samples = math.floor(rate * duration)
  local data = love.sound.newSoundData(samples, rate, 16, 1)
  local shimmerFreq = freq * 1.5
  local octaveFreq = freq * 2.0
  for i = 0, samples - 1 do
    local t = i / rate
    local attack = math.min(1, t / 0.008)
    local env = attack * math.exp(-t * 5.2)
    local bell = (math.sin(2 * math.pi * freq * t)
      + 0.30 * math.sin(2 * math.pi * octaveFreq * t) * math.exp(-t * 8)) * 0.44 * env
    local twinkle = 0
    if t >= 0.055 then
      local lt = t - 0.055
      local tEnv = math.min(1, lt / 0.006) * math.exp(-lt * 6.8)
      twinkle = (math.sin(2 * math.pi * shimmerFreq * t)
        + 0.20 * math.sin(2 * math.pi * octaveFreq * t)) * 0.30 * tEnv
    end
    data:setSample(i, math.max(-1, math.min(1, bell + twinkle)))
  end
  return love.audio.newSource(data, "static")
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

function Audio.load()
  Audio.horn = makeHornSound()
  Audio.horn:setVolume(0.42)

  Audio.lane = makeLaneSound()
  Audio.lane:setVolume(0.18)

  Audio.boing = makeBoingSound()
  Audio.boing:setVolume(0.24)

  -- Ascending C Major Pentatonic chimes for collectibles 1..10
  local scaleFreqs = {
    523.25,  -- C5
    587.33,  -- D5
    659.25,  -- E5
    783.99,  -- G5
    880.00,  -- A5
    1046.50, -- C6
    1174.66, -- D6
    1318.51, -- E6
    1567.98, -- G6
    1760.00, -- A6
  }
  Audio.collectNotes = {}
  for i, f in ipairs(scaleFreqs) do
    Audio.collectNotes[i] = makeCollectNote(f)
    Audio.collectNotes[i]:setVolume(0.22)
  end

  Audio.start = makeArpeggioSound({
    { t0 = 0.00, freq = 523.25 },
    { t0 = 0.08, freq = 659.25 },
    { t0 = 0.16, freq = 783.99 },
    { t0 = 0.24, freq = 1046.50 },
  }, 0.72, 5.5, 0.22)
  Audio.start:setVolume(0.28)

  Audio.fanfare = makeArpeggioSound({
    { t0 = 0.00, freq = 523.25 },
    { t0 = 0.10, freq = 659.25 },
    { t0 = 0.20, freq = 783.99 },
    { t0 = 0.30, freq = 1046.50 },
    { t0 = 0.42, freq = 1318.51 },
    { t0 = 0.54, freq = 1567.98 },
  }, 1.05, 4.0, 0.22)
  Audio.fanfare:setVolume(0.28)

  local function loadVoiceList(files)
    local list = {}
    for _, path in ipairs(files) do
      if love.filesystem.getInfo(path) then
        local src = love.audio.newSource(path, "static")
        src:setPitch(1.0)
        src:setVolume(1.0)
        table.insert(list, src)
      end
    end
    return list
  end

  AudioLibrary.load("girl")
end

function Audio.play(snd)
  if snd then
    snd:stop()
    snd:play()
  end
end

function Audio.playCollect(count, kind)
  if Audio.collectNotes and #Audio.collectNotes > 0 then
    local idx = ((count - 1) % #Audio.collectNotes) + 1
    Audio.play(Audio.collectNotes[idx])
  end
  if kind == "cupcake" or kind == "icecream" then
    if love.math.random() < 0.72 then
      AudioLibrary.play("girl", "food")
    else
      AudioLibrary.play("girl", { "joy", "action" })
    end
  elseif kind == "rose" or kind == "tulip" or kind == "butterfly" or kind == "crown" then
    if love.math.random() < 0.72 then
      AudioLibrary.play("girl", { "cute", "magic" })
    else
      AudioLibrary.play("girl", { "joy", "action" })
    end
  else
    AudioLibrary.play("girl", { "joy", "action", "magic" })
  end
end

function Audio.playHorn()
  Audio.play(Audio.horn)
end

function Audio.playBoing()
  Audio.play(Audio.boing)
  if love.math.random() < 0.75 then
    AudioLibrary.play("girl", { "giggle", "action" })
  end
end

function Audio.playWin()
  Audio.play(Audio.fanfare)
  AudioLibrary.play("girl", "celebration")
end

return Audio
