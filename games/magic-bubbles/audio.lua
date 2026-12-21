-- Procedural audio & voice bank for Magic Bubbles (R36H)
-- Bubbly pentatonic pops, wand sparkle wave, special surprise chimes, intro & fanfare
local AudioLibrary = require("assets.audio.audio_library")
local Audio = {}

local popSounds = {}
local wandPool = {}
local wandPoolIdx = 0
local specialSound = nil
local giantSound = nil
local startSound = nil
local fanfareSound = nil

local reactionVoices = {}
local foodVoices = {}
local winVoices = {}
local lastVoiceIdx = 0
local lastFoodIdx = 0
local lastWinIdx = 0

-- Soft, satisfying upward pitch-sweep bubble pop + pentatonic bell harmonic
local function makeBubblePop(baseFreq)
  local rate = 44100
  local duration = 0.22
  local samples = math.floor(rate * duration)
  local data = love.sound.newSoundData(samples, rate, 16, 1)
  local phase = 0
  for i = 0, samples - 1 do
    local t = i / rate
    local progress = t / duration
    -- Quick bubble "bloop" pitch rise in the first 55ms
    local sweep = baseFreq * (0.68 + 0.62 * math.min(1, t / 0.055))
    phase = phase + (2 * math.pi * sweep) / rate
    local popEnv = math.min(1, t / 0.004) * math.exp(-t * 22)
    local bloop = math.sin(phase) * 0.34 * popEnv
    -- Gentle sparkling bell tail on baseFreq
    local bellEnv = math.min(1, t / 0.008) * math.exp(-t * 11)
    local bell = (math.sin(2 * math.pi * baseFreq * t) + 0.22 * math.sin(2 * math.pi * baseFreq * 2 * t)) * 0.22 * bellEnv
    local sample = bloop + bell
    data:setSample(i, math.max(-1, math.min(1, sample)))
  end
  return love.audio.newSource(data, "static")
end

-- Airy magic wand sparkle wave
local function makeWandSound()
  local rate = 44100
  local duration = 0.32
  local samples = math.floor(rate * duration)
  local data = love.sound.newSoundData(samples, rate, 16, 1)
  local notes = {
    { t0 = 0.00, freq = 880.00 },
    { t0 = 0.045, freq = 1046.50 },
    { t0 = 0.09, freq = 1318.51 },
    { t0 = 0.135, freq = 1567.98 },
  }
  local noiseState = 0
  for i = 0, samples - 1 do
    local t = i / rate
    local progress = t / duration
    local env = math.sin(math.pi * progress) ^ 1.2
    local rawNoise = (math.random() * 2 - 1)
    noiseState = noiseState * 0.85 + rawNoise * 0.15
    local sample = noiseState * 0.14 * env
    for _, n in ipairs(notes) do
      if t >= n.t0 then
        local lt = t - n.t0
        local nEnv = math.min(1, lt / 0.006) * math.exp(-lt * 14)
        sample = sample + math.sin(2 * math.pi * n.freq * t) * 0.18 * nEnv
      end
    end
    data:setSample(i, math.max(-1, math.min(1, sample)))
  end
  return love.audio.newSource(data, "static")
end

-- Sparkly fairy arpeggio for surprise bubbles (unicorn, crown, star)
local function makeSpecialSound()
  local rate = 44100
  local duration = 0.50
  local samples = math.floor(rate * duration)
  local data = love.sound.newSoundData(samples, rate, 16, 1)
  local notes = {
    { t0 = 0.00, freq = 783.99 },  -- G5
    { t0 = 0.055, freq = 1046.50 }, -- C6
    { t0 = 0.11, freq = 1318.51 },  -- E6
    { t0 = 0.165, freq = 1567.98 }, -- G6
  }
  for i = 0, samples - 1 do
    local t = i / rate
    local sample = 0
    for _, n in ipairs(notes) do
      if t >= n.t0 then
        local lt = t - n.t0
        local env = math.min(1, lt / 0.006) * math.exp(-lt * 9.5)
        sample = sample + (math.sin(2 * math.pi * n.freq * t)
          + 0.24 * math.sin(2 * math.pi * n.freq * 2 * t)) * 0.22 * env
      end
    end
    data:setSample(i, math.max(-1, math.min(1, sample)))
  end
  return love.audio.newSource(data, "static")
end

-- Shimmering rainbow pop for giant rainbow bubbles
local function makeGiantSound()
  local rate = 44100
  local duration = 0.62
  local samples = math.floor(rate * duration)
  local data = love.sound.newSoundData(samples, rate, 16, 1)
  local notes = {
    { t0 = 0.00, freq = 523.25 },
    { t0 = 0.05, freq = 659.25 },
    { t0 = 0.10, freq = 783.99 },
    { t0 = 0.15, freq = 1046.50 },
    { t0 = 0.20, freq = 1318.51 },
    { t0 = 0.25, freq = 1567.98 },
  }
  for i = 0, samples - 1 do
    local t = i / rate
    local sample = 0
    for _, n in ipairs(notes) do
      if t >= n.t0 then
        local lt = t - n.t0
        local env = math.min(1, lt / 0.008) * math.exp(-lt * 7.5)
        sample = sample + (math.sin(2 * math.pi * n.freq * t)
          + 0.25 * math.sin(2 * math.pi * n.freq * 2 * t)) * 0.20 * env
      end
    end
    data:setSample(i, math.max(-1, math.min(1, sample)))
  end
  return love.audio.newSource(data, "static")
