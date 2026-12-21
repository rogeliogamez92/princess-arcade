-- Audio module: procedural princess chimes/fanfare + bundled voice clips
local AudioLibrary = require("assets.audio.audio_library")
local Audio = {}

local chimeSound = nil
local fanfareSound = nil
local startSound = nil
local eatVoices = {}
local winVoices = {}
local lastEatIdx = 0
local lastWinIdx = 0

local function makeChimeSound()
  local rate = 44100
  local duration = 0.22
  local samples = math.floor(rate * duration)
  local data = love.sound.newSoundData(samples, rate, 16, 1)
  for i = 0, samples - 1 do
    local t = i / rate
    local env = math.exp(-t * 11)
    local freq = (t < 0.08) and 1046.5 or 1318.5
    local wave = math.sin(2 * math.pi * freq * t) * 0.35
    data:setSample(i, wave * env)
  end
  return love.audio.newSource(data, "static")
end

local function makeStartSound()
  local rate = 44100
  local duration = 0.85
  local samples = math.floor(rate * duration)
  local data = love.sound.newSoundData(samples, rate, 16, 1)
  local notes = {
    { t0 = 0.00, freq = 523.25 },
    { t0 = 0.09, freq = 659.25 },
    { t0 = 0.18, freq = 783.99 },
    { t0 = 0.27, freq = 987.77 },
    { t0 = 0.36, freq = 1046.50 },
  }
  for i = 0, samples - 1 do
    local t = i / rate
    local sample = 0
    for _, n in ipairs(notes) do
      if t >= n.t0 then
        local lt = t - n.t0
        local attack = math.min(1, lt / 0.01)
        local decay = math.exp(-lt * 5.2)
        local env = attack * decay
        sample = sample + (math.sin(2 * math.pi * n.freq * t)
          + 0.25 * math.sin(2 * math.pi * n.freq * 2 * t)) * 0.22 * env
      end
    end
    data:setSample(i, math.max(-1, math.min(1, sample)))
  end
  return love.audio.newSource(data, "static")
end

local function makeFanfareSound()
  local rate = 44100
  local duration = 1.45
  local samples = math.floor(rate * duration)
  local data = love.sound.newSoundData(samples, rate, 16, 1)
  local notes = {
    { t0 = 0.00, t1 = 0.16, freq = 523.25 },
    { t0 = 0.16, t1 = 0.32, freq = 659.25 },
    { t0 = 0.32, t1 = 0.48, freq = 783.99 },
    { t0 = 0.48, t1 = 0.72, freq = 1046.50 },
    { t0 = 0.72, t1 = 0.88, freq = 783.99 },
    { t0 = 0.88, t1 = 1.45, freq = 1046.50 },
  }
  for i = 0, samples - 1 do
    local t = i / rate
    local sample = 0
    for _, n in ipairs(notes) do
      if t >= n.t0 and t < n.t1 then
        local lt = t - n.t0
        local attack = math.min(1, lt / 0.015)
        local decay = math.exp(-lt * 3.8)
        local env = attack * decay
        sample = (math.sin(2 * math.pi * n.freq * t)
          + 0.35 * math.sin(2 * math.pi * n.freq * 2 * t)
          + 0.15 * math.sin(2 * math.pi * n.freq * 3 * t)) * 0.38 * env
        break
      end
    end
    data:setSample(i, math.max(-1, math.min(1, sample)))
  end
  return love.audio.newSource(data, "static")
end

local function loadVoice(filename, pitch)
  local ok, src = pcall(love.audio.newSource, filename, "static")
  if ok and src then
    src:setPitch(pitch or 1.22)
    return src
  end
  return nil
end

function Audio.load()
  chimeSound = makeChimeSound()
  if chimeSound then chimeSound:setVolume(0.22) end
  fanfareSound = makeFanfareSound()
  if fanfareSound then fanfareSound:setVolume(0.26) end
  startSound = makeStartSound()
  if startSound then startSound:setVolume(0.28) end

  AudioLibrary.load("snake")
end

function Audio.playStart()
  if startSound then
    startSound:stop()
    startSound:play()
  end
end

function Audio.playEat(score)
  if chimeSound then
    chimeSound:stop()
    chimeSound:setPitch(0.92 + (score or 1) * 0.05)
    chimeSound:play()
  end
  AudioLibrary.play("snake", "food")
end

function Audio.playWin()
  if fanfareSound then
    fanfareSound:stop()
    fanfareSound:setVolume(0.26)
    fanfareSound:play()
  end
  AudioLibrary.play("snake", "celebration")
end

return Audio
