-- audio.lua: Synthesized cheerful sounds for Unicorn Jump

local AudioLibrary = require("assets.audio.audio_library")
local Audio = {}

local function makeJumpSound(baseFreq, endFreq, duration)
  local rate = 44100
  local samples = math.floor(rate * duration)
  local data = love.sound.newSoundData(samples, rate, 16, 1)
  local phase = 0
  for i = 0, samples - 1 do
    local t = i / rate
    local p = t / duration
    local freq = baseFreq + (endFreq - baseFreq) * (1 - (1 - p) * (1 - p))
    phase = phase + 2 * math.pi * freq / rate
    local env = math.sin(math.min(1, p / 0.12) * math.pi * 0.5) * math.exp(-p * 4.5)
    local wave = (math.sin(phase) + 0.25 * math.sin(phase * 2)) * 0.28
    data:setSample(i, math.max(-1, math.min(1, wave * env)))
  end
  return love.audio.newSource(data, "static")
end

local function makeSparkleNote(freq)
  local rate = 44100
  local duration = 0.42
  local samples = math.floor(rate * duration)
  local data = love.sound.newSoundData(samples, rate, 16, 1)
  local shimmerFreq = freq * 1.5 -- bright magical fifth
  local octaveFreq = freq * 2.0  -- crisp bell octave
  for i = 0, samples - 1 do
    local t = i / rate
    local attack = math.min(1, t / 0.008)
    local env = attack * math.exp(-t * 5.2)
    -- Loud, bright glockenspiel / magical chime
    local bell = (math.sin(2 * math.pi * freq * t)
      + 0.35 * math.sin(2 * math.pi * octaveFreq * t) * math.exp(-t * 8)) * 0.52 * env
    -- Sparkling follow-up note 70ms later
    local twinkle = 0
    if t >= 0.07 then
      local lt = t - 0.07
      local tEnv = math.min(1, lt / 0.006) * math.exp(-lt * 7.0)
      twinkle = (math.sin(2 * math.pi * shimmerFreq * t)
        + 0.25 * math.sin(2 * math.pi * octaveFreq * t)) * 0.36 * tEnv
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
  Audio.jump = makeJumpSound(360, 680, 0.16)
  Audio.jump:setVolume(0.24)
  Audio.floorBounce = makeJumpSound(280, 560, 0.20)
  Audio.floorBounce:setVolume(0.22)

  -- Rising rainbow xylophone/bell sparkle scale for stars 1..10 in each level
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
  Audio.starNotes = {}
  for i, f in ipairs(scaleFreqs) do
    Audio.starNotes[i] = makeSparkleNote(f)
    Audio.starNotes[i]:setVolume(0.20)
  end

  AudioLibrary.load("girl")

  Audio.start = makeArpeggioSound({
    { t0 = 0.00, freq = 523.25 },
    { t0 = 0.08, freq = 659.25 },
    { t0 = 0.16, freq = 783.99 },
    { t0 = 0.24, freq = 1046.50 },
  }, 0.75, 5.5, 0.22)
  Audio.start:setVolume(0.28)
  Audio.fanfare = makeArpeggioSound({
    { t0 = 0.00, freq = 523.25 },
    { t0 = 0.10, freq = 659.25 },
    { t0 = 0.20, freq = 783.99 },
    { t0 = 0.30, freq = 1046.50 },
    { t0 = 0.42, freq = 1318.51 },
  }, 0.95, 4.2, 0.20)
  Audio.fanfare:setVolume(0.26)
end

function Audio.play(snd)
  if snd then
    snd:stop()
    snd:play()
  end
end

function Audio.playStar(starsCollected)
  if Audio.starNotes and #Audio.starNotes > 0 then
    local idx = ((starsCollected - 1) % #Audio.starNotes) + 1
    Audio.play(Audio.starNotes[idx])
  end
  AudioLibrary.play("girl", { "joy", "magic", "cute", "action", "giggle" })
end

return Audio
