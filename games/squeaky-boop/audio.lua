-- Synthesized squeaky-toy / fairy sounds + normalized shared girl voice clips
local AudioLibrary = require("assets.audio.audio_library")
local Audio = {}

local SR = 22050
local PI2 = math.pi * 2

local function makeSource(duration, fn)
  local n = math.floor(SR * duration)
  local data = love.sound.newSoundData(n, SR, 16, 1)
  for i = 0, n - 1 do
    local t = i / SR
    local s = fn(t, duration)
    if s > 1 then s = 1 elseif s < -1 then s = -1 end
    data:setSample(i, s)
  end
  return love.audio.newSource(data, "static")
end

local function makeChime(freq)
  return makeSource(0.32, function(t, d)
    local env = math.exp(-t * 9.5) * math.min(1, t * 80)
    local s = math.sin(PI2 * freq * t) * 0.65
      + math.sin(PI2 * freq * 2.0 * t) * 0.25 * math.exp(-t * 14)
      + math.sin(PI2 * freq * 3.0 * t) * 0.10 * math.exp(-t * 20)
    return s * env * 0.24
  end)
end

function Audio.load()
  -- Bouncy squeaky-toy boop ("boing-squeak!")
  Audio.squeak = makeSource(0.24, function(t, d)
    local env = math.sin(math.min(1, t / 0.015) * math.pi * 0.5) * math.exp(-t * 11)
    -- Upward squeak chirp + bouncy spring undertone
    local f1 = 760 + 620 * math.sin(math.min(1, t / 0.12) * math.pi)
    local f2 = 340 + 180 * math.sin(t * 28)
    local s = math.sin(PI2 * f1 * t) * 0.62
      + math.sin(PI2 * f1 * 2.0 * t) * 0.18
      + math.sin(PI2 * f2 * t) * 0.28
    return s * env * 0.26
  end)

  -- Gentle soft rubber squeak when swinging over an empty spot
  Audio.whiff = makeSource(0.14, function(t, d)
    local env = math.min(1, t * 70) * math.exp(-t * 18)
    local f = 520 + 180 * (t / d)
    return math.sin(PI2 * f * t) * env * 0.18
  end)

  -- Tiny soft step pop when moving Left / Right
  Audio.step = makeSource(0.075, function(t, d)
    local env = math.min(1, t * 120) * math.exp(-t * 32)
    local f = 440 + 140 * (t / d)
    return math.sin(PI2 * f * t) * env * 0.16
  end)

  -- Cheerful pop-up bloop
  Audio.popup = makeSource(0.14, function(t, d)
    local env = math.min(1, t * 90) * math.exp(-t * 17)
    local f = 320 + 380 * (t / d)
    return (math.sin(PI2 * f * t) * 0.75 + math.sin(PI2 * f * 2 * t) * 0.25) * env * 0.20
  end)

  -- Gentle downward bloop when a critter ducks away (Level 4+)
  Audio.hide = makeSource(0.16, function(t, d)
    local env = math.min(1, t * 60) * math.exp(-t * 14)
    local f = 480 - 220 * (t / d)
    return math.sin(PI2 * f * t) * env * 0.16
  end)

  -- Rising C Major Pentatonic chimes across 10 boops
  local notes = { 523.25, 587.33, 659.25, 783.99, 880.00, 1046.50, 1174.66, 1318.51, 1567.98, 1760.00 }
  Audio.chimes = {}
  for i, freq in ipairs(notes) do
    Audio.chimes[i] = makeChime(freq)
  end

  -- Warm start harp arpeggio
  Audio.start = makeSource(0.75, function(t, d)
    local arp = { 523.25, 659.25, 783.99, 1046.50, 1318.51 }
    local out = 0
    for i, f in ipairs(arp) do
      local st = (i - 1) * 0.085
      if t >= st then
        local lt = t - st
        local env = math.min(1, lt * 60) * math.exp(-lt * 6.5)
        out = out + (math.sin(PI2 * f * lt) * 0.7 + math.sin(PI2 * f * 2 * lt) * 0.25) * env
      end
    end
    return out * 0.22
  end)

  -- Joyful level-up fanfare
  Audio.win = makeSource(1.15, function(t, d)
    local melody = {
      { 0.00, 523.25, 0.16 },
      { 0.12, 659.25, 0.16 },
      { 0.24, 783.99, 0.16 },
      { 0.36, 1046.50, 0.28 },
      { 0.56, 880.00, 0.16 },
      { 0.70, 1046.50, 0.42 },
    }
    local out = 0
    for _, n in ipairs(melody) do
      local st, f, dur = n[1], n[2], n[3]
      if t >= st and t <= st + dur + 0.25 then
        local lt = t - st
        local env = math.min(1, lt * 70) * math.exp(-lt * 5.2)
        out = out + (math.sin(PI2 * f * lt) * 0.65 + math.sin(PI2 * f * 2 * lt) * 0.25) * env
      end
    end
    return out * 0.24
  end)

  -- Shared normalized girl voice bank (category-based random selection)
  AudioLibrary.load("girl")
end

function Audio.play(src, pitch)
  if not src then return end
  src:stop()
  src:setPitch(pitch or 1.0)
  src:play()
end

function Audio.playChime(stepIndex)
  if not Audio.chimes or #Audio.chimes == 0 then return end
  local idx = math.max(1, math.min(#Audio.chimes, stepIndex))
  Audio.play(Audio.chimes[idx], 1.0)
end

function Audio.playBoopVoice(critterKind)
  if critterKind == "unicorn" then
    AudioLibrary.play("girl", "magic")
  else
    AudioLibrary.play("girl", { "giggle", "action", "cute", "joy" })
  end
end

function Audio.playWinVoice()
  AudioLibrary.play("girl", "celebration")
end

return Audio
