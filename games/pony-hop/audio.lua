-- audio.lua: Synthesized gentle sounds and princess voice bank for Pony Hop

local AudioLibrary = require("assets.audio.audio_library")
local Audio = {}

local function makeJumpSound()
  local rate = 44100
  local duration = 0.22
  local samples = math.floor(rate * duration)
  local data = love.sound.newSoundData(samples, rate, 16, 1)
  local phase = 0
  for i = 0, samples - 1 do
    local t = i / rate
    local p = t / duration
    local freq = 350 + 440 * (1 - (1 - p) * (1 - p))
    phase = phase + 2 * math.pi * freq / rate
    local env = math.sin(math.min(1, p / 0.12) * math.pi * 0.5) * math.exp(-p * 4.2)
    local shimmer = 0.20 * math.sin(phase * 2.0) + 0.10 * math.sin(phase * 3.0)
    local wave = (math.sin(phase) + shimmer) * 0.28
    data:setSample(i, math.max(-1, math.min(1, wave * env)))
  end
  return love.audio.newSource(data, "static")
end

local function makeLaneSound()
  local rate = 44100
  local duration = 0.11
  local samples = math.floor(rate * duration)
  local data = love.sound.newSoundData(samples, rate, 16, 1)
  local phase = 0
  for i = 0, samples - 1 do
    local t = i / rate
    local p = t / duration
    local freq = 480 + 180 * p
    phase = phase + 2 * math.pi * freq / rate
    local env = math.sin(p * math.pi) * 0.22
    data:setSample(i, math.max(-1, math.min(1, math.sin(phase) * env)))
  end
  return love.audio.newSource(data, "static")
end

local function makeTrotSound(pitchMult)
  -- Soft, cozy wooden hoof-clop
  local rate = 44100
  local duration = 0.065
  local samples = math.floor(rate * duration)
  local data = love.sound.newSoundData(samples, rate, 16, 1)
  local f1 = 230 * (pitchMult or 1.0)
  local f2 = 520 * (pitchMult or 1.0)
  for i = 0, samples - 1 do
    local t = i / rate
    local env = math.min(1, t / 0.004) * math.exp(-t * 58)
    local wave = (math.sin(2 * math.pi * f1 * t) * 0.65
      + math.sin(2 * math.pi * f2 * t) * 0.35) * 0.22 * env
    data:setSample(i, math.max(-1, math.min(1, wave)))
  end
  return love.audio.newSource(data, "static")
end

local function makeChompNote(freq)
  -- Crisp carrot crunch + sparkling pentatonic bell
  local rate = 44100
  local duration = 0.38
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
    if t >= 0.06 then
      local lt = t - 0.06
      local tEnv = math.min(1, lt / 0.006) * math.exp(-lt * 6.8)
      twinkle = (math.sin(2 * math.pi * shimmerFreq * t)
        + 0.20 * math.sin(2 * math.pi * octaveFreq * t)) * 0.30 * tEnv
    end
    -- Subtle playful crunch pop in the first 45ms
    local crunch = 0
    if t < 0.045 then
      local cEnv = math.sin((t / 0.045) * math.pi) * 0.14
      crunch = (math.sin(2 * math.pi * 1100 * t) * math.sin(2 * math.pi * 170 * t)) * cEnv
    end
    data:setSample(i, math.max(-1, math.min(1, bell + twinkle + crunch)))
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
  Audio.jump = makeJumpSound()
  Audio.jump:setVolume(0.26)

  Audio.lane = makeLaneSound()
  Audio.lane:setVolume(0.18)

  Audio.trotA = makeTrotSound(1.0)
  Audio.trotA:setVolume(0.18)
  Audio.trotB = makeTrotSound(1.16)
  Audio.trotB:setVolume(0.18)
  Audio.trotToggle = false

  -- Ascending C Major Pentatonic chimes for carrots 1..10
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
  Audio.chompNotes = {}
  for i, f in ipairs(scaleFreqs) do
    Audio.chompNotes[i] = makeChompNote(f)
    Audio.chompNotes[i]:setVolume(0.22)
  end

  Audio.clearJump = makeArpeggioSound({
    { t0 = 0.00, freq = 783.99 },
    { t0 = 0.05, freq = 1046.50 },
    { t0 = 0.10, freq = 1318.51 },
  }, 0.42, 6.5, 0.18)
  Audio.clearJump:setVolume(0.22)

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

function Audio.playTrot()
  Audio.trotToggle = not Audio.trotToggle
  local snd = Audio.trotToggle and Audio.trotA or Audio.trotB
  Audio.play(snd)
end

function Audio.playCarrot(count, isGolden)
  if Audio.chompNotes and #Audio.chompNotes > 0 then
    local idx = ((count - 1) % #Audio.chompNotes) + 1
    Audio.play(Audio.chompNotes[idx])
  end
  if isGolden then
    Audio.play(Audio.clearJump)
    AudioLibrary.play("girl", { "cute", "magic" })
  elseif love.math.random() < 0.65 then
    AudioLibrary.play("girl", "food")
  else
    AudioLibrary.play("girl", { "joy", "giggle" })
  end
end

function Audio.playClearObstacle()
  Audio.play(Audio.clearJump)
  if love.math.random() < 0.45 then
    AudioLibrary.play("girl", { "action", "joy" })
  end
end

function Audio.playWin()
  Audio.play(Audio.fanfare)
  AudioLibrary.play("girl", "celebration")
end

return Audio
