-- world.lua: Water-ring-toss physics, moving spikes, mermaid, fish, and particles

local Audio = require("audio")

local World = {}

World.W = 640
World.H = 480

-- Full-screen underwater tank bounds
World.TANK_LEFT = 0
World.TANK_RIGHT = 640
World.TANK_TOP = 0
World.TANK_BOTTOM = 480

World.TARGET_RINGS = 10
World.INTRO_DURATION = 3.8
World.INTRO_SKIP_DELAY = 0.35
World.WIN_DURATION = 3.2

local RING_RADIUS = 16
local GRAVITY = 102

local RING_COLORS = {
  { 1.00, 0.45, 0.72 }, -- bubble pink
  { 1.00, 0.84, 0.30 }, -- sunny gold
  { 0.40, 0.92, 0.86 }, -- aqua seafoam
  { 0.76, 0.56, 1.00 }, -- lavender
  { 1.00, 0.56, 0.44 }, -- coral peach
  { 0.52, 0.95, 0.64 }, -- mint
  { 0.48, 0.78, 1.00 }, -- sky blue
  { 1.00, 0.68, 0.86 }, -- pastel rose
  { 1.00, 0.94, 0.48 }, -- lemon
  { 0.92, 0.48, 0.96 }, -- orchid
}

local FISH_COLORS = {
  { body = { 1.00, 0.58, 0.76 }, fin = { 1.00, 0.86, 0.45 } },
  { body = { 0.46, 0.88, 0.96 }, fin = { 0.84, 0.64, 1.00 } },
  { body = { 1.00, 0.82, 0.38 }, fin = { 1.00, 0.52, 0.48 } },
  { body = { 0.62, 0.94, 0.72 }, fin = { 0.44, 0.78, 1.00 } },
  { body = { 0.86, 0.60, 1.00 }, fin = { 1.00, 0.72, 0.86 } },
}

local function clamp(v, lo, hi)
  if v < lo then return lo end
  if v > hi then return hi end
  return v
end

-- Curved/sloped floor height so rings naturally roll toward the water jets
function World.floorY(x)
  local mid = (World.TANK_LEFT + World.TANK_RIGHT) * 0.5
  local norm = (x - mid) / ((World.TANK_RIGHT - World.TANK_LEFT) * 0.5)
  -- Gentle mound in the center (like the real water toy!) sloping down to the sides
  local mound = math.max(0, 1 - norm * norm) * 20
  return World.TANK_BOTTOM - mound
end

local function makeSpikes(level)
  -- Level 1: both still
  -- Level 2: left spike moves gently
  -- Level 3: right spike moves gently
  -- Level 4+: both move gently, capped at a comfortable speed for a 4-year-old
  local extra = math.max(0, level - 4)
  local s1AmpX, s1AmpY, s1Speed = 0, 0, 0
  local s2AmpX, s2AmpY, s2Speed = 0, 0, 0

  if level == 2 then
    s1AmpX, s1AmpY, s1Speed = 24, 8, 0.95
  elseif level == 3 then
    s2AmpX, s2AmpY, s2Speed = 26, 9, 1.05
  elseif level >= 4 then
    s1AmpX = math.min(34, 22 + extra * 3)
    s1AmpY = math.min(14, 8 + extra * 1.5)
    s1Speed = math.min(1.45, 1.0 + extra * 0.1)

    s2AmpX = math.min(34, 22 + extra * 3)
    s2AmpY = math.min(14, 8 + extra * 1.5)
    s2Speed = math.min(1.45, 1.1 + extra * 0.1)
  end

  return {
    {
      id = 1,
      baseX = 208,
      baseY = 358,
      x = 208,
      y = 358,
      length = 112,
      ampX = s1AmpX,
      ampY = s1AmpY,
      speed = s1Speed,
      phase = 0,
      color = { 1.00, 0.54, 0.78 },
      caughtCount = 0,
      pulse = 0,
    },
    {
      id = 2,
      baseX = 432,
      baseY = 358,
      x = 432,
      y = 358,
      length = 112,
      ampX = s2AmpX,
      ampY = s2AmpY,
      speed = s2Speed,
      phase = math.pi * 0.85,
      color = { 0.52, 0.90, 0.94 },
      caughtCount = 0,
      pulse = 0,
    },
  }
end

