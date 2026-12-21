-- world.lua: Brick patterns, star-orb physics, no-fail rainbow floor pickup, and particles

local Audio = require("audio")

local World = {}

World.W = 640
World.H = 480
World.WALL_L = 4
World.WALL_R = 636
World.WALL_T = 10
World.FLOOR_Y = 460
World.PADDLE_Y = 398

-- Soft pastel jewel/candy palette
World.BRICK_COLORS = {
  { 1.00, 0.52, 0.72 }, -- rose pink
  { 1.00, 0.68, 0.46 }, -- peach coral
  { 1.00, 0.88, 0.42 }, -- sunny gold
  { 0.56, 0.92, 0.68 }, -- mint candy
  { 0.54, 0.82, 1.00 }, -- sky sapphire
  { 0.78, 0.60, 1.00 }, -- lavender amethyst
}

local function clamp(v, lo, hi)
  if v < lo then return lo end
  if v > hi then return hi end
  return v
end

local function makeBrick(x, y, w, h, colorIdx, isSurprise)
  local col = World.BRICK_COLORS[((colorIdx - 1) % #World.BRICK_COLORS) + 1]
  return {
    x = x,
    y = y,
    w = w,
    h = h,
    color = col,
    colorIdx = colorIdx,
    surprise = isSurprise or false,
    alive = true,
    popScale = 1.0,
    bobPhase = math.random() * math.pi * 2,
    shimmer = math.random() * math.pi * 2,
  }
end

local function buildPattern(level)
  local bricks = {}
  local patternIdx = ((level - 1) % 5) + 1

  if patternIdx == 1 then
    -- Level 1: Simple rainbow arc (9 big chunky bricks)
    local bw, bh = 62, 30
    local cols = 7
    local totalW = cols * bw + (cols - 1) * 8
    local startX = (World.W - totalW) * 0.5
    local arcY = { 150, 126, 108, 100, 108, 126, 150 }
    for i = 1, cols do
      local bx = startX + (i - 1) * (bw + 8)
      table.insert(bricks, makeBrick(bx, arcY[i], bw, bh, i, false))
    end
    -- Two cozy center jewel bricks underneath
    table.insert(bricks, makeBrick(World.W * 0.5 - bw - 10, 152, bw, bh, 1, false))
    table.insert(bricks, makeBrick(World.W * 0.5 + 10, 152, bw, bh, 6, false))

  elseif patternIdx == 2 then
    -- Level 2: Cute Heart pattern (12 chunky bricks)
    local bw, bh = 58, 28
    local cx = World.W * 0.5
    local coords = {
      { -1.6, 0, 1 }, { -0.6, 0, 1 }, { 0.6, 0, 6 }, { 1.6, 0, 6 },
      { -2.1, 1, 2 }, { -1.0, 1, 1 }, { 0.0, 1, 3 }, { 1.0, 1, 1 }, { 2.1, 1, 5 },
      { -1.1, 2, 4 }, { 0.0, 2, 1 }, { 1.1, 2, 4 },
      { 0.0, 3, 3 },
    }
    for idx, c in ipairs(coords) do
      local bx = cx + c[1] * (bw + 6) - bw * 0.5
      local by = 92 + c[2] * (bh + 8)
      local isSurprise = (level >= 3 and idx == 7)
      table.insert(bricks, makeBrick(bx, by, bw, bh, c[3], isSurprise))
    end

  elseif patternIdx == 3 then
    -- Level 3: Royal Crown pattern (13 chunky bricks + 1 surprise jewel)
    local bw, bh = 58, 28
    local cx = World.W * 0.5
    local coords = {
      { -2.0, 0, 3 }, { 0.0, 0, 3 }, { 2.0, 0, 3 },
      { -2.0, 1, 1 }, { -1.0, 1, 6 }, { 0.0, 1, 1 }, { 1.0, 1, 6 }, { 2.0, 1, 1 },
      { -2.0, 2, 3 }, { -1.0, 2, 3 }, { 0.0, 2, 5 }, { 1.0, 2, 3 }, { 2.0, 2, 3 },
    }
    for idx, c in ipairs(coords) do
      local bx = cx + c[1] * (bw + 8) - bw * 0.5
      local by = 96 + c[2] * (bh + 10)
      local isSurprise = (idx == 6)
      table.insert(bricks, makeBrick(bx, by, bw, bh, c[3], isSurprise))
    end

  elseif patternIdx == 4 then
    -- Level 4: Enchanted Castle pattern (15 chunky bricks + 2 surprise jewels)
    local bw, bh = 54, 26
    local cx = World.W * 0.5
    local coords = {
      { -2.5, 0, 6 }, { 0.0, 0, 1 }, { 2.5, 0, 6 },
      { -2.5, 1, 5 }, { -1.25, 1, 3 }, { 0.0, 1, 2 }, { 1.25, 1, 3 }, { 2.5, 1, 5 },
      { -2.5, 2, 4 }, { -1.25, 2, 1 }, { 0.0, 2, 6 }, { 1.25, 2, 1 }, { 2.5, 2, 4 },
      { -1.25, 3, 2 }, { 1.25, 3, 2 },
    }
    for idx, c in ipairs(coords) do
      local bx = cx + c[1] * (bw + 8) - bw * 0.5
      local by = 88 + c[2] * (bh + 9)
      local isSurprise = (idx == 6 or idx == 11)
      table.insert(bricks, makeBrick(bx, by, bw, bh, c[3], isSurprise))
    end

  else
    -- Level 5+: Sparkling Star pattern (14 chunky bricks + 2 surprise jewels)
    local bw, bh = 56, 26
    local cx = World.W * 0.5
    local coords = {
      { 0.0, 0, 3 },
      { -1.0, 1, 2 }, { 0.0, 1, 3 }, { 1.0, 1, 2 },
      { -2.2, 2, 1 }, { -1.1, 2, 5 }, { 0.0, 2, 6 }, { 1.1, 2, 5 }, { 2.2, 2, 1 },
      { -1.1, 3, 4 }, { 0.0, 3, 3 }, { 1.1, 3, 4 },
      { -1.6, 4, 6 }, { 1.6, 4, 6 },
    }
    for idx, c in ipairs(coords) do
      local bx = cx + c[1] * (bw + 6) - bw * 0.5
      local by = 84 + c[2] * (bh + 8)
      local isSurprise = (idx == 3 or idx == 7)
      table.insert(bricks, makeBrick(bx, by, bw, bh, c[3], isSurprise))
    end
  end

  return bricks
end

function World.getOrbSpeed(level)
  -- Very slow & gentle on Level 1, gradually livelier, capped at a comfortable pace
  return math.min(240, 185 + (level - 1) * 14)
end

function World.getPaddleWidth(level)
  -- Extra-wide 160px on Level 1, stays very generous (min 136px)
  return math.max(136, 160 - (level - 1) * 6)
end

function World.init(level)
  World.level = level or 1
  World.time = 0
  World.bricks = buildPattern(World.level)
  World.totalBricks = #World.bricks
  World.poppedBricks = 0

  World.paddle = {
    x = World.W * 0.5,
    y = World.PADDLE_Y,
    w = World.getPaddleWidth(World.level),
    h = 22,
    speed = 350,
    hopTimer = 0,
    hopOffset = 0,
    smileTimer = 0,
    facing = 0,
  }

  World.orbs = {}
  World.spawnOrb(World.paddle.x, World.paddle.y - 24, "ready")

  World.particles = {}
  World.rings = {}
  World.confetti = {}
  World.autoLaunchTimer = 0
  World.levelComplete = false

  -- Ambient twinkling crystal hall dust
  World.ambientStars = {}
  for i = 1, 28 do
    table.insert(World.ambientStars, {
      x = math.random(28, World.W - 28),
      y = math.random(62, World.H - 70),
      r = 1.5 + math.random() * 2.2,
      phase = math.random() * math.pi * 2,
      speed = 1.2 + math.random() * 1.8,
    })
  end
end

function World.spawnOrb(x, y, state, vx, vy)
  local orb = {
    x = x,
    y = y,
    r = 13,
    vx = vx or 0,
    vy = vy or 0,
    state = state or "flying", -- "ready", "flying", "floor"
    spin = 0,
    floorBob = 0,
    floorWait = 0,
    dryBounces = 0,
    trail = {},
    trailTimer = 0,
  }
  table.insert(World.orbs, orb)
  return orb
end

function World.spawnSparkles(x, y, color, count, kind)
  for i = 1, (count or 10) do
    local angle = math.random() * math.pi * 2
    local spd = 45 + math.random() * 130
    table.insert(World.particles, {
      x = x,
      y = y,
      vx = math.cos(angle) * spd,
      vy = math.sin(angle) * spd - 30,
      r = 3 + math.random() * 4.5,
      color = color or World.BRICK_COLORS[math.random(1, #World.BRICK_COLORS)],
      life = 0.55 + math.random() * 0.45,
      maxLife = 0.95,
      kind = kind or (math.random() < 0.35 and "heart" or "star"),
      rot = math.random() * math.pi * 2,
      vrot = (math.random() - 0.5) * 6,
    })
  end
end

function World.spawnRing(x, y, color)
  table.insert(World.rings, {
    x = x,
    y = y,
    r = 10,
    maxR = 46,
    color = color or { 1.0, 0.88, 0.55 },
    life = 0.38,
    maxLife = 0.38,
  })
end

function World.spawnConfetti(count)
  for i = 1, (count or 48) do
    table.insert(World.confetti, {
      x = math.random(30, World.W - 30),
      y = math.random(-80, 60),
      vx = (math.random() - 0.5) * 70,
      vy = 55 + math.random() * 85,
      w = 6 + math.random() * 6,
      h = 5 + math.random() * 5,
      color = World.BRICK_COLORS[math.random(1, #World.BRICK_COLORS)],
      rot = math.random() * math.pi * 2,
      vrot = (math.random() - 0.5) * 7,
      kind = math.random() < 0.28 and "heart" or "rect",
    })
  end
end

local function findNearestBrick(x, y)
  local best, bestDist = nil, 1e9
  for _, b in ipairs(World.bricks) do
    if b.alive then
      local bx = b.x + b.w * 0.5
      local by = b.y + b.h * 0.5
      local d = (bx - x) ^ 2 + (by - y) ^ 2
      if d < bestDist then
        bestDist = d
        best = b
      end
    end
  end
  return best
end

local function applyGemAssist(orb, forceDirect)
  local target = findNearestBrick(orb.x, orb.y)
  if not target then return end
  local tx = target.x + target.w * 0.5
  local ty = target.y + target.h * 0.5
  local dx = tx - orb.x
  local dy = ty - orb.y
  local dist = math.sqrt(dx * dx + dy * dy)
  if dist < 1 then return end

  local spd = World.getOrbSpeed(World.level)
  local desiredX = (dx / dist) * spd
  local desiredY = (dy / dist) * spd

  if forceDirect then
    orb.vx = desiredX
    orb.vy = desiredY
    orb.dryBounces = 0
  else
    -- Gentle 18% tilt toward the closest gem so she never feels stuck
    local vx = orb.vx * 0.82 + desiredX * 0.18
    local vy = orb.vy * 0.82 + desiredY * 0.18
    local vlen = math.sqrt(vx * vx + vy * vy)
    if vlen > 0.001 then
      orb.vx = (vx / vlen) * spd
      orb.vy = (vy / vlen) * spd
    end
  end
end

local function launchOrbUpward(orb, biasX)
  local spd = World.getOrbSpeed(World.level)
  -- Gentle aim-assist toward nearest remaining brick so kids always make progress
  local target = findNearestBrick(orb.x, orb.y)
  local angle = -math.pi * 0.5 + (biasX or 0) * 0.45
  if target then
    local tx = target.x + target.w * 0.5
    local ty = target.y + target.h * 0.5
    local toTarget = math.atan2(ty - orb.y, tx - orb.x)
    -- Clamp to a nice upward cone (-145 deg to -35 deg)
    toTarget = clamp(toTarget, -math.pi * 0.80, -math.pi * 0.20)
    -- Blend paddle aim with gentle target assist
    angle = angle * 0.45 + toTarget * 0.55
  end
  angle = clamp(angle, -math.pi * 0.80, -math.pi * 0.20)
  orb.vx = math.cos(angle) * spd
  orb.vy = math.sin(angle) * spd
  orb.state = "flying"
end

function World.triggerHop()
  local p = World.paddle
  p.hopTimer = 0.26
  p.smileTimer = 0.65
  World.spawnSparkles(p.x, p.y - 6, { 1.0, 0.90, 0.55 }, 7, "star")

  local launchedAny = false
  for _, orb in ipairs(World.orbs) do
    if orb.state == "ready" then
      launchOrbUpward(orb, (math.random() - 0.5) * 0.4)
      Audio.playBounce()
      launchedAny = true
    elseif orb.state == "floor" then
      -- If close enough, hop onto the paddle and launch right away when button pressed!
      if math.abs(orb.x - p.x) <= p.w * 0.65 + orb.r + 16 then
        orb.y = p.y - p.h * 0.5 - orb.r - 2
        launchOrbUpward(orb, (orb.x - p.x) / (p.w * 0.5))
        World.spawnSparkles(orb.x, orb.y, { 1.0, 0.75, 0.95 }, 12, "star")
        World.spawnRing(orb.x, orb.y, { 1.0, 0.85, 0.95 })
        Audio.playScoop()
        launchedAny = true
      end
    end
  end
  if not launchedAny then
    Audio.playWall()
  end
end

local function popBrick(brick, allowChain)
  if not brick.alive then return end
  brick.alive = false
  World.poppedBricks = World.poppedBricks + 1
  World.paddle.smileTimer = 0.75

  local cx = brick.x + brick.w * 0.5
  local cy = brick.y + brick.h * 0.5
  World.spawnSparkles(cx, cy, brick.color, brick.surprise and 18 or 11)
  World.spawnRing(cx, cy, brick.color)
  Audio.playBrickPop(brick.surprise)

  if brick.surprise and allowChain then
    -- Pop up to 2 nearby bricks in a cheerful rainbow burst
    local poppedNeighbors = 0
    for _, other in ipairs(World.bricks) do
      if other.alive and poppedNeighbors < 2 then
        local ox = other.x + other.w * 0.5
        local oy = other.y + other.h * 0.5
        local dist = math.sqrt((ox - cx) ^ 2 + (oy - cy) ^ 2)
        if dist < 95 then
          popBrick(other, false)
          poppedNeighbors = poppedNeighbors + 1
        end
      end
    end
    -- Also release a bonus second star-orb if we only have 1 orb in play!
    if #World.orbs < 2 then
      local spd = World.getOrbSpeed(World.level)
      local angle = -math.pi * 0.35 - math.random() * 0.3
      World.spawnOrb(cx, cy, "flying", math.cos(angle) * spd, math.sin(angle) * spd)
    end
  end
end

function World.update(dt, moveDir)
  World.time = World.time + dt
  local p = World.paddle

  -- Move paddle smoothly
  if moveDir ~= 0 then
    p.x = p.x + moveDir * p.speed * dt
    p.facing = moveDir
    World.autoLaunchTimer = World.autoLaunchTimer + dt
  else
    p.facing = p.facing * math.max(0, 1 - dt * 8)
  end

  local halfW = p.w * 0.5
  p.x = clamp(p.x, World.WALL_L + halfW, World.WALL_R - halfW)

  -- Paddle hop animation
  if p.hopTimer > 0 then
    p.hopTimer = math.max(0, p.hopTimer - dt)
    local t = 1 - (p.hopTimer / 0.26)
    p.hopOffset = -math.sin(t * math.pi) * 14
  else
    p.hopOffset = 0
  end

  if p.smileTimer > 0 then
    p.smileTimer = math.max(0, p.smileTimer - dt)
  end

  -- Update orbs
  for _, orb in ipairs(World.orbs) do
    orb.spin = orb.spin + dt * 3.8

    if orb.state == "ready" then
      orb.x = p.x
      orb.y = p.y + p.hopOffset - p.h * 0.5 - orb.r - 3

    elseif orb.state == "floor" then
      -- Linger softly on the rainbow ribbon floor before drifting toward the paddle
      orb.floorBob = orb.floorBob + dt * 4.5
      orb.y = World.FLOOR_Y - orb.r - math.abs(math.sin(orb.floorBob)) * 3.5

      if orb.floorWait > 0 then
        orb.floorWait = math.max(0, orb.floorWait - dt)
      else
        local dx = p.x - orb.x
        local driftSpeed = 115
        if math.abs(dx) > 4 then
          orb.x = orb.x + (dx > 0 and 1 or -1) * math.min(math.abs(dx), driftSpeed * dt)
        end
        orb.x = clamp(orb.x, World.WALL_L + orb.r, World.WALL_R - orb.r)
      end

      -- Once the orb reaches the paddle (either by drifting or the paddle sliding over),
      -- scoop it onto the paddle where it rests until the player presses a button!
      if math.abs(orb.x - p.x) <= halfW + orb.r + 6 then
        orb.state = "ready"
        orb.vx = 0
        orb.vy = 0
        orb.x = p.x
        orb.y = p.y + p.hopOffset - p.h * 0.5 - orb.r - 3
        p.hopTimer = 0.18
        p.smileTimer = 0.65
        World.spawnSparkles(orb.x, orb.y, { 1.0, 0.85, 0.98 }, 10, "star")
        World.spawnRing(orb.x, orb.y, { 1.0, 0.82, 0.96 })
        Audio.playScoop()
      end

    elseif orb.state == "flying" then
      orb.x = orb.x + orb.vx * dt
      orb.y = orb.y + orb.vy * dt

      -- Rainbow trail
      orb.trailTimer = orb.trailTimer + dt
      if orb.trailTimer >= 0.025 then
        orb.trailTimer = 0
        local colIdx = (math.floor(World.time * 8) % #World.BRICK_COLORS) + 1
        table.insert(orb.trail, {
          x = orb.x,
          y = orb.y,
          life = 0.32,
          maxLife = 0.32,
          color = World.BRICK_COLORS[colIdx],
        })
      end

      -- Left / Right wall bounce
      if orb.x - orb.r < World.WALL_L then
        orb.x = World.WALL_L + orb.r
        orb.vx = math.abs(orb.vx)
        orb.dryBounces = orb.dryBounces + 1
        applyGemAssist(orb, orb.dryBounces >= 3)
        Audio.playWall()
      elseif orb.x + orb.r > World.WALL_R then
        orb.x = World.WALL_R - orb.r
        orb.vx = -math.abs(orb.vx)
        orb.dryBounces = orb.dryBounces + 1
        applyGemAssist(orb, orb.dryBounces >= 3)
        Audio.playWall()
      end

      -- Top wall bounce
      if orb.y - orb.r < World.WALL_T then
        orb.y = World.WALL_T + orb.r
        orb.vy = math.abs(orb.vy)
        -- Prevent nearly-horizontal infinite loops
        if math.abs(orb.vy) < 60 then
          orb.vy = 85
        end
        orb.dryBounces = orb.dryBounces + 1
        applyGemAssist(orb, orb.dryBounces >= 3)
        Audio.playWall()
      end

      -- Paddle bounce (generous hitbox)
      local py = p.y + p.hopOffset
      if orb.vy > 0
        and orb.y + orb.r >= py - p.h * 0.5 - 4
        and orb.y - orb.r <= py + p.h * 0.5
        and orb.x + orb.r >= p.x - halfW - 6
        and orb.x - orb.r <= p.x + halfW + 6 then
        orb.y = py - p.h * 0.5 - orb.r - 1
        local offset = clamp((orb.x - p.x) / halfW, -1, 1)
        local spd = World.getOrbSpeed(World.level)
        local bounceAngle = -math.pi * 0.5 + offset * 0.88
        orb.vx = math.cos(bounceAngle) * spd
        orb.vy = math.sin(bounceAngle) * spd
        orb.dryBounces = orb.dryBounces + 1
        applyGemAssist(orb, orb.dryBounces >= 3)
        p.hopTimer = 0.16
        p.smileTimer = 0.55
        World.spawnSparkles(orb.x, py - p.h * 0.5, { 1.0, 0.92, 0.60 }, 8, "star")
        Audio.playBounce()
      end

      -- Brick collisions
      for _, b in ipairs(World.bricks) do
        if b.alive then
          local closestX = clamp(orb.x, b.x, b.x + b.w)
          local closestY = clamp(orb.y, b.y, b.y + b.h)
          local dx = orb.x - closestX
          local dy = orb.y - closestY
          if dx * dx + dy * dy <= orb.r * orb.r then
            -- Reflect along dominant penetration axis
            if math.abs(dx) > math.abs(dy) then
              orb.vx = -orb.vx
            else
              orb.vy = -orb.vy
            end
            orb.dryBounces = 0
            popBrick(b, true)
            break
          end
        end
      end

      -- No-fail rainbow ribbon floor landing!
      if orb.y + orb.r >= World.FLOOR_Y then
        orb.y = World.FLOOR_Y - orb.r
        orb.vx = 0
        orb.vy = 0
        orb.state = "floor"
        orb.floorBob = 0
        orb.floorWait = 1.6
        World.spawnSparkles(orb.x, World.FLOOR_Y - 4, { 1.0, 0.82, 0.96 }, 8, "star")
        Audio.playWall()
      end
    end

    -- Update orb trail
    for i = #orb.trail, 1, -1 do
      local tr = orb.trail[i]
      tr.life = tr.life - dt
      if tr.life <= 0 then
        table.remove(orb.trail, i)
      end
    end
  end

  -- Update particles
  for i = #World.particles, 1, -1 do
    local pt = World.particles[i]
    pt.x = pt.x + pt.vx * dt
    pt.y = pt.y + pt.vy * dt
    pt.vy = pt.vy + 110 * dt
    pt.rot = pt.rot + pt.vrot * dt
    pt.life = pt.life - dt
    if pt.life <= 0 then
      table.remove(World.particles, i)
    end
  end

  -- Update pop rings
  for i = #World.rings, 1, -1 do
    local rg = World.rings[i]
    rg.life = rg.life - dt
    local t = 1 - (rg.life / rg.maxLife)
    rg.r = 10 + (rg.maxR - 10) * t
    if rg.life <= 0 then
      table.remove(World.rings, i)
    end
  end

  -- Check level completion (all bricks popped!)
  local remaining = 0
  for _, b in ipairs(World.bricks) do
    if b.alive then
      remaining = remaining + 1
    end
  end
  if remaining == 0 and not World.levelComplete then
    World.levelComplete = true
    World.spawnConfetti(56)
  end
end

function World.updateConfetti(dt)
  World.time = World.time + dt
  for _, c in ipairs(World.confetti) do
    c.x = c.x + c.vx * dt + math.sin(World.time * 3 + c.rot) * 18 * dt
    c.y = c.y + c.vy * dt
    c.rot = c.rot + c.vrot * dt
    if c.y > World.H + 16 then
      c.y = -12
      c.x = math.random(30, World.W - 30)
    end
  end
end

return World
