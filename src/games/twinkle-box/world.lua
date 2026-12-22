-- Twinkle Box: World State, Cat Animations, Particles & Rainbow Meter

local Audio = require("audio")

local World = {}

World.WIDTH = 640
World.HEIGHT = 480
World.INTRO_DURATION = 3.8
World.INTRO_SKIP_DELAY = 0.35
World.RAINBOW_GOAL = 20
World.RAINBOW_SHOW_DURATION = 8.5

-- Pastel palette echoing the R36H:
-- Left cluster (1-4, D-Pad): cozy lavender / pastel-plum / pink tones
-- Right cluster (5-8, Y/X/B/A): green (Y), blue (X), yellow (B), coral-red (A)
World.ORB_COLORS = {
  { 0.78, 0.58, 1.00 }, -- 1: D-Pad Left  (C5) - Soft Lavender
  { 0.96, 0.62, 0.88 }, -- 2: D-Pad Down  (D5) - Orchid Pink
  { 0.68, 0.52, 0.98 }, -- 3: D-Pad Up    (E5) - Royal Lavender
  { 0.88, 0.68, 1.00 }, -- 4: D-Pad Right (G5) - Lilac
  { 0.52, 0.92, 0.62 }, -- 5: Y / Left    (A5) - Pastel Green
  { 0.48, 0.78, 1.00 }, -- 6: X / Top     (C6) - Pastel Blue
  { 1.00, 0.90, 0.42 }, -- 7: B / Bottom  (D6) - Pastel Yellow
  { 1.00, 0.48, 0.54 }, -- 8: A / Right   (E6) - Pastel Coral-Red
}

local function makeOrbs()
  -- Left cluster (D-Pad cross) and Right cluster (Y/X/B/A diamond),
  -- softly echoing the R36H layout on either side of the cat
  local lx, ly = 122, 295
  local rx, ry = 518, 255
  local spread = 46
  local positions = {
    { lx - spread, ly },          -- 1: D-Pad Left
    { lx,          ly + spread }, -- 2: D-Pad Down
    { lx,          ly - spread }, -- 3: D-Pad Up
    { lx + spread, ly },          -- 4: D-Pad Right
    { rx - spread, ry },          -- 5: Y (Left, Green)
    { rx,          ry - spread }, -- 6: X (Top, Blue)
    { rx,          ry + spread }, -- 7: B (Bottom, Yellow)
    { rx + spread, ry },          -- 8: A (Right, Red)
  }
  local orbs = {}
  for i = 1, 8 do
    orbs[i] = {
      index = i,
      x = positions[i][1],
      y = positions[i][2],
      baseRadius = 21,
      pulse = 0,
      glow = 0,
      color = World.ORB_COLORS[i],
    }
  end
  return orbs
end

local function makeStars()
  local stars = {}
  for i = 1, 58 do
    stars[i] = {
      x = love.math.random(16, 624),
      y = love.math.random(14, 290),
      size = love.math.random() * 2.2 + 1.0,
      phase = love.math.random() * math.pi * 2,
      speed = love.math.random() * 2.2 + 1.2,
    }
  end
  return stars
end

local function makeClouds()
  local clouds = {}
  for i = 1, 5 do
    clouds[i] = {
      x = (i - 1) * 155 + love.math.random(-20, 20),
      y = love.math.random(65, 195),
      scale = love.math.random() * 0.45 + 0.75,
      speed = love.math.random() * 8 + 5,
    }
  end
  return clouds
end

