-- world.lua: Gentle, no-fail pinball physics and level state for Princess Sparkle Pinball

local Audio = require("audio")

local World = {}

World.WIDTH = 640
World.HEIGHT = 480

World.TABLE_LEFT = 46
World.TABLE_RIGHT = 508
World.TABLE_TOP = 26
World.TABLE_BOTTOM = 468
World.ARCH_Y = 112
World.ARCH_CX = 277
World.ARCH_RX = 231
World.ARCH_RY = 86

World.GOAL = 10
World.INTRO_DURATION = 3.8
World.INTRO_SKIP_DELAY = 0.35
World.WIN_DURATION = 3.2
World.WIN_SKIP_DELAY = 1.5

World.BALL_RADIUS = 13
World.FLIPPER_LEN = 104
World.FLIPPER_RADIUS = 11
World.CLOUD_Y = 446

local RAINBOW = {
  { 1.00, 0.56, 0.74 }, -- rose pink
  { 1.00, 0.76, 0.44 }, -- warm peach
  { 1.00, 0.92, 0.48 }, -- sunny gold
  { 0.58, 0.94, 0.72 }, -- mint
  { 0.56, 0.84, 1.00 }, -- sky
  { 0.80, 0.64, 1.00 }, -- lavender
}

local function clamp(v, lo, hi)
  if v < lo then return lo end
  if v > hi then return hi end
  return v
end

local function makeBall(x, y, vx, vy, isBonus)
  return {
    x = x,
    y = y,
    vx = vx or 0,
    vy = vy or 0,
    r = World.BALL_RADIUS,
    trail = {},
    trailTimer = 0,
    rot = 0,
    stuckTimer = 0,
    restingOnCloud = false,
    isBonus = isBonus or false,
    hueShift = isBonus and 0.5 or 0,
  }
end

