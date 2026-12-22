-- World state and game logic for Magic Bubbles (R36H, 640x480)
-- Controls: Fly with D-Pad/Stick/Arrows/WASD; press A/B/X/Y or Space to wave wand & pop bubbles!
-- Drops: 50% empty (pop + droplets), 40% common (heart, flower, butterfly), 10% special (unicorn, cupcake, star, crown)
local Audio = require("audio")

local World = {}

World.W = 640
World.H = 480
World.GOAL = 10

local BUBBLE_PALETTES = {
  { 1.00, 0.72, 0.86 }, -- pastel rose pink
  { 0.78, 0.72, 1.00 }, -- soft lavender
  { 0.64, 0.90, 1.00 }, -- sky aqua
  { 0.70, 0.96, 0.82 }, -- mint pastel
  { 1.00, 0.89, 0.62 }, -- butter gold
  { 1.00, 0.78, 0.68 }, -- warm peach
}

local PETAL_COLORS = {
  { 1.00, 0.68, 0.84 },
  { 1.00, 0.88, 0.52 },
  { 0.74, 0.90, 1.00 },
  { 0.84, 0.72, 1.00 },
  { 0.70, 0.96, 0.80 },
  { 1.00, 0.78, 0.62 },
}

local COMMON_DROPS = { "heart", "flower", "butterfly", "candy", "donut", "taco" }
local SPECIAL_DROPS = { "unicorn", "cupcake", "star", "crown", "rainbow", "kitty", "doggy" }

local function clamp(v, lo, hi)
  if v < lo then return lo end
  if v > hi then return hi end
  return v
end

function World.load()
  World.time = 0
  World.level = 1
  World.popped = 0
  World.state = "intro"
  World.introTimer = 0
  World.winTimer = 0

  World.fairy = {
    x = World.W * 0.5,
    y = World.H * 0.52,
    vx = 0,
    vy = 0,
    tilt = 0,
    facing = 1,
    wandTimer = 0,
    wandCooldown = 0,
    happyTimer = 0,
    bobPhase = 0,
  }

  World.bubbles = {}
  World.particles = {}
  World.popRings = {}
  World.surprises = {}
  World.petals = {}
  World.wandWaves = {}
  World.fireflies = {}

  -- Warm glowing forest fireflies
  for i = 1, 24 do
    table.insert(World.fireflies, {
      x = math.random(24, World.W - 24),
      y = math.random(50, World.H - 65),
      vx = (math.random() - 0.5) * 14,
      vy = (math.random() - 0.5) * 10,
      phase = math.random() * math.pi * 2,
      speed = 1.6 + math.random() * 1.6,
      size = 2.0 + math.random() * 2.2,
    })
  end

  World.seedIntroBubbles()
end

function World.getSpeedScale()
  return math.min(1.55, 1.0 + math.max(0, World.level - 2) * 0.14)
end

