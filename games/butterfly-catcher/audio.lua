-- Procedural audio for Butterfly Catcher (R36H)
-- Soft net whoosh, butterfly chime, fairy twinkle, rainbow catch, intro arpeggio, level-up fanfare
local AudioLibrary = require("assets.audio.audio_library")
local Audio = {}

local whooshSound = nil
local catchChimes = {}
local fairySound = nil
local rainbowSound = nil
local surpriseSound = nil
local startSound = nil
local fanfareSound = nil
local rareVoices = {}
local winVoices = {}
local lastVoiceIdx = 0
local lastWinIdx = 0

local function makeWhooshSound()
  local rate = 44100
  local duration = 0.22
  local samples = math.floor(rate * duration)
  local data = love.sound.newSoundData(samples, rate, 16, 1)
  local noiseState = 0
  for i = 0, samples - 1 do
    local t = i / rate
    local progress = t / duration
    -- Soft airy whoosh + gentle rising sparkle tone
    local env = math.sin(math.pi * progress) ^ 1.3
    local rawNoise = (math.random() * 2 - 1)
    noiseState = noiseState * 0.82 + rawNoise * 0.18
    local freq = 420 + 520 * progress
    local twinkle = math.sin(2 * math.pi * freq * t) * 0.14
    local sample = (noiseState * 0.28 + twinkle) * env
    data:setSample(i, math.max(-1, math.min(1, sample)))
  end
  return love.audio.newSource(data, "static")
end

local function makeCatchChime(baseFreq)
  local rate = 44100
  local duration = 0.30
  local samples = math.floor(rate * duration)
  local data = love.sound.newSoundData(samples, rate, 16, 1)
  local f1 = baseFreq
  local f2 = baseFreq * 1.25 -- major third up
  for i = 0, samples - 1 do
    local t = i / rate
    local sample = 0
    -- First note
    local env1 = math.min(1, t / 0.008) * math.exp(-t * 10)
    sample = sample + (math.sin(2 * math.pi * f1 * t) + 0.25 * math.sin(2 * math.pi * f1 * 2 * t)) * 0.28 * env1
    -- Second note slightly delayed
    if t >= 0.065 then
      local lt = t - 0.065
      local env2 = math.min(1, lt / 0.008) * math.exp(-lt * 9)
      sample = sample + (math.sin(2 * math.pi * f2 * t) + 0.22 * math.sin(2 * math.pi * f2 * 2 * t)) * 0.30 * env2
    end
    data:setSample(i, math.max(-1, math.min(1, sample)))
  end
  return love.audio.newSource(data, "static")
end

local function makeFairySound()
  local rate = 44100
  local duration = 0.48
  local samples = math.floor(rate * duration)
  local data = love.sound.newSoundData(samples, rate, 16, 1)
  local notes = {
    { t0 = 0.00, freq = 1046.50 }, -- C6
    { t0 = 0.06, freq = 1318.51 }, -- E6
    { t0 = 0.12, freq = 1567.98 }, -- G6
    { t0 = 0.18, freq = 2093.00 }, -- C7
  }
  for i = 0, samples - 1 do
    local t = i / rate
    local sample = 0
    for _, n in ipairs(notes) do
      if t >= n.t0 then
        local lt = t - n.t0
        local env = math.min(1, lt / 0.006) * math.exp(-lt * 11)
        sample = sample + math.sin(2 * math.pi * n.freq * t) * 0.24 * env
      end
    end
    data:setSample(i, math.max(-1, math.min(1, sample)))
  end
  return love.audio.newSource(data, "static")
end

local function makeRainbowSound()
  local rate = 44100
  local duration = 0.62
  local samples = math.floor(rate * duration)
  local data = love.sound.newSoundData(samples, rate, 16, 1)
  local notes = {
    { t0 = 0.00, freq = 659.25 },
    { t0 = 0.055, freq = 783.99 },
    { t0 = 0.11, freq = 987.77 },
    { t0 = 0.165, freq = 1174.66 },
    { t0 = 0.22, freq = 1567.98 },
  }
  for i = 0, samples - 1 do
    local t = i / rate
    local sample = 0
    for _, n in ipairs(notes) do
      if t >= n.t0 then
        local lt = t - n.t0
        local env = math.min(1, lt / 0.008) * math.exp(-lt * 7.5)
        sample = sample + (math.sin(2 * math.pi * n.freq * t)
          + 0.28 * math.sin(2 * math.pi * n.freq * 2 * t)) * 0.22 * env
      end
    end
    data:setSample(i, math.max(-1, math.min(1, sample)))
  end
  return love.audio.newSource(data, "static")
end

local function makeSurpriseSound()
  local rate = 44100
  local duration = 0.42
  local samples = math.floor(rate * duration)
  local data = love.sound.newSoundData(samples, rate, 16, 1)
  -- Bright, bubbly 3-note magic bell flourish (G5 -> B5 -> D6 -> G6)
  local notes = {
    { t0 = 0.00, freq = 783.99 },
    { t0 = 0.06, freq = 987.77 },
    { t0 = 0.12, freq = 1174.66 },
    { t0 = 0.19, freq = 1567.98 },
  }
  for i = 0, samples - 1 do
    local t = i / rate
    local sample = 0
    for _, n in ipairs(notes) do
      if t >= n.t0 then
        local lt = t - n.t0
        local env = math.min(1, lt / 0.007) * math.exp(-lt * 9.5)
        sample = sample + (math.sin(2 * math.pi * n.freq * t)
          + 0.25 * math.sin(2 * math.pi * n.freq * 2 * t)) * 0.23 * env
      end
    end
    data:setSample(i, math.max(-1, math.min(1, sample)))
  end
  return love.audio.newSource(data, "static")
