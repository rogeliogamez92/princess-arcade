-- Procedural audio & voice bank for Star Pop (R36H)
-- Gentle wand sparkles, pentatonic star pops, bonus unicorn chime, intro & fanfare
local AudioLibrary = require("assets.audio.audio_library")
local Audio = {}

local popSounds = {}
local shootSound = nil
local bonusSound = nil
local bounceSound = nil
local startSound = nil
local fanfareSound = nil

local reactionVoices = {}
local winVoices = {}
local lastVoiceIdx = 0
local lastWinIdx = 0

local function makePopSound(baseFreq)
  local rate = 44100
  local duration = 0.24
  local samples = math.floor(rate * duration)
  local data = love.sound.newSoundData(samples, rate, 16, 1)
  local phase = 0
  for i = 0, samples - 1 do
    local t = i / rate
    local sweep = baseFreq * (0.72 + 0.56 * math.min(1, t / 0.05))
    phase = phase + (2 * math.pi * sweep) / rate
    local popEnv = math.min(1, t / 0.004) * math.exp(-t * 20)
    local bloop = math.sin(phase) * 0.30 * popEnv
    local bellEnv = math.min(1, t / 0.008) * math.exp(-t * 10)
    local bell = (math.sin(2 * math.pi * baseFreq * t) + 0.24 * math.sin(2 * math.pi * baseFreq * 2 * t)) * 0.24 * bellEnv
    data:setSample(i, math.max(-1, math.min(1, bloop + bell)))
  end
  return love.audio.newSource(data, "static")
end

local function makeShootSound()
  local rate = 44100
  local duration = 0.16
  local samples = math.floor(rate * duration)
  local data = love.sound.newSoundData(samples, rate, 16, 1)
  local phase = 0
  for i = 0, samples - 1 do
    local t = i / rate
    local freq = 660 + 520 * (t / duration)
    phase = phase + (2 * math.pi * freq) / rate
    local env = math.min(1, t / 0.006) * math.exp(-t * 18)
    local sample = (math.sin(phase) * 0.26 + math.sin(phase * 2) * 0.08) * env
    data:setSample(i, math.max(-1, math.min(1, sample)))
  end
  return love.audio.newSource(data, "static")
end

local function makeBonusSound()
  local rate = 44100
  local duration = 0.54
  local samples = math.floor(rate * duration)
  local data = love.sound.newSoundData(samples, rate, 16, 1)
  local notes = {
    { t0 = 0.00, freq = 659.25 },
    { t0 = 0.055, freq = 783.99 },
    { t0 = 0.11, freq = 1046.50 },
    { t0 = 0.165, freq = 1318.51 },
    { t0 = 0.22, freq = 1567.98 },
  }
  for i = 0, samples - 1 do
    local t = i / rate
    local sample = 0
    for _, n in ipairs(notes) do
      if t >= n.t0 then
        local lt = t - n.t0
        local env = math.min(1, lt / 0.006) * math.exp(-lt * 8.5)
        sample = sample + (math.sin(2 * math.pi * n.freq * t) + 0.22 * math.sin(2 * math.pi * n.freq * 2 * t)) * 0.20 * env
      end
    end
    data:setSample(i, math.max(-1, math.min(1, sample)))
  end
  return love.audio.newSource(data, "static")
end

local function makeBounceSound()
  local rate = 44100
  local duration = 0.26
  local samples = math.floor(rate * duration)
  local data = love.sound.newSoundData(samples, rate, 16, 1)
  local phase = 0
  for i = 0, samples - 1 do
    local t = i / rate
    local freq = 340 + 280 * math.sin(math.pi * math.min(1, t / 0.22))
    phase = phase + (2 * math.pi * freq) / rate
    local env = math.min(1, t / 0.01) * math.exp(-t * 10)
    data:setSample(i, math.max(-1, math.min(1, math.sin(phase) * 0.28 * env)))
  end
  return love.audio.newSource(data, "static")
end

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
        sample = sample + (math.sin(2 * math.pi * n.freq * t) + 0.20 * math.sin(2 * math.pi * n.freq * 2 * t)) * 0.24 * env
      end
    end
    data:setSample(i, math.max(-1, math.min(1, sample)))
  end
  return love.audio.newSource(data, "static")
end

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
        sample = sample + (math.sin(2 * math.pi * n.freq * t) + 0.22 * math.sin(2 * math.pi * n.freq * 2 * t)) * 0.18 * env
      end
    end
    data:setSample(i, math.max(-1, math.min(1, sample)))
  end
  return love.audio.newSource(data, "static")
end

local function loadVoice(filename)
  local ok, src = pcall(love.audio.newSource, filename, "static")
  if ok and src then
    src:setVolume(1.0)
    src:setPitch(1.0)
    return src
  end
  return nil
end

local function playReactionVoice()
  AudioLibrary.play("girl", { "cute", "magic", "action", "giggle" })
end

function Audio.load()
  local pentatonic = { 523.25, 587.33, 659.25, 783.99, 880.00 }
  popSounds = {}
  for i, f in ipairs(pentatonic) do
    popSounds[i] = makePopSound(f)
    popSounds[i]:setVolume(0.24)
  end

  shootSound = makeShootSound()
  if shootSound then shootSound:setVolume(0.18) end

  bonusSound = makeBonusSound()
  if bonusSound then bonusSound:setVolume(0.25) end

  bounceSound = makeBounceSound()
  if bounceSound then bounceSound:setVolume(0.20) end

  startSound = makeStartSound()
  if startSound then startSound:setVolume(0.26) end

  fanfareSound = makeFanfareSound()
  if fanfareSound then fanfareSound:setVolume(0.24) end

  AudioLibrary.load("girl")
end

function Audio.playShoot()
  if shootSound then
    shootSound:stop()
    shootSound:setPitch(0.95 + math.random() * 0.10)
    shootSound:play()
  end
end

function Audio.playPop(popCount, isBonus)
  if isBonus and bonusSound then
    bonusSound:stop()
    bonusSound:play()
    playReactionVoice()
    return
  end

  if #popSounds > 0 then
    local idx = ((popCount or 1) - 1) % #popSounds + 1
    local s = popSounds[idx]
    s:stop()
    s:setPitch(0.97 + math.random() * 0.06)
    s:play()
  end

  -- Play a cheerful voice clip frequently (every 2nd pop or on first pop)
  if popCount == 1 or (popCount % 2 == 0) then
    playReactionVoice()
  end
end

function Audio.playBounce()
  if bounceSound then
    bounceSound:stop()
    bounceSound:play()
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
