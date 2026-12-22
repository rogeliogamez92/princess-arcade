-- world.lua: State machine, princess run + skip physics, falling treasures, and particles

local World = {}

World.W = 640
World.H = 480
World.GROUND_Y = 418
World.MARGIN_X = 36
World.GOAL = 10

local WALK_SPEED = 215
local SKIP_DURATION = 0.28
local SKIP_COOLDOWN = 0.15
local SKIP_SPEED_MULT = 1.65
local SKIP_HOP_HEIGHT = 44

local PASTEL_COLORS = {
  { 1.00, 0.88, 0.35 }, -- sunny gold
  { 1.00, 0.62, 0.80 }, -- cotton candy pink
  { 0.72, 0.62, 1.00 }, -- soft lavender
  { 0.55, 0.92, 0.85 }, -- mint aqua
  { 1.00, 0.74, 0.52 }, -- warm peach
  { 0.98, 0.52, 0.72 }, -- rose pink
}

local function makeBgStars()
  local stars = {}
  for i = 1, 55 do
    stars[i] = {
      x = love.math.random(12, World.W - 12),
      y = love.math.random(16, 290),
      r = 1.0 + love.math.random() * 2.0,
      phase = love.math.random() * math.pi * 2,
      speed = 1.5 + love.math.random() * 2.5,
    }
  end
  return stars
end

local function makeBgClouds()
  return {
    { x = 90,  y = 82,  scale = 1.0,  speed = 7  },
    { x = 280, y = 58,  scale = 0.82, speed = 5  },
    { x = 470, y = 96,  scale = 1.15, speed = 6  },
    { x = 600, y = 66,  scale = 0.75, speed = 8  },
  }
end

local function makeBgFireflies()
  local flies = {}
  for i = 1, 10 do
    flies[i] = {
      x = love.math.random(30, World.W - 30),
      y = love.math.random(310, 445),
      phase = love.math.random() * math.pi * 2,
      speed = 0.8 + love.math.random() * 1.2,
      drift = 12 + love.math.random() * 18,
    }
  end
  return flies
end