end

local function makeStartSound()
  local rate = 44100
  local duration = 0.85
  local samples = math.floor(rate * duration)
  local data = love.sound.newSoundData(samples, rate, 16, 1)
  local notes = {
    { t0 = 0.00, freq = 523.25 },
    { t0 = 0.09, freq = 659.25 },
    { t0 = 0.18, freq = 783.99 },
    { t0 = 0.27, freq = 987.77 },
    { t0 = 0.36, freq = 1046.50 },
  }
  for i = 0, samples - 1 do
    local t = i / rate
    local sample = 0
    for _, n in ipairs(notes) do
      if t >= n.t0 then
        local lt = t - n.t0
        local env = math.min(1, lt / 0.01) * math.exp(-lt * 5.2)
        sample = sample + (math.sin(2 * math.pi * n.freq * t)
          + 0.25 * math.sin(2 * math.pi * n.freq * 2 * t)) * 0.22 * env
      end
    end
    data:setSample(i, math.max(-1, math.min(1, sample)))
  end
  return love.audio.newSource(data, "static")
end

local function makeFanfareSound()
  local rate = 44100
  local duration = 1.45
  local samples = math.floor(rate * duration)
  local data = love.sound.newSoundData(samples, rate, 16, 1)
  local notes = {
    { t0 = 0.00, t1 = 0.16, freq = 523.25 },
    { t0 = 0.16, t1 = 0.32, freq = 659.25 },
    { t0 = 0.32, t1 = 0.48, freq = 783.99 },
    { t0 = 0.48, t1 = 0.72, freq = 1046.50 },
    { t0 = 0.72, t1 = 0.88, freq = 783.99 },
    { t0 = 0.88, t1 = 1.45, freq = 1046.50 },
  }
  for i = 0, samples - 1 do
    local t = i / rate
    local sample = 0
    for _, n in ipairs(notes) do
      if t >= n.t0 and t < n.t1 then
        local lt = t - n.t0
        local env = math.min(1, lt / 0.015) * math.exp(-lt * 3.8)
        sample = (math.sin(2 * math.pi * n.freq * t)
          + 0.35 * math.sin(2 * math.pi * n.freq * 2 * t)
          + 0.15 * math.sin(2 * math.pi * n.freq * 3 * t)) * 0.36 * env
        break
      end
    end
    data:setSample(i, math.max(-1, math.min(1, sample)))
  end
  return love.audio.newSource(data, "static")
end

local function loadVoice(filename, pitch)
  local ok, src = pcall(love.audio.newSource, filename, "static")
  if ok and src then
    src:setPitch(pitch or 1.22)
    return src
  end
  return nil
end

function Audio.load()
  whooshSound = makeWhooshSound()
  if whooshSound then whooshSound:setVolume(0.18) end
  local pentatonic = { 523.25, 587.33, 659.25, 783.99, 880.00 }
  catchChimes = {}
  for i, f in ipairs(pentatonic) do
    catchChimes[i] = makeCatchChime(f)
    catchChimes[i]:setVolume(0.20)
  end
  fairySound = makeFairySound()
  rainbowSound = makeRainbowSound()
  surpriseSound = makeSurpriseSound()
  if fairySound then fairySound:setVolume(0.22) end
  if rainbowSound then rainbowSound:setVolume(0.24) end
  if surpriseSound then surpriseSound:setVolume(0.22) end
  startSound = makeStartSound()
  if startSound then startSound:setVolume(0.28) end
  fanfareSound = makeFanfareSound()
  if fanfareSound then fanfareSound:setVolume(0.24) end

  AudioLibrary.load("girl")
end

local function playRareVoice()
  AudioLibrary.play("girl", { "cute", "magic", "giggle" })
end

function Audio.playWhoosh()
  if whooshSound then
    whooshSound:stop()
    whooshSound:setPitch(0.95 + math.random() * 0.15)
    whooshSound:play()
  end
end

function Audio.playCatch(kind, scoreIndex)
  if kind == "fairy" and fairySound then
    fairySound:stop()
    fairySound:play()
    playRareVoice()
    return
  end
  if (kind == "rainbow" or kind == "pegacorn") and rainbowSound then
    rainbowSound:stop()
    rainbowSound:play()
    playRareVoice()
    return
  end
  if kind ~= "butterfly" and surpriseSound then
    surpriseSound:stop()
    surpriseSound:play()
    playRareVoice()
    return
  end
  if #catchChimes > 0 then
    local idx = ((scoreIndex or 1) - 1) % #catchChimes + 1
    local s = catchChimes[idx]
    s:stop()
    s:play()
  end
end

function Audio.playStart()
  if startSound then
    startSound:stop()
    startSound:play()
  end
end

function Audio.playWin()
  if fanfareSound then
    fanfareSound:stop()
    fanfareSound:play()
  end
  AudioLibrary.play("girl", "celebration")
end

return Audio
