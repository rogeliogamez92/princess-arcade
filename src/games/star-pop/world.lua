-- Game state & simulation for Star Pop (R36H)
-- No-fail Space Invaders–inspired princess magic wand game
local Audio = require("audio")

local World = {}

local SCREEN_W = 640
local SCREEN_H = 480

World.SCREEN_W = SCREEN_W
World.SCREEN_H = SCREEN_H

local TARGET_KINDS = {
  "star", "cloud", "heart", "bunny",
  "butterfly", "moon", "cupcake", "kitty",
  "donut", "rainbow", "crown", "strawberry",
  "lollipop", "daisy", "sun", "icecream",
}
local PASTEL_COLORS = {
  { 1.00, 0.84, 0.36 }, -- sunny gold
  { 1.00, 0.62, 0.80 }, -- rose pink
  { 0.72, 0.66, 1.00 }, -- soft lavender
  { 0.56, 0.88, 0.96 }, -- sky aqua
  { 0.64, 0.94, 0.74 }, -- mint pastel
  { 1.00, 0.74, 0.54 }, -- peach
}

local function spawnSparkles(x, y, count, color)
  for i = 1, count do
    local angle = (i / count) * math.pi * 2 + (math.random() - 0.5) * 0.45
    local speed = 55 + math.random() * 115
    local c = color or PASTEL_COLORS[math.random(#PASTEL_COLORS)]
    table.insert(World.particles, {
      x = x,
      y = y,
      vx = math.cos(angle) * speed,
      vy = math.sin(angle) * speed - 20,
      size = 3.5 + math.random() * 4.5,
      life = 0,
      maxLife = 0.45 + math.random() * 0.35,
      color = { c[1], c[2], c[3] },
      kind = (i % 3 == 0) and "star" or "dot",
      rot = math.random() * math.pi * 2,
      vrot = (math.random() - 0.5) * 6,
    })
  end
end

local function spawnConfetti()
  for _ = 1, 55 do
    local c = PASTEL_COLORS[math.random(#PASTEL_COLORS)]
    table.insert(World.confetti, {
      x = math.random(20, SCREEN_W - 20),
      y = -math.random(10, 140),
      vx = (math.random() - 0.5) * 70,
      vy = 55 + math.random() * 85,
      size = 5 + math.random() * 5,
      rot = math.random() * math.pi * 2,
      vrot = (math.random() - 0.5) * 7,
      color = { c[1], c[2], c[3] },
      shape = (math.random() < 0.4) and "star" or "rect",
    })
  end
  for i = 1, 7 do
    local c = PASTEL_COLORS[(i - 1) % #PASTEL_COLORS + 1]
    table.insert(World.balloons, {
      x = 60 + (i - 1) * 86 + (math.random() - 0.5) * 20,
      y = SCREEN_H + 30 + math.random(0, 90),
      vy = -(65 + math.random() * 35),
      phase = math.random() * math.pi * 2,
      color = { c[1], c[2], c[3] },
    })
  end
end

local function buildWave(level)
  World.targets = {}
  World.shots = {}
  World.poppedCount = 0

  -- Gentle ramp-up:
  -- Level 1: 2x5 (10), Level 2: 2x6 (12), Level 3+: 3x5 (15)
  local rows, cols
  if level == 1 then
    rows, cols = 2, 5
  elseif level == 2 then
    rows, cols = 2, 6
  else
    rows, cols = 3, 5
  end

  World.waveTotal = rows * cols
  World.formationDir = 1
  -- Level 1: targets stay in place (lively idle bobbing only)
  -- Level 2: gentle left-to-right glide, no downward steps
  -- Level 3+: gentle left-to-right + gentle downward steps
  if level == 1 then
    World.formationSpeed = 0
    World.stepDownDist = 0
  elseif level == 2 then
    World.formationSpeed = 26
    World.stepDownDist = 0
  else
    World.formationSpeed = math.min(60, 26 + (level - 2) * 8)
    World.stepDownDist = 12
  end

  local spacingX = (cols == 6) and 80 or 92
  local spacingY = 58
  local totalW = (cols - 1) * spacingX
  local startX = (SCREEN_W - totalW) * 0.5
  local startY = 82

  -- Build a varied pool of target kinds so every wave has lots of variety
  local pool = {}
  for i = 1, #TARGET_KINDS do
    pool[i] = TARGET_KINDS[i]
  end
  for i = #pool, 2, -1 do
    local j = math.random(i)
    pool[i], pool[j] = pool[j], pool[i]
  end

  local idx = 0
  for r = 1, rows do
    for c = 1, cols do
      idx = idx + 1
      local kind = pool[((idx - 1) % #pool) + 1]
      local color = PASTEL_COLORS[((r * 2 + c + level) % #PASTEL_COLORS) + 1]
      table.insert(World.targets, {
        x = startX + (c - 1) * spacingX,
        y = startY + (r - 1) * spacingY,
        baseY = startY + (r - 1) * spacingY,
        radius = 23,
        kind = kind,
        color = { color[1], color[2], color[3] },
        phase = (r * 0.9 + c * 0.6),
        alive = true,
        squish = 0,
      })
    end
  end

  World.bonus = nil
  World.bonusTimer = 6.5 + math.random() * 3.5
end

function World.load()
  World.time = 0
  World.state = "intro" -- "intro", "playing", "win"
  World.introTimer = 0
  World.winTimer = 0
  World.level = 1

  World.player = {
    x = SCREEN_W * 0.5,
    y = 412,
    speed = 250,
    facing = 1,
    walkPhase = 0,
    wandGlow = 0,
    wandSwing = 0,
    shootCooldown = 0,
    happyHop = 0,
  }

  World.targets = {}
  World.shots = {}
  World.particles = {}
  World.confetti = {}
  World.balloons = {}
  World.popRings = {}
  World.bonus = nil
  World.bonusTimer = 7.0
  World.waveTotal = 10
  World.poppedCount = 0

  -- Decorative ambient clouds & stars
  World.bgClouds = {}
  for i = 1, 6 do
    table.insert(World.bgClouds, {
      x = (i - 1) * 125 + math.random(0, 40),
      y = 65 + (i % 3) * 68 + math.random(-12, 12),
      scale = 0.72 + (i % 3) * 0.18,
      speed = 6 + (i % 3) * 3.5,
    })
  end

  World.bgStars = {}
  for _ = 1, 28 do
    table.insert(World.bgStars, {
      x = math.random(16, SCREEN_W - 16),
      y = math.random(18, 290),
      size = 1.8 + math.random() * 2.4,
      phase = math.random() * math.pi * 2,
    })
  end

  buildWave(World.level)
end

function World.startPlayingFromIntro()
  if World.state ~= "intro" then return end
  World.state = "playing"
  World.player.wandGlow = 0.4
end

function World.advanceFromWin()
  if World.state ~= "win" then return end
  World.level = World.level + 1
  World.confetti = {}
  World.balloons = {}
  buildWave(World.level)
  World.state = "playing"
  Audio.playStart()
end

local function fireWand()
  local p = World.player
  p.shootCooldown = 0.24
  p.wandGlow = 0.42
  p.wandSwing = 0.38
  p.happyHop = 0.16

  local c = PASTEL_COLORS[math.random(#PASTEL_COLORS)]
  table.insert(World.shots, {
    x = p.x + p.facing * 18,
    y = p.y - 36,
    vy = -420,
    radius = 15,
    color = { c[1], c[2], c[3] },
    age = 0,
  })
  spawnSparkles(p.x + p.facing * 18, p.y - 38, 5, { 1.0, 0.94, 0.55 })
  Audio.playShoot()
end

local function popTarget(target, isBonus)
  target.alive = false
  World.poppedCount = World.poppedCount + 1
  spawnSparkles(target.x, target.y, isBonus and 20 or 12, target.color)
  table.insert(World.popRings, {
    x = target.x,
    y = target.y,
    radius = 10,
    maxRadius = isBonus and 66 or 44,
    life = 0,
    maxLife = 0.38,
    color = target.color,
  })
  Audio.playPop(World.poppedCount, isBonus)
end

function World.update(dt, dx, firePressed, fireHeld, anySkip)
  World.time = World.time + dt

  -- Ambient clouds
  for _, cl in ipairs(World.bgClouds) do
    cl.x = cl.x + cl.speed * dt
    if cl.x > SCREEN_W + 90 then
      cl.x = -90
    end
  end

  -- Update particles
  for i = #World.particles, 1, -1 do
    local pt = World.particles[i]
    pt.life = pt.life + dt
    if pt.life >= pt.maxLife then
      table.remove(World.particles, i)
    else
      pt.x = pt.x + pt.vx * dt
      pt.y = pt.y + pt.vy * dt
      pt.vy = pt.vy + 110 * dt
      pt.rot = pt.rot + pt.vrot * dt
    end
  end

  -- Update pop rings
  for i = #World.popRings, 1, -1 do
    local r = World.popRings[i]
    r.life = r.life + dt
    if r.life >= r.maxLife then
      table.remove(World.popRings, i)
    else
      local t = r.life / r.maxLife
      r.radius = 10 + (r.maxRadius - 10) * (1 - (1 - t) * (1 - t))
    end
  end

  -- Intro state (3.8s, skippable after 0.35s)
  if World.state == "intro" then
    World.introTimer = World.introTimer + dt
    World.player.wandGlow = 0.4 + 0.3 * math.sin(World.time * 5)
    if (World.introTimer > 0.35 and anySkip) or World.introTimer >= 3.8 then
      World.startPlayingFromIntro()
    end
    return
  end

  -- Win celebration state (~3.2s, skippable after 1.4s)
  if World.state == "win" then
    World.winTimer = World.winTimer + dt
    World.player.x = World.player.x + (SCREEN_W * 0.5 - World.player.x) * math.min(1, dt * 4)
    World.player.wandGlow = 0.6 + 0.4 * math.sin(World.time * 8)

    for _, cf in ipairs(World.confetti) do
      cf.x = cf.x + cf.vx * dt + math.sin(World.time * 3 + cf.rot) * 18 * dt
      cf.y = cf.y + cf.vy * dt
      cf.rot = cf.rot + cf.vrot * dt
      if cf.y > SCREEN_H + 16 then
        cf.y = -12
        cf.x = math.random(20, SCREEN_W - 20)
      end
    end

    for _, bl in ipairs(World.balloons) do
      bl.y = bl.y + bl.vy * dt
      bl.x = bl.x + math.sin(World.time * 2.2 + bl.phase) * 22 * dt
    end

    if (World.winTimer > 1.4 and anySkip) or World.winTimer >= 3.2 then
      World.advanceFromWin()
    end
    return
  end

  -- Playing state
  local p = World.player
  if math.abs(dx) > 0.05 then
    p.x = p.x + dx * p.speed * dt
    p.x = math.max(44, math.min(SCREEN_W - 44, p.x))
    p.facing = (dx > 0) and 1 or -1
    p.isMoving = true
    p.walkPhase = p.walkPhase + dt * 10
  else
    p.isMoving = false
    p.walkPhase = 0
  end

  if p.shootCooldown > 0 then p.shootCooldown = math.max(0, p.shootCooldown - dt) end
  if p.wandGlow > 0 then p.wandGlow = math.max(0, p.wandGlow - dt) end
  if p.wandSwing > 0 then p.wandSwing = math.max(0, p.wandSwing - dt) end
  if p.happyHop > 0 then p.happyHop = math.max(0, p.happyHop - dt) end

  -- Tap fires immediately (0.24s cooldown); holding gently auto-fires every 0.34s
  if firePressed and p.shootCooldown <= 0 then
    fireWand()
  elseif fireHeld and p.shootCooldown <= 0 then
    fireWand()
    p.shootCooldown = 0.34
  end

  -- Move shots
  for i = #World.shots, 1, -1 do
    local s = World.shots[i]
    s.y = s.y + s.vy * dt
    s.age = s.age + dt
    if s.y < -24 then
      table.remove(World.shots, i)
    end
  end

  -- Move target formation gently side-to-side
  local minX, maxX, maxY = SCREEN_W, 0, 0
  local aliveCount = 0
  for _, tg in ipairs(World.targets) do
    if tg.alive then
      aliveCount = aliveCount + 1
      tg.x = tg.x + World.formationDir * World.formationSpeed * dt
      tg.y = tg.baseY + math.sin(World.time * 2.6 + tg.phase) * 5
      if tg.x < minX then minX = tg.x end
      if tg.x > maxX then maxX = tg.x end
      if tg.baseY > maxY then maxY = tg.baseY end
    end
  end

  if aliveCount > 0 then
    local hitEdge = (World.formationDir > 0 and maxX >= SCREEN_W - 42)
      or (World.formationDir < 0 and minX <= 42)
    if hitEdge then
      World.formationDir = -World.formationDir
      -- No-fail bounce back up if they ever get close to the princess!
      if maxY >= 295 then
        local lift = 115
        for _, tg in ipairs(World.targets) do
          if tg.alive then
            tg.baseY = math.max(76, tg.baseY - lift)
            spawnSparkles(tg.x, tg.y, 4, { 1.0, 0.92, 0.6 })
          end
        end
        Audio.playBounce()
      else
        for _, tg in ipairs(World.targets) do
          if tg.alive then
            tg.baseY = tg.baseY + World.stepDownDist
          end
        end
      end
    end
  end

  -- Bonus flying rainbow unicorn across the top sky
  if not World.bonus then
    World.bonusTimer = World.bonusTimer - dt
    if World.bonusTimer <= 0 and aliveCount > 1 then
      local dir = (math.random() < 0.5) and 1 or -1
      World.bonus = {
        x = (dir == 1) and -36 or (SCREEN_W + 36),
        y = 48,
        vx = dir * 92,
        radius = 26,
        alive = true,
        color = { 1.0, 0.72, 0.92 },
      }
      World.bonusTimer = 11 + math.random() * 5
    end
  else
    local b = World.bonus
    b.x = b.x + b.vx * dt
    b.y = 48 + math.sin(World.time * 4.5) * 6
    if b.x < -60 or b.x > SCREEN_W + 60 then
      World.bonus = nil
    end
  end

  -- Check shot collisions (generous hitboxes for 4-year-old joy)
  for si = #World.shots, 1, -1 do
    local s = World.shots[si]
    local hit = false

    -- Check bonus unicorn first
    if World.bonus and World.bonus.alive then
      local dxB = s.x - World.bonus.x
      local dyB = s.y - World.bonus.y
      if dxB * dxB + dyB * dyB <= (s.radius + World.bonus.radius + 6) ^ 2 then
        local bx, by = World.bonus.x, World.bonus.y
        World.bonus = nil
        hit = true
        spawnSparkles(bx, by, 24, { 1.0, 0.85, 0.45 })
        table.insert(World.popRings, {
          x = bx,
          y = by,
          radius = 12,
          maxRadius = 78,
          life = 0,
          maxLife = 0.45,
          color = { 1.0, 0.76, 0.92 },
        })
        Audio.playPop(World.poppedCount + 1, true)
        -- Bonus rainbow magic also pops 1 nearby target!
        for _, tg in ipairs(World.targets) do
          if tg.alive then
            popTarget(tg, false)
            break
          end
        end
      end
    end

    if not hit then
      for _, tg in ipairs(World.targets) do
        if tg.alive then
          local ddx = s.x - tg.x
          local ddy = s.y - tg.y
          local hitR = s.radius + tg.radius + 5
          if ddx * ddx + ddy * ddy <= hitR * hitR then
            popTarget(tg, false)
            hit = true
            break
          end
        end
      end
    end

    if hit then
      table.remove(World.shots, si)
    end
  end

  -- Check wave clear
  local remaining = 0
  for _, tg in ipairs(World.targets) do
    if tg.alive then remaining = remaining + 1 end
  end
  if remaining == 0 then
    World.state = "win"
    World.winTimer = 0
    World.shots = {}
    World.bonus = nil
    spawnConfetti()
    Audio.playWin()
  end
end

return World
