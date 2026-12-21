-- audio.lua: Synthesized underwater bubble, harp, and sparkle sounds for Mermaid Rings

local AudioLibrary = require("assets.audio.audio_library")
local Audio = {}

-- Underwater water-jet whoosh + bubbly bloop burst
local function makeWaterJetSound(pitchShift)
  local rate = 44100
  local duration = 0.28
  local samples = math.floor(rate * duration)
  local data = love.sound.newSoundData(samples, rate, 16, 1)

  -- Low-pass filtered noise state for gentle water rush
  local lp = 0
  local seed = math.floor(pitchShift * 997) + 17

  -- 3 rising micro-bubbles inside the jet
  local bubbles = {
    { t0 = 0.00, dur = 0.09, f0 = 240 * pitchShift, f1 = 560 * pitchShift, amp = 0.24 },
    { t0 = 0.05, dur = 0.10, f0 = 320 * pitchShift, f1 = 740 * pitchShift, amp = 0.20 },
    { t0 = 0.11, dur = 0.11, f0 = 400 * pitchShift, f1 = 900 * pitchShift, amp = 0.16 },
  }
  local phases = { 0, 0, 0 }

  for i = 0, samples - 1 do
    local t = i / rate
    local p = t / duration

    -- Deterministic PRNG for soft water noise
    seed = (seed * 1103515245 + 12345) % 2147483648
    local white = (seed / 1073741824) - 1.0
    lp = lp + 0.09 * (white - lp)
    local rushEnv = math.sin(math.min(1, p / 0.18) * math.pi * 0.5) * math.exp(-p * 3.8)
    local sample = lp * 0.34 * rushEnv

    -- Add bubbly bloop sweeps
    for b = 1, #bubbles do
      local bub = bubbles[b]
      if t >= bub.t0 and t <= bub.t0 + bub.dur then
        local lt = (t - bub.t0) / bub.dur
        local freq = bub.f0 + (bub.f1 - bub.f0) * (lt * lt)
        phases[b] = phases[b] + 2 * math.pi * freq / rate
        local bEnv = math.sin(lt * math.pi) * math.exp(-lt * 1.4)
        sample = sample + math.sin(phases[b]) * bub.amp * bEnv
      end
    end

    data:setSample(i, math.max(-1, math.min(1, sample)))
  end

  return love.audio.newSource(data, "static")
end

-- Soft underwater bubble pop / ring clink
local function makeBubblePop(baseFreq)
  local rate = 44100
  local duration = 0.09
  local samples = math.floor(rate * duration)
  local data = love.sound.newSoundData(samples, rate, 16, 1)
  local phase = 0
  for i = 0, samples - 1 do
    local t = i / rate
    local p = t / duration
    local freq = baseFreq * (1 + 1.3 * p * p)
    phase = phase + 2 * math.pi * freq / rate
    local env = math.sin(p * math.pi) * math.exp(-p * 2.5)
    local sample = math.sin(phase) * 0.14 * env
    data:setSample(i, math.max(-1, math.min(1, sample)))
  end
  return love.audio.newSource(data, "static")
end

-- Magical underwater harp + water-drop plip when a ring lands on a spike
local function makeRingCatchNote(freq)
  local rate = 44100
  local duration = 0.50
  local samples = math.floor(rate * duration)
  local data = love.sound.newSoundData(samples, rate, 16, 1)
  local fifth = freq * 1.5
  local octave = freq * 2.0
  local dropPhase = 0

  for i = 0, samples - 1 do
    local t = i / rate
    local attack = math.min(1, t / 0.008)
    local env = attack * math.exp(-t * 4.6)

    -- Warm underwater harp / celesta bell
    local bell = (math.sin(2 * math.pi * freq * t)
      + 0.30 * math.sin(2 * math.pi * octave * t) * math.exp(-t * 7.5)) * 0.48 * env

    -- Sparkle fifth 65ms later
    local twinkle = 0
    if t >= 0.065 then
      local lt = t - 0.065
      local tEnv = math.min(1, lt / 0.006) * math.exp(-lt * 6.5)
      twinkle = (math.sin(2 * math.pi * fifth * t)
        + 0.22 * math.sin(2 * math.pi * octave * t)) * 0.34 * tEnv
    end

    -- Cute little water-drop "plip" at the very start
    local plip = 0
    if t < 0.06 then
      local p = t / 0.06
      local df = 420 + 620 * p * p
      dropPhase = dropPhase + 2 * math.pi * df / rate
      plip = math.sin(dropPhase) * 0.22 * math.sin(p * math.pi)
    end

    data:setSample(i, math.max(-1, math.min(1, bell + twinkle + plip)))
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
          + 0.25 * math.sin(2 * math.pi * n.freq * 2 * t) * math.exp(-lt * 6)) * amp * env
      end
    end
    data:setSample(i, math.max(-1, math.min(1, sample)))
  end
  return love.audio.newSource(data, "static")