local function spawnParticles(state, x, y, count, color, speedScale)
  speedScale = speedScale or 1.0
  for _ = 1, count do
    local angle = love.math.random() * math.pi * 2
    local spd = (45 + love.math.random() * 145) * speedScale
    local c = color or RAINBOW[love.math.random(1, #RAINBOW)]
    table.insert(state.particles, {
      x = x,
      y = y,
      vx = math.cos(angle) * spd,
      vy = math.sin(angle) * spd - 20,
      life = 0,
      maxLife = 0.45 + love.math.random() * 0.40,
      size = 3 + love.math.random() * 4.5,
      color = c,
      kind = (love.math.random() < 0.55) and "star" or "dot",
      rot = love.math.random() * math.pi * 2,
    })
  end
end

local function spawnConfetti(state, count)
  for _ = 1, count do
    local c = RAINBOW[love.math.random(1, #RAINBOW)]
    table.insert(state.confetti, {
      x = love.math.random(40, World.WIDTH - 40),
      y = -love.math.random(10, 140),
      vx = (love.math.random() - 0.5) * 70,
      vy = 55 + love.math.random() * 85,
      rot = love.math.random() * math.pi * 2,
      vrot = (love.math.random() - 0.5) * 6,
      size = 5 + love.math.random() * 5,
      color = c,
      kind = (love.math.random() < 0.45) and "star" or "ribbon",
    })
  end
end

local function buildWalls()
  local walls = {}
  -- Left and right straight side walls
  table.insert(walls, { x1 = World.TABLE_LEFT, y1 = World.ARCH_Y, x2 = World.TABLE_LEFT, y2 = 346 })
  table.insert(walls, { x1 = World.TABLE_RIGHT, y1 = World.ARCH_Y, x2 = World.TABLE_RIGHT, y2 = 346 })
  -- Angled guide rails leading smoothly onto flippers
  table.insert(walls, { x1 = World.TABLE_LEFT, y1 = 346, x2 = 152, y2 = 418 })
  table.insert(walls, { x1 = World.TABLE_RIGHT, y1 = 346, x2 = 402, y2 = 418 })

  -- Smooth top castle arch (16 segments from left to right)
  local segs = 16
  for i = 0, segs - 1 do
    local a1 = math.pi + (i / segs) * math.pi
    local a2 = math.pi + ((i + 1) / segs) * math.pi
    local x1 = World.ARCH_CX + math.cos(a1) * World.ARCH_RX
    local y1 = World.ARCH_Y + math.sin(a1) * World.ARCH_RY
    local x2 = World.ARCH_CX + math.cos(a2) * World.ARCH_RX
    local y2 = World.ARCH_Y + math.sin(a2) * World.ARCH_RY
    table.insert(walls, { x1 = x1, y1 = y1, x2 = x2, y2 = y2 })
  end
  return walls
end

local function buildLevelLayout(level)
  local cx = World.ARCH_CX
  local bumpers = {}
  local blockers = {}
  local spinner = nil
  local jewel = nil

  -- Classic pinball slingshot blockers above the flippers (angled bouncy cushions)
  table.insert(blockers, { x1 = 92,  y1 = 304, x2 = 140, y2 = 356, bouncy = true, kind = "slingshot" })
  table.insert(blockers, { x1 = 462, y1 = 304, x2 = 414, y2 = 356, bouncy = true, kind = "slingshot" })

  if level == 1 then
    -- Level 1: 4 big, friendly glowing bumpers
    bumpers = {
      { x = cx,       y = 128, r = 28, kind = "star",     color = { 1.00, 0.86, 0.40 }, hitTimer = 0, lit = false, popped = false, popOutTimer = 0, popInTimer = 0 },
      { x = cx - 98,  y = 198, r = 27, kind = "mushroom", color = { 1.00, 0.56, 0.76 }, hitTimer = 0, lit = false, popped = false, popOutTimer = 0, popInTimer = 0 },
      { x = cx + 98,  y = 198, r = 27, kind = "mushroom", color = { 0.78, 0.60, 1.00 }, hitTimer = 0, lit = false, popped = false, popOutTimer = 0, popInTimer = 0 },
      { x = cx,       y = 264, r = 26, kind = "star",     color = { 0.58, 0.92, 0.86 }, hitTimer = 0, lit = false, popped = false, popOutTimer = 0, popInTimer = 0 },
    }
  elseif level == 2 then
    -- Level 2: Sparser bumpers + side deflectors + rainbow spinner
    bumpers = {
      { x = cx - 86,  y = 142, r = 23, kind = "mushroom", color = { 1.00, 0.56, 0.76 }, hitTimer = 0, lit = false, popped = false, popOutTimer = 0, popInTimer = 0 },
      { x = cx + 86,  y = 142, r = 23, kind = "mushroom", color = { 0.78, 0.60, 1.00 }, hitTimer = 0, lit = false, popped = false, popOutTimer = 0, popInTimer = 0 },
      { x = cx - 142, y = 248, r = 21, kind = "heart",    color = { 1.00, 0.52, 0.68 }, hitTimer = 0, lit = false, popped = false, popOutTimer = 0, popInTimer = 0 },
      { x = cx + 142, y = 248, r = 21, kind = "heart",    color = { 1.00, 0.52, 0.68 }, hitTimer = 0, lit = false, popped = false, popOutTimer = 0, popInTimer = 0 },
    }
    -- Angled upper castle-gate deflectors
    table.insert(blockers, { x1 = 72,  y1 = 180, x2 = 124, y2 = 208, bouncy = false, kind = "rail" })
    table.insert(blockers, { x1 = 482, y1 = 180, x2 = 430, y2 = 208, bouncy = false, kind = "rail" })
    spinner = { x = cx, y = 216, w = 58, angle = 0, spinVel = 0, hitCooldown = 0 }
  else
    -- Level 3+: Sparser, smaller targets + moving castle-shield blocker(s) + multi-ball jewel
    local rMain = (level >= 4) and 20 or 22
    bumpers = {
      { x = cx - 112, y = 148, r = rMain, kind = "mushroom", color = { 1.00, 0.56, 0.76 }, hitTimer = 0, lit = false, popped = false, popOutTimer = 0, popInTimer = 0 },
      { x = cx + 112, y = 148, r = rMain, kind = "mushroom", color = { 0.78, 0.60, 1.00 }, hitTimer = 0, lit = false, popped = false, popOutTimer = 0, popInTimer = 0 },
      { x = cx,       y = 266, r = rMain, kind = "star",     color = { 1.00, 0.86, 0.40 }, hitTimer = 0, lit = false, popped = false, popOutTimer = 0, popInTimer = 0 },
    }
    -- Angled upper castle-gate deflectors
    table.insert(blockers, { x1 = 70,  y1 = 194, x2 = 122, y2 = 220, bouncy = false, kind = "rail" })
    table.insert(blockers, { x1 = 484, y1 = 194, x2 = 432, y2 = 220, bouncy = false, kind = "rail" })
    -- Gentle moving horizontal castle-shield blocker in the upper-middle
    table.insert(blockers, {
      moving = true,
      cx = cx,
      y = 196,
      halfW = 36,
      amp = 74,
      speed = math.min(2.1, 1.25 + (level - 3) * 0.25),
      phase = 0,
      x1 = cx - 36, y1 = 196, x2 = cx + 36, y2 = 196,
      bouncy = false,
      kind = "shield",
    })
    if level >= 4 then
      table.insert(blockers, {
        moving = true,
        cx = cx,
        y = 308,
        halfW = 30,
        amp = 62,
        speed = 1.5,
        phase = math.pi,
        x1 = cx - 30, y1 = 308, x2 = cx + 30, y2 = 308,
        bouncy = false,
        kind = "shield",
      })
    end
    spinner = { x = cx, y = 144, w = 52, angle = 0, spinVel = 0, hitCooldown = 0 }
    jewel = { x = cx, y = 74, r = 18, hitTimer = 0, cooldown = 0 }
  end

  return bumpers, blockers, spinner, jewel
end

local function getFlipperTip(f)
  return f.px + math.cos(f.angle) * f.len, f.py + math.sin(f.angle) * f.len
end

function World.startLevel(state, level)
  state.level = level
  state.mode = "playing"
  state.stars = 0
  state.combo = 0
  state.winTimer = 0
  state.confetti = {}
  state.particles = {}
  state.princessCheer = 0.6
  state.cloudBounce = 0
  state.plungerWaiting = true
  state.plungerTimer = 0
  state.tableFlash = 0
  state.bumperRespawnTimer = 0

  state.bumpers, state.blockers, state.spinner, state.jewel = buildLevelLayout(level)

  -- Gentle gravity & bounce ramp-up, capped comfortably for a 4-year-old
  state.gravity = math.min(315, 245 + (level - 1) * 26)
  state.bumperBounce = math.min(395, 325 + (level - 1) * 24)

  state.balls = {
    makeBall(World.ARCH_CX, World.CLOUD_Y - World.BALL_RADIUS, 0, 0, false),
  }

  state.leftFlipper.activeTimer = 0
  state.rightFlipper.activeTimer = 0
  Audio.play(Audio.start)
end

function World.newState()
  local state = {
    mode = "intro",
    level = 1,
    stars = 0,
    combo = 0,
    time = 0,
    introTimer = 0,
    winTimer = 0,
    princessCheer = 0,
    cloudBounce = 0,
    plungerWaiting = true,
    plungerTimer = 0,
    tableFlash = 0,
    bumperRespawnTimer = 0,
    gravity = 245,
    bumperBounce = 325,
    walls = buildWalls(),
    bumpers = {},
    blockers = {},
    spinner = nil,
    jewel = nil,
    balls = {},
    particles = {},
    confetti = {},
    fairyLights = {},
    leftFlipper = {
      side = "left",
      px = 152,
      py = 418,
      len = World.FLIPPER_LEN,
      restAngle = 0.36,
      upAngle = -0.58,
      angle = 0.36,
      prevAngle = 0.36,
      activeTimer = 0,
    },
    rightFlipper = {
      side = "right",
      px = 402,
      py = 418,
      len = World.FLIPPER_LEN,
      restAngle = math.pi - 0.36,
      upAngle = math.pi + 0.58,
      angle = math.pi - 0.36,
      prevAngle = math.pi - 0.36,
      activeTimer = 0,
    },
  }

  -- Decorative fairy lights along the castle arch
  for i = 0, 14 do
    local a = math.pi + (i / 14) * math.pi
    table.insert(state.fairyLights, {
      x = World.ARCH_CX + math.cos(a) * (World.ARCH_RX + 10),
      y = World.ARCH_Y + math.sin(a) * (World.ARCH_RY + 10),
      color = RAINBOW[(i % #RAINBOW) + 1],
      phase = i * 0.55,
    })
  end

  state.bumpers, state.blockers, state.spinner, state.jewel = buildLevelLayout(1)
  state.balls = { makeBall(World.ARCH_CX, World.CLOUD_Y - World.BALL_RADIUS, 0, 0, false) }

  return state
end

local function launchBall(state)
  if not state.plungerWaiting then return end
  state.plungerWaiting = false
  state.plungerTimer = 0
  local b = state.balls[1]
  if b then
    local dir = (love.math.random() < 0.5) and -1 or 1
    b.vx = dir * (65 + love.math.random() * 75)
    b.vy = -445
    spawnParticles(state, b.x, b.y + 8, 12, nil, 1.0)
  end
  state.cloudBounce = 1.0
  Audio.play(Audio.launch)
end

function World.flip(state, side)
  if state.mode ~= "playing" then return end

  if state.plungerWaiting then
    launchBall(state)
  end

  -- Launch any ball currently resting on the rainbow cloud cushion
  local launchedFromCloud = false
  for _, ball in ipairs(state.balls) do
    if ball.restingOnCloud then
      ball.restingOnCloud = false
      local aimDir = (side == "left") and 1 or -1
      ball.vx = aimDir * (65 + love.math.random() * 75)
      ball.vy = -440
      spawnParticles(state, ball.x, ball.y + 8, 12, nil, 1.0)
      launchedFromCloud = true
    end
  end
  if launchedFromCloud then
    state.cloudBounce = 1.0
    Audio.play(Audio.cloud)
  end

  local f = (side == "left") and state.leftFlipper or state.rightFlipper
  f.activeTimer = 0.22
  Audio.play(Audio.flipper, (side == "left") and 0.98 or 1.04)

  -- Immediately kick any ball resting on or very close to this flipper so it always triggers!
  local tx, ty = getFlipperTip(f)
  local dx = tx - f.px
  local dy = ty - f.py
  local lenSq = dx * dx + dy * dy
  for _, ball in ipairs(state.balls) do
    if not ball.restingOnCloud then
      local t = clamp(((ball.x - f.px) * dx + (ball.y - f.py) * dy) / lenSq, 0, 1)
      local cx = f.px + t * dx
      local cy = f.py + t * dy
      local distSq = (ball.x - cx) * (ball.x - cx) + (ball.y - cy) * (ball.y - cy)
      local triggerDist = ball.r + World.FLIPPER_RADIUS + 18
      if distSq <= triggerDist * triggerDist then
        local power = 380 + t * 140
        local aimX = (f.side == "left") and (55 + t * 90) or -(55 + t * 90)
        ball.vx = ball.vx * 0.25 + aimX
        ball.vy = -power
        ball.y = math.min(ball.y, cy - ball.r - World.FLIPPER_RADIUS * 0.5)
        spawnParticles(state, cx, cy, 8, { 1.0, 0.90, 0.45 }, 0.9)
      end
    end
  end
end

local function awardStar(state, x, y, color)
  state.stars = math.min(World.GOAL, state.stars + 1)
  state.combo = state.combo + 1
  state.princessCheer = 0.75
  state.tableFlash = 0.28
  spawnParticles(state, x, y, 10, color, 1.0)
  Audio.playBumper(state.combo)

  if state.stars >= World.GOAL then
    state.mode = "win"
    state.winTimer = 0
    state.princessCheer = 3.2
    spawnConfetti(state, 55)
    Audio.play(Audio.win)
    Audio.playWinVoice()
  elseif state.stars % 3 == 0 then
    Audio.playHitVoice()
  end
end

local function collideSegment(ball, x1, y1, x2, y2, restitution, extraVx, extraVy)
  local dx = x2 - x1
  local dy = y2 - y1
  local lenSq = dx * dx + dy * dy
  if lenSq < 0.0001 then return false end

  local t = clamp(((ball.x - x1) * dx + (ball.y - y1) * dy) / lenSq, 0, 1)
  local cx = x1 + t * dx
  local cy = y1 + t * dy
  local nx = ball.x - cx
  local ny = ball.y - cy
  local distSq = nx * nx + ny * ny
  local minDist = ball.r

  if distSq < minDist * minDist and distSq > 0.000001 then
    local dist = math.sqrt(distSq)
    nx = nx / dist
    ny = ny / dist
    -- Push out
    ball.x = cx + nx * minDist
    ball.y = cy + ny * minDist

    local vn = ball.vx * nx + ball.vy * ny
    if vn < 0 then
      ball.vx = ball.vx - (1 + restitution) * vn * nx + (extraVx or 0)
      ball.vy = ball.vy - (1 + restitution) * vn * ny + (extraVy or 0)
      return true, t
    elseif extraVx or extraVy then
      ball.vx = ball.vx + (extraVx or 0)
      ball.vy = ball.vy + (extraVy or 0)
      return true, t
    end
  end
  return false, 0
end

local function updateFlipper(f, dt)
  f.prevAngle = f.angle
  if f.activeTimer > 0 then
    f.activeTimer = math.max(0, f.activeTimer - dt)
  end
  local target = (f.activeTimer > 0) and f.upAngle or f.restAngle
  local speed = (f.activeTimer > 0) and 22.0 or 10.5
  local diff = target - f.angle
  local step = speed * dt
  if math.abs(diff) <= step then
    f.angle = target
  else
    f.angle = f.angle + (diff > 0 and step or -step)
  end
end

local function collideFlipper(state, ball, f, dt)
  local tx, ty = getFlipperTip(f)
  local dx = tx - f.px
  local dy = ty - f.py
  local lenSq = dx * dx + dy * dy
  local t = clamp(((ball.x - f.px) * dx + (ball.y - f.py) * dy) / lenSq, 0, 1)
  local cx = f.px + t * dx
  local cy = f.py + t * dy
  local nx = ball.x - cx
  local ny = ball.y - cy
  local distSq = nx * nx + ny * ny
  local minDist = ball.r + World.FLIPPER_RADIUS

  if distSq < minDist * minDist and distSq > 0.000001 then
    local dist = math.sqrt(distSq)
    nx = nx / dist
    ny = ny / dist
    ball.x = cx + nx * minDist
    ball.y = cy + ny * minDist

    local angVel = (f.angle - f.prevAngle) / math.max(dt, 0.001)
    local swingingUp = (f.side == "left" and angVel < -1.0) or (f.side == "right" and angVel > 1.0)

    if swingingUp or f.activeTimer > 0.08 then
      -- Big joyful upward launch proportional to lever arm
      local power = 355 + t * 145
      local aimX = (f.side == "left") and (60 + t * 85) or -(60 + t * 85)
      ball.vx = ball.vx * 0.35 + aimX
      ball.vy = -power
      spawnParticles(state, cx, cy, 6, { 1.0, 0.90, 0.45 }, 0.8)
    else
      local vn = ball.vx * nx + ball.vy * ny
      if vn < 0 then
        ball.vx = ball.vx - 1.55 * vn * nx
        ball.vy = ball.vy - 1.55 * vn * ny
      end
    end
  end
end

local function stepPhysics(state, dt)
  updateFlipper(state.leftFlipper, dt)
  updateFlipper(state.rightFlipper, dt)

  if state.plungerWaiting then
    state.plungerTimer = state.plungerTimer + dt
    return
  end

  local substeps = 4
  local sdt = dt / substeps
  local maxSpeed = 520

  for _, ball in ipairs(state.balls) do
    if ball.restingOnCloud then
      ball.y = World.CLOUD_Y - ball.r
      ball.vx = 0
      ball.vy = 0
      ball.stuckTimer = 0
    else
    for _ = 1, substeps do
      ball.vy = ball.vy + state.gravity * sdt
      ball.x = ball.x + ball.vx * sdt
      ball.y = ball.y + ball.vy * sdt

      -- Walls & top arch
      for _, w in ipairs(state.walls) do
        collideSegment(ball, w.x1, w.y1, w.x2, w.y2, 0.78)
      end

      -- Slingshots & level blockers
      for _, bl in ipairs(state.blockers) do
        local rest = bl.bouncy and 1.15 or 0.85
        local hit = collideSegment(ball, bl.x1, bl.y1, bl.x2, bl.y2, rest)
        if hit and bl.bouncy then
          Audio.play(Audio.wall, 1.12)
          spawnParticles(state, ball.x, ball.y, 4, { 1.0, 0.86, 0.52 }, 0.6)
        end
      end

      -- Flippers
      collideFlipper(state, ball, state.leftFlipper, sdt)
      collideFlipper(state, ball, state.rightFlipper, sdt)

      -- Bumpers (pop away when hit; all pop back in once every bumper is popped)
      for _, b in ipairs(state.bumpers) do
        if not b.popped then
          local dx = ball.x - b.x
          local dy = ball.y - b.y
          local minDist = ball.r + b.r
          local distSq = dx * dx + dy * dy
          if distSq < minDist * minDist then
            local nx, ny = 0, -1
            if distSq > 0.000001 then
              local dist = math.sqrt(distSq)
              nx = dx / dist
              ny = dy / dist
            end
            ball.x = b.x + nx * minDist
            ball.y = b.y + ny * minDist

            local bounce = state.bumperBounce
            ball.vx = nx * bounce + (love.math.random() - 0.5) * 40
            ball.vy = ny * bounce - 30

            -- Brief grace window during pop-in so a ball overlapping a respawning bumper doesn't instantly re-pop it
            if b.popInTimer <= 0.16 then
              b.popped = true
              b.popOutTimer = 0.18
              b.hitTimer = 0.35
              b.lit = true
              awardStar(state, b.x, b.y, b.color)

              if state.mode == "playing" then
                local allPopped = true
                for _, other in ipairs(state.bumpers) do
                  if not other.popped then
                    allPopped = false
                    break
                  end
                end
                if allPopped then
                  state.bumperRespawnTimer = 0.32
                end
              end
            end
          end
        end
      end

      -- Level 2+ Rainbow Spinner
      if state.spinner then
        local sp = state.spinner
        if math.abs(ball.x - sp.x) < sp.w * 0.5 + ball.r * 0.5
          and math.abs(ball.y - sp.y) < 12 + ball.r * 0.5 then
          if sp.hitCooldown <= 0 then
            sp.hitCooldown = 0.45
            sp.spinVel = 24
            Audio.play(Audio.spinner)
            spawnParticles(state, sp.x, sp.y, 8, nil, 0.9)
            awardStar(state, sp.x, sp.y, { 1.0, 0.85, 0.45 })
          end
        end
      end

      -- Level 3+ Multi-ball Rainbow Jewel
      if state.jewel then
        local jw = state.jewel
        local dx = ball.x - jw.x
        local dy = ball.y - jw.y
        local minDist = ball.r + jw.r
        local distSq = dx * dx + dy * dy
        if distSq < minDist * minDist and distSq > 0.000001 then
          local dist = math.sqrt(distSq)
          local nx = dx / dist
          local ny = dy / dist
          ball.x = jw.x + nx * minDist
          ball.y = jw.y + ny * minDist
          ball.vx = nx * 300
          ball.vy = ny * 300

          if jw.cooldown <= 0 then
            jw.cooldown = 2.0
            jw.hitTimer = 0.5
            spawnParticles(state, jw.x, jw.y, 16, nil, 1.2)
            if #state.balls < 2 then
              table.insert(state.balls, makeBall(jw.x, jw.y + 24, (love.math.random() - 0.5) * 180, 120, true))
              Audio.play(Audio.multiball)
              Audio.playHitVoice()
            else
              awardStar(state, jw.x, jw.y, { 0.8, 0.7, 1.0 })
            end
          end
        end
      end

      -- No-Fail Rainbow Cloud Cushion at the bottom: softly catches the ball until player flips!
      if ball.y + ball.r >= World.CLOUD_Y then
        ball.y = World.CLOUD_Y - ball.r
        ball.vx = 0
        ball.vy = 0
        ball.restingOnCloud = true
        state.cloudBounce = 0.7
        spawnParticles(state, ball.x, World.CLOUD_Y, 5, nil, 0.5)
        break
      end

      -- Keep ball inside outer bounds safely
      ball.x = clamp(ball.x, World.TABLE_LEFT + ball.r, World.TABLE_RIGHT - ball.r)
      ball.y = clamp(ball.y, World.TABLE_TOP + ball.r, World.CLOUD_Y - ball.r)

      -- Cap speed for smooth, friendly feel
      local spd = math.sqrt(ball.vx * ball.vx + ball.vy * ball.vy)
      if spd > maxSpeed then
        local scale = maxSpeed / spd
        ball.vx = ball.vx * scale
        ball.vy = ball.vy * scale
      end
    end

    -- Spin visual & rainbow trail
    ball.rot = ball.rot + (ball.vx * 0.012 + 2.5) * dt
    ball.trailTimer = ball.trailTimer + dt
    if ball.trailTimer >= 0.025 then
      ball.trailTimer = 0
      table.insert(ball.trail, 1, { x = ball.x, y = ball.y })
      if #ball.trail > 12 then
        table.remove(ball.trail)
      end
    end

    -- Anti-stuck gentle magic nudge
    local spd = math.sqrt(ball.vx * ball.vx + ball.vy * ball.vy)
    if spd < 35 then
      ball.stuckTimer = ball.stuckTimer + dt
      if ball.stuckTimer >= 0.55 then
        ball.stuckTimer = 0
        ball.vx = (ball.x < 320 and 120 or -120)
        ball.vy = -260
        spawnParticles(state, ball.x, ball.y, 6, nil, 0.7)
      end
    else
      ball.stuckTimer = 0
    end
    end
  end
end

function World.update(state, dt)
  state.time = state.time + dt

  if state.princessCheer > 0 then
    state.princessCheer = math.max(0, state.princessCheer - dt)
  end
  if state.cloudBounce > 0 then
    state.cloudBounce = math.max(0, state.cloudBounce - dt * 3.5)
  end
  if state.tableFlash > 0 then
    state.tableFlash = math.max(0, state.tableFlash - dt)
  end

  for _, b in ipairs(state.bumpers) do
    if b.hitTimer > 0 then
      b.hitTimer = math.max(0, b.hitTimer - dt)
    end
    if b.popOutTimer > 0 then
      b.popOutTimer = math.max(0, b.popOutTimer - dt)
    end
    if b.popInTimer > 0 then
      b.popInTimer = math.max(0, b.popInTimer - dt)
    end
  end

  if state.bumperRespawnTimer > 0 then
    state.bumperRespawnTimer = math.max(0, state.bumperRespawnTimer - dt)
    if state.bumperRespawnTimer == 0 and state.mode == "playing" then
      for _, b in ipairs(state.bumpers) do
        b.popped = false
        b.popOutTimer = 0
        b.popInTimer = 0.32
        b.hitTimer = 0
        b.lit = false
        spawnParticles(state, b.x, b.y, 8, b.color, 0.85)
      end
      Audio.play(Audio.spinner)
    end
  end

  -- Update moving castle-shield blockers (Level 3+)
  for _, bl in ipairs(state.blockers) do
    if bl.moving then
      local ox = math.sin(state.time * bl.speed + bl.phase) * bl.amp
      bl.x1 = bl.cx + ox - bl.halfW
      bl.x2 = bl.cx + ox + bl.halfW
    end
  end

  if state.spinner then
    if state.spinner.hitCooldown > 0 then
      state.spinner.hitCooldown = math.max(0, state.spinner.hitCooldown - dt)
    end
    state.spinner.angle = state.spinner.angle + state.spinner.spinVel * dt
    state.spinner.spinVel = state.spinner.spinVel * math.exp(-3.2 * dt)
  end

  if state.jewel then
    if state.jewel.hitTimer > 0 then
      state.jewel.hitTimer = math.max(0, state.jewel.hitTimer - dt)
    end
    if state.jewel.cooldown > 0 then
      state.jewel.cooldown = math.max(0, state.jewel.cooldown - dt)
    end
  end

  -- Update particles
  for i = #state.particles, 1, -1 do
    local p = state.particles[i]
    p.life = p.life + dt
    if p.life >= p.maxLife then
      table.remove(state.particles, i)
    else
      p.x = p.x + p.vx * dt
      p.y = p.y + p.vy * dt
      p.vy = p.vy + 120 * dt
      p.rot = p.rot + 4 * dt
    end
  end

  -- Update confetti
  for _, c in ipairs(state.confetti) do
    c.x = c.x + c.vx * dt + math.sin(state.time * 3 + c.rot) * 18 * dt
    c.y = c.y + c.vy * dt
    c.rot = c.rot + c.vrot * dt
    if c.y > World.HEIGHT + 20 then
      c.y = -15
      c.x = love.math.random(40, World.WIDTH - 40)
    end
  end

  if state.mode == "intro" then
    local prevTimer = state.introTimer
    state.introTimer = state.introTimer + dt

    -- Cheerful alternating flipper wave during intro
    local wave = math.sin(state.introTimer * 5.2)
    state.leftFlipper.angle = state.leftFlipper.restAngle - math.max(0, wave) * 0.62
    state.rightFlipper.angle = state.rightFlipper.restAngle + math.max(0, -wave) * 0.62

    -- Cascade magical light-up pops across the bumpers in sequence!
    for idx, b in ipairs(state.bumpers) do
      local triggerT = 0.35 + (idx - 1) * 0.42
      if prevTimer < triggerT and state.introTimer >= triggerT then
        b.hitTimer = 0.35
        b.lit = true
        state.princessCheer = 0.6
        spawnParticles(state, b.x, b.y, 12, b.color, 1.0)
        Audio.playBumper(idx)
      end
    end

    -- Periodic rainbow sparkles rising from the cloud cushion
    if math.floor(prevTimer * 5) < math.floor(state.introTimer * 5) then
      spawnParticles(state, World.ARCH_CX + (love.math.random() - 0.5) * 60, World.CLOUD_Y - 12, 3, nil, 0.65)
    end

    -- Gentle cloud pulse
    state.cloudBounce = math.max(0, math.sin(state.introTimer * 4.5) * 0.35)

    if state.introTimer >= World.INTRO_DURATION then
      World.startLevel(state, 1)
    end
    return
  end

  if state.mode == "win" then
    state.winTimer = state.winTimer + dt
    if state.winTimer >= World.WIN_DURATION then
      World.startLevel(state, state.level + 1)
    end
    return
  end

  stepPhysics(state, dt)
end

return World
