-- audio.lua: Synthesized gentle sounds and voice clips for Doggie Run

local AudioLibrary = require("assets.audio.audio_library")
local Audio = {}

local function makeKibbleCrunch(freq)
  -- Soft musical kibble crunch + bright pentatonic chime
  local rate = 44100
  local duration = 0.28
  local samples = math.floor(rate * duration)
  local data = love.sound.newSoundData(samples, rate, 16, 1)
  local octave = freq * 2.0
  for i = 0, samples - 1 do
    local t = i / rate
    local attack = math.min(1, t / 0.006)
    local env = attack * math.exp(-t * 7.0)
    local bell = (math.sin(2 * math.pi * freq * t)
      + 0.25 * math.sin(2 * math.pi * octave * t) * math.exp(-t * 10)) * 0.42 * env
    local crunch = 0
    if t < 0.042 then
      local cEnv = math.sin((t / 0.042) * math.pi) * 0.16
      crunch = (math.sin(2 * math.pi * 1250 * t) * math.sin(2 * math.pi * 210 * t)) * cEnv
    end
    data:setSample(i, math.max(-1, math.min(1, bell + crunch)))
  end
  return love.audio.newSource(data, "static")
end

local function makeBigChomp()
  -- Juicy double-chomp + sparkle chord when catching a steak or chicken leg
  local rate = 44100
  local duration = 0.48
  local samples = math.floor(rate * duration)
  local data = love.sound.newSoundData(samples, rate, 16, 1)
  local notes = {
    { t0 = 0.00, freq = 523.25 },
    { t0 = 0.07, freq = 659.25 },
    { t0 = 0.14, freq = 783.99 },
    { t0 = 0.21, freq = 1046.50 },
  }
  for i = 0, samples - 1 do
    local t = i / rate
    local sample = 0
    -- Playful bite pop
    if t < 0.08 then
      local bEnv = math.sin((t / 0.08) * math.pi) * 0.22
      local biteFreq = 320 - 140 * (t / 0.08)
      sample = sample + math.sin(2 * math.pi * biteFreq * t) * bEnv
    end
    for _, n in ipairs(notes) do
      if t >= n.t0 then
        local lt = t - n.t0
        local env = math.min(1, lt / 0.008) * math.exp(-lt * 6.0)
        sample = sample + (math.sin(2 * math.pi * n.freq * t)
          + 0.22 * math.sin(2 * math.pi * n.freq * 2 * t)) * 0.24 * env
      end
    end
    data:setSample(i, math.max(-1, math.min(1, sample)))
  end
  return love.audio.newSource(data, "static")
end

local function makePuppyYip(baseFreq)
  -- Cute, gentle puppy "arf / yip!" with warm formant harmonic
  local rate = 44100
  local duration = 0.20
  local samples = math.floor(rate * duration)
  local data = love.sound.newSoundData(samples, rate, 16, 1)
  local phase = 0
  local f0 = baseFreq or 460
  for i = 0, samples - 1 do
    local t = i / rate
    local p = t / duration
    -- Upward-then-downward happy puppy bark contour
    local freq = f0 + 360 * math.sin(p * math.pi) - 90 * p
    phase = phase + 2 * math.pi * freq / rate
    local env = math.sin(math.min(1, p / 0.14) * math.pi * 0.5) * math.exp(-p * 4.2)
    local wave = (math.sin(phase) * 0.60 + math.sin(phase * 2.0) * 0.28 + math.sin(phase * 3.0) * 0.12)
    data:setSample(i, math.max(-1, math.min(1, wave * env * 0.36)))
  end
  return love.audio.newSource(data, "static")
end

local function makeDoubleYip()
  -- Cheerful excited "arf-arf!" double puppy bark for intro & win celebrations
  local rate = 44100
  local duration = 0.44
  local samples = math.floor(rate * duration)
  local data = love.sound.newSoundData(samples, rate, 16, 1)
  local phase = 0
  for i = 0, samples - 1 do
    local t = i / rate
    local sample = 0
    -- First yip: 0.00..0.17s, Second higher yip: 0.21..0.42s
    if t < 0.17 then
      local p = t / 0.17
      local freq = 450 + 330 * math.sin(p * math.pi)
      phase = phase + 2 * math.pi * freq / rate
      local env = math.sin(math.min(1, p / 0.15) * math.pi * 0.5) * math.exp(-p * 4.0)
      sample = (math.sin(phase) * 0.62 + math.sin(phase * 2.0) * 0.28) * env * 0.34
    elseif t >= 0.21 and t < 0.42 then
      local p = (t - 0.21) / 0.21
      local freq = 520 + 390 * math.sin(p * math.pi)
      phase = phase + 2 * math.pi * freq / rate
      local env = math.sin(math.min(1, p / 0.14) * math.pi * 0.5) * math.exp(-p * 3.8)
      sample = (math.sin(phase) * 0.62 + math.sin(phase * 2.0) * 0.28) * env * 0.36
    end
    data:setSample(i, math.max(-1, math.min(1, sample)))
  end
  return love.audio.newSource(data, "static")
