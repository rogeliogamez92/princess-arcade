-- audio.lua: Synthesized warm, sparkly sounds for Starry Basket

local AudioLibrary = require("assets.audio.audio_library")
local Audio = {}

local function makeSkipSound()
  local rate = 44100
  local duration = 0.22
  local samples = math.floor(rate * duration)
  local data = love.sound.newSoundData(samples, rate, 16, 1)
  local phase = 0
  for i = 0, samples - 1 do
    local t = i / rate
    local p = t / duration
    -- Playful bouncy upward glide + airy fairy-dust shimmer
    local freq = 420 + 460 * (1 - (1 - p) * (1 - p))
    phase = phase + 2 * math.pi * freq / rate
    local env = math.sin(math.min(1, p / 0.14) * math.pi * 0.5) * math.exp(-p * 4.2)
    local shimmer = 0.22 * math.sin(phase * 2.0) + 0.10 * math.sin(phase * 3.0)
    local wave = (math.sin(phase) + shimmer) * 0.28
    data:setSample(i, math.max(-1, math.min(1, wave * env)))
  end
  return love.audio.newSource(data, "static")
end

local function makeSparkleNote(freq)
  local rate = 44100
  local duration = 0.42
  local samples = math.floor(rate * duration)
  local data = love.sound.newSoundData(samples, rate, 16, 1)
  local shimmerFreq = freq * 1.5
  local octaveFreq = freq * 2.0
  for i = 0, samples - 1 do
    local t = i / rate
    local attack = math.min(1, t / 0.008)
    local env = attack * math.exp(-t * 5.0)
    local bell = (math.sin(2 * math.pi * freq * t)
      + 0.32 * math.sin(2 * math.pi * octaveFreq * t) * math.exp(-t * 8)) * 0.48 * env
    local twinkle = 0
    if t >= 0.065 then
      local lt = t - 0.065
      local tEnv = math.min(1, lt / 0.006) * math.exp(-lt * 6.8)
      twinkle = (math.sin(2 * math.pi * shimmerFreq * t)
        + 0.22 * math.sin(2 * math.pi * octaveFreq * t)) * 0.34 * tEnv
    end
    data:setSample(i, math.max(-1, math.min(1, bell + twinkle)))
  end
  return love.audio.newSource(data, "static")
end

local function makePoofSound()
  -- Very soft, gentle stardust puff (zero negative/harsh sound)
  local rate = 44100
  local duration = 0.16
  local samples = math.floor(rate * duration)
  local data = love.sound.newSoundData(samples, rate, 16, 1)
  for i = 0, samples - 1 do
    local t = i / rate
    local env = math.min(1, t / 0.015) * math.exp(-t * 18)
    local sample = (math.sin(2 * math.pi * 880 * t) * 0.12
      + math.sin(2 * math.pi * 1318.5 * t) * 0.08) * env
    data:setSample(i, math.max(-1, math.min(1, sample)))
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
  Audio.skip = makeSkipSound()
  Audio.skip:setVolume(0.28)

  Audio.poof = makePoofSound()
  Audio.poof:setVolume(0.20)

  -- Ascending C Major Pentatonic chimes for catches 1..10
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
  Audio.catchNotes = {}
  for i, f in ipairs(scaleFreqs) do
    Audio.catchNotes[i] = makeSparkleNote(f)
    Audio.catchNotes[i]:setVolume(0.20)
  end

  Audio.rainbowCatch = makeArpeggioSound({
    { t0 = 0.00, freq = 659.25 },
    { t0 = 0.05, freq = 783.99 },
    { t0 = 0.10, freq = 1046.50 },
    { t0 = 0.15, freq = 1318.51 },
    { t0 = 0.21, freq = 1567.98 },
  }, 0.65, 5.2, 0.20)
  Audio.rainbowCatch:setVolume(0.26)

  -- Small magical fairy twinkle for 20% rare surprise catches
  Audio.rareSparkle = makeArpeggioSound({
    { t0 = 0.00, freq = 1174.66 }, -- D6
    { t0 = 0.055, freq = 1567.98 }, -- G6
    { t0 = 0.11, freq = 2093.00 }, -- C7
  }, 0.45, 7.2, 0.16)
  Audio.rareSparkle:setVolume(0.22)

  Audio.start = makeArpeggioSound({
    { t0 = 0.00, freq = 523.25 },
    { t0 = 0.08, freq = 659.25 },
    { t0 = 0.16, freq = 783.99 },
    { t0 = 0.24, freq = 1046.50 },
  }, 0.75, 5.5, 0.22)
  Audio.start:setVolume(0.30)

  Audio.fanfare = makeArpeggioSound({
    { t0 = 0.00, freq = 523.25 },
    { t0 = 0.10, freq = 659.25 },
    { t0 = 0.20, freq = 783.99 },
    { t0 = 0.30, freq = 1046.50 },
    { t0 = 0.42, freq = 1318.51 },
  }, 1.00, 4.0, 0.22)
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

function Audio.playCatch(catchesCount, isRainbow, kind)
  if isRainbow then
    Audio.play(Audio.rainbowCatch)
  elseif Audio.catchNotes and #Audio.catchNotes > 0 then
    local idx = ((catchesCount - 1) % #Audio.catchNotes) + 1
    Audio.play(Audio.catchNotes[idx])
    if kind and kind ~= "star" and Audio.rareSparkle then
      Audio.play(Audio.rareSparkle)
    end
  end

  local isYummyTreat = (kind == "cupcake" or kind == "donut" or kind == "lollipop")
  local isRare = (isRainbow or (kind and kind ~= "star" and not isYummyTreat))
  if isYummyTreat then
    AudioLibrary.play("girl", "food")
  elseif isRare then
    AudioLibrary.play("girl", { "cute", "magic" })
  else
    AudioLibrary.play("girl", { "joy", "action", "giggle" })
  end
end

return Audio
