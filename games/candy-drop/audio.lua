-- audio.lua: Synthesized gentle sounds and princess voice bank for Candy Drop

local AudioLibrary = require("assets.audio.audio_library")
local Audio = {}

local function makeLaneSound()
  local rate = 44100
  local duration = 0.11
  local samples = math.floor(rate * duration)
  local data = love.sound.newSoundData(samples, rate, 16, 1)
  local phase = 0
  for i = 0, samples - 1 do
    local t = i / rate
    local p = t / duration
    local freq = 440 + 220 * p
    phase = phase + 2 * math.pi * freq / rate
    local env = math.sin(p * math.pi) * 0.24
    data:setSample(i, math.max(-1, math.min(1, math.sin(phase) * env)))
  end
  return love.audio.newSource(data, "static")
end

local function makeDropSound()
  local rate = 44100
  local duration = 0.20
  local samples = math.floor(rate * duration)
  local data = love.sound.newSoundData(samples, rate, 16, 1)
  local phase = 0
  for i = 0, samples - 1 do
    local t = i / rate
    local p = t / duration
    local freq = 680 - 300 * p
    phase = phase + 2 * math.pi * freq / rate
    local env = math.sin(p * math.pi) * 0.26
    local w = math.sin(phase) * 0.78 + math.sin(phase * 2) * 0.16
    data:setSample(i, math.max(-1, math.min(1, w * env)))
  end
  return love.audio.newSource(data, "static")
end

local function makeSquishSound()
  local rate = 44100
  local duration = 0.14
  local samples = math.floor(rate * duration)
  local data = love.sound.newSoundData(samples, rate, 16, 1)
  local phase = 0
  for i = 0, samples - 1 do
    local t = i / rate
    local p = t / duration
    local freq = 260 + 210 * math.sin(p * math.pi)
    phase = phase + 2 * math.pi * freq / rate
    local env = math.min(1, t / 0.008) * math.exp(-p * 4.5)
    local w = (math.sin(phase) * 0.8 + math.sin(phase * 2) * 0.2) * 0.30 * env
    data:setSample(i, math.max(-1, math.min(1, w)))
  end
  return love.audio.newSource(data, "static")
end

local function makeBoingSound()
  local rate = 44100
  local duration = 0.26
  local samples = math.floor(rate * duration)
  local data = love.sound.newSoundData(samples, rate, 16, 1)
  local phase = 0
  for i = 0, samples - 1 do
    local t = i / rate
    local p = t / duration
    local freq = 250 + 210 * math.sin(p * math.pi * 2.5) * (1 - p * 0.5) + 110 * p
    phase = phase + 2 * math.pi * freq / rate
    local env = math.min(1, t / 0.01) * math.exp(-p * 3.8)
    local w = (math.sin(phase) * 0.75 + math.sin(phase * 2) * 0.25) * 0.30 * env
    data:setSample(i, math.max(-1, math.min(1, w)))
  end
  return love.audio.newSource(data, "static")
end

local function makePopNote(freq)
  local rate = 44100
  local duration = 0.38
  local samples = math.floor(rate * duration)
  local data = love.sound.newSoundData(samples, rate, 16, 1)
  local shimmerFreq = freq * 1.5
  local octaveFreq = freq * 2.0
  for i = 0, samples - 1 do
    local t = i / rate
    local attack = math.min(1, t / 0.006)
    local env = attack * math.exp(-t * 5.0)
    local bell = (math.sin(2 * math.pi * freq * t)
      + 0.30 * math.sin(2 * math.pi * octaveFreq * t) * math.exp(-t * 8)) * 0.44 * env
    local twinkle = 0
    if t >= 0.05 then
      local lt = t - 0.05
      local tEnv = math.min(1, lt / 0.006) * math.exp(-lt * 6.5)
      twinkle = (math.sin(2 * math.pi * shimmerFreq * t)
        + 0.22 * math.sin(2 * math.pi * octaveFreq * t)) * 0.30 * tEnv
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
  Audio.lane = makeLaneSound()
  Audio.lane:setVolume(0.18)

  Audio.drop = makeDropSound()
  Audio.drop:setVolume(0.20)

  Audio.squish = makeSquishSound()
  Audio.squish:setVolume(0.22)

  Audio.boing = makeBoingSound()
  Audio.boing:setVolume(0.24)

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
  Audio.popNotes = {}
  for i, f in ipairs(scaleFreqs) do
    Audio.popNotes[i] = makePopNote(f)
    Audio.popNotes[i]:setVolume(0.24)
  end

  Audio.rainbowBurst = makeArpeggioSound({
    { t0 = 0.00, freq = 523.25 },
    { t0 = 0.05, freq = 659.25 },
    { t0 = 0.10, freq = 783.99 },
    { t0 = 0.15, freq = 1046.50 },
    { t0 = 0.21, freq = 1318.51 },
    { t0 = 0.27, freq = 1567.98 },
  }, 0.80, 4.8, 0.22)
  Audio.rainbowBurst:setVolume(0.26)

  Audio.start = makeArpeggioSound({
    { t0 = 0.00, freq = 523.25 },
    { t0 = 0.08, freq = 659.25 },
    { t0 = 0.16, freq = 783.99 },
    { t0 = 0.24, freq = 1046.50 },
  }, 0.72, 5.5, 0.22)
  Audio.start:setVolume(0.26)

  Audio.fanfare = makeArpeggioSound({
    { t0 = 0.00, freq = 523.25 },
    { t0 = 0.10, freq = 659.25 },
    { t0 = 0.20, freq = 783.99 },
    { t0 = 0.30, freq = 1046.50 },
    { t0 = 0.42, freq = 1318.51 },
    { t0 = 0.54, freq = 1567.98 },
  }, 1.05, 4.0, 0.22)
  Audio.fanfare:setVolume(0.28)

  AudioLibrary.load("girl")
end

function Audio.play(snd)
  if snd then
    snd:stop()
    snd:play()
  end
end

function Audio.playLane()
  Audio.play(Audio.lane)
end

function Audio.playDrop()
  Audio.play(Audio.drop)
end

function Audio.playSquish()
  Audio.play(Audio.squish)
end

function Audio.playBoing()
  Audio.play(Audio.boing)
  if love.math.random() < 0.70 then
    AudioLibrary.play("girl", { "giggle", "action" })
  end
end

function Audio.playPop(count, isRainbow, isChain)
  if isRainbow then
    Audio.play(Audio.rainbowBurst)
    AudioLibrary.play("girl", { "magic", "joy" })
    return
  end
  if Audio.popNotes and #Audio.popNotes > 0 then
    local idx = ((math.max(1, count) - 1) % #Audio.popNotes) + 1
    Audio.play(Audio.popNotes[idx])
  end
  if isChain then
    AudioLibrary.play("girl", { "magic", "joy" })
  elseif love.math.random() < 0.60 then
    AudioLibrary.play("girl", "food")
  else
    AudioLibrary.play("girl", { "joy", "cute" })
  end
end

function Audio.playWin()
  Audio.play(Audio.fanfare)
  AudioLibrary.play("girl", "celebration")
end

return Audio
