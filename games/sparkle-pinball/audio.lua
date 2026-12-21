-- audio.lua: Synthesized pinball SFX and princess voice bank for Princess Sparkle Pinball

local AudioLibrary = require("assets.audio.audio_library")
local Audio = {}

local function makeFlipperSound()
  -- Crisp, cheerful pastel flipper clack-chime
  local rate = 44100
  local duration = 0.12
  local samples = math.floor(rate * duration)
  local data = love.sound.newSoundData(samples, rate, 16, 1)
  local phase = 0
  for i = 0, samples - 1 do
    local t = i / rate
    local p = t / duration
    local freq = 280 + 380 * (1 - (1 - p) * (1 - p))
    phase = phase + 2 * math.pi * freq / rate
    local env = math.min(1, t / 0.004) * math.exp(-t * 28)
    local click = math.sin(2 * math.pi * 1200 * t) * math.exp(-t * 95) * 0.25
    local body = (math.sin(phase) + 0.22 * math.sin(phase * 2)) * 0.34 * env
    data:setSample(i, math.max(-1, math.min(1, body + click)))
  end
  return love.audio.newSource(data, "static")
end

local function makeBumperNote(freq)
  -- Bouncy mushroom/heart bumper boing + bright musical chime
  local rate = 44100
  local duration = 0.30
  local samples = math.floor(rate * duration)
  local data = love.sound.newSoundData(samples, rate, 16, 1)
  local phase = 0
  for i = 0, samples - 1 do
    local t = i / rate
    local p = t / duration
    local bend = freq * (0.92 + 0.12 * math.min(1, p * 5))
    phase = phase + 2 * math.pi * bend / rate
    local attack = math.min(1, t / 0.005)
    local env = attack * math.exp(-t * 7.2)
    local body = math.sin(phase) * 0.50 * env
    local over = math.sin(phase * 2.0) * 0.20 * attack * math.exp(-t * 11.5)
    local sparkle = math.sin(phase * 3.0) * 0.10 * attack * math.exp(-t * 17.0)
    data:setSample(i, math.max(-1, math.min(1, body + over + sparkle)))
  end
  return love.audio.newSource(data, "static")
end

local function makeSpinnerTrill()
  -- Quick shimmering trill when the orb zips through the rainbow spinner
  local rate = 44100
  local duration = 0.16
  local samples = math.floor(rate * duration)
  local data = love.sound.newSoundData(samples, rate, 16, 1)
  local notes = {
    { t0 = 0.00, freq = 783.99 },
    { t0 = 0.04, freq = 1046.50 },
    { t0 = 0.08, freq = 1318.51 },
  }
  for i = 0, samples - 1 do
    local t = i / rate
    local sample = 0
    for _, n in ipairs(notes) do
      if t >= n.t0 then
        local lt = t - n.t0
        local env = math.min(1, lt / 0.004) * math.exp(-lt * 24)
        sample = sample + math.sin(2 * math.pi * n.freq * t) * 0.24 * env
      end
    end
    data:setSample(i, math.max(-1, math.min(1, sample)))
  end
  return love.audio.newSource(data, "static")
end

local function makeCloudBoing()
  -- Soft, cozy rainbow cloud cushion bounce
  local rate = 44100
  local duration = 0.24
  local samples = math.floor(rate * duration)
  local data = love.sound.newSoundData(samples, rate, 16, 1)
  local phase = 0
  for i = 0, samples - 1 do
    local t = i / rate
    local p = t / duration
    local freq = 260 + 260 * math.sin(p * math.pi * 0.85)
    phase = phase + 2 * math.pi * freq / rate
    local env = math.min(1, p / 0.10) * math.exp(-p * 4.2)
    local wave = (math.sin(phase) + 0.20 * math.sin(phase * 2)) * 0.32 * env
    data:setSample(i, math.max(-1, math.min(1, wave)))
  end
  return love.audio.newSource(data, "static")
end