local function makeMeadowFlowers()
  local flowers = {}
  for i = 1, 18 do
    flowers[i] = {
      x = 18 + (i - 1) * 35 + love.math.random(-10, 10),
      y = World.GROUND_Y + 12 + love.math.random(0, 38),
      color = PASTEL_COLORS[((i - 1) % #PASTEL_COLORS) + 1],
      size = 3.5 + love.math.random() * 2.5,
      phase = love.math.random() * math.pi * 2,
    }
  end
  return flowers
end

function World.newState()
  return {
    mode = "intro",
    level = 1,
    catches = 0,
    caughtColors = {},
    introTimer = 0,
    winTimer = 0,
    bgTime = 0,
    spawnTimer = 0.6,
    princess = {
      x = World.W * 0.5,
      y = World.GROUND_Y,
      vx = 0,
      facing = 1,
      walkCycle = 0,
      skipTimer = 0,
      skipCooldown = 0,
      skipDir = 1,
      skipBuffer = 0,
      basketBounce = 0,
      happyTimer = 0,
      wingPhase = 0,
    },
    treasures = {},
    particles = {},
    balloons = {},
    bgStars = makeBgStars(),
    bgClouds = makeBgClouds(),
    bgFireflies = makeBgFireflies(),
    flowers = makeMeadowFlowers(),
  }
end

local function addParticle(state, p)
  if #state.particles < 180 then
    table.insert(state.particles, p)
  end
end

function World.spawnSparkleBurst(state, x, y, color, count, includeHearts)
  for i = 1, count do
    local ang = (i / count) * math.pi * 2 + love.math.random() * 0.5
    local spd = 45 + love.math.random() * 115
    local isHeart = includeHearts and (i % 4 == 0)
    addParticle(state, {
      kind = isHeart and "heart" or "sparkle",
      x = x + love.math.random(-8, 8),
      y = y + love.math.random(-8, 8),
      vx = math.cos(ang) * spd,
      vy = math.sin(ang) * spd - 45,
      gravity = 130,
      size = isHeart and (6 + love.math.random() * 3) or (4 + love.math.random() * 4),
      life = 0.55 + love.math.random() * 0.35,
      maxLife = 0.9,
      color = color,
      rot = love.math.random() * math.pi * 2,
      rotSpeed = (love.math.random() - 0.5) * 6,
    })
  end
end

local function spawnFairyDust(state, x, y)
  local col = PASTEL_COLORS[love.math.random(1, #PASTEL_COLORS)]
  addParticle(state, {
    kind = "sparkle",
    x = x + love.math.random(-10, 10),
    y = y + love.math.random(-6, 6),
    vx = (love.math.random() - 0.5) * 35,
    vy = 15 + love.math.random() * 25,
    gravity = 20,
    size = 3 + love.math.random() * 3.5,
    life = 0.42 + love.math.random() * 0.25,
    maxLife = 0.67,
    color = col,
    rot = love.math.random() * math.pi * 2,
    rotSpeed = (love.math.random() - 0.5) * 5,
  })
end

local function spawnStardustPoof(state, x, y, color)
  for i = 1, 7 do
    local ang = -math.pi * (0.1 + 0.8 * (i / 7))
    local spd = 24 + love.math.random() * 42
    addParticle(state, {
      kind = "poof",
      x = x + love.math.random(-6, 6),
      y = y,
      vx = math.cos(ang) * spd,
      vy = math.sin(ang) * spd,
      gravity = 30,
      size = 3 + love.math.random() * 3,
      life = 0.45 + love.math.random() * 0.25,
      maxLife = 0.70,
      color = color,
      rot = 0,
      rotSpeed = 0,
    })
  end
end

local STAR_COLORS = {
  { 1.00, 0.88, 0.35 }, -- sunny gold
  { 0.50, 0.92, 1.00 }, -- sky aqua
  { 1.00, 0.62, 0.84 }, -- cotton candy pink
  { 0.60, 0.96, 0.72 }, -- mint glow
  { 0.80, 0.68, 1.00 }, -- soft lavender
  { 1.00, 0.76, 0.50 }, -- warm peach
}

local function spawnTreasure(state)
  local lv = math.min(state.level, 6)
  local isRainbow = (state.level >= 2) and (love.math.random() < 0.10)

  local surpriseKinds = {
    "cupcake", "heart", "firefly", "crown",
    "donut", "rainbow", "unicorn", "lollipop", "flower",
  }

  local kind
  if isRainbow then
    kind = "rainbow_star"
  elseif love.math.random() < 0.80 then
    kind = "star"
  else
    kind = surpriseKinds[love.math.random(1, #surpriseKinds)]
  end

  local kindColors = {
    star = { 1.00, 0.88, 0.35 },
    cupcake = { 1.00, 0.62, 0.82 },
    heart = { 1.00, 0.48, 0.70 },
    firefly = { 0.78, 1.00, 0.55 },
    crown = { 1.00, 0.84, 0.30 },
    donut = { 1.00, 0.70, 0.86 },
    rainbow = { 0.65, 0.90, 1.00 },
    unicorn = { 0.95, 0.82, 1.00 },
    lollipop = { 1.00, 0.56, 0.78 },
    flower = { 1.00, 0.76, 0.52 },
    rainbow_star = { 1.00, 0.75, 0.95 },
  }

  local color = (kind == "star")
    and STAR_COLORS[love.math.random(1, #STAR_COLORS)]
    or kindColors[kind]

  local minSpeed = 48 + (lv - 1) * 7
  local maxSpeed = 62 + (lv - 1) * 8
  local baseX = love.math.random(68, World.W - 68)

  table.insert(state.treasures, {
    x = baseX,
    baseX = baseX,
    y = -24,
    vy = minSpeed + love.math.random() * (maxSpeed - minSpeed),
    kind = kind,
    isRainbow = isRainbow,
    color = color,
    swayAmp = 14 + love.math.random() * 18,
    swayFreq = 1.4 + love.math.random() * 1.1,
    swayPhase = love.math.random() * math.pi * 2,
    rot = 0,
    rotSpeed = (love.math.random() - 0.5) * 1.4,
    radius = 20,
  })
end

local function triggerWin(state, Audio)
  state.mode = "win"
  state.winTimer = 0
  state.treasures = {}
  state.balloons = {}

  for i = 1, 9 do
    table.insert(state.balloons, {
      x = 55 + (i - 1) * 66 + love.math.random(-14, 14),
      y = World.H + 30 + love.math.random(0, 120),
      vy = -(68 + love.math.random() * 38),
      swayPhase = love.math.random() * math.pi * 2,
      color = PASTEL_COLORS[((i - 1) % #PASTEL_COLORS) + 1],
      r = 18 + love.math.random() * 5,
    })
  end

  for i = 1, 36 do
    local col = PASTEL_COLORS[love.math.random(1, #PASTEL_COLORS)]
    addParticle(state, {
      kind = "confetti",
      x = love.math.random(30, World.W - 30),
      y = love.math.random(-80, 180),
      vx = (love.math.random() - 0.5) * 70,
      vy = 55 + love.math.random() * 85,
      gravity = 35,
      size = 5 + love.math.random() * 4,
      life = 2.8 + love.math.random() * 0.8,
      maxLife = 3.6,
      color = col,
      rot = love.math.random() * math.pi * 2,
      rotSpeed = (love.math.random() - 0.5) * 8,
    })
  end

  if Audio then
    Audio.play(Audio.fanfare)
  end
end

function World.startNextLevel(state)
  state.level = state.level + 1
  state.catches = 0
  state.caughtColors = {}
  state.treasures = {}
  state.balloons = {}
  state.spawnTimer = 0.5
  state.mode = "playing"
end

local function updateBackground(state, dt)
  for _, c in ipairs(state.bgClouds) do
    c.x = c.x + c.speed * dt
    if c.x > World.W + 90 then
      c.x = -90
    end
  end
end

local function updateParticles(state, dt)
  for i = #state.particles, 1, -1 do
    local p = state.particles[i]
    p.life = p.life - dt
    if p.life <= 0 then
      table.remove(state.particles, i)
    else
      p.x = p.x + p.vx * dt
      p.y = p.y + p.vy * dt
      p.vy = p.vy + p.gravity * dt
      p.rot = p.rot + p.rotSpeed * dt
    end
  end
end

function World.updateIntro(state, dt)
  updateBackground(state, dt)
  updateParticles(state, dt)

  local p = state.princess
  p.wingPhase = p.wingPhase + dt * 11
  p.x = World.W * 0.5 + math.sin(state.introTimer * 1.8) * 55
  p.facing = math.cos(state.introTimer * 1.8) >= 0 and 1 or -1
  p.y = World.GROUND_Y - math.abs(math.sin(state.introTimer * 3.6)) * 22
  p.happyTimer = 0.5

  if love.math.random() < dt * 10 then
    spawnFairyDust(state, p.x - p.facing * 14, p.y - 18)
  end
end

function World.updateWin(state, dt)
  state.winTimer = state.winTimer + dt
  updateBackground(state, dt)
  updateParticles(state, dt)

  local p = state.princess
  p.wingPhase = p.wingPhase + dt * 16
  p.x = p.x + (World.W * 0.5 - p.x) * math.min(1, dt * 4)
  p.y = World.GROUND_Y - math.abs(math.sin(state.winTimer * 7.5)) * 32
  p.facing = math.sin(state.winTimer * 4.5) >= 0 and 1 or -1
  p.happyTimer = 1.0

  for _, b in ipairs(state.balloons) do
    b.y = b.y + b.vy * dt
    b.x = b.x + math.sin(state.bgTime * 2.2 + b.swayPhase) * 18 * dt
  end

  if love.math.random() < dt * 14 then
    spawnFairyDust(state, p.x + love.math.random(-24, 24), p.y - 24)
  end
end

function World.update(state, dt, inputX, Audio)
  updateBackground(state, dt)
  updateParticles(state, dt)

  local p = state.princess
  if p.skipBuffer > 0 then p.skipBuffer = math.max(0, p.skipBuffer - dt) end
  if p.skipCooldown > 0 then p.skipCooldown = math.max(0, p.skipCooldown - dt) end
  if p.basketBounce > 0 then p.basketBounce = math.max(0, p.basketBounce - dt * 4.5) end
  if p.happyTimer > 0 then p.happyTimer = math.max(0, p.happyTimer - dt) end

  -- Update facing direction from player input
  if inputX < -0.1 then
    p.facing = -1
  elseif inputX > 0.1 then
    p.facing = 1
  end

  -- Trigger Princess Skip if buffered and ready
  if p.skipBuffer > 0 and p.skipTimer <= 0 and p.skipCooldown <= 0 then
    p.skipTimer = SKIP_DURATION
    p.skipBuffer = 0
    p.skipDir = (math.abs(inputX) > 0.1) and (inputX > 0 and 1 or -1) or p.facing
    p.facing = p.skipDir
    if Audio then
      Audio.play(Audio.skip)
    end
    spawnFairyDust(state, p.x, p.y - 10)
    spawnFairyDust(state, p.x, p.y - 16)
  end

  -- Horizontal & vertical movement
  if p.skipTimer > 0 then
    p.skipTimer = p.skipTimer - dt
    local progress = 1 - math.max(0, p.skipTimer) / SKIP_DURATION
    p.vx = p.skipDir * WALK_SPEED * SKIP_SPEED_MULT
    p.y = World.GROUND_Y - math.sin(progress * math.pi) * SKIP_HOP_HEIGHT
    p.wingPhase = p.wingPhase + dt * 24

    if love.math.random() < dt * 28 then
      spawnFairyDust(state, p.x - p.skipDir * 16, p.y - 18)
    end

    if p.skipTimer <= 0 then
      p.skipTimer = 0
      p.skipCooldown = SKIP_COOLDOWN
      p.y = World.GROUND_Y
    end
  else
    p.vx = inputX * WALK_SPEED
    p.y = World.GROUND_Y
    p.wingPhase = p.wingPhase + dt * (math.abs(inputX) > 0.1 and 13 or 7)
    if math.abs(inputX) > 0.1 then
      p.walkCycle = p.walkCycle + dt * 11
    end
  end

  p.x = p.x + p.vx * dt
  if p.x < World.MARGIN_X then
    p.x = World.MARGIN_X
  elseif p.x > World.W - World.MARGIN_X then
    p.x = World.W - World.MARGIN_X
  end

  -- Spawn falling treasures (lively count, gentle relaxed speeds)
  local lv = math.min(state.level, 6)
  local maxItems = (lv == 1) and 3 or ((lv <= 3) and 4 or 5)
  local spawnInterval = math.max(0.80, 1.15 - (lv - 1) * 0.07)

  state.spawnTimer = state.spawnTimer - dt
  if state.spawnTimer <= 0 and #state.treasures < maxItems then
    spawnTreasure(state)
    state.spawnTimer = spawnInterval * (0.85 + love.math.random() * 0.30)
  elseif #state.treasures == 0 and state.spawnTimer > 0.35 then
    state.spawnTimer = 0.35
  end

  -- Basket catch center (generous hitbox)
  local bx = p.x + p.facing * 12
  local by = p.y - 28

  for i = #state.treasures, 1, -1 do
    local tr = state.treasures[i]
    tr.y = tr.y + tr.vy * dt
    tr.x = tr.baseX + math.sin(state.bgTime * tr.swayFreq + tr.swayPhase) * tr.swayAmp
    tr.x = math.max(32, math.min(World.W - 32, tr.x))
    tr.rot = tr.rot + tr.rotSpeed * dt

    -- Generous catch check (basket or princess body)
    local dxBasket = math.abs(tr.x - bx)
    local dyBasket = math.abs(tr.y - by)
    local dxBody = tr.x - p.x
    local dyBody = tr.y - (p.y - 26)
    local caught = (dxBasket < 44 and dyBasket < 36) or (dxBody * dxBody + dyBody * dyBody < 42 * 42)

    if caught then
      table.remove(state.treasures, i)
      state.catches = state.catches + 1
      local slotColor = tr.isRainbow
        and PASTEL_COLORS[((state.catches - 1) % #PASTEL_COLORS) + 1]
        or tr.color
      state.caughtColors[state.catches] = slotColor

      p.basketBounce = 1.0
      p.happyTimer = 0.65

      if tr.isRainbow then
        for _, col in ipairs(PASTEL_COLORS) do
          World.spawnSparkleBurst(state, tr.x, tr.y, col, 4, true)
        end
        addParticle(state, {
          kind = "ring",
          x = tr.x,
          y = tr.y,
          vx = 0,
          vy = 0,
          gravity = 0,
          size = 16,
          life = 0.50,
          maxLife = 0.50,
          color = { 1.0, 0.92, 0.55 },
          rot = 0,
          rotSpeed = 0,
        })
      elseif tr.kind ~= "star" then
        -- Small special glow ring + extra golden sparkles for rare surprise catches
        World.spawnSparkleBurst(state, tr.x, tr.y, tr.color, 14, true)
        World.spawnSparkleBurst(state, tr.x, tr.y, { 1.0, 0.95, 0.60 }, 6, false)
        addParticle(state, {
          kind = "ring",
          x = tr.x,
          y = tr.y,
          vx = 0,
          vy = 0,
          gravity = 0,
          size = 14,
          life = 0.44,
          maxLife = 0.44,
          color = tr.color,
          rot = 0,
          rotSpeed = 0,
        })
      else
        World.spawnSparkleBurst(state, tr.x, tr.y, tr.color, 12, true)
      end

      if Audio then
        Audio.playCatch(state.catches, tr.isRainbow, tr.kind)
      end

      if state.catches >= World.GOAL then
        triggerWin(state, Audio)
        return
      end
    elseif tr.y >= World.GROUND_Y + 8 then
      -- Soft stardust poof on grass (zero negative feedback)
      spawnStardustPoof(state, tr.x, World.GROUND_Y + 4, tr.color)
      if Audio then
        Audio.play(Audio.poof)
      end
      table.remove(state.treasures, i)
    end
  end
end

return World