-- Drop table: starts at 30% empty (Level 1), gently ramping to 50% empty (Level 3+); 10% special
local function pickBubbleDrop()
  local emptyChance = math.min(0.50, 0.30 + (World.level - 1) * 0.10)
  local r = math.random()
  if r < emptyChance then
    return "empty", "empty"
  elseif r < 0.90 then
    return COMMON_DROPS[math.random(#COMMON_DROPS)], "common"
  else
    return SPECIAL_DROPS[math.random(#SPECIAL_DROPS)], "special"
  end
end

local function makeBubble(x, y, targetX, targetY, fromEdge)
  local kind, tier = pickBubbleDrop()
  local isMega = (World.level >= 3 and tier == "special" and math.random() < 0.45)
  local radius
  if World.level == 1 then
    radius = 32 + math.random(0, 6)
  elseif isMega then
    radius = 40 + math.random(0, 5)
  else
    radius = 27 + math.random(0, 7)
  end

  local speedScale = World.getSpeedScale()
  local vx, vy = 0, 0
  local mode = "bob"

  if World.level == 1 then
    mode = "bob"
  elseif World.level == 2 then
    mode = "drift"
    vx = (math.random() - 0.5) * 20
    vy = -(14 + math.random() * 10)
  elseif World.level == 3 then
    mode = "drift"
    vx = (math.random() - 0.5) * 28 * speedScale
    vy = -(20 + math.random() * 14) * speedScale
  else
    mode = "bounce"
    local angle = math.random() * math.pi * 2
    local spd = (30 + math.random() * 22) * speedScale
    vx = math.cos(angle) * spd
    vy = math.sin(angle) * spd
  end

  return {
    x = x,
    y = y,
    baseX = targetX or x,
    baseY = targetY or y,
    entering = fromEdge or false,
    vx = vx,
    vy = vy,
    r = radius,
    mode = mode,
    swayAmp = 9 + math.random() * 12,
    swaySpeed = 0.9 + math.random() * 0.8,
    phase = math.random() * math.pi * 2,
    wobblePhase = math.random() * math.pi * 2,
    kind = kind,
    tier = tier,
    isMega = isMega,
    color = BUBBLE_PALETTES[math.random(#BUBBLE_PALETTES)],
    hueShift = math.random() * math.pi * 2,
  }
end

-- Intro bubbles AND cute surprise items dancing in a playful ring around the fairy!
function World.seedIntroBubbles()
  World.bubbles = {}
  World.surprises = {}
  local count = 8
  for i = 1, count do
    local angle = (i - 1) * (math.pi * 2 / count)
    local rx = World.W * 0.5 + math.cos(angle) * 115
    local ry = World.H * 0.50 + math.sin(angle) * 78
    local b = makeBubble(rx, ry, rx, ry, false)
    b.orbitIndex = i
    b.orbitAngle = angle
    table.insert(World.bubbles, b)
  end

  local showcaseItems = {
    "unicorn", "cupcake", "kitty", "doggy", "rainbow", "crown",
    "star", "butterfly", "heart", "flower", "candy", "donut", "taco"
  }
  for i, kind in ipairs(showcaseItems) do
    local angle = (i - 1) * (math.pi * 2 / #showcaseItems)
    table.insert(World.surprises, {
      x = World.W * 0.5 + math.cos(angle) * 170,
      y = World.H * 0.50 + math.sin(angle) * 118,
      vx = 0,
      vy = 0,
      life = 0,
      kind = kind,
      tier = "special",
      spin = 0,
      phase = i * 0.7,
      orbitAngle = angle,
      isIntroShowcase = true,
    })
  end
end

-- Spawn a fresh wave of bubbles entering smoothly from all 4 sides
function World.spawnWaveFromAllSides(count)
  count = count or math.min(8, 5 + math.floor((World.level - 1) * 0.6))
  for i = 1, count do
    local side = ((i - 1) % 4) + 1 -- 1=left, 2=right, 3=top, 4=bottom
    local tx = math.random(76, World.W - 76)
    local ty = math.random(92, World.H - 96)
    local sx, sy
    if side == 1 then
      sx = -42 - math.random(0, 35)
      sy = ty + math.random(-35, 35)
    elseif side == 2 then
      sx = World.W + 42 + math.random(0, 35)
      sy = ty + math.random(-35, 35)
    elseif side == 3 then
      sx = tx + math.random(-35, 35)
      sy = -42 - math.random(0, 35)
    else
      sx = tx + math.random(-35, 35)
      sy = World.H + 42 + math.random(0, 35)
    end
    table.insert(World.bubbles, makeBubble(sx, sy, tx, ty, true))
  end
end

local function spawnSparkles(x, y, count, color, speedMin, speedMax)
  for i = 1, count do
    local angle = math.random() * math.pi * 2
    local spd = (speedMin or 35) + math.random() * ((speedMax or 115) - (speedMin or 35))
    local c = color or PETAL_COLORS[math.random(#PETAL_COLORS)]
    table.insert(World.particles, {
      x = x,
      y = y,
      vx = math.cos(angle) * spd,
      vy = math.sin(angle) * spd - 12,
      life = 0,
      maxLife = 0.45 + math.random() * 0.35,
      size = 3.2 + math.random() * 3.8,
      color = c,
      isStar = (i % 2 == 0),
    })
  end
end

local function spawnSurprise(x, y, kind, tier)
  if kind == "empty" then return end
  local vx = (math.random() - 0.5) * 34
  local vy = -38 - math.random() * 14
  if kind == "butterfly" then
    vx = ((math.random() < 0.5) and -1 or 1) * (42 + math.random() * 20)
    vy = -26 - math.random() * 14
  end
  table.insert(World.surprises, {
    x = x,
    y = y,
    vx = vx,
    vy = vy,
    life = 0,
    kind = kind,
    tier = tier,
    spin = (math.random() - 0.5) * 0.8,
    phase = math.random() * math.pi * 2,
    isIntroShowcase = false,
  })
end

local function spawnWinPetals()
  World.petals = {}
  for i = 1, 52 do
    table.insert(World.petals, {
      x = math.random(20, World.W - 20),
      y = math.random(-150, -10),
      vx = (math.random() - 0.5) * 40,
      vy = 48 + math.random() * 58,
      rot = math.random() * math.pi * 2,
      vrot = (math.random() - 0.5) * 5,
      w = 8 + math.random() * 4,
      h = 5 + math.random() * 3,
      color = PETAL_COLORS[math.random(#PETAL_COLORS)],
    })
  end
end

function World.popBubble(index)
  local b = World.bubbles[index]
  if not b then return end

  table.insert(World.popRings, {
    x = b.x,
    y = b.y,
    r = b.r * 0.75,
    maxR = b.r * 1.95,
    life = 0,
    maxLife = 0.34,
    color = b.color,
    rainbow = (b.tier == "special" or b.isMega),
  })

  local sparkCount = (b.tier == "special") and 22 or ((b.tier == "common") and 14 or 9)
  spawnSparkles(b.x, b.y, sparkCount, nil, 40, (b.tier == "special") and 160 or 115)
  spawnSurprise(b.x, b.y, b.kind, b.tier)

  table.remove(World.bubbles, index)

  if World.state == "playing" then
    Audio.playPop(b.kind, b.tier, World.popped + 1)

    -- Bubbles only count toward the level goal if there was an item inside!
    if b.kind ~= "empty" then
      World.popped = World.popped + 1
      World.fairy.happyTimer = 0.45

      if World.popped >= World.GOAL then
        World.state = "win"
        World.winTimer = 0
        spawnWinPetals()
        Audio.playWin()
      end
    end
  end
end

function World.triggerWandWave()
  local f = World.fairy
  if f.wandCooldown > 0 then return end
  f.wandTimer = 0.34
  f.wandCooldown = 0.24
  Audio.playWand()

  local wx = f.x + f.facing * 26
  local wy = f.y - 8

  table.insert(World.wandWaves, {
    x = wx,
    y = wy,
    r = 10,
    maxR = 44,
    life = 0,
    maxLife = 0.28,
  })
  spawnSparkles(wx, wy, 10, { 1.0, 0.92, 0.48 }, 35, 90)

  -- Tighter wand hitbox: pop ONLY the single closest bubble in range
  local popRadius = 34
  local bestIdx = nil
  local bestDistSq = math.huge
  for i = 1, #World.bubbles do
    local b = World.bubbles[i]
    local dx = b.x - wx
    local dy = b.y - wy
    local distSq = dx * dx + dy * dy
    local reach = popRadius + b.r
    if distSq <= reach * reach and distSq < bestDistSq then
      bestDistSq = distSq
      bestIdx = i
    end
  end

  if bestIdx then
    World.popBubble(bestIdx)
  end
end

function World.startPlayingFromIntro()
  World.state = "playing"
  World.bubbles = {}
  World.surprises = {}
  World.spawnWaveFromAllSides(6)
end

function World.advanceFromWin()
  World.level = World.level + 1
  World.popped = 0
  World.state = "playing"
  World.winTimer = 0
  World.petals = {}
  World.bubbles = {}
  World.spawnWaveFromAllSides()
  Audio.playStart()
end

function World.update(dt, dx, dy, actionPressed, anySkip)
  World.time = World.time + dt

  -- Gentle firefly drift
  for _, ff in ipairs(World.fireflies) do
    ff.x = ff.x + (ff.vx + math.sin(World.time * 1.2 + ff.phase) * 8) * dt
    ff.y = ff.y + (ff.vy + math.cos(World.time * 1.1 + ff.phase) * 6) * dt
    if ff.x < 12 then ff.x = World.W - 12 end
    if ff.x > World.W - 12 then ff.x = 12 end
    if ff.y < 36 then ff.y = World.H - 72 end
    if ff.y > World.H - 68 then ff.y = 40 end
  end

  -- Update particles
  for i = #World.particles, 1, -1 do
    local p = World.particles[i]
    p.life = p.life + dt
    p.x = p.x + p.vx * dt
    p.y = p.y + p.vy * dt
    p.vx = p.vx * (1 - 2.2 * dt)
    p.vy = p.vy * (1 - 1.8 * dt) + 26 * dt
    if p.life >= p.maxLife then
      table.remove(World.particles, i)
    end
  end

  -- Update pop rings
  for i = #World.popRings, 1, -1 do
    local r = World.popRings[i]
    r.life = r.life + dt
    if r.life >= r.maxLife then
      table.remove(World.popRings, i)
    end
  end

  -- Update wand waves
  for i = #World.wandWaves, 1, -1 do
    local w = World.wandWaves[i]
    w.life = w.life + dt
    if w.life >= w.maxLife then
      table.remove(World.wandWaves, i)
    end
  end

  -- Update released surprises: float gently until they leave the screen!
  for i = #World.surprises, 1, -1 do
    local s = World.surprises[i]
    s.life = s.life + dt
    if not s.isIntroShowcase then
      if s.kind == "butterfly" then
        s.x = s.x + s.vx * dt
        s.y = s.y + (s.vy + math.sin(World.time * 9 + s.phase) * 24) * dt
      else
        s.x = s.x + (s.vx + math.sin(World.time * 2.5 + s.phase) * 16) * dt
        s.y = s.y + s.vy * dt
      end
      if s.y < -42 or s.x < -42 or s.x > World.W + 42 then
        table.remove(World.surprises, i)
      end
    end
  end

  -- Update fairy timers
  local f = World.fairy
  f.bobPhase = f.bobPhase + dt * 3.4
  if f.wandTimer > 0 then f.wandTimer = math.max(0, f.wandTimer - dt) end
  if f.wandCooldown > 0 then f.wandCooldown = math.max(0, f.wandCooldown - dt) end
  if f.happyTimer > 0 then f.happyTimer = math.max(0, f.happyTimer - dt) end

  -- Intro state (3.8s, skippable after 0.35s): bubbles dance joyfully around the fairy!
  if World.state == "intro" then
    World.introTimer = World.introTimer + dt
    f.x = World.W * 0.5 + math.sin(World.introTimer * 2.2) * 18
    f.y = World.H * 0.50 + math.sin(World.introTimer * 4.4) * 12
    f.facing = (math.cos(World.introTimer * 2.2) >= 0) and 1 or -1
    f.happyTimer = 0.2

    for i, b in ipairs(World.bubbles) do
      local baseAngle = b.orbitAngle or ((i - 1) * (math.pi * 2 / math.max(1, #World.bubbles)))
      local a = baseAngle + World.introTimer * 1.45
      local radiusX = 104 + math.sin(World.introTimer * 3.0 + i) * 14
      local radiusY = 68 + math.cos(World.introTimer * 2.6 + i) * 12
      b.x = f.x + math.cos(a) * radiusX
      b.y = f.y + math.sin(a) * radiusY + math.sin(World.introTimer * 4.5 + i * 1.2) * 8
    end

    for i, s in ipairs(World.surprises) do
      if s.isIntroShowcase then
        local a = (s.orbitAngle or 0) - World.introTimer * 1.05
        local radiusX = 188 + math.sin(World.introTimer * 2.4 + i) * 12
        local radiusY = 128 + math.cos(World.introTimer * 2.2 + i) * 10
        s.x = f.x + math.cos(a) * radiusX
        s.y = f.y + math.sin(a) * radiusY + math.sin(World.introTimer * 4.0 + i) * 7
      end
    end

    if (anySkip and World.introTimer > 0.35) or World.introTimer >= 3.8 then
      World.startPlayingFromIntro()
    end
    return
  end

  -- Wordless win celebration (~3.0s, skippable after 1.5s)
  if World.state == "win" then
    World.winTimer = World.winTimer + dt
    local targetX = World.W * 0.5 + math.sin(World.winTimer * 4.5) * 44
    local targetY = World.H * 0.46 + math.abs(math.sin(World.winTimer * 6.0)) * -24
    f.x = f.x + (targetX - f.x) * math.min(1, dt * 6)
    f.y = f.y + (targetY - f.y) * math.min(1, dt * 6)
    f.facing = (math.cos(World.winTimer * 4.5) >= 0) and 1 or -1
    f.happyTimer = 0.5

    for _, c in ipairs(World.petals) do
      c.x = c.x + c.vx * dt + math.sin(World.time * 3 + c.rot) * 18 * dt
      c.y = c.y + c.vy * dt
      c.rot = c.rot + c.vrot * dt
      if c.y > World.H + 20 then
        c.y = -15
        c.x = math.random(20, World.W - 20)
      end
    end

    if math.random() < dt * 9 then
      spawnSparkles(
        f.x + (math.random() - 0.5) * 120,
        f.y + (math.random() - 0.5) * 90,
        3, nil, 25, 70
      )
    end

    if (anySkip and World.winTimer > 1.5) or World.winTimer >= 3.0 then
      World.advanceFromWin()
    end
    return
  end

  -- Playing state: smooth 8-direction fairy flight
  local len = math.sqrt(dx * dx + dy * dy)
  if len > 1 then
    dx = dx / len
    dy = dy / len
  end

  local speed = 240
  f.vx = f.vx + (dx * speed - f.vx) * math.min(1, dt * 11)
  f.vy = f.vy + (dy * speed - f.vy) * math.min(1, dt * 11)
  f.x = clamp(f.x + f.vx * dt, 36, World.W - 36)
  f.y = clamp(f.y + f.vy * dt, 62, World.H - 54)

  if math.abs(dx) > 0.1 then
    f.facing = (dx > 0) and 1 or -1
  end

  -- Smooth forward flight tilt (0 = upright hover, up to ~0.24 rad when flying fast)
  local targetTilt = (math.abs(f.vx) / speed) * 0.24
  f.tilt = f.tilt + (targetTilt - f.tilt) * math.min(1, dt * 10)

  -- Soft fairy-dust trail when moving
  if (math.abs(f.vx) > 28 or math.abs(f.vy) > 28) and math.random() < dt * 18 then
    table.insert(World.particles, {
      x = f.x + f.facing * 26 + (math.random() - 0.5) * 6,
      y = f.y - 8 + (math.random() - 0.5) * 6,
      vx = (math.random() - 0.5) * 18,
      vy = 10 + math.random() * 14,
      life = 0,
      maxLife = 0.42,
      size = 2.8 + math.random() * 2.0,
      color = { 1.0, 0.92, 0.54 },
      isStar = true,
    })
  end

  -- Button press pops bubbles! (No automatic touch-to-pop)
  if actionPressed then
    World.triggerWandWave()
    if World.state ~= "playing" then return end
  end

  -- Update bubbles
  for i = #World.bubbles, 1, -1 do
    local b = World.bubbles[i]
    if b.entering then
      -- Smoothly glide in from screen edges to target position
      b.x = b.x + (b.baseX - b.x) * math.min(1, dt * 2.8)
      b.y = b.y + (b.baseY - b.y) * math.min(1, dt * 2.8)
      local ddx, ddy = b.baseX - b.x, b.baseY - b.y
      if ddx * ddx + ddy * ddy < 16 then
        b.entering = false
      end
    elseif b.mode == "bob" then
      b.x = b.baseX + math.sin(World.time * b.swaySpeed + b.phase) * 8
      b.y = b.baseY + math.cos(World.time * 1.4 + b.phase) * 7
    elseif b.mode == "drift" then
      b.baseX = b.baseX + b.vx * dt
      if b.baseX < b.r + 18 or b.baseX > World.W - b.r - 18 then
        b.vx = -b.vx
        b.baseX = clamp(b.baseX, b.r + 18, World.W - b.r - 18)
      end
      b.y = b.y + b.vy * dt
      b.x = clamp(b.baseX + math.sin(World.time * b.swaySpeed + b.phase) * b.swayAmp, b.r + 12, World.W - b.r - 12)
      -- Wrap gently around top to bottom so bubbles never permanently vanish
      if b.y < -b.r - 20 then
        b.y = World.H + b.r + 14
      end
    else
      -- Level 4+: gentle bouncing bubbles
      b.x = b.x + b.vx * dt
      b.y = b.y + b.vy * dt
      if b.x < b.r + 14 then
        b.x = b.r + 14
        b.vx = math.abs(b.vx)
      elseif b.x > World.W - b.r - 14 then
        b.x = World.W - b.r - 14
        b.vx = -math.abs(b.vx)
      end
      if b.y < 58 + b.r then
        b.y = 58 + b.r
        b.vy = math.abs(b.vy)
      elseif b.y > World.H - 54 - b.r then
        b.y = World.H - 54 - b.r
        b.vy = -math.abs(b.vy)
      end
    end
  end

  -- When all bubbles are popped, a fresh wave enters from all 4 sides!
  if #World.bubbles == 0 and World.state == "playing" then
    World.spawnWaveFromAllSides()
  end
end

return World
