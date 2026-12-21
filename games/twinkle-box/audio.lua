-- Twinkle Box: Procedural Polyphonic Synthesizer
-- 4 instrument voices across an 8-note C Major Pentatonic scale,
-- plus tambourine shimmer, bouncy drum pop, harp glissando,
-- wind-chime twinkles, magical giggle, intro melody, and celebration fanfare.

local Audio = {}

local SAMPLE_RATE = 44100

-- C Major Pentatonic: C5, D5, E5, G5, A5, C6, D6, E6
Audio.NOTES = {
  523.25, -- 1: C5
  587.33, -- 2: D5
  659.25, -- 3: E5
  783.99, -- 4: G5
  880.00, -- 5: A5
  1046.50, -- 6: C6
  1174.66, -- 7: D6
  1318.51, -- 8: E6
}

Audio.VOICES = {
  { id = "musicbox",  name = "Music Box" },
  { id = "harp",      name = "Fairy Harp" },
  { id = "xylophone", name = "Toy Xylophone" },
  { id = "bells",     name = "Dreamy Bells" },
}

local noteSources = {} -- noteSources[voiceIdx][noteIdx]
local chimeSources = {}
local activeClones = {}
local scheduled = {} -- delayed notes for glissando / intro / fanfare

local function clamp(x, lo, hi)
  if x < lo then return lo end
  if x > hi then return hi end
  return x
end

local function softClip(x)
  -- Gentle tanh-like soft saturation
  if x > 1 then return 0.76 end
  if x < -1 then return -0.76 end
  return x - (x * x * x) * 0.24
end

local function makeSound(duration, fn)
  local count = math.max(1, math.floor(SAMPLE_RATE * duration))
  local data = love.sound.newSoundData(count, SAMPLE_RATE, 16, 1)
  for i = 0, count - 1 do
    local t = i / SAMPLE_RATE
    local s = softClip(fn(t, duration))
    data:setSample(i, clamp(s, -0.95, 0.95))
  end
  return love.audio.newSource(data, "static")
end

local function makeNoteSource(voiceId, freq)
  local pi2 = math.pi * 2
  if voiceId == "musicbox" then
    -- Delicate music box tine: bright initial ping + warm bell-like decay
    return makeSound(1.35, function(t)
      local env = math.min(1, t / 0.004) * math.exp(-t * 3.1)
      local ping = math.exp(-t * 28.0) * 0.35
      local s = math.sin(pi2 * freq * t) * 0.65
        + math.sin(pi2 * freq * 2.0 * t) * 0.24 * math.exp(-t * 4.5)
        + math.sin(pi2 * freq * 3.0 * t) * 0.10 * math.exp(-t * 7.0)
        + math.sin(pi2 * freq * 5.0 * t) * ping
      return s * env * 0.42
    end)
  elseif voiceId == "harp" then
    -- Warm plucked fairy harp: soft attack, rich 2nd/3rd harmonics, lush tail
    return makeSound(1.65, function(t)
      local env = math.min(1, t / 0.012) * math.exp(-t * 2.2)
      local s = math.sin(pi2 * freq * t) * 0.62
        + math.sin(pi2 * freq * 2.0 * t) * 0.28 * math.exp(-t * 3.0)
        + math.sin(pi2 * freq * 3.0 * t) * 0.14 * math.exp(-t * 5.0)
        + math.sin(pi2 * freq * 4.0 * t) * 0.06 * math.exp(-t * 7.5)
      return s * env * 0.42
    end)
  elseif voiceId == "xylophone" then
    -- Playful wooden toy xylophone: snappy mallet knock + crisp fundamental
    return makeSound(0.65, function(t)
      local env = math.min(1, t / 0.003) * math.exp(-t * 6.8)
      local knock = math.exp(-t * 42.0) * math.sin(pi2 * freq * 3.92 * t) * 0.32
      local s = math.sin(pi2 * freq * t) * 0.78
        + math.sin(pi2 * freq * 3.0 * t) * 0.18 * math.exp(-t * 14.0)
        + knock
      return s * env * 0.46
    end)
  else -- "bells"
    -- Dreamy shimmer bells: gentle vibrato/detune + airy overtone
    return makeSound(1.75, function(t)
      local env = math.min(1, t / 0.015) * math.exp(-t * 2.0)
      local s = math.sin(pi2 * freq * t) * 0.50
        + math.sin(pi2 * (freq * 1.003) * t) * 0.22
        + math.sin(pi2 * freq * 2.0 * t) * 0.18 * math.exp(-t * 2.8)
        + math.sin(pi2 * freq * 2.756 * t) * 0.10 * math.exp(-t * 5.5)
      return s * env * 0.40
    end)
  end