function World.newState()
  local state = {
    mode = "intro", -- "intro" | "playing" (no win/lockout state)
    time = 0,
    introTimer = 0,

    voiceIdx = 1,
    voicePop = 0, -- scales instrument badge briefly on switch

    rainbowCount = 0,
    rainbowDisplay = 0, -- smoothly interpolated 0..1
    rainbowPulse = 0,
    rainbowShowTimer = 0, -- > 0 while full rainbow glows & tune plays
    nextTuneIdx = love.math.random(1, Audio.TUNE_COUNT),

    keySpin = 0, -- golden wind-up key rotation
    keySpinBoost = 0,
    stageHop = 0,

    cat = {
      x = 320,
      y = 310,
      hopY = 0,
      hopVel = 0,
      tilt = 0,
      targetTilt = 0,
      spin = 0,
      spinTimer = 0,
      happyTimer = 0,
      earWiggle = 0,
      blinkTimer = 2.4,
      blinking = false,
      pose = 0,
    },

    orbs = makeOrbs(),
    shoulders = {
      l2 = { x = 112, y = 42, w = 68, h = 28, pulse = 0, glow = 0, color = { 1.00, 0.78, 0.50 } }, -- L2: Glissando
      l1 = { x = 190, y = 42, w = 68, h = 28, pulse = 0, glow = 0, color = { 1.00, 0.90, 0.48 } }, -- L1: Tambourine
      r1 = { x = 450, y = 42, w = 68, h = 28, pulse = 0, glow = 0, color = { 1.00, 0.60, 0.80 } }, -- R1: Drum Pop
      r2 = { x = 528, y = 42, w = 68, h = 28, pulse = 0, glow = 0, color = { 0.76, 0.68, 1.00 } }, -- R2: Voice Switch
    },
    stars = makeStars(),
    clouds = makeClouds(),

    particles = {},
    notes = {},
    rings = {},
    shootingStars = {},
  }
  return state
end

local function spawnSparkles(state, x, y, color, count, speedMin, speedMax)
  for _ = 1, count do
    local a = love.math.random() * math.pi * 2
    local spd = love.math.random() * (speedMax - speedMin) + speedMin
    local life = love.math.random() * 0.55 + 0.45
    table.insert(state.particles, {
      x = x,
      y = y,
      vx = math.cos(a) * spd,
      vy = math.sin(a) * spd - 20,
      gravity = 70,
      size = love.math.random() * 4 + 3,
      life = life,
      maxLife = life,
      color = color,
      kind = (love.math.random() < 0.55) and "star" or "dot",
      rot = love.math.random() * math.pi * 2,
      rotSpd = (love.math.random() - 0.5) * 6,
    })
  end
end

local function spawnFloatingNote(state, x, y, color, big)
  table.insert(state.notes, {
    x = x,
    y = y,
    vx = (love.math.random() - 0.5) * 32,
    vy = -(love.math.random() * 45 + 55),
    life = 1.4,
    maxLife = 1.4,
    color = color,
    scale = big and 1.35 or 1.0,
    swayPhase = love.math.random() * math.pi * 2,
    double = love.math.random() < 0.45,
  })
end

local function spawnRing(state, x, y, color, maxRadius)
  table.insert(state.rings, {
    x = x,
    y = y,
    radius = 12,
    maxRadius = maxRadius or 90,
    life = 0.65,
    maxLife = 0.65,
    color = color,
  })
end

