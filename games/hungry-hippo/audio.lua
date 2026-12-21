-- audio.lua: Cheerful synthesized sounds for Hungry Hippo

local AudioLibrary = require("assets.audio.audio_library")
local Audio = {}

local function makeSweep(baseFreq, endFreq, duration, amp)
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
    local wave = (math.sin(phase) + 0.25 * math.sin(phase * 2)) * amp
    data:setSample(i, math.max(-1, math.min(1, wave * env)))
  end
  return love.audio.newSource(data, "static")
end

local function makeBloop()
  local rate = 44100
  local duration = 0.22
  local samples = math.floor(rate * duration)
  local data = love.sound.newSoundData(samples, rate, 16, 1)
  local phase = 0
  for i = 0, samples - 1 do
    local t = i / rate
    local p = t / duration
    -- Playful cartoon boing/bloop wobble
    local freq = 260 + 90 * math.sin(p * math.pi * 2.5) - 60 * p
    phase = phase + 2 * math.pi * freq / rate
    local env = math.min(1, p / 0.08) * math.exp(-p * 3.8)
    local wave = (math.sin(phase) + 0.18 * math.sin(phase * 2)) * 0.26
    data:setSample(i, math.max(-1, math.min(1, wave * env)))
  end
  return love.audio.newSource(data, "static")
end

local function makeSparkleNote(freq)
  local rate = 44100
  local duration = 0.30
  local samples = math.floor(rate * duration)
  local data = love.sound.newSoundData(samples, rate, 16, 1)
  local shimmerFreq = freq * 1.5
  for i = 0, samples - 1 do
    local t = i / rate
    local attack = math.min(1, t / 0.006)
    local env = attack * math.exp(-t * 9.0)
    local bell = (math.sin(2 * math.pi * freq * t)
      + 0.28 * math.sin(2 * math.pi * freq * 2 * t) * math.exp(-t * 14)) * 0.28 * env
    local twinkle = 0
    if t >= 0.055 then
      local lt = t - 0.055
      local tEnv = math.min(1, lt / 0.005) * math.exp(-lt * 13)
      twinkle = math.sin(2 * math.pi * shimmerFreq * t) * 0.16 * tEnv
    end
    data:setSample(i, math.max(-1, math.min(1, bell + twinkle)))
  end
  return love.audio.newSource(data, "static")
end

local function makeArpeggio(notes, duration, decayRate, amp)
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
  Audio.chomp = makeSweep(240, 460, 0.13, 0.24)
  Audio.chomp:setVolume(0.26)
  Audio.bloop = makeBloop()
  Audio.bloop:setVolume(0.24)

  local scaleFreqs = {
    523.25,  -- C5
    587.33,  -- D5
    659.25,  -- E5
    698.46,  -- F5
    783.99,  -- G5
    880.00,  -- A5
    987.77,  -- B5
    1046.50, -- C6
  }
  Audio.eatNotes = {}
  for i, f in ipairs(scaleFreqs) do
    Audio.eatNotes[i] = makeSparkleNote(f)
    Audio.eatNotes[i]:setVolume(0.22)
  end

  Audio.start = makeArpeggio({
    { t0 = 0.00, freq = 523.25 },
    { t0 = 0.09, freq = 659.25 },
    { t0 = 0.18, freq = 783.99 },
    { t0 = 0.27, freq = 1046.50 },
  }, 0.75, 5.5, 0.22)
  Audio.start:setVolume(0.28)

  Audio.fanfare = makeArpeggio({
    { t0 = 0.00, freq = 523.25 },
    { t0 = 0.09, freq = 659.25 },
    { t0 = 0.18, freq = 783.99 },
    { t0 = 0.27, freq = 1046.50 },
    { t0 = 0.38, freq = 1318.51 },
    { t0 = 0.50, freq = 1567.98 },
  }, 1.15, 4.2, 0.22)
  Audio.fanfare:setVolume(0.26)

  -- Load jolly hippo voice clips (10 distinct eat phrases + 2 celebration voices)
  local function loadClip(path)
    if love.filesystem.getInfo(path) then
      local s = love.audio.newSource(path, "static")
      s:setVolume(1.0)
      return s
    end
    return nil
  end

  AudioLibrary.load("fat")
end

function Audio.play(src)
  if not src then return end
  src:stop()
  src:play()
end

function Audio.playEat(step)
  local idx = ((step - 1) % #Audio.eatNotes) + 1
  Audio.play(Audio.eatNotes[idx])
  AudioLibrary.play("fat", "food")
end

function Audio.playWin()
  Audio.play(Audio.fanfare)
  AudioLibrary.play("fat", "celebration")
end

return Audio
