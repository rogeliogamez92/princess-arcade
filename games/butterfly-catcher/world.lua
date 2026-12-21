-- World state, princess movement, net swing, critter AI, and particles
local Audio = require("audio")

local World = {}

World.W = 640
World.H = 480
World.GOAL = 10

World.PALETTE = {
  { 1.00, 0.45, 0.74 }, -- rose pink
  { 0.76, 0.52, 1.00 }, -- lavender
  { 0.42, 0.94, 0.72 }, -- mint green
  { 1.00, 0.86, 0.34 }, -- sunny gold
  { 0.44, 0.82, 1.00 }, -- sky blue
  { 1.00, 0.62, 0.46 }, -- peach coral
  { 1.00, 0.38, 0.48 }, -- cherry berry
  { 0.30, 0.90, 0.92 }, -- turquoise
  { 0.72, 0.96, 0.44 }, -- lime blossom
  { 0.94, 0.42, 0.96 }, -- orchid magenta
  { 0.56, 0.64, 1.00 }, -- periwinkle
  { 1.00, 0.74, 0.32 }, -- apricot amber
}

World.state = "intro"
World.level = 1
World.score = 0
World.time = 0
World.introTimer = 0
World.winTimer = 0

World.princess = {}
World.critters = {}
World.introShowcase = {}
World.caughtSlots = {}
World.caughtSpirals = {}
World.catchRings = {}
World.flowers = {}
World.fireflies = {}
World.particles = {}
World.winButterflies = {}

local function clamp(v, lo, hi)
  if v < lo then return lo end
  if v > hi then return hi end
  return v
end

local function angleDiff(a, b)
  local d = (a - b + math.pi) % (math.pi * 2) - math.pi
  return d
end