end

local function makeTambourine()
  -- Fairy tambourine / sparkle shimmer
  local pi2 = math.pi * 2
  local seed = 1337
  local function nextRand()
    seed = (seed * 1103515245 + 12345) % 2147483648
    return (seed / 1073741824) - 1.0
  end
  return makeSound(0.55, function(t)
    local env = math.min(1, t / 0.005) * math.exp(-t * 7.5)
    local jingle = math.sin(pi2 * 3520 * t) * 0.25
      + math.sin(pi2 * 4698 * t) * 0.22
      + math.sin(pi2 * 6271 * t) * 0.18
    local shimmer = nextRand() * 0.28 * math.exp(-t * 12.0)
    return (jingle + shimmer) * env * 0.36
  end)
end

local function makeDrumPop()
  -- Bouncy pastel drum / cheerful pop
  local pi2 = math.pi * 2
  return makeSound(0.32, function(t)
    local env = math.min(1, t / 0.004) * math.exp(-t * 11.0)
    -- Pitch glides down from 340Hz -> 130Hz for a cute bouncy tom/pop
    local freq = 130 + 210 * math.exp(-t * 18.0)
    local phase = pi2 * (130 * t + (210 / 18.0) * (1 - math.exp(-t * 18.0)))
    local s = math.sin(phase) * 0.80 + math.sin(phase * 2.0) * 0.18 * math.exp(-t * 20.0)
    return s * env * 0.52
  end)
end