end

-- Gentle intro chime
local function makeStartSound()
  local rate = 44100
  local duration = 0.72
  local samples = math.floor(rate * duration)
  local data = love.sound.newSoundData(samples, rate, 16, 1)
  local notes = {
    { t0 = 0.00, freq = 523.25 },
    { t0 = 0.10, freq = 659.25 },
    { t0 = 0.20, freq = 783.99 },
    { t0 = 0.30, freq = 1046.50 },
  }
  for i = 0, samples - 1 do
    local t = i / rate
    local sample = 0
    for _, n in ipairs(notes) do
      if t >= n.t0 then
        local lt = t - n.t0
        local env = math.min(1, lt / 0.01) * math.exp(-lt * 5.5)
        sample = sample + (math.sin(2 * math.pi * n.freq * t)
          + 0.20 * math.sin(2 * math.pi * n.freq * 2 * t)) * 0.24 * env
      end
    end
    data:setSample(i, math.max(-1, math.min(1, sample)))
  end
  return love.audio.newSource(data, "static")
end

-- Joyful level-up fanfare
local function makeFanfareSound()
  local rate = 44100
  local duration = 1.25
  local samples = math.floor(rate * duration)
  local data = love.sound.newSoundData(samples, rate, 16, 1)
  local notes = {
    { t0 = 0.00, freq = 523.25, dur = 0.16 },
    { t0 = 0.13, freq = 659.25, dur = 0.16 },
    { t0 = 0.26, freq = 783.99, dur = 0.18 },
    { t0 = 0.42, freq = 1046.50, dur = 0.55 },
    { t0 = 0.42, freq = 783.99, dur = 0.55 },
    { t0 = 0.42, freq = 659.25, dur = 0.55 },
  }
  for i = 0, samples - 1 do
    local t = i / rate
    local sample = 0
    for _, n in ipairs(notes) do
      if t >= n.t0 then
        local lt = t - n.t0
        local env = math.min(1, lt / 0.01) * math.exp(-lt * (2.8 / n.dur))
        sample = sample + (math.sin(2 * math.pi * n.freq * t)
          + 0.22 * math.sin(2 * math.pi * n.freq * 2 * t)) * 0.18 * env
      end
    end
    data:setSample(i, math.max(-1, math.min(1, sample)))
  end
  return love.audio.newSource(data, "static")
end

local function playFoodVoice()
  return AudioLibrary.play("girl", "food")
end

local function playReactionVoice()
  AudioLibrary.play("girl", { "cute", "magic", "giggle" })
end

function Audio.load()
  local pentatonic = { 523.25, 587.33, 659.25, 783.99, 880.00 }
  popSounds = {}
  for i, f in ipairs(pentatonic) do
    popSounds[i] = makeBubblePop(f)
    popSounds[i]:setVolume(0.22)
  end

  wandPool = {}
  wandPoolIdx = 0
  local baseWand = makeWandSound()
  if baseWand then
    local pitches = { 0.97, 1.00, 1.03 }
    for i, p in ipairs(pitches) do
      local src = (i == 1) and baseWand or baseWand:clone()
      src:setVolume(0.20)
      src:setPitch(p)
      wandPool[i] = src
    end
  end

  specialSound = makeSpecialSound()
  if specialSound then specialSound:setVolume(0.24) end

  giantSound = makeGiantSound()
  if giantSound then giantSound:setVolume(0.25) end

  startSound = makeStartSound()
  if startSound then startSound:setVolume(0.26) end

  fanfareSound = makeFanfareSound()
  if fanfareSound then fanfareSound:setVolume(0.24) end

  AudioLibrary.load("girl")
end

function Audio.playPop(kind, tier, scoreIndex)
  if tier == "special" and specialSound then
    if specialSound:isPlaying() then specialSound:stop() end
    specialSound:play()
  elseif #popSounds > 0 then
    local idx = ((scoreIndex or 1) - 1) % #popSounds + 1
    local s = popSounds[idx]
    if s:isPlaying() then s:stop() end
    s:play()
  end

  -- Play a cheerful voice clip for every non-empty item!
  if kind == "cupcake" or kind == "candy" or kind == "donut" or kind == "taco" then
    if not playFoodVoice() then
      playReactionVoice()
    end
  elseif kind and kind ~= "empty" then
    playReactionVoice()
  end
end

function Audio.playWand()
  if #wandPool == 0 then return end
  wandPoolIdx = (wandPoolIdx % #wandPool) + 1
  local s = wandPool[wandPoolIdx]
  if not s:isPlaying() then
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