end

function Audio.load()
  -- 4 pitch variations for the water jet so repeated button presses feel lively
  Audio.jets = {
    makeWaterJetSound(0.94),
    makeWaterJetSound(1.02),
    makeWaterJetSound(1.10),
    makeWaterJetSound(1.18),
  }
  for _, j in ipairs(Audio.jets) do j:setVolume(0.28) end
  Audio.jetIndex = 1

  Audio.pops = {
    makeBubblePop(340),
    makeBubblePop(440),
    makeBubblePop(540),
  }
  for _, p in ipairs(Audio.pops) do p:setVolume(0.24) end
  Audio.popCooldown = 0

  -- Rising 10-note aquatic scale for rings 1..10
  local scaleFreqs = {
    523.25,  -- C5
    587.33,  -- D5
    659.25,  -- E5
    698.46,  -- F5
    783.99,  -- G5
    880.00,  -- A5
    987.77,  -- B5
    1046.50, -- C6
    1174.66, -- D6
    1318.51, -- E6
  }
  Audio.catchNotes = {}
  for i, f in ipairs(scaleFreqs) do
    Audio.catchNotes[i] = makeRingCatchNote(f)
    Audio.catchNotes[i]:setVolume(0.22)
  end

  -- Dreamy underwater mermaid harp intro
  Audio.start = makeArpeggioSound({
    { t0 = 0.00, freq = 392.00 },
    { t0 = 0.08, freq = 493.88 },
    { t0 = 0.16, freq = 587.33 },
    { t0 = 0.24, freq = 783.99 },
    { t0 = 0.34, freq = 987.77 },
  }, 0.90, 4.5, 0.22)
  Audio.start:setVolume(0.28)

  -- Joyful level-up mermaid fanfare
  Audio.fanfare = makeArpeggioSound({
    { t0 = 0.00, freq = 523.25 },
    { t0 = 0.09, freq = 659.25 },
    { t0 = 0.18, freq = 783.99 },
    { t0 = 0.27, freq = 1046.50 },
    { t0 = 0.38, freq = 987.77 },
    { t0 = 0.48, freq = 1046.50 },
    { t0 = 0.58, freq = 1318.51 },
  }, 1.35, 3.6, 0.24)
  Audio.fanfare:setVolume(0.26)

  AudioLibrary.load("girl")
end

function Audio.update(dt)
  if Audio.popCooldown > 0 then
    Audio.popCooldown = math.max(0, Audio.popCooldown - dt)
  end
end

function Audio.play(src)
  if not src then return end
  src:stop()
  src:play()
end

function Audio.playJet()
  local src = Audio.jets[Audio.jetIndex]
  Audio.jetIndex = (Audio.jetIndex % #Audio.jets) + 1
  Audio.play(src)
end

function Audio.playPop()
  if Audio.popCooldown > 0 then return end
  Audio.popCooldown = 0.12
  local idx = love.math.random(1, #Audio.pops)
  Audio.play(Audio.pops[idx])
end

function Audio.playCatch(count)
  local idx = math.max(1, math.min(#Audio.catchNotes, count))
  Audio.play(Audio.catchNotes[idx])
  AudioLibrary.play("girl", { "joy", "cute", "magic", "action" })
end

return Audio
