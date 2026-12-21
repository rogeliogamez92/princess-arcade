-- audio.lua: Synthesized crystal/xylophone SFX and princess voice bank for Rainbow Bricks

local AudioLibrary = require("assets.audio.audio_library")
local Audio = {}

local function makeBounceSound()
  -- Soft, bouncy crystal paddle boing
  local rate = 44100
  local duration = 0.18
  local samples = math.floor(rate * duration)
  local data = love.sound.newSoundData(samples, rate, 16, 1)
  local phase = 0
  for i = 0, samples - 1 do
    local t = i / rate
    local p = t / duration
    local freq = 340 + 360 * (1 - (1 - p) * (1 - p))
    phase = phase + 2 * math.pi * freq / rate
    local env = math.min(1, p / 0.08) * math.exp(-p * 4.5)
    local wave = (math.sin(phase) + 0.25 * math.sin(phase * 2.0)) * 0.34
    data:setSample(i, math.max(-1, math.min(1, wave * env)))
  end
  return love.audio.newSource(data, "static")
end

local function makeWallSound()
  -- Gentle soft sparkle tap for wall/ceiling bounce
  local rate = 44100
  local duration = 0.09
  local samples = math.floor(rate * duration)
  local data = love.sound.newSoundData(samples, rate, 16, 1)
  for i = 0, samples - 1 do
    local t = i / rate
    local env = math.min(1, t / 0.005) * math.exp(-t * 42)
    local wave = (math.sin(2 * math.pi * 660 * t) * 0.7
      + math.sin(2 * math.pi * 1320 * t) * 0.3) * 0.24 * env
    data:setSample(i, math.max(-1, math.min(1, wave)))
  end
  return love.audio.newSource(data, "static")
end

local function makeXylophoneNote(freq)
  -- Bright, cozy pastel xylophone pop with shimmering overtone
  local rate = 44100
  local duration = 0.34
  local samples = math.floor(rate * duration)
  local data = love.sound.newSoundData(samples, rate, 16, 1)
  local overtone = freq * 2.0
  local sparkle = freq * 3.0
  for i = 0, samples - 1 do
    local t = i / rate
    local attack = math.min(1, t / 0.005)
    local env = attack * math.exp(-t * 6.2)
    local body = math.sin(2 * math.pi * freq * t) * 0.55 * env
    local ring = math.sin(2 * math.pi * overtone * t) * 0.22 * math.exp(-t * 10.5) * attack
    local ping = math.sin(2 * math.pi * sparkle * t) * 0.12 * math.exp(-t * 16.0) * attack
    data:setSample(i, math.max(-1, math.min(1, body + ring + ping)))
  end
  return love.audio.newSource(data, "static")
end

local function makeSurprisePopSound()
  -- Magical rainbow burst chord for surprise bricks
  local rate = 44100
  local duration = 0.52
  local samples = math.floor(rate * duration)
  local data = love.sound.newSoundData(samples, rate, 16, 1)
  local notes = {
    { t0 = 0.00, freq = 523.25 },
    { t0 = 0.05, freq = 659.25 },
    { t0 = 0.10, freq = 783.99 },
    { t0 = 0.15, freq = 1046.50 },
    { t0 = 0.21, freq = 1318.51 },
  }
  for i = 0, samples - 1 do
    local t = i / rate
    local sample = 0
    for _, n in ipairs(notes) do
      if t >= n.t0 then
        local lt = t - n.t0
        local env = math.min(1, lt / 0.008) * math.exp(-lt * 5.0)
        sample = sample + (math.sin(2 * math.pi * n.freq * t)
          + 0.25 * math.sin(2 * math.pi * n.freq * 2 * t)) * 0.20 * env
      end
    end
    data:setSample(i, math.max(-1, math.min(1, sample)))
  end
  return love.audio.newSource(data, "static")
end

local function makeScoopSound()
  -- Cheerful rising chime when the orb is scooped from the rainbow floor
  local rate = 44100
  local duration = 0.34
  local samples = math.floor(rate * duration)
  local data = love.sound.newSoundData(samples, rate, 16, 1)
  local notes = {
    { t0 = 0.00, freq = 440.00 },
    { t0 = 0.07, freq = 587.33 },
    { t0 = 0.14, freq = 783.99 },
  }
  for i = 0, samples - 1 do
    local t = i / rate
    local sample = 0
    for _, n in ipairs(notes) do
      if t >= n.t0 then
        local lt = t - n.t0
        local env = math.min(1, lt / 0.008) * math.exp(-lt * 6.5)
        sample = sample + (math.sin(2 * math.pi * n.freq * t)
          + 0.22 * math.sin(2 * math.pi * n.freq * 2 * t)) * 0.24 * env
      end
    end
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