local function makeGiggle()
  -- Magical sparkle giggle / ascending arpeggio chirp
  local pi2 = math.pi * 2
  local freqs = { 783.99, 1046.50, 1318.51, 1567.98 }
  return makeSound(0.48, function(t)
    local idx = math.min(#freqs, math.floor(t / 0.085) + 1)
    local localT = t - (idx - 1) * 0.085
    local env = math.min(1, localT / 0.006) * math.exp(-localT * 10.0)
    local f = freqs[idx] * (1.0 + 0.04 * math.sin(pi2 * 14 * t))
    local s = math.sin(pi2 * f * t) * 0.7 + math.sin(pi2 * f * 2 * t) * 0.25
    return s * env * 0.40
  end)
end

local function makeVoiceSwitch()
  -- Gentle magical whoosh-chime when cycling instrument
  local pi2 = math.pi * 2
  return makeSound(0.35, function(t)
    local env = math.min(1, t / 0.01) * math.exp(-t * 8.0)
    local f = 660 + 440 * (t / 0.35)
    local s = math.sin(pi2 * f * t) * 0.6 + math.sin(pi2 * f * 1.5 * t) * 0.25
    return s * env * 0.34
  end)
end

local function playClone(src, volume, pitch)
  if not src then return end
  -- Keep voice count reasonable so mashing stays clean
  if #activeClones >= 24 then
    local oldest = table.remove(activeClones, 1)
    if oldest and oldest:isPlaying() then
      oldest:stop()
    end
  end
  local clone = src:clone()
  clone:setVolume(volume or 0.75)
  if pitch then
    clone:setPitch(pitch)
  end
  clone:play()
  table.insert(activeClones, clone)
end

function Audio.load()
  noteSources = {}
  for vIdx, v in ipairs(Audio.VOICES) do
    noteSources[vIdx] = {}
    for nIdx, freq in ipairs(Audio.NOTES) do
      noteSources[vIdx][nIdx] = makeNoteSource(v.id, freq)
    end
  end

  -- High wind-chime twinkles (C6, D6, E6, G6, A6)
  local chimeFreqs = { 1046.50, 1174.66, 1318.51, 1567.98, 1760.00 }
  chimeSources = {}
  for i, f in ipairs(chimeFreqs) do
    chimeSources[i] = makeNoteSource("bells", f)
  end

  Audio.tambourine = makeTambourine()
  Audio.drumPop = makeDrumPop()
  Audio.giggle = makeGiggle()
  Audio.voiceSwitch = makeVoiceSwitch()
end

function Audio.playNote(voiceIdx, noteIdx, volume)
  local v = noteSources[voiceIdx] or noteSources[1]
  if not v then return end
  local src = v[noteIdx]
  if src then
    playClone(src, volume or 0.55)
  end
end

local function playPitch(voiceIdx, freq, volume)
  local v = noteSources[voiceIdx] or noteSources[1]
  if not v or not v[1] then return end
  playClone(v[1], volume or 0.45, freq / Audio.NOTES[1])
end

function Audio.playTambourine()
  playClone(Audio.tambourine, 0.48)
end

function Audio.playDrumPop()
  playClone(Audio.drumPop, 0.55)
end

function Audio.playGiggle()
  playClone(Audio.giggle, 0.52)
end

function Audio.playVoiceSwitch()
  playClone(Audio.voiceSwitch, 0.48)
end

function Audio.playChime()
  if #chimeSources == 0 then return end
  local idx = love.math.random(1, #chimeSources)
  playClone(chimeSources[idx], 0.36)
end

function Audio.playGlissando(voiceIdx)
  -- Ascending pentatonic sweep across all 8 notes
  for i = 1, #Audio.NOTES do
    table.insert(scheduled, {
      delay = (i - 1) * 0.048,
      fn = function()
        Audio.playNote(voiceIdx or 2, i, 0.45)
      end,
    })
  end
end

function Audio.playIntroMelody()
  -- Gentle music-box lullaby snippet (~2.2s)
  local seq = {
    { 0.15, 1 }, { 0.45, 3 }, { 0.75, 4 }, { 1.05, 6 },
    { 1.45, 5 }, { 1.75, 4 }, { 2.05, 3 }, { 2.45, 6 },
  }
  for _, item in ipairs(seq) do
    table.insert(scheduled, {
      delay = item[1],
      fn = function()
        Audio.playNote(1, item[2], 0.45)
      end,
    })
  end
end

-- Note frequencies (G4 to C6) for recognizable classic children's melodies
local P = {
  G4 = 392.00, A4 = 440.00, B4 = 493.88,
  C5 = 523.25, D5 = 587.33, E5 = 659.25, F5 = 698.46,
  G5 = 783.99, A5 = 880.00, B5 = 987.77, C6 = 1046.50,
}

-- 12 recognizable classic tunes played when the rainbow fills (every 20 sounds)
-- Each entry is { timeOffset, noteName }
local TUNES = {
  -- 1. Twinkle Twinkle Little Star
  {
    { 0.00, "C5" }, { 0.34, "C5" }, { 0.68, "G5" }, { 1.02, "G5" },
    { 1.36, "A5" }, { 1.70, "A5" }, { 2.04, "G5" },
    { 2.72, "F5" }, { 3.06, "F5" }, { 3.40, "E5" }, { 3.74, "E5" },
    { 4.08, "D5" }, { 4.42, "D5" }, { 4.76, "C5" },
  },
  -- 2. Happy Birthday
  {
    { 0.00, "G4" }, { 0.24, "G4" }, { 0.42, "A4" }, { 0.76, "G4" }, { 1.10, "C5" }, { 1.44, "B4" },
    { 2.02, "G4" }, { 2.26, "G4" }, { 2.44, "A4" }, { 2.78, "G4" }, { 3.12, "D5" }, { 3.46, "C5" },
    { 4.04, "G4" }, { 4.26, "G4" }, { 4.44, "G5" }, { 4.76, "E5" }, { 5.08, "C5" }, { 5.40, "B4" }, { 5.72, "A4" },
  },
  -- 3. We Wish You a Merry Christmas
  {
    { 0.00, "G4" }, { 0.30, "C5" }, { 0.60, "C5" }, { 0.76, "D5" }, { 0.92, "C5" }, { 1.08, "B4" }, { 1.24, "A4" }, { 1.54, "A4" },
    { 1.84, "A4" }, { 2.14, "D5" }, { 2.44, "D5" }, { 2.60, "E5" }, { 2.76, "D5" }, { 2.92, "C5" }, { 3.08, "B4" }, { 3.38, "G4" },
    { 3.68, "G4" }, { 3.98, "E5" }, { 4.28, "E5" }, { 4.44, "F5" }, { 4.60, "E5" }, { 4.76, "D5" }, { 4.92, "C5" }, { 5.22, "A4" },
    { 5.52, "G4" }, { 5.68, "G4" }, { 5.84, "A4" }, { 6.10, "D5" }, { 6.36, "B4" }, { 6.62, "C5" },
  },
  -- 4. You Are My Sunshine
  {
    { 0.00, "G4" }, { 0.28, "C5" }, { 0.56, "D5" }, { 0.84, "E5" }, { 1.28, "E5" },
    { 1.84, "E5" }, { 2.12, "D5" }, { 2.40, "E5" }, { 2.68, "C5" }, { 3.12, "C5" },
    { 3.68, "C5" }, { 3.96, "D5" }, { 4.24, "E5" }, { 4.52, "F5" }, { 4.86, "A5" },
    { 5.36, "A5" }, { 5.64, "G5" }, { 5.92, "F5" }, { 6.20, "E5" },
  },
  -- 5. Jingle Bells
  {
    { 0.00, "E5" }, { 0.28, "E5" }, { 0.56, "E5" },
    { 1.12, "E5" }, { 1.40, "E5" }, { 1.68, "E5" },
    { 2.24, "E5" }, { 2.52, "G5" }, { 2.80, "C5" }, { 3.16, "D5" }, { 3.38, "E5" },
    { 4.10, "F5" }, { 4.38, "F5" }, { 4.66, "F5" }, { 4.94, "F5" },
    { 5.22, "F5" }, { 5.50, "E5" }, { 5.78, "E5" }, { 6.06, "E5" }, { 6.22, "E5" },
    { 6.38, "D5" }, { 6.66, "D5" }, { 6.94, "E5" }, { 7.22, "D5" }, { 7.56, "G5" },
  },
  -- 6. Mary Had a Little Lamb
  {
    { 0.00, "E5" }, { 0.30, "D5" }, { 0.60, "C5" }, { 0.90, "D5" }, { 1.20, "E5" }, { 1.50, "E5" }, { 1.80, "E5" },
    { 2.38, "D5" }, { 2.68, "D5" }, { 2.98, "D5" },
    { 3.56, "E5" }, { 3.86, "G5" }, { 4.16, "G5" },
    { 4.74, "E5" }, { 5.04, "D5" }, { 5.34, "C5" }, { 5.64, "D5" }, { 5.94, "E5" }, { 6.24, "E5" }, { 6.54, "E5" },
    { 6.84, "D5" }, { 7.14, "D5" }, { 7.44, "E5" }, { 7.74, "D5" }, { 8.04, "C5" },
  },
  -- 7. Row, Row, Row Your Boat
  {
    { 0.00, "C5" }, { 0.38, "C5" }, { 0.76, "C5" }, { 1.04, "D5" }, { 1.22, "E5" },
    { 1.62, "E5" }, { 1.90, "D5" }, { 2.08, "E5" }, { 2.36, "F5" }, { 2.54, "G5" },
    { 3.10, "C6" }, { 3.26, "C6" }, { 3.42, "C6" }, { 3.66, "G5" }, { 3.82, "G5" }, { 3.98, "G5" },
    { 4.22, "E5" }, { 4.38, "E5" }, { 4.54, "E5" }, { 4.78, "C5" }, { 4.94, "C5" }, { 5.10, "C5" },
    { 5.38, "G5" }, { 5.66, "F5" }, { 5.84, "E5" }, { 6.12, "D5" }, { 6.30, "C5" },
  },
  -- 8. Frère Jacques (Are You Sleeping)
  {
    { 0.00, "C5" }, { 0.32, "D5" }, { 0.64, "E5" }, { 0.96, "C5" },
    { 1.34, "C5" }, { 1.66, "D5" }, { 1.98, "E5" }, { 2.30, "C5" },
    { 2.68, "E5" }, { 3.00, "F5" }, { 3.32, "G5" },
    { 3.92, "E5" }, { 4.24, "F5" }, { 4.56, "G5" },
    { 5.16, "G5" }, { 5.34, "A5" }, { 5.52, "G5" }, { 5.70, "F5" }, { 5.92, "E5" }, { 6.24, "C5" },
    { 6.62, "C5" }, { 6.94, "G4" }, { 7.26, "C5" },
  },
  -- 9. Old MacDonald Had a Farm
  {
    { 0.00, "C5" }, { 0.28, "C5" }, { 0.56, "C5" }, { 0.84, "G4" }, { 1.12, "A4" }, { 1.40, "A4" }, { 1.68, "G4" },
    { 2.24, "E5" }, { 2.52, "E5" }, { 2.80, "D5" }, { 3.08, "D5" }, { 3.36, "C5" },
    { 4.00, "G4" }, { 4.28, "C5" }, { 4.56, "C5" }, { 4.84, "C5" }, { 5.12, "G4" }, { 5.40, "A4" }, { 5.68, "A4" }, { 5.96, "G4" },
    { 6.52, "E5" }, { 6.80, "E5" }, { 7.08, "D5" }, { 7.36, "D5" }, { 7.64, "C5" },
  },
  -- 10. London Bridge Is Falling Down
  {
    { 0.00, "G5" }, { 0.36, "A5" }, { 0.54, "G5" }, { 0.82, "F5" }, { 1.10, "E5" }, { 1.38, "F5" }, { 1.66, "G5" },
    { 2.22, "D5" }, { 2.50, "E5" }, { 2.78, "F5" },
    { 3.34, "E5" }, { 3.62, "F5" }, { 3.90, "G5" },
    { 4.46, "G5" }, { 4.82, "A5" }, { 5.00, "G5" }, { 5.28, "F5" }, { 5.56, "E5" }, { 5.84, "F5" }, { 6.12, "G5" },
    { 6.68, "D5" }, { 7.16, "G5" }, { 7.64, "E5" }, { 7.92, "C5" },
  },
  -- 11. Itsy Bitsy Spider
  {
    { 0.00, "G4" }, { 0.26, "C5" }, { 0.56, "C5" }, { 0.82, "C5" }, { 1.12, "D5" }, { 1.38, "E5" }, { 1.76, "E5" },
    { 2.20, "E5" }, { 2.46, "D5" }, { 2.74, "C5" }, { 3.00, "D5" }, { 3.28, "E5" }, { 3.56, "C5" },
    { 4.18, "E5" }, { 4.48, "E5" }, { 4.76, "F5" }, { 5.04, "G5" }, { 5.42, "G5" },
    { 5.86, "F5" }, { 6.14, "E5" }, { 6.42, "F5" }, { 6.70, "G5" }, { 6.98, "E5" },
  },
  -- 12. Brahms' Lullaby
  {
    { 0.00, "E5" }, { 0.24, "E5" }, { 0.48, "G5" },
    { 1.12, "E5" }, { 1.36, "E5" }, { 1.60, "G5" },
    { 2.24, "E5" }, { 2.52, "G5" }, { 2.80, "C6" }, { 3.24, "B5" }, { 3.68, "A5" }, { 4.02, "A5" }, { 4.36, "G5" },
    { 4.96, "D5" }, { 5.24, "E5" }, { 5.52, "F5" }, { 5.88, "D5" },
    { 6.32, "D5" }, { 6.60, "E5" }, { 6.88, "F5" },
    { 7.40, "D5" }, { 7.68, "F5" }, { 7.96, "B5" }, { 8.24, "A5" }, { 8.52, "G5" }, { 8.80, "B5" }, { 9.08, "C6" },
  },
}

Audio.TUNE_COUNT = #TUNES

function Audio.playTune(tuneIdx, voiceIdx)
  local idx = ((tuneIdx - 1) % #TUNES) + 1
  local tune = TUNES[idx]
  local v = voiceIdx or 1
  local accentVoice = (v % #Audio.VOICES) + 1
  for i, item in ipairs(tune) do
    local delay, noteName = item[1], item[2]
    local freq = P[noteName] or P.C5
    table.insert(scheduled, {
      delay = delay,
      fn = function()
        playPitch(v, freq, 0.45)
        if i == #tune then
          playPitch(accentVoice, freq * 1.5, 0.24)
        end
      end,
    })
  end
  table.insert(scheduled, {
    delay = 0.05,
    fn = function() Audio.playTambourine() end,
  })
end

function Audio.update(dt)
  -- Prune finished clones
  for i = #activeClones, 1, -1 do
    if not activeClones[i]:isPlaying() then
      table.remove(activeClones, i)
    end
  end

  -- Trigger scheduled notes
  for i = #scheduled, 1, -1 do
    local item = scheduled[i]
    item.delay = item.delay - dt
    if item.delay <= 0 then
      item.fn()
      table.remove(scheduled, i)
    end
  end
end

return Audio