local function spawnParticles(x, y, count, color, isRainbow)
  local shapes = { "star", "heart", "dot" }
  for _ = 1, count do
    local a = math.random() * math.pi * 2
    local spd = math.random(45, 185)
    local c = isRainbow and World.PALETTE[math.random(#World.PALETTE)] or color
    table.insert(World.particles, {
      x = x,
      y = y,
      vx = math.cos(a) * spd,
      vy = math.sin(a) * spd - 20,
      life = 0.55 + math.random() * 0.40,
      maxLife = 0.95,
      size = 4 + math.random() * 5,
      color = c,
      shape = shapes[math.random(#shapes)],
      rot = math.random() * math.pi * 2,
      rotSpd = (math.random() - 0.5) * 6,
    })
  end
end

local function spawnConfetti(count)
  for _ = 1, count do
    table.insert(World.particles, {
      x = math.random(40, World.W - 40),
      y = -math.random(10, 120),
      vx = (math.random() - 0.5) * 60,
      vy = 65 + math.random() * 75,
      life = 2.6 + math.random() * 1.0,
      maxLife = 3.6,
      size = 5 + math.random() * 4,
      color = World.PALETTE[math.random(#World.PALETTE)],
      shape = (math.random() < 0.4) and "star" or "dot",
      rot = math.random() * math.pi * 2,
      rotSpd = (math.random() - 0.5) * 8,
    })
  end
end

local function initGarden()
  World.flowers = {}
  local cols, rows = 4, 2
  local cellW = (World.W - 120) / cols
  local cellH = (World.H - 150) / rows
  for r = 1, rows do
    for c = 1, cols do
      local fx = 60 + (c - 0.5) * cellW + math.random(-28, 28)
      local fy = 104 + (r - 0.5) * cellH + math.random(-22, 22)
      table.insert(World.flowers, {
        x = clamp(fx, 52, World.W - 52),
        y = clamp(fy, 98, World.H - 48),
        color = World.PALETTE[math.random(#World.PALETTE)],
        petals = 5,
        size = 7 + math.random() * 3,
        phase = math.random() * math.pi * 2,
        sway = 0,
        swayVel = 0,
      })
    end
  end

  World.fireflies = {}
  for _ = 1, 8 do
    table.insert(World.fireflies, {
      x = math.random(28, World.W - 28),
      y = math.random(80, World.H - 28),
      vx = (math.random() - 0.5) * 12,
      vy = (math.random() - 0.5) * 10,
      phase = math.random() * math.pi * 2,
      speed = 1.2 + math.random() * 1.4,
      size = 1.4 + math.random() * 0.9,
    })
  end
end

local function getLevelSpeed()
  local capped = math.min(World.level, 6)
  return 44 + (capped - 1) * 11
end

local function spawnCritter(forceEdge)
  local x, y
  if forceEdge then
    local side = math.random(4)
    if side == 1 then
      x, y = 26, math.random(96, World.H - 48)
    elseif side == 2 then
      x, y = World.W - 26, math.random(96, World.H - 48)
    elseif side == 3 then
      x, y = math.random(48, World.W - 48), 86
    else
      x, y = math.random(48, World.W - 48), World.H - 30
    end
  else
    for _ = 1, 8 do
      x = math.random(60, World.W - 60)
      y = math.random(100, World.H - 55)
      local dx = x - World.princess.x
      local dy = y - World.princess.y
      if dx * dx + dy * dy > 110 * 110 then
        break
      end
    end
  end

  local kind = "butterfly"
  local roll = math.random()
  if roll < 0.80 then
    -- 80% butterflies (with occasional rainbow butterfly on Level 2+)
    if World.level >= 2 and roll > 0.74 then
      kind = "rainbow"
    else
      kind = "butterfly"
    end
  else
    -- 20% random surprise critters
    local surprises = { "fairy", "bee", "dragonfly", "ladybug", "bird", "pegacorn" }
    kind = surprises[math.random(#surprises)]
  end

  local baseSpeed = getLevelSpeed()
  local speed = baseSpeed * (0.85 + math.random() * 0.30)
  if kind == "fairy" or kind == "dragonfly" or kind == "bird" then
    speed = speed * 1.10
  elseif kind == "ladybug" or kind == "bee" then
    speed = speed * 0.90
  elseif kind == "pegacorn" then
    speed = speed * 1.05
  end

  local angle = math.random() * math.pi * 2
  local color = World.PALETTE[math.random(#World.PALETTE)]

  table.insert(World.critters, {
    kind = kind,
    x = x,
    y = y,
    vx = math.cos(angle) * speed,
    vy = math.sin(angle) * speed,
    speed = speed,
    angle = angle,
    color = color,
    wingPhase = math.random() * math.pi * 2,
    bobPhase = math.random() * math.pi * 2,
    turnTimer = 0.8 + math.random() * 1.6,
    restTimer = 0,
    restCooldown = (World.level == 1) and (1.2 + math.random() * 2.0) or (2.6 + math.random() * 3.0),
    targetFlower = nil,
    trailTimer = 0,
    scale = (kind == "rainbow" or kind == "pegacorn") and 1.12 or (0.95 + math.random() * 0.15),
  })
end

local function targetCritterCount()
  return (World.level == 1) and 5 or 6
end

function World.resetRound()
  World.score = 0
  World.caughtSlots = {}
  World.caughtSpirals = {}
  World.catchRings = {}
  World.critters = {}
  World.winButterflies = {}

  World.princess = {
    x = World.W * 0.5,
    y = World.H * 0.56,
    speed = 168,
    facingAngle = 0,
    walkCycle = 0,
    isMoving = false,
    happyTimer = 0,
    swingTimer = 0,
    swingDuration = 0.25,
    swingCooldown = 0,
    swingAngle = 0,
    swingDir = 1,
    netGlowTimer = 0,
  }

  local count = targetCritterCount()
  for _ = 1, count do
    spawnCritter(false)
  end
end

function World.load()
  World.state = "intro"
  World.level = 1
  World.time = 0
  World.introTimer = 0
  World.winTimer = 0
  World.particles = {}
  initGarden()
  World.resetRound()

  -- Dance showcase of all 7 critter types around the princess during intro
  local showcaseKinds = {
    { kind = "butterfly", color = World.PALETTE[1] },
    { kind = "fairy", color = World.PALETTE[4] },
    { kind = "bee", color = World.PALETTE[4] },
    { kind = "dragonfly", color = World.PALETTE[8] },
    { kind = "ladybug", color = World.PALETTE[7] },
    { kind = "pegacorn", color = World.PALETTE[2] },
    { kind = "bird", color = World.PALETTE[5] },
  }
  World.introShowcase = {}
  for i, item in ipairs(showcaseKinds) do
    local a = ((i - 1) / #showcaseKinds) * math.pi * 2 - math.pi * 0.5
    table.insert(World.introShowcase, {
      kind = item.kind,
      color = item.color,
      baseAngle = a,
      wingPhase = i * 0.9,
      bobPhase = i * 1.1,
    })
  end
end

function World.triggerSwing()
  if World.state ~= "playing" then return end
  local p = World.princess
  if p.swingCooldown > 0 then return end

  p.swingTimer = p.swingDuration
  p.swingCooldown = 0.37
  p.swingAngle = p.facingAngle
  p.swingDir = -p.swingDir
  Audio.playWhoosh()

  -- Subtle swoop sparkles along the net arc
  local arcR = 62
  for i = -2, 2 do
    local a = p.swingAngle + i * 0.42
    table.insert(World.particles, {
      x = p.x + math.cos(a) * arcR,
      y = p.y + math.sin(a) * arcR,
      vx = math.cos(a) * 28,
      vy = math.sin(a) * 28,
      life = 0.28 + math.random() * 0.12,
      maxLife = 0.40,
      size = 3 + math.random() * 2.5,
      color = { 1.0, 0.92, 1.0 },
      shape = "dot",
      rot = 0,
      rotSpd = 0,
    })
  end
end

local function startWinCelebration()
  World.state = "win"
  World.winTimer = 0
  Audio.playWin()
  spawnConfetti(42)

  World.winButterflies = {}
  for i = 1, 10 do
    local a = (i / 10) * math.pi * 2
    table.insert(World.winButterflies, {
      angle = a,
      radius = 75 + (i % 3) * 26,
      speed = 1.4 + (i % 2) * 0.45,
      color = World.PALETTE[((i - 1) % #World.PALETTE) + 1],
      wingPhase = math.random() * math.pi * 2,
      isFairy = (i % 4 == 0),
    })
  end
end

function World.advanceFromWin()
  if World.state ~= "win" then return end
  World.level = World.level + 1
  World.state = "playing"
  World.resetRound()
end

local function checkNetCatches()
  local p = World.princess
  if p.swingTimer <= 0 then return end

  for i = #World.critters, 1, -1 do
    local c = World.critters[i]
    local dx = c.x - p.x
    local dy = c.y - p.y
    local dist = math.sqrt(dx * dx + dy * dy)
    local ang = math.atan2(dy, dx)
    local diff = math.abs(angleDiff(ang, p.swingAngle))

    -- Generous forgiving hitbox: wide front arc OR close around princess
    local caught = (dist <= 96 and diff <= 1.45) or (dist <= 46)
    if caught then
      table.remove(World.critters, i)
      World.score = math.min(World.GOAL, World.score + 1)
      p.happyTimer = 0.85
      p.netGlowTimer = 0.45

      table.insert(World.caughtSlots, {
        color = c.color,
        kind = c.kind,
        pop = 1.0,
      })

      table.insert(World.caughtSpirals, {
        x = c.x,
        y = c.y,
        color = c.color,
        kind = c.kind,
        timer = 0,
        duration = 0.75,
        wingPhase = c.wingPhase,
      })

      Audio.playCatch(c.kind, World.score)
      if c.kind ~= "butterfly" then
        local ringColor = (c.kind == "fairy") and { 1.0, 0.92, 0.45 }
          or ((c.kind == "rainbow" or c.kind == "pegacorn") and { 1.0, 0.72, 0.98 } or c.color)
        table.insert(World.catchRings, {
          x = c.x,
          y = c.y,
          timer = 0,
          duration = 0.55,
          color = ringColor,
        })
      end
      if c.kind == "rainbow" or c.kind == "pegacorn" then
        spawnParticles(c.x, c.y, 28, c.color, true)
      elseif c.kind == "fairy" then
        spawnParticles(c.x, c.y, 22, { 1.0, 0.92, 0.45 }, false)
      elseif c.kind ~= "butterfly" then
        spawnParticles(c.x, c.y, 22, c.color, false)
      else
        spawnParticles(c.x, c.y, 16, c.color, false)
      end

      if World.score >= World.GOAL then
        startWinCelebration()
        return
      else
        spawnCritter(true)
      end
    end
  end
end

local function updateAmbient(dt)
  local p = World.princess

  -- Flowers gently sway when princess walks near
  for _, f in ipairs(World.flowers) do
    local dx = f.x - p.x
    local dy = f.y - p.y
    local d2 = dx * dx + dy * dy
    if d2 < 46 * 46 and p.isMoving then
      local push = (dx >= 0) and 1 or -1
      f.swayVel = f.swayVel + push * 14 * dt
    end
    -- Spring back to 0
    f.swayVel = f.swayVel + (-f.sway * 22 - f.swayVel * 4.5) * dt
    f.sway = clamp(f.sway + f.swayVel * dt, -0.45, 0.45)
  end

  -- Fireflies
  for _, ff in ipairs(World.fireflies) do
    ff.phase = ff.phase + ff.speed * dt
    ff.x = ff.x + ff.vx * dt
    ff.y = ff.y + ff.vy * dt
    if ff.x < 16 or ff.x > World.W - 16 then ff.vx = -ff.vx end
    if ff.y < 72 or ff.y > World.H - 16 then ff.vy = -ff.vy end
  end

  -- Particles
  for i = #World.particles, 1, -1 do
    local pt = World.particles[i]
    pt.x = pt.x + pt.vx * dt
    pt.y = pt.y + pt.vy * dt
    pt.vx = pt.vx * (1 - 1.4 * dt)
    pt.rot = pt.rot + pt.rotSpd * dt
    pt.life = pt.life - dt
    if pt.life <= 0 then
      table.remove(World.particles, i)
    end
  end

  -- Caught spirals
  for i = #World.caughtSpirals, 1, -1 do
    local s = World.caughtSpirals[i]
    s.timer = s.timer + dt
    s.wingPhase = s.wingPhase + dt * 22
    s.x = s.x + math.cos(s.timer * 10) * 32 * dt
    s.y = s.y - 68 * dt
    if s.timer >= s.duration then
      table.remove(World.caughtSpirals, i)
    end
  end

  -- Rare catch expanding sparkle rings
  for i = #World.catchRings, 1, -1 do
    local r = World.catchRings[i]
    r.timer = r.timer + dt
    if r.timer >= r.duration then
      table.remove(World.catchRings, i)
    end
  end

  -- Slot pop animations
  for _, slot in ipairs(World.caughtSlots) do
    if slot.pop > 0 then
      slot.pop = math.max(0, slot.pop - dt * 3.2)
    end
  end
end

local function updateCritters(dt)
  local marginL, marginR = 46, World.W - 46
  local marginT, marginB = 92, World.H - 42

  for _, c in ipairs(World.critters) do
    c.wingPhase = c.wingPhase + dt * (c.restTimer > 0 and 4.5 or (c.kind == "fairy" and 18 or 13))
    c.bobPhase = c.bobPhase + dt * 3.6

    if c.kind == "fairy" or c.kind == "rainbow" or c.kind == "pegacorn" then
      c.trailTimer = c.trailTimer - dt
      if c.trailTimer <= 0 then
        c.trailTimer = 0.14
        local col = (c.kind == "fairy") and { 1.0, 0.94, 0.55 } or World.PALETTE[math.random(#World.PALETTE)]
        table.insert(World.particles, {
          x = c.x + math.random(-4, 4),
          y = c.y + math.random(-4, 4),
          vx = (math.random() - 0.5) * 12,
          vy = -10 - math.random() * 10,
          life = 0.45,
          maxLife = 0.45,
          size = 2.8,
          color = col,
          shape = "dot",
          rot = 0,
          rotSpd = 0,
        })
      end
    end

    -- Resting on a flower (mostly butterflies, especially in early levels)
    if c.restTimer > 0 then
      c.restTimer = c.restTimer - dt
      if c.targetFlower then
        c.x = c.x + (c.targetFlower.x - c.x) * math.min(1, dt * 6)
        c.y = c.y + (c.targetFlower.y - 6 - c.y) * math.min(1, dt * 6)
      end
      if c.restTimer <= 0 then
        c.targetFlower = nil
        c.restCooldown = (World.level == 1) and (2.2 + math.random() * 2.4) or (4.0 + math.random() * 3.5)
        c.angle = math.random() * math.pi * 2
      end
    else
      -- Gentle curved wandering
      c.turnTimer = c.turnTimer - dt
      if c.turnTimer <= 0 then
        c.turnTimer = 0.7 + math.random() * 1.4
        c.angle = c.angle + (math.random() - 0.5) * 1.5
      end

      -- Occasionally pick a flower to rest/hover on
      if c.kind == "butterfly" or c.kind == "bee" or c.kind == "ladybug" or c.kind == "bird" then
        c.restCooldown = c.restCooldown - dt
        if c.restCooldown <= 0 and #World.flowers > 0 then
          local f = World.flowers[math.random(#World.flowers)]
          local dx, dy = f.x - c.x, f.y - c.y
          if dx * dx + dy * dy < 150 * 150 then
            c.targetFlower = f
            c.restTimer = (World.level == 1) and (2.2 + math.random() * 1.4) or (1.2 + math.random() * 1.0)
          else
            c.restCooldown = 1.2
          end
        end
      end

      -- Smoothly steer back inside margins
      if c.x < marginL then
        c.angle = c.angle + angleDiff(0, c.angle) * math.min(1, dt * 4.5)
      elseif c.x > marginR then
        c.angle = c.angle + angleDiff(math.pi, c.angle) * math.min(1, dt * 4.5)
      end
      if c.y < marginT then
        c.angle = c.angle + angleDiff(math.pi * 0.5, c.angle) * math.min(1, dt * 4.5)
      elseif c.y > marginB then
        c.angle = c.angle + angleDiff(-math.pi * 0.5, c.angle) * math.min(1, dt * 4.5)
      end

      c.vx = math.cos(c.angle) * c.speed
      c.vy = math.sin(c.angle) * c.speed
      c.x = clamp(c.x + c.vx * dt, 24, World.W - 24)
      c.y = clamp(c.y + c.vy * dt, 78, World.H - 24)
    end
  end
end

function World.update(dt, dx, dy, swingPressed, anySkipInput)
  World.time = World.time + dt
  updateAmbient(dt)

  if World.state == "intro" then
    World.introTimer = World.introTimer + dt
    for _, sc in ipairs(World.introShowcase) do
      sc.wingPhase = sc.wingPhase + dt * 15
      sc.bobPhase = sc.bobPhase + dt * 5.2
    end
    -- Princess happily waves her net during intro
    World.princess.facingAngle = math.sin(World.time * 2.2) * 0.55 - 0.3
    if World.introTimer >= 3.8 or (World.introTimer > 0.35 and anySkipInput) then
      World.state = "playing"
    end
    return
  end

  if World.state == "win" then
    World.winTimer = World.winTimer + dt
    World.princess.happyTimer = 1.0
    for _, wb in ipairs(World.winButterflies) do
      wb.angle = wb.angle + wb.speed * dt
      wb.wingPhase = wb.wingPhase + dt * 16
    end
    if World.winTimer >= 3.2 or (World.winTimer > 1.5 and anySkipInput) then
      World.advanceFromWin()
    end
    return
  end

  -- Playing state
  local p = World.princess
  local mag = math.sqrt(dx * dx + dy * dy)
  if mag > 0.05 then
    p.isMoving = true
    local nx, ny = dx, dy
    if mag > 1 then nx, ny = dx / mag, dy / mag end
    p.x = clamp(p.x + nx * p.speed * dt, 34, World.W - 34)
    p.y = clamp(p.y + ny * p.speed * dt, 86, World.H - 34)
    p.walkCycle = p.walkCycle + dt * 11 * math.min(1, mag)

    local targetAngle = math.atan2(ny, nx)
    p.facingAngle = p.facingAngle + angleDiff(targetAngle, p.facingAngle) * math.min(1, dt * 16)
  else
    p.isMoving = false
  end

  if p.happyTimer > 0 then p.happyTimer = math.max(0, p.happyTimer - dt) end
  if p.netGlowTimer > 0 then p.netGlowTimer = math.max(0, p.netGlowTimer - dt) end
  if p.swingCooldown > 0 then p.swingCooldown = math.max(0, p.swingCooldown - dt) end
  if p.swingTimer > 0 then
    p.swingTimer = math.max(0, p.swingTimer - dt)
  end

  if swingPressed then
    World.triggerSwing()
  end

  checkNetCatches()
  updateCritters(dt)
end

return World