local function loadVoices(paths)
  local list = {}
  for _, path in ipairs(paths) do
    local ok, src = pcall(love.audio.newSource, path, "static")
    if ok and src then
      src:setVolume(1.0)
      table.insert(list, src)
    end
  end
  return list
end

function Audio.load()
  Audio.bounce = makeBounceSound()
  Audio.bounce:setVolume(0.24)

  Audio.wall = makeWallSound()
  Audio.wall:setVolume(0.18)

  Audio.scoop = makeScoopSound()
  Audio.scoop:setVolume(0.24)

  Audio.surprise = makeSurprisePopSound()
  Audio.surprise:setVolume(0.26)

  -- C Major Pentatonic rising xylophone scale (C5 -> E6)
  local freqs = { 523.25, 587.33, 659.25, 783.99, 880.00, 1046.50, 1174.66, 1318.51 }
  Audio.popNotes = {}
  for i, f in ipairs(freqs) do
    local s = makeXylophoneNote(f)
    s:setVolume(0.25)
    Audio.popNotes[i] = s
  end
  Audio.comboIndex = 0

  Audio.startHarp = makeArpeggioSound({
    { t0 = 0.00, freq = 523.25 },
    { t0 = 0.08, freq = 659.25 },
    { t0 = 0.16, freq = 783.99 },
    { t0 = 0.24, freq = 1046.50 },
  }, 0.85, 3.8, 0.22)
  Audio.startHarp:setVolume(0.24)

  Audio.fanfare = makeArpeggioSound({
    { t0 = 0.00, freq = 523.25 },
    { t0 = 0.10, freq = 659.25 },
    { t0 = 0.20, freq = 783.99 },
    { t0 = 0.30, freq = 1046.50 },
    { t0 = 0.44, freq = 880.00 },
    { t0 = 0.56, freq = 1046.50 },
    { t0 = 0.70, freq = 1318.51 },
  }, 1.45, 2.8, 0.20)
  Audio.fanfare:setVolume(0.26)

  AudioLibrary.load("girl")
  Audio.voiceCooldown = 0
end

function Audio.update(dt)
  if Audio.voiceCooldown > 0 then
    Audio.voiceCooldown = math.max(0, Audio.voiceCooldown - dt)
  end
end

function Audio.playBounce()
  if not Audio.bounce then return end
  Audio.comboIndex = 0
  Audio.bounce:stop()
  Audio.bounce:setPitch(0.96 + math.random() * 0.08)
  Audio.bounce:play()
end

function Audio.playWall()
  if not Audio.wall then return end
  Audio.wall:stop()
  Audio.wall:setPitch(0.95 + math.random() * 0.10)
  Audio.wall:play()
end

function Audio.playScoop()
  if not Audio.scoop then return end
  Audio.comboIndex = 0
  Audio.scoop:stop()
  Audio.scoop:play()
end

function Audio.playBrickPop(isSurprise)
  if isSurprise and Audio.surprise then
    Audio.surprise:stop()
    Audio.surprise:play()
    if Audio.voiceCooldown <= 0 then
      AudioLibrary.play("girl", { "cute", "magic", "action", "giggle" })
      Audio.voiceCooldown = 1.4
    end
    return
  end

  if Audio.popNotes and #Audio.popNotes > 0 then
    Audio.comboIndex = (Audio.comboIndex % #Audio.popNotes) + 1
    local s = Audio.popNotes[Audio.comboIndex]
    s:stop()
    s:setPitch(0.99 + math.random() * 0.02)
    s:play()
  end

  if Audio.voiceCooldown <= 0 and math.random() < 0.38 then
    AudioLibrary.play("girl", { "joy", "cute", "magic", "action", "giggle" })
    Audio.voiceCooldown = 1.8
  end
end

function Audio.playStart()
  if Audio.startHarp then
    Audio.startHarp:stop()
    Audio.startHarp:play()
  end
end

function Audio.playWin()
  if Audio.fanfare then
    Audio.fanfare:stop()
    Audio.fanfare:play()
  end
  AudioLibrary.play("girl", "celebration")
  Audio.voiceCooldown = 2.0
end

return Audio