local function makeRings()
  local rings = {}
  for i = 1, World.TARGET_RINGS do
    -- Place rings gently near the bottom-right and bottom-left so they are ready to launch
    local side = (i % 2 == 0) and 1 or -1
    local rx = (side > 0)
      and love.math.random(460, 596)
      or love.math.random(44, 180)
    local ry = love.math.random(390, 456)
    rings[i] = {
      id = i,
      x = rx,
      y = ry,
      vx = love.math.random(-14, 14),
      vy = love.math.random(-12, 8),
      radius = RING_RADIUS,
      angle = love.math.random() * 0.6 - 0.3,
      vAngle = 0,
      phase = love.math.random() * math.pi * 2,
      color = RING_COLORS[((i - 1) % #RING_COLORS) + 1],
      state = "free", -- "free" | "hooked"
      spikeId = nil,
      stackIndex = 0,
      catchFlash = 0,
    }
  end
  return rings
end

local function makeFish()
  local fish = {}
  for i = 1, 5 do
    local dir = (i % 2 == 0) and 1 or -1
    fish[i] = {
      x = love.math.random(World.TANK_LEFT + 30, World.TANK_RIGHT - 30),
      y = love.math.random(105, 290),
      baseY = love.math.random(105, 290),
      dir = dir,
      speed = love.math.random(24, 46),
      size = love.math.random(12, 18),
      phase = love.math.random() * math.pi * 2,
      palette = FISH_COLORS[i],
      dartTimer = 0,
    }
  end
  return fish
end

local function makeAmbientBubbles()
  local list = {}
  for i = 1, 22 do
    list[i] = {
      x = love.math.random(World.TANK_LEFT + 12, World.TANK_RIGHT - 12),
      y = love.math.random(World.TANK_TOP + 12, World.TANK_BOTTOM - 12),
      r = love.math.random(2, 5),
      vy = -love.math.random(14, 34),
      phase = love.math.random() * math.pi * 2,
      alpha = love.math.random(20, 45) / 100,
    }
  end
  return list
end

function World.newState()
  local state = {
    mode = "intro", -- "intro" | "playing" | "win"
    introTimer = 0,
    winTimer = 0,
    bgTime = 0,
    level = 1,
    caughtTotal = 0,
    spikes = makeSpikes(1),
    rings = makeRings(),
    fish = makeFish(),
    ambientBubbles = makeAmbientBubbles(),
    jetBubbles = {},
    sparkles = {},
    confetti = {},
    rightJetPulse = 0,
    leftJetPulse = 0,
    rightButtonPress = 0,
    leftButtonPress = 0,
    swirl = 0, -- positive = right-to-left top swirl, negative = left-to-right
    mermaid = {
      x = 320,
      y = 165,
      cheerTimer = 0,
    },
  }
  return state
end

function World.startLevel(state, level)
  state.level = level
  state.caughtTotal = 0
  state.spikes = makeSpikes(level)
  state.rings = makeRings()
  state.jetBubbles = {}
  state.sparkles = {}
  state.confetti = {}
  state.swirl = 0
  state.mode = "playing"
end

function World.spawnSparkles(state, x, y, count, color)
  for _ = 1, count do
    local ang = love.math.random() * math.pi * 2
    local spd = love.math.random(35, 130)
    state.sparkles[#state.sparkles + 1] = {
      x = x,
      y = y,
      vx = math.cos(ang) * spd,
      vy = math.sin(ang) * spd - 20,
      life = love.math.random(45, 90) / 100,
      maxLife = 0.9,
      size = love.math.random(3, 7),
      color = color or { 1.0, 0.92, 0.55 },
    }
  end
end

local function spawnWinConfetti(state)
  state.confetti = {}
  for _ = 1, 56 do
    local col = RING_COLORS[love.math.random(1, #RING_COLORS)]
    state.confetti[#state.confetti + 1] = {
      x = love.math.random(World.TANK_LEFT + 10, World.TANK_RIGHT - 10),
      y = love.math.random(World.TANK_TOP - 30, World.TANK_TOP + 60),
      vx = love.math.random(-55, 55),
      vy = love.math.random(35, 110),
      angle = love.math.random() * math.pi * 2,
      vAngle = love.math.random(-5, 5),
      size = love.math.random(5, 9),
      color = col,
    }
  end
end

-- Fire a water jet from the right (any A/B/X/Y button) or left (D-pad left)
function World.fireJet(state, side)
  local isRight = (side ~= "left")
  local nozzleX = isRight and (World.TANK_RIGHT - 56) or (World.TANK_LEFT + 56)
  local nozzleY = World.TANK_BOTTOM - 10

  if isRight then
    state.rightJetPulse = 1.0
    state.rightButtonPress = 1.0
    state.swirl = clamp(state.swirl + 0.85, -1.5, 1.5)
  else
    state.leftJetPulse = 1.0
    state.leftButtonPress = 1.0
    state.swirl = clamp(state.swirl - 0.85, -1.5, 1.5)
  end

  Audio.playJet()

  -- Spawn visible rising jet bubbles
  for _ = 1, 14 do
    local spreadX = love.math.random(-28, 28)
    local pushX = isRight and love.math.random(-95, -15) or love.math.random(15, 95)
    state.jetBubbles[#state.jetBubbles + 1] = {
      x = nozzleX + spreadX * 0.5,
      y = nozzleY - love.math.random(0, 12),
      vx = pushX + spreadX,
      vy = -love.math.random(180, 320),
      r = love.math.random(3, 8),
      life = love.math.random(55, 110) / 100,
      maxLife = 1.1,
    }
  end

  -- Apply underwater fluid impulse to all free rings
  for _, ring in ipairs(state.rings) do
    if ring.state == "free" then
      local dx = ring.x - nozzleX
      local dy = ring.y - nozzleY
      local dist = math.sqrt(dx * dx + dy * dy)

      -- Strong localized jet cone near the nozzle; fades out on the opposite side & top
      -- so the circulation vortex smoothly carries rings down the far wall and back across the bottom
      local coneStrength = math.exp(-dist / 195)
      local topAtten = clamp((ring.y - 95) / 210, 0.10, 1.0)
      local baseLift = (12 + 335 * coneStrength) * topAtten

      -- Arc inward toward the spikes near the nozzle
      local inwardDir = isRight and -1 or 1
      local horizPush = inwardDir * (175 * coneStrength) * topAtten

      -- Slight random turbulence so rings fan out organically
      local jitterX = love.math.random(-22, 22)
      local jitterY = love.math.random(-18, 16)

      ring.vx = clamp(ring.vx + horizPush + jitterX, -290, 290)
      ring.vy = clamp(ring.vy - baseLift + jitterY, -340, 250)
      ring.vAngle = clamp(ring.vAngle + inwardDir * (1.8 + 2.5 * coneStrength) + (love.math.random() - 0.5) * 2, -6, 6)
    end
  end

  -- Make nearby fish dart playfully
  for _, f in ipairs(state.fish) do
    if math.abs(f.x - nozzleX) < 180 then
      f.dartTimer = 0.6
    end
  end
end

local function updateSpikes(state, dt)
  for _, sp in ipairs(state.spikes) do
    if sp.speed > 0 then
      local t = state.bgTime * sp.speed + sp.phase
      sp.x = sp.baseX + math.sin(t) * sp.ampX
      sp.y = sp.baseY + math.cos(t * 0.7) * sp.ampY
    else
      sp.x = sp.baseX
      sp.y = sp.baseY
    end
    if sp.pulse > 0 then
      sp.pulse = math.max(0, sp.pulse - dt * 2.5)
    end
  end
end

local function updateRings(state, dt)
  local left = World.TANK_LEFT + RING_RADIUS + 3
  local right = World.TANK_RIGHT - RING_RADIUS - 3
  local top = World.TANK_TOP + 56 + RING_RADIUS

  for _, ring in ipairs(state.rings) do
    if ring.catchFlash > 0 then
      ring.catchFlash = math.max(0, ring.catchFlash - dt * 2.2)
    end

    if ring.state == "hooked" then
      -- Follow the spike smoothly and stack neatly from the base upward
      local sp = state.spikes[ring.spikeId]
      local targetX = sp.x + math.sin(state.bgTime * 2.6 + ring.phase) * 1.4
      local stackOffset = 10 + (ring.stackIndex - 1) * 7.5
      local targetY = sp.y - math.min(sp.length - 14, stackOffset)
      ring.x = ring.x + (targetX - ring.x) * math.min(1, dt * 14)
      ring.y = ring.y + (targetY - ring.y) * math.min(1, dt * 14)
      ring.angle = ring.angle * math.exp(-8 * dt)
    else
      -- True 2D tank circulation vortex (water cycles around the tank!):
      -- swirl > 0 (right jet): right side UP -> top LEFT -> left side DOWN -> bottom RIGHT
      -- swirl < 0 (left jet):  left side UP -> top RIGHT -> right side DOWN -> bottom LEFT
      local swirlForceX = 0
      local swirlForceY = 0
      if math.abs(state.swirl) > 0.02 then
        local nx = clamp((ring.x - 320) / 300, -1, 1)
        local ny = clamp((ring.y - 265) / 200, -1, 1)
        swirlForceX = state.swirl * ny * 190
        swirlForceY = -state.swirl * nx * 190
      end

      local flutter = math.sin(state.bgTime * 2.4 + ring.phase) * 24
      ring.vx = ring.vx + (swirlForceX + flutter) * dt
      ring.vy = ring.vy + (GRAVITY + swirlForceY) * dt

      -- Water drag
      ring.vx = ring.vx * math.exp(-1.55 * dt)
      ring.vy = ring.vy * math.exp(-1.30 * dt)

      ring.x = ring.x + ring.vx * dt
      ring.y = ring.y + ring.vy * dt

      -- Smooth tilt/wobble in water
      ring.vAngle = ring.vAngle * math.exp(-3.0 * dt)
      ring.angle = ring.angle + ring.vAngle * dt
      local targetAngle = clamp(ring.vx * 0.0022, -0.45, 0.45)
      ring.angle = ring.angle + (targetAngle - ring.angle) * math.min(1, dt * 2.5)

      -- Tank wall bounces (soft underwater bounce)
      if ring.x < left then
        ring.x = left
        if math.abs(ring.vx) > 65 then Audio.playPop() end
        ring.vx = math.abs(ring.vx) * 0.55 + 10
      elseif ring.x > right then
        ring.x = right
        if math.abs(ring.vx) > 65 then Audio.playPop() end
        ring.vx = -math.abs(ring.vx) * 0.55 - 10
      end

      if ring.y < top then
        ring.y = top
        ring.vy = math.abs(ring.vy) * 0.55 + 32
        -- Gentle return current away from the top corners back toward the spikes
        ring.vx = ring.vx + clamp((320 - ring.x) * 0.35, -75, 75)
      end

      local fy = World.floorY(ring.x) - RING_RADIUS
      if ring.y > fy then
        ring.y = fy
        if ring.vy > 75 then Audio.playPop() end
        ring.vy = -math.abs(ring.vy) * 0.30
        -- Roll gently down the center mound toward the water jets
        local mid = (World.TANK_LEFT + World.TANK_RIGHT) * 0.5
        if math.abs(ring.x - mid) < 110 then
          ring.vx = ring.vx + ((ring.x >= mid) and 38 or -38) * dt
        end
      end

      -- Spike catch check (only in playing mode, near the tip while descending)
      if state.mode == "playing" and ring.vy > -15 then
        for _, sp in ipairs(state.spikes) do
          local tipY = sp.y - sp.length
          local dx = math.abs(ring.x - sp.x)
          -- Ring must pass cleanly over the spike tip / upper shaft
          if dx < 16 and ring.y >= tipY - 10 and ring.y <= tipY + 36 then
            ring.state = "hooked"
            ring.spikeId = sp.id
            sp.caughtCount = sp.caughtCount + 1
            ring.stackIndex = sp.caughtCount
            ring.catchFlash = 1.0
            sp.pulse = 1.0
            state.caughtTotal = state.caughtTotal + 1
            state.mermaid.cheerTimer = 1.15

            Audio.playCatch(state.caughtTotal)
            World.spawnSparkles(state, sp.x, tipY + 10, 14, ring.color)

            if state.caughtTotal >= World.TARGET_RINGS then
              state.mode = "win"
              state.winTimer = 0
              state.mermaid.cheerTimer = 3.5
              spawnWinConfetti(state)
              Audio.play(Audio.fanfare)
            end
            break
          end
        end
      end
    end
  end

  -- Soft ring-to-ring separation for free rings so they float naturally
  for i = 1, #state.rings do
    local a = state.rings[i]
    if a.state == "free" then
      for j = i + 1, #state.rings do
        local b = state.rings[j]
        if b.state == "free" then
          local dx = b.x - a.x
          local dy = b.y - a.y
          local distSq = dx * dx + dy * dy
          local minDist = RING_RADIUS * 1.85
          if distSq > 0.01 and distSq < minDist * minDist then
            local dist = math.sqrt(distSq)
            local overlap = (minDist - dist) * 0.42
            local nx, ny = dx / dist, dy / dist
            a.x = a.x - nx * overlap
            a.y = a.y - ny * overlap
            b.x = b.x + nx * overlap
            b.y = b.y + ny * overlap
            a.vx = a.vx - nx * 12
            a.vy = a.vy - ny * 12
            b.vx = b.vx + nx * 12
            b.vy = b.vy + ny * 12
          end
        end
      end
    end
  end
end

local function updateFishAndParticles(state, dt)
  -- Mermaid gentle figure-8 swim in the background
  local m = state.mermaid
  if m.cheerTimer > 0 then
    m.cheerTimer = math.max(0, m.cheerTimer - dt)
  end
  m.x = 320 + math.sin(state.bgTime * 0.55) * 115
  m.y = 148 + math.sin(state.bgTime * 1.1) * 18

  -- Swimming fish
  for _, f in ipairs(state.fish) do
    local mult = 1.0
    if f.dartTimer > 0 then
      f.dartTimer = math.max(0, f.dartTimer - dt)
      mult = 2.2
    end
    f.x = f.x + f.dir * f.speed * mult * dt
    f.y = f.baseY + math.sin(state.bgTime * 2.2 + f.phase) * 10
    if f.x < World.TANK_LEFT - 26 then
      f.dir = 1
    elseif f.x > World.TANK_RIGHT + 26 then
      f.dir = -1
    end
  end

  -- Ambient rising bubbles
  for _, b in ipairs(state.ambientBubbles) do
    b.y = b.y + b.vy * dt
    b.x = b.x + math.sin(state.bgTime * 1.8 + b.phase) * 8 * dt
    if b.y < World.TANK_TOP + 6 then
      b.y = World.TANK_BOTTOM - 8
      b.x = love.math.random(World.TANK_LEFT + 14, World.TANK_RIGHT - 14)
    end
  end

  -- Jet bubbles
  for i = #state.jetBubbles, 1, -1 do
    local b = state.jetBubbles[i]
    b.life = b.life - dt
    b.vx = b.vx * math.exp(-2.2 * dt)
    b.vy = b.vy * math.exp(-1.1 * dt) - 25 * dt
    b.x = b.x + b.vx * dt
    b.y = b.y + b.vy * dt
    if b.life <= 0 or b.y < World.TANK_TOP + 4 then
      table.remove(state.jetBubbles, i)
    end
  end

  -- Sparkles
  for i = #state.sparkles, 1, -1 do
    local s = state.sparkles[i]
    s.life = s.life - dt
    s.vx = s.vx * math.exp(-2.4 * dt)
    s.vy = s.vy * math.exp(-2.0 * dt)
    s.x = s.x + s.vx * dt
    s.y = s.y + s.vy * dt
    if s.life <= 0 then
      table.remove(state.sparkles, i)
    end
  end

  -- Win confetti
  for _, c in ipairs(state.confetti) do
    c.x = c.x + c.vx * dt
    c.y = c.y + c.vy * dt
    c.angle = c.angle + c.vAngle * dt
    if c.y > World.TANK_BOTTOM then
      c.y = World.TANK_TOP
      c.x = love.math.random(World.TANK_LEFT + 10, World.TANK_RIGHT - 10)
    end
  end
end

function World.update(state, dt)
  state.bgTime = state.bgTime + dt
  state.swirl = state.swirl * math.exp(-1.25 * dt)
  state.rightJetPulse = math.max(0, state.rightJetPulse - dt * 3.2)
  state.leftJetPulse = math.max(0, state.leftJetPulse - dt * 3.2)
  state.rightButtonPress = math.max(0, state.rightButtonPress - dt * 5.0)
  state.leftButtonPress = math.max(0, state.leftButtonPress - dt * 5.0)

  if state.mode == "intro" then
    state.introTimer = state.introTimer + dt
    if state.introTimer >= World.INTRO_DURATION then
      state.mode = "playing"
    end
  elseif state.mode == "win" then
    state.winTimer = state.winTimer + dt
    if state.winTimer >= World.WIN_DURATION then
      World.startLevel(state, state.level + 1)
    end
  end

  updateSpikes(state, dt)
  updateRings(state, dt)
  updateFishAndParticles(state, dt)
end

return World
