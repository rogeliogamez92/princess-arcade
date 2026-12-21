-- world.lua: Platform/star generation, star-based levels, physics & particles

local World = {}

World.W = 640
World.H = 480
World.GRAVITY = 720
World.JUMP_VY = -510
World.FLOOR_JUMP_VY = -530
World.MOVE_SPEED = 245
World.PLAT_STEP_MIN = 108
World.PLAT_STEP_MAX = 128
World.PLAT_HEIGHT = 18
World.FLOOR_HEIGHT = 28
World.STARS_PER_LEVEL = 10

World.RAINBOW = {
  { 1.00, 0.45, 0.68 }, -- pink
  { 1.00, 0.72, 0.45 }, -- peach
  { 1.00, 0.92, 0.48 }, -- sunny gold
  { 0.56, 0.94, 0.72 }, -- mint
  { 0.55, 0.84, 1.00 }, -- sky blue
  { 0.80, 0.60, 1.00 }, -- lavender
}

function World.spawnSparkles(state, x, y, count, speed)
  speed = speed or 110
  for _ = 1, count do
    local angle = love.math.random() * math.pi * 2
    local spd = (0.35 + love.math.random() * 0.65) * speed
    local col = World.RAINBOW[love.math.random(1, #World.RAINBOW)]
    table.insert(state.particles, {
      x = x,
      y = y,
      vx = math.cos(angle) * spd,
      vy = math.sin(angle) * spd - 35,
      size = 3 + love.math.random() * 4,
      life = 0.45 + love.math.random() * 0.4,
      maxLife = 0.85,
      color = col,
    })
  end
end

function World.triggerWinCelebration(state, Audio)
  state.mode = "win"
  state.winTimer = 0
  Audio.play(Audio.fanfare)
  state.winConfetti = {}
  for _ = 1, 36 do
    local col = World.RAINBOW[love.math.random(1, #World.RAINBOW)]
    table.insert(state.winConfetti, {
      x = love.math.random(20, World.W - 20),
      y = -love.math.random(10, 180),
      vy = 70 + love.math.random() * 85,
      vx = (love.math.random() - 0.5) * 45,
      rot = love.math.random() * math.pi * 2,
      vrot = (love.math.random() - 0.5) * 5,
      size = 7 + love.math.random() * 7,
      kind = love.math.random(1, 3), -- 1=star, 2=heart, 3=ribbon
      color = col,
    })
  end
  World.spawnSparkles(state, state.unicorn.x, state.unicorn.y, 26, 190)
end

function World.updateWin(state, dt)
  state.winTimer = state.winTimer + dt
  for i = #state.winConfetti, 1, -1 do
    local c = state.winConfetti[i]
    c.x = c.x + (c.vx + math.sin(state.bgTime * 4 + c.rot) * 18) * dt
    c.y = c.y + c.vy * dt
    c.rot = c.rot + c.vrot * dt
    if c.y > World.H + 30 then
      c.y = -20
      c.x = love.math.random(20, World.W - 20)
    end
  end
end

-- Level-based difficulty (driven by stars collected, 10 stars per level):
-- Level 1: all static, extra-wide platforms
-- Level 2: 1 moving every 4 platforms, still wide
-- Level 3: 1 moving every 3 platforms, width gently narrows
-- Level 4+: 1 moving every 2 platforms, gentle speed & width cap
local function isMovingForLevel(level, index)
  if level <= 1 then
    return false
  elseif level == 2 then
    return (index % 4 == 0)
  elseif level == 3 then
    return (index % 3 == 0)
  else
    return (index % 2 == 1)
  end
end

local function createPlatform(state, index, prevX, y)
  local level = state.level
  local moving = isMovingForLevel(level, index)

  -- Extra-wide platforms for Levels 1 & 2; very gradual narrowing from Level 3 onward
  local startW = moving and 260 or 290
  local minW = 140
  local shrink = 0
  if level >= 3 then
    shrink = math.min(startW - minW, (level - 2) * 18)
  end
  local w = startW - shrink

  local maxHorizontalReach = 185
  local minX = math.max(30, prevX - maxHorizontalReach)
  local maxX = math.min(World.W - 30 - w, prevX + maxHorizontalReach)
  if minX > maxX then
    minX = 30
    maxX = World.W - 30 - w
  end

  local x = love.math.random(math.floor(minX), math.floor(maxX))
  local vx = 0
  if moving then
    local ramp = math.min(1, (level - 2) / 5)
    local spd = 38 + ramp * 40 -- 38 px/s up to 78 px/s max
    vx = (love.math.random(0, 1) == 0) and spd or -spd
  end

  local plat = {
    index = index,
    x = x,
    y = y,
    w = w,
    h = World.PLAT_HEIGHT,
    moving = moving,
    vx = vx,
    style = ((index - 1) % 3) + 1,
    bounce = 0,
  }

  -- Generous star placement so collecting 10 stars per level feels lively & rewarding
  if index >= 1 and (index % 5 ~= 0) then
    table.insert(state.stars, {
      x = x + w / 2,
      y = y - 30,
      platIndex = index,
      collected = false,
      pulse = love.math.random() * math.pi * 2,
    })
  end

  return plat
end

function World.ensurePlatformsAhead(state)
  local topY = state.cameraY - 240
  local highestY = World.H - World.FLOOR_HEIGHT
  local prevX = World.W / 2 - 140

  if #state.platforms > 0 then
    local last = state.platforms[#state.platforms]
    highestY = last.y
    prevX = last.x
  end

  while highestY > topY do
    state.highestPlatformIndex = state.highestPlatformIndex + 1
    local step = love.math.random(World.PLAT_STEP_MIN, World.PLAT_STEP_MAX)
    local nextY = highestY - step
    local plat = createPlatform(state, state.highestPlatformIndex, prevX, nextY)
    table.insert(state.platforms, plat)
    highestY = nextY
    prevX = plat.x
  end
end

function World.newState()
  local state = {
    mode = "intro", -- "intro", "playing", or "win"
    introTimer = 0,
    winTimer = 0,
    bgTime = 0,
    cameraY = 0,
    highestPlatformIndex = 0,
    starsCollected = 0,
    level = 1,
    unicorn = {
      x = World.W / 2,
      y = World.H - World.FLOOR_HEIGHT - 32,
      vx = 0,
      vy = 0,
      facing = 1,
      radius = 32,
      grounded = true,
      standingPlat = nil,
      coyoteTimer = 0,
      jumpBuffer = 0,
      squash = 0,
      happyTimer = 0.5,
      rainbowTrail = {},
    },
    platforms = {},
    stars = {},
    particles = {},
    winConfetti = {},
    bgSparkles = {},
  }

  for _ = 1, 28 do
    table.insert(state.bgSparkles, {
      x = love.math.random(14, World.W - 14),
      y = love.math.random(14, World.H - 64),
      phase = love.math.random() * math.pi * 2,
      size = 2 + love.math.random() * 2.8,
    })
  end

  World.ensurePlatformsAhead(state)
  return state
end

function World.update(state, dt, inputX, Audio)
  local u = state.unicorn

  -- Update moving platforms
  for _, p in ipairs(state.platforms) do
    if p.moving then
      p.x = p.x + p.vx * dt
      if p.x < 24 then
        p.x = 24
        p.vx = math.abs(p.vx)
      elseif p.x + p.w > World.W - 24 then
        p.x = World.W - 24 - p.w
        p.vx = -math.abs(p.vx)
      end
    end
    if p.bounce > 0 then
      p.bounce = math.max(0, p.bounce - dt * 5)
    end
  end

  -- Sync stars attached to moving platforms
  for _, s in ipairs(state.stars) do
    s.pulse = s.pulse + dt * 4
    if not s.collected and s.platIndex then
      for _, p in ipairs(state.platforms) do
        if p.index == s.platIndex then
          s.x = p.x + p.w / 2
          break
        end
      end
    end
  end

  -- Unicorn horizontal movement
  local targetVx = inputX * World.MOVE_SPEED
  u.vx = u.vx + (targetVx - u.vx) * math.min(1, dt * 14)
  if math.abs(inputX) > 0.1 then
    u.facing = (inputX > 0) and 1 or -1
  end

  -- Ride moving platform while standing on it
  if u.grounded and u.standingPlat and u.standingPlat.moving then
    u.x = u.x + u.standingPlat.vx * dt
  end

  local prevBottom = u.y + u.radius
  u.x = u.x + u.vx * dt
  u.x = math.max(36, math.min(World.W - 36, u.x))

  -- Check if still supported by standing platform
  if u.grounded and u.standingPlat then
    local p = u.standingPlat
    local stillOn = (u.x + 20 >= p.x) and (u.x - 20 <= p.x + p.w)
    if not stillOn then
      u.grounded = false
      u.standingPlat = nil
    else
      u.y = p.y - u.radius
      u.vy = 0
    end
  end

  -- Coyote time & jump buffer
  if u.grounded then
    u.coyoteTimer = 0.14
  else
    u.coyoteTimer = math.max(0, u.coyoteTimer - dt)
  end
  if u.jumpBuffer > 0 then
    u.jumpBuffer = math.max(0, u.jumpBuffer - dt)
  end

  -- Execute jump
  if u.jumpBuffer > 0 and u.coyoteTimer > 0 then
    local onFloor = (u.standingPlat == nil)
    u.vy = onFloor and World.FLOOR_JUMP_VY or World.JUMP_VY
    u.grounded = false
    u.standingPlat = nil
    u.coyoteTimer = 0
    u.jumpBuffer = 0
    u.squash = 0.85
    u.happyTimer = 0.45
    Audio.play(onFloor and Audio.floorBounce or Audio.jump)
    World.spawnSparkles(state, u.x, u.y + u.radius, 8, 100)
  end

  -- Vertical physics when airborne
  if not u.grounded then
    u.vy = u.vy + World.GRAVITY * dt
    u.y = u.y + u.vy * dt
  end
  local currBottom = u.y + u.radius

  if u.squash > 0 then
    u.squash = math.max(0, u.squash - dt * 5)
  end
  if u.happyTimer > 0 then
    u.happyTimer = math.max(0, u.happyTimer - dt)
  end

  -- Rainbow trail
  if not u.grounded or math.abs(u.vx) > 25 then
    table.insert(u.rainbowTrail, 1, { x = u.x, y = u.y + 6, life = 0.35 })
  end
  for i = #u.rainbowTrail, 1, -1 do
    u.rainbowTrail[i].life = u.rainbowTrail[i].life - dt
    if u.rainbowTrail[i].life <= 0 then
      table.remove(u.rainbowTrail, i)
    end
  end

  -- Platform landing check
  if not u.grounded and u.vy > 0 then
    for _, p in ipairs(state.platforms) do
      local withinX = (u.x + 20 >= p.x) and (u.x - 20 <= p.x + p.w)
      if withinX and prevBottom <= p.y + 12 and currBottom >= p.y then
        u.y = p.y - u.radius
        u.vy = 0
        u.grounded = true
        u.standingPlat = p
        u.squash = 0.7
        u.happyTimer = 0.35
        p.bounce = 1.0
        World.spawnSparkles(state, u.x, p.y, 6, 80)
        break
      end
    end
  end

  -- Safe rainbow-cloud floor at bottom of screen
  local floorY = state.cameraY + World.H - World.FLOOR_HEIGHT
  if u.y + u.radius >= floorY and u.vy >= 0 then
    u.y = floorY - u.radius
    u.vy = 0
    u.grounded = true
    u.standingPlat = nil
    if prevBottom < floorY - 2 then
      u.squash = 0.7
      World.spawnSparkles(state, u.x, floorY, 8, 90)
    end
  end

  -- Smooth upward-only camera follow
  local targetCamY = u.y - World.H * 0.46
  if targetCamY < state.cameraY then
    state.cameraY = state.cameraY + (targetCamY - state.cameraY) * math.min(1, dt * 6.5)
  end

  -- Collect stars & advance level every 10 stars
  for _, s in ipairs(state.stars) do
    if not s.collected then
      local dx = u.x - s.x
      local dy = u.y - s.y
      if dx * dx + dy * dy < 38 * 38 then
        s.collected = true
        state.starsCollected = state.starsCollected + 1
        u.happyTimer = 0.6
        Audio.playStar(state.starsCollected)
        World.spawnSparkles(state, s.x, s.y, 12, 130)

        local newLevel = math.floor(state.starsCollected / World.STARS_PER_LEVEL) + 1
        if newLevel > state.level then
          state.level = newLevel
          World.triggerWinCelebration(state, Audio)
        end
      end
    end
  end

  -- Generate platforms ahead & prune far-below ones
  World.ensurePlatformsAhead(state)
  local cullY = state.cameraY + World.H + 80
  for i = #state.platforms, 1, -1 do
    if state.platforms[i].y > cullY then
      table.remove(state.platforms, i)
    end
  end
  for i = #state.stars, 1, -1 do
    if state.stars[i].y > cullY or state.stars[i].collected then
      table.remove(state.stars, i)
    end
  end

  -- Update particles
  for i = #state.particles, 1, -1 do
    local pt = state.particles[i]
    pt.x = pt.x + pt.vx * dt
    pt.y = pt.y + pt.vy * dt
    pt.vy = pt.vy + 140 * dt
    pt.life = pt.life - dt
    if pt.life <= 0 then
      table.remove(state.particles, i)
    end
  end

  -- Update win celebration confetti
  for i = #state.winConfetti, 1, -1 do
    local c = state.winConfetti[i]
    c.x = c.x + (c.vx + math.sin(state.bgTime * 4 + c.rot) * 18) * dt
    c.y = c.y + c.vy * dt
    c.rot = c.rot + c.vrot * dt
    if c.y > World.H + 30 then
      table.remove(state.winConfetti, i)
    end
  end
end

return World