local function spawnHeartBurst(state, x, y, count)
  local colors = {
    { 1.00, 0.55, 0.78 },
    { 1.00, 0.76, 0.88 },
    { 1.00, 0.88, 0.50 },
    { 0.78, 0.66, 1.00 },
  }
  for _ = 1, count do
    local a = love.math.random() * math.pi * 2
    local spd = love.math.random() * 110 + 45
    local life = love.math.random() * 0.7 + 0.65
    table.insert(state.particles, {
      x = x,
      y = y,
      vx = math.cos(a) * spd,
      vy = math.sin(a) * spd - 45,
      gravity = 55,
      size = love.math.random() * 5 + 6,
      life = life,
      maxLife = life,
      color = colors[love.math.random(1, #colors)],
      kind = "heart",
      rot = (love.math.random() - 0.5) * 0.5,
      rotSpd = (love.math.random() - 0.5) * 2,
    })
  end
end

local function triggerRainbowTune(state)
  state.rainbowShowTimer = World.RAINBOW_SHOW_DURATION
  state.rainbowCount = World.RAINBOW_GOAL
  state.rainbowDisplay = 1.0
  state.keySpinBoost = 6.0

  Audio.playTune(state.nextTuneIdx, state.voiceIdx)
  state.nextTuneIdx = (state.nextTuneIdx % Audio.TUNE_COUNT) + 1

  -- Sparkle & floating note burst across the rainbow
  for i = 1, 5 do
    local fx = 100 + (i - 1) * 110
    local fy = 105 + (i % 2) * 35
    local col = World.ORB_COLORS[(i * 2) % 8 + 1]
    spawnSparkles(state, fx, fy, col, 14, 45, 145)
    spawnFloatingNote(state, fx, fy, col, true)
  end
end

local function addRainbowProgress(state, amount)
  if state.mode ~= "playing" then return end
  if state.rainbowShowTimer > 0 then
    -- Rainbow is already glowing & playing a tune; keep pulsing it gently
    state.rainbowPulse = 1.0
    return
  end
  state.rainbowCount = state.rainbowCount + amount
  state.rainbowPulse = 1.0
  if state.rainbowCount >= World.RAINBOW_GOAL then
    triggerRainbowTune(state)
  end
end

local function bounceCat(state, strength)
  local c = state.cat
  c.hopVel = -(strength or 175)
  c.happyTimer = 0.75
  c.earWiggle = 1.0
  c.pose = (c.pose % 3) + 1
  state.keySpinBoost = math.min(state.keySpinBoost + 2.2, 7.0)
end

function World.playNote(state, noteIdx)
  noteIdx = math.max(1, math.min(8, noteIdx))
  if state.rainbowShowTimer <= 0 then
    Audio.playNote(state.voiceIdx, noteIdx)
  end

  local orb = state.orbs[noteIdx]
  orb.pulse = 1.0
  orb.glow = 1.0

  local isHigh = noteIdx >= 5
  local isTop = noteIdx == 8
  spawnFloatingNote(state, orb.x, orb.y - 12, orb.color, isTop)
  spawnSparkles(state, orb.x, orb.y, orb.color, isTop and 22 or (isHigh and 14 or 9), 40, isTop and 170 or 125)
  spawnRing(state, orb.x, orb.y, orb.color, isTop and 105 or 72)

  if isTop then
    -- Extra rainbow firework high in the sky
    local fx = love.math.random(170, 470)
    local fy = love.math.random(80, 155)
    for k = 1, 3 do
      spawnSparkles(state, fx, fy, World.ORB_COLORS[love.math.random(1, 8)], 9, 50, 155)
    end
  end

  -- Tilt cat gently toward the played orb
  state.cat.targetTilt = (orb.x - 320) / 235 * 0.22
  bounceCat(state, isTop and 210 or 165)
  addRainbowProgress(state, 1)
end

function World.playTambourine(state)
  if state.rainbowShowTimer <= 0 then
    Audio.playTambourine()
  end
  local s = state.shoulders.l1
  s.pulse, s.glow = 1.0, 1.0
  local gold = s.color
  spawnRing(state, s.x, s.y, gold, 70)
  spawnRing(state, 320, 290, gold, 150)
  spawnSparkles(state, s.x, s.y, gold, 10, 35, 110)
  spawnSparkles(state, 320, 270, gold, 12, 65, 160)
  bounceCat(state, 150)
  addRainbowProgress(state, 1)
end

function World.playDrumPop(state)
  if state.rainbowShowTimer <= 0 then
    Audio.playDrumPop()
  end
  local s = state.shoulders.r1
  s.pulse, s.glow = 1.0, 1.0
  state.stageHop = 1.0
  local pink = s.color
  spawnRing(state, s.x, s.y, pink, 70)
  spawnHeartBurst(state, s.x, s.y + 8, 5)
  spawnHeartBurst(state, 320, 355, 8)
  spawnRing(state, 320, 375, pink, 120)
  bounceCat(state, 225)
  addRainbowProgress(state, 1)
end

function World.playGlissando(state)
  if state.rainbowShowTimer <= 0 then
    Audio.playGlissando(state.voiceIdx)
  end
  local s = state.shoulders.l2
  s.pulse, s.glow = 1.0, 1.0
  spawnRing(state, s.x, s.y, s.color, 85)
  spawnSparkles(state, s.x, s.y, s.color, 12, 40, 120)
  -- Shooting star arc launching from L2 across the sky
  table.insert(state.shootingStars, {
    x = s.x,
    y = s.y + 18,
    vx = 470,
    vy = 15,
    life = 1.15,
    maxLife = 1.15,
    trail = {},
  })
  for i = 1, 8 do
    state.orbs[i].glow = 0.85
  end
  bounceCat(state, 195)
  addRainbowProgress(state, 1)
end

function World.cycleVoice(state)
  state.voiceIdx = (state.voiceIdx % #Audio.VOICES) + 1
  state.voicePop = 1.0
  local s = state.shoulders.r2
  s.pulse, s.glow = 1.0, 1.0
  if state.rainbowShowTimer <= 0 then
    Audio.playVoiceSwitch()
  end
  -- Magical swirl from R2 and around the cat
  local c = World.ORB_COLORS[(state.voiceIdx * 2) % 8 + 1]
  spawnRing(state, s.x, s.y, c, 80)
  spawnSparkles(state, s.x, s.y, c, 12, 35, 110)
  spawnRing(state, 320, 305, c, 130)
  spawnSparkles(state, 320, 295, c, 14, 55, 145)
  bounceCat(state, 160)
end

function World.playGiggle(state)
  if state.rainbowShowTimer <= 0 then
    Audio.playGiggle()
  end
  state.cat.spinTimer = 0.72
  spawnHeartBurst(state, 320, 295, 14)
  bounceCat(state, 210)
  addRainbowProgress(state, 1)
end

function World.playStickChime(state, dx, dy)
  if state.rainbowShowTimer <= 0 then
    Audio.playChime()
  end
  state.cat.targetTilt = dx * 0.28
  state.cat.happyTimer = 0.45
  local sx = 320 + dx * 120
  local sy = 275 + dy * 70
  local c = World.ORB_COLORS[love.math.random(1, 8)]
  spawnSparkles(state, sx, sy, c, 6, 30, 85)
  state.keySpinBoost = math.min(state.keySpinBoost + 1.0, 5.0)
  addRainbowProgress(state, 1)
end

function World.update(state, dt)
  state.time = state.time + dt

  -- Mode timers
  if state.mode == "intro" then
    state.introTimer = state.introTimer + dt
    -- Gentle twirl and sparkle during intro
    state.cat.tilt = math.sin(state.time * 3.2) * 0.14
    state.cat.hopY = -math.abs(math.sin(state.time * 4.0)) * 16
    state.cat.happyTimer = 0.5
    if love.math.random() < dt * 7 then
      local ox = love.math.random(140, 500)
      local oy = love.math.random(130, 330)
      spawnSparkles(state, ox, oy, World.ORB_COLORS[love.math.random(1, 8)], 2, 15, 45)
    end
    if state.introTimer >= World.INTRO_DURATION then
      state.mode = "playing"
      state.cat.hopY = 0
    end
  else
    -- Playing mode: cat hop physics (always playable, even during rainbow tune!)
    local c = state.cat
    if c.hopY < 0 or c.hopVel < 0 then
      c.hopVel = c.hopVel + 620 * dt
      c.hopY = c.hopY + c.hopVel * dt
      if c.hopY >= 0 then
        c.hopY = 0
        c.hopVel = 0
      end
    end

    if state.rainbowShowTimer > 0 then
      state.rainbowShowTimer = state.rainbowShowTimer - dt
      -- Gentle happy sway & sparkles while the rainbow glows and tune plays
      c.happyTimer = math.max(c.happyTimer, 0.3)
      c.targetTilt = math.sin(state.time * 6.5) * 0.16
      if love.math.random() < dt * 11 then
        local fx = love.math.random(90, 550)
        local fy = love.math.random(60, 210)
        spawnSparkles(state, fx, fy, World.ORB_COLORS[love.math.random(1, 8)], 3, 30, 105)
      end
      if state.rainbowShowTimer <= 0 then
        state.rainbowShowTimer = 0
        state.rainbowCount = 0
      end
    end

    c.tilt = c.tilt + (c.targetTilt - c.tilt) * math.min(1, dt * 8)
    c.targetTilt = c.targetTilt * math.max(0, 1 - dt * 2.2)
  end

  -- Cat spin, blink, ears, happy timer
  local c = state.cat
  if c.spinTimer > 0 then
    c.spinTimer = math.max(0, c.spinTimer - dt)
    c.spin = (1 - c.spinTimer / 0.72) * math.pi * 2
  else
    c.spin = 0
  end
  if c.happyTimer > 0 then
    c.happyTimer = math.max(0, c.happyTimer - dt)
  end
  if c.earWiggle > 0 then
    c.earWiggle = math.max(0, c.earWiggle - dt * 2.8)
  end
  c.blinkTimer = c.blinkTimer - dt
  if c.blinkTimer <= 0 then
    c.blinking = not c.blinking
    c.blinkTimer = c.blinking and 0.13 or (love.math.random() * 2.6 + 2.0)
  end

  -- Music box wind-up key & stage hop
  state.keySpinBoost = math.max(0, state.keySpinBoost - dt * 3.0)
  state.keySpin = state.keySpin + (1.1 + state.keySpinBoost) * dt
  if state.stageHop > 0 then
    state.stageHop = math.max(0, state.stageHop - dt * 4.5)
  end

  -- Voice badge pop & rainbow meter smoothing
  if state.voicePop > 0 then
    state.voicePop = math.max(0, state.voicePop - dt * 2.4)
  end
  local targetRainbow = math.min(1, state.rainbowCount / World.RAINBOW_GOAL)
  state.rainbowDisplay = state.rainbowDisplay + (targetRainbow - state.rainbowDisplay) * math.min(1, dt * 6)
  if state.rainbowPulse > 0 then
    state.rainbowPulse = math.max(0, state.rainbowPulse - dt * 2.5)
  end

  -- Orbs & shoulder chimes decay
  for _, orb in ipairs(state.orbs) do
    if orb.pulse > 0 then orb.pulse = math.max(0, orb.pulse - dt * 3.4) end
    if orb.glow > 0 then orb.glow = math.max(0, orb.glow - dt * 1.8) end
  end
  for _, s in pairs(state.shoulders) do
    if s.pulse > 0 then s.pulse = math.max(0, s.pulse - dt * 3.4) end
    if s.glow > 0 then s.glow = math.max(0, s.glow - dt * 1.8) end
  end

  -- Drifting clouds
  for _, c in ipairs(state.clouds) do
    c.x = c.x + c.speed * dt
    if c.x > World.WIDTH + 90 then
      c.x = -90
    end
  end

  -- Particles
  for i = #state.particles, 1, -1 do
    local p = state.particles[i]
    p.life = p.life - dt
    if p.life <= 0 then
      table.remove(state.particles, i)
    else
      p.vy = p.vy + p.gravity * dt
      p.x = p.x + p.vx * dt
      p.y = p.y + p.vy * dt
      p.rot = p.rot + p.rotSpd * dt
    end
  end

  -- Floating musical notes
  for i = #state.notes, 1, -1 do
    local n = state.notes[i]
    n.life = n.life - dt
    if n.life <= 0 then
      table.remove(state.notes, i)
    else
      n.x = n.x + (n.vx + math.sin(state.time * 4.5 + n.swayPhase) * 24) * dt
      n.y = n.y + n.vy * dt
    end
  end

  -- Expanding sparkle rings
  for i = #state.rings, 1, -1 do
    local r = state.rings[i]
    r.life = r.life - dt
    if r.life <= 0 then
      table.remove(state.rings, i)
    else
      local prog = 1 - (r.life / r.maxLife)
      r.radius = 12 + (r.maxRadius - 12) * prog
    end
  end

  -- Shooting stars
  for i = #state.shootingStars, 1, -1 do
    local s = state.shootingStars[i]
    s.life = s.life - dt
    if s.life <= 0 then
      table.remove(state.shootingStars, i)
    else
      s.x = s.x + s.vx * dt
      s.y = s.y + s.vy * dt
      s.vy = s.vy + 115 * dt
      table.insert(s.trail, { x = s.x, y = s.y })
      if #s.trail > 14 then table.remove(s.trail, 1) end
      if love.math.random() < dt * 28 then
        spawnSparkles(state, s.x, s.y, World.ORB_COLORS[love.math.random(1, 8)], 1, 15, 50)
      end
    end
  end
end

return World