end

local function makePawStep(freq)
  -- Soft, cozy little paw-pad tap on garden stones
  local rate = 44100
  local duration = 0.045
  local samples = math.floor(rate * duration)
  local data = love.sound.newSoundData(samples, rate, 16, 1)
  for i = 0, samples - 1 do
    local t = i / rate
    local env = math.min(1, t / 0.004) * math.exp(-t * 70)
    local wave = math.sin(2 * math.pi * freq * t) * 0.20 * env
    data:setSample(i, math.max(-1, math.min(1, wave)))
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

local function loadVoiceGroup(paths)
  local list = {}
  for _, p in ipairs(paths) do
    if love.filesystem.getInfo(p) then
      local src = love.audio.newSource(p, "static")
      src:setVolume(1.0)
      list[#list + 1] = src
    end
  end
  return list
end

function Audio.load()
  -- Rising C Major Pentatonic kibble crunch notes
  local freqs = { 523.25, 587.33, 659.25, 783.99, 880.00, 1046.50 }
  Audio.crunchNotes = {}
  for i, f in ipairs(freqs) do
    local src = makeKibbleCrunch(f)
    src:setVolume(0.22)
    Audio.crunchNotes[i] = src
  end

  Audio.bigChomp = makeBigChomp()
  Audio.bigChomp:setVolume(0.28)

  Audio.yips = {
    makePuppyYip(430),
    makePuppyYip(490),
    makePuppyYip(540),
  }
  for _, y in ipairs(Audio.yips) do
    y:setVolume(0.24)
  end
  Audio.yip = Audio.yips[2]

  Audio.doubleYip = makeDoubleYip()
  Audio.doubleYip:setVolume(0.26)

  Audio.pawA = makePawStep(210)
  Audio.pawA:setVolume(0.14)
  Audio.pawB = makePawStep(250)
  Audio.pawB:setVolume(0.14)
  Audio.lastYipIdx = 0

  -- Gentle start harp
  Audio.start = makeArpeggioSound({
    { t0 = 0.00, freq = 523.25 },
    { t0 = 0.08, freq = 659.25 },
    { t0 = 0.16, freq = 783.99 },
    { t0 = 0.25, freq = 1046.50 },
  }, 0.72, 4.5, 0.20)
  Audio.start:setVolume(0.24)

  -- Cheerful level-up fanfare
  Audio.win = makeArpeggioSound({
    { t0 = 0.00, freq = 523.25 },
    { t0 = 0.11, freq = 659.25 },
    { t0 = 0.22, freq = 783.99 },
    { t0 = 0.34, freq = 1046.50 },
    { t0 = 0.48, freq = 880.00 },
    { t0 = 0.60, freq = 1046.50 },
    { t0 = 0.74, freq = 1318.51 },
  }, 1.35, 3.2, 0.20)
  Audio.win:setVolume(0.28)

  AudioLibrary.load("girl")
end

function Audio.play(src, pitch)
  if not src then return end
  src:stop()
  src:setPitch(pitch or 1.0)
  src:play()
end

function Audio.playCrunch(comboIndex)
  if not Audio.crunchNotes or #Audio.crunchNotes == 0 then return end
  local idx = ((comboIndex - 1) % #Audio.crunchNotes) + 1
  local src = Audio.crunchNotes[idx]
  src:stop()
  src:setPitch(1.0)
  src:play()
end

function Audio.playVoice(group, lastKey)
  if not group or #group == 0 then return end
  if Audio.activeVoice then
    Audio.activeVoice:stop()
  end
  local idx = love.math.random(1, #group)
  if #group > 1 and idx == Audio[lastKey] then
    idx = (idx % #group) + 1
  end
  Audio[lastKey] = idx
  local src = group[idx]
  src:stop()
  src:setPitch(0.98 + love.math.random() * 0.04)
  src:play()
  Audio.activeVoice = src
end

function Audio.playYip()
  if not Audio.yips or #Audio.yips == 0 then return end
  local idx = love.math.random(1, #Audio.yips)
  if #Audio.yips > 1 and idx == Audio.lastYipIdx then
    idx = (idx % #Audio.yips) + 1
  end
  Audio.lastYipIdx = idx
  local src = Audio.yips[idx]
  src:stop()
  src:setPitch(0.97 + love.math.random() * 0.06)
  src:play()
end

function Audio.playDoubleYip()
  Audio.play(Audio.doubleYip, 0.98 + love.math.random() * 0.04)
end

function Audio.playFoodVoice()
  AudioLibrary.play("girl", { "food", "giggle" })
end

function Audio.playWinVoice()
  AudioLibrary.play("girl", "celebration")
end

return Audio