local function makeWallTap()
  -- Gentle soft rail tap
  local rate = 44100
  local duration = 0.08
  local samples = math.floor(rate * duration)
  local data = love.sound.newSoundData(samples, rate, 16, 1)
  for i = 0, samples - 1 do
    local t = i / rate
    local env = math.min(1, t / 0.004) * math.exp(-t * 45)
    local wave = (math.sin(2 * math.pi * 620 * t) * 0.7
      + math.sin(2 * math.pi * 1240 * t) * 0.3) * 0.20 * env
    data:setSample(i, math.max(-1, math.min(1, wave)))
  end
  return love.audio.newSource(data, "static")
end

local function makeLaunchSound()
  -- Springy rainbow plunger launch chime
  local rate = 44100
  local duration = 0.32
  local samples = math.floor(rate * duration)
  local data = love.sound.newSoundData(samples, rate, 16, 1)
  local phase = 0
  for i = 0, samples - 1 do
    local t = i / rate
    local p = t / duration
    local freq = 320 + 540 * p * p
    phase = phase + 2 * math.pi * freq / rate
    local env = math.min(1, t / 0.008) * math.exp(-t * 6.5)
    local wave = (math.sin(phase) + 0.25 * math.sin(phase * 2)) * 0.30 * env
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
  Audio.flipper = makeFlipperSound()
  Audio.flipper:setVolume(0.22)

  Audio.wall = makeWallTap()
  Audio.wall:setVolume(0.18)

  Audio.cloud = makeCloudBoing()
  Audio.cloud:setVolume(0.24)

  Audio.spinner = makeSpinnerTrill()
  Audio.spinner:setVolume(0.22)

  Audio.launch = makeLaunchSound()
  Audio.launch:setVolume(0.24)

  -- C Major Pentatonic scale for rising bumper hits
  local scale = { 523.25, 587.33, 659.25, 783.99, 880.00, 1046.50, 1174.66, 1318.51 }
  Audio.bumperNotes = {}
  for i, freq in ipairs(scale) do
    local src = makeBumperNote(freq)
    src:setVolume(0.26)
    Audio.bumperNotes[i] = src
  end

  Audio.multiball = makeArpeggioSound({
    { t0 = 0.00, freq = 523.25 },
    { t0 = 0.06, freq = 659.25 },
    { t0 = 0.12, freq = 783.99 },
    { t0 = 0.18, freq = 1046.50 },
    { t0 = 0.25, freq = 1318.51 },
  }, 0.65, 4.5, 0.24)
  Audio.multiball:setVolume(0.28)

  Audio.start = makeArpeggioSound({
    { t0 = 0.00, freq = 523.25 },
    { t0 = 0.08, freq = 659.25 },
    { t0 = 0.16, freq = 783.99 },
    { t0 = 0.24, freq = 1046.50 },
  }, 0.72, 4.2, 0.26)
  Audio.start:setVolume(0.26)

  Audio.win = makeArpeggioSound({
    { t0 = 0.00, freq = 523.25 },
    { t0 = 0.10, freq = 659.25 },
    { t0 = 0.20, freq = 783.99 },
    { t0 = 0.30, freq = 1046.50 },
    { t0 = 0.42, freq = 1318.51 },
    { t0 = 0.56, freq = 1567.98 },
  }, 1.25, 2.8, 0.24)
  Audio.win:setVolume(0.28)

  AudioLibrary.load("girl")
  Audio.voiceCooldown = 0
end

function Audio.update(dt)
  if Audio.voiceCooldown > 0 then
    Audio.voiceCooldown = math.max(0, Audio.voiceCooldown - dt)
  end
end

function Audio.play(src, pitch)
  if not src then return end
  src:stop()
  src:setPitch(pitch or 1.0)
  src:play()
end

function Audio.playBumper(combo)
  if not Audio.bumperNotes or #Audio.bumperNotes == 0 then return end
  local idx = ((combo - 1) % #Audio.bumperNotes) + 1
  Audio.play(Audio.bumperNotes[idx], 1.0)
end

function Audio.playHitVoice()
  if Audio.voiceCooldown > 0 then return end
  Audio.voiceCooldown = 1.8
  AudioLibrary.play("girl", { "joy", "magic", "action", "giggle" })
end

function Audio.playWinVoice()
  Audio.voiceCooldown = 2.0
  AudioLibrary.play("girl", "celebration")
end

return Audio
