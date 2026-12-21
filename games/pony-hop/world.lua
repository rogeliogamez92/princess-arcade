-- world.lua: 3-lane scrolling, carrot & obstacle spawning, gentle obstacle-wait mechanic, and progression

local World = {}

World.W = 640
World.H = 480
World.GOAL = 10
World.LANE_Y = { 268, 340, 412 }
World.PONY_X = 148

local function levelSpeed(level)
  -- Level 1: very slow, gentle trot; gentle ramp-up capped at a relaxed pace
  return math.min(205, 112 + (level - 1) * 20)
end

local function makeFlowers()
  local list = {}
  local colors = {
    { 1.00, 0.72, 0.84 }, -- rose pink
    { 1.00, 0.90, 0.48 }, -- buttercup
    { 0.80, 0.70, 1.00 }, -- lavender
    { 1.00, 0.82, 0.64 }, -- peach
  }
  for i = 1, 28 do
    table.insert(list, {
      x = love.math.random(0, World.W),
      y = love.math.random(228, World.H - 12),
      color = colors[love.math.random(1, #colors)],
      size = 3 + love.math.random() * 2.5,
      phase = love.math.random() * math.pi * 2,
    })
  end
  return list
end

local function makeClouds()
  return {
    { x = 80,  y = 66,  scale = 1.05, speed = 10 },
    { x = 270, y = 48,  scale = 0.82, speed = 7 },
    { x = 470, y = 78,  scale = 1.15, speed = 12 },
    { x = 610, y = 52,  scale = 0.72, speed = 8 },
  }
end

function World.newState()
  local s = {
    mode = "intro",
    time = 0,
    introTimer = 0,
    winTimer = 0,
    level = 1,
    carrotsCollected = 0,
    scrollX = 0,
    speed = levelSpeed(1),
    spawnTimer = 0.6,
    obstacleCooldown = 2.4,
    laneStayTime = 0,
    pathEndCooldown = 4.0,
    pony = {
      x = World.PONY_X,
      lane = 2,
      y = World.LANE_Y[2],
      z = 0,          -- jump height above lane
      vz = 0,         -- vertical jump velocity
      jumping = false,
      waiting = false,
      waitReason = nil, -- "jump" or "lane"
      waitBob = 0,
      trotPhase = 0,
      trotSoundTimer = 0,
      happyTimer = 0,
      jumpBuffer = 0,
    },
    carrots = {},
    obstacles = {},
    pathEnds = {},
    particles = {},
    confetti = {},
    clouds = makeClouds(),
    flowers = makeFlowers(),
  }
  -- Pre-populate a welcoming couple of carrots on the trail
  table.insert(s.carrots, {
    x = 390,
    lane = 2,
    bobPhase = 0,
    golden = false,
    collected = false,
  })
  table.insert(s.carrots, {
    x = 540,
    lane = 1,
    bobPhase = 1.6,
    golden = false,
    collected = false,
  })
  return s
end

function World.spawnSparkles(state, x, y, count, palette)
  local colors = palette or {
    { 1.00, 0.92, 0.45 },
    { 1.00, 0.70, 0.86 },
    { 0.74, 0.94, 1.00 },
    { 1.00, 0.64, 0.32 },
  }
  for i = 1, count do
    local angle = love.math.random() * math.pi * 2
    local spd = 35 + love.math.random() * 105
    table.insert(state.particles, {
      x = x + love.math.random(-8, 8),
      y = y + love.math.random(-8, 8),
      vx = math.cos(angle) * spd,
      vy = math.sin(angle) * spd - 30,
      life = 0.45 + love.math.random() * 0.45,
      maxLife = 0.90,
      size = 3 + love.math.random() * 4,
      color = colors[love.math.random(1, #colors)],
      kind = (love.math.random() < 0.5) and "star" or "circle",
    })
  end
end

local function spawnWinConfetti(state)
  state.confetti = {}
  local colors = {
    { 1.00, 0.58, 0.78 },
    { 1.00, 0.88, 0.36 },
    { 0.62, 0.90, 1.00 },
    { 0.78, 0.68, 1.00 },
    { 1.00, 0.64, 0.30 },
    { 0.60, 0.94, 0.68 },
  }
  for i = 1, 55 do
    table.insert(state.confetti, {
      x = love.math.random(20, World.W - 20),
      y = love.math.random(-140, 220),
      vx = love.math.random(-45, 45),
      vy = 40 + love.math.random() * 80,
      rot = love.math.random() * math.pi * 2,
      vrot = love.math.random(-5, 5),
      size = 5 + love.math.random() * 5,
      color = colors[love.math.random(1, #colors)],
      shape = (i % 4 == 0) and "carrot" or ((i % 3 == 0) and "star" or "petal"),
    })
  end
end

function World.startNextLevel(state)
  state.level = state.level + 1
  state.carrotsCollected = 0
  state.mode = "playing"
  state.winTimer = 0
  state.speed = levelSpeed(state.level)
  state.carrots = {}
  state.obstacles = {}
  state.pathEnds = {}
  state.confetti = {}
  state.spawnTimer = 0.55
  state.obstacleCooldown = math.max(1.5, 2.3 - (state.level - 1) * 0.2)
  state.laneStayTime = 0
  state.pathEndCooldown = 4.0
  state.pony.lane = 2
  state.pony.y = World.LANE_Y[2]
  state.pony.z = 0
  state.pony.vz = 0
  state.pony.jumping = false
  state.pony.waiting = false
  state.pony.waitReason = nil
  state.pony.jumpBuffer = 0
end

function World.changeLane(state, delta, Audio)
  local p = state.pony
  local nextLane = math.max(1, math.min(3, p.lane + delta))
  if nextLane ~= p.lane then
    p.lane = nextLane
    p.waiting = false
    p.waitReason = nil
    state.laneStayTime = 0
    Audio.play(Audio.lane)
    World.spawnSparkles(state, p.x - 10, p.y - p.z, 5)
  end
end

function World.triggerJump(state, Audio)
  local p = state.pony
  -- When waiting at a path end, pony can't jump over it (needs to switch lanes),
  -- but still do a playful little hop in place if she presses A.
  if not p.jumping then
    p.jumping = true
    if p.waitReason ~= "lane" then
      p.waiting = false
      p.waitReason = nil
    end
    p.vz = 395
    p.jumpBuffer = 0
    Audio.play(Audio.jump)
    World.spawnSparkles(state, p.x - 6, p.y - 6, 10)
  else
    p.jumpBuffer = 0.16
  end
end

local function isLaneClosedAt(state, lane, x)
  for _, pe in ipairs(state.pathEnds) do
    if pe.lane == lane and x >= pe.x - 40 and x <= pe.x + pe.width + 40 then
      return true
    end
  end
  return false
end

local function spawnPathEnd(state, lane)
  table.insert(state.pathEnds, {
    lane = lane,
    x = World.W + 70,
    width = 270,
  })
  -- Place an inviting carrot in an adjacent open lane to encourage switching
  local otherLane = (lane == 2) and (love.math.random() < 0.5 and 1 or 3) or 2
  table.insert(state.carrots, {
    x = World.W + 135,
    lane = otherLane,
    bobPhase = love.math.random() * math.pi * 2,
    golden = true,
    collected = false,
  })
  state.pathEndCooldown = 6.5
  state.laneStayTime = 0
end

local function spawnWave(state)
  local lane = love.math.random(1, 3)
  if isLaneClosedAt(state, lane, World.W + 60) then
    lane = (lane % 3) + 1
  end
  local canSpawnObstacle = (state.obstacleCooldown <= 0)
  local obstacleChance = (state.level == 1) and 0.28 or ((state.level == 2) and 0.44 or 0.55)

  if canSpawnObstacle and love.math.random() < obstacleChance then
    local kinds = { "fence", "fence", "hedge", "log" }
    local kind = kinds[love.math.random(1, #kinds)]
    table.insert(state.obstacles, {
      x = World.W + 56,
      lane = lane,
      kind = kind,
      cleared = false,
      wobble = 0,
    })
    -- Place a rewarding carrot right after the obstacle (or in an open lane)
    if love.math.random() < 0.72 then
      table.insert(state.carrots, {
        x = World.W + 138,
        lane = lane,
        bobPhase = love.math.random() * math.pi * 2,
        golden = (love.math.random() < 0.20),
        collected = false,
      })
    else
      local otherLane = (lane % 3) + 1
      table.insert(state.carrots, {
        x = World.W + 64,
        lane = otherLane,
        bobPhase = love.math.random() * math.pi * 2,
        golden = false,
        collected = false,
      })
    end
    state.obstacleCooldown = math.max(1.35, 2.6 - (state.level - 1) * 0.25)
  else
    -- Spawn 1 or 2 inviting carrots
    local count = (love.math.random() < 0.35) and 2 or 1
    for i = 1, count do
      table.insert(state.carrots, {
        x = World.W + 44 + (i - 1) * 68,
        lane = lane,
        bobPhase = love.math.random() * math.pi * 2,
        golden = (i == count and love.math.random() < 0.16),
        collected = false,
      })
    end
  end
end

local function updateParticles(state, dt)
  for i = #state.particles, 1, -1 do
    local pt = state.particles[i]
    pt.life = pt.life - dt
    pt.x = pt.x + pt.vx * dt
    pt.y = pt.y + pt.vy * dt
    pt.vy = pt.vy + 110 * dt
    if pt.life <= 0 then
      table.remove(state.particles, i)
    end
  end
end

function World.update(state, dt, Audio)
  state.time = state.time + dt

  -- Always drift clouds gently
  for _, c in ipairs(state.clouds) do
    c.x = c.x - c.speed * dt
    if c.x < -80 then
      c.x = World.W + 80
    end
  end

  updateParticles(state, dt)

  if state.mode == "intro" then
    state.introTimer = state.introTimer + dt
    state.pony.trotPhase = state.pony.trotPhase + dt * 6.5
    if state.introTimer >= 3.8 then
      state.mode = "playing"
    end
    return
  end

  if state.mode == "win" then
    state.winTimer = state.winTimer + dt
    state.pony.trotPhase = state.pony.trotPhase + dt * 10
    for _, c in ipairs(state.confetti) do
      c.x = c.x + c.vx * dt + math.sin(state.time * 3 + c.rot) * 18 * dt
      c.y = c.y + c.vy * dt
      c.rot = c.rot + c.vrot * dt
      if c.y > World.H + 24 then
        c.y = -20
        c.x = love.math.random(20, World.W - 20)
      end
    end
    if state.winTimer >= 3.1 then
      World.startNextLevel(state)
    end
    return
  end

  -- Playing mode
  local p = state.pony
  if p.happyTimer > 0 then
    p.happyTimer = math.max(0, p.happyTimer - dt)
  end
  if p.jumpBuffer > 0 then
    p.jumpBuffer = math.max(0, p.jumpBuffer - dt)
  end

  -- Smoothly glide between lanes
  local targetY = World.LANE_Y[p.lane]
  p.y = p.y + (targetY - p.y) * math.min(1, dt * 13)

  -- Jump physics
  if p.jumping then
    p.z = p.z + p.vz * dt
    p.vz = p.vz - 920 * dt
    if p.z <= 0 then
      p.z = 0
      p.vz = 0
      p.jumping = false
      if p.jumpBuffer > 0 then
        World.triggerJump(state, Audio)
      end
    end
  end

  -- Check gentle no-fail waiting:
  -- 1) Path end in current lane (must switch lanes; cannot jump over)
  -- 2) Obstacle right in front of the pony on the ground (wait for Jump or Lane Switch)
  local blocked = false
  local waitReason = nil
  for _, pe in ipairs(state.pathEnds) do
    if pe.lane == p.lane then
      local dx = pe.x - p.x
      if dx > 20 and dx < 62 then
        blocked = true
        waitReason = "lane"
        break
      end
    end
  end
  if not blocked then
    for _, ob in ipairs(state.obstacles) do
      if ob.lane == p.lane and not ob.cleared then
        local dx = ob.x - p.x
        if dx > 28 and dx < 62 and p.z < 18 then
          blocked = true
          waitReason = "jump"
          break
        end
      end
    end
  end
  p.waiting = blocked
  p.waitReason = waitReason

  local moveSpeed = blocked and 0 or state.speed
  if blocked then
    p.waitBob = p.waitBob + dt * 6.0
  else
    p.waitBob = 0
    state.scrollX = state.scrollX + moveSpeed * dt
    p.trotPhase = p.trotPhase + dt * (p.jumping and 4.5 or 9.5)

    -- Track how long the pony stays in the same lane; if too long, end this path ahead
    state.laneStayTime = state.laneStayTime + dt
    state.pathEndCooldown = math.max(0, state.pathEndCooldown - dt)
    if state.laneStayTime >= 7.5 and state.pathEndCooldown <= 0 then
      local alreadyEnding = false
      for _, pe in ipairs(state.pathEnds) do
        if pe.lane == p.lane and pe.x + pe.width > p.x then
          alreadyEnding = true
          break
        end
      end
      if not alreadyEnding then
        spawnPathEnd(state, p.lane)
      end
    end

    -- Soft hoof-clop rhythm while trotting on the ground
    if not p.jumping then
      p.trotSoundTimer = p.trotSoundTimer - dt
      if p.trotSoundTimer <= 0 then
        Audio.playTrot()
        p.trotSoundTimer = math.max(0.24, 0.38 - (state.level - 1) * 0.03)
      end
    end

    -- Scroll wildflowers
    for _, f in ipairs(state.flowers) do
      f.x = f.x - moveSpeed * dt
      if f.x < -12 then
        f.x = World.W + 12
        f.y = love.math.random(228, World.H - 12)
      end
    end

    -- Spawning
    state.obstacleCooldown = math.max(0, state.obstacleCooldown - dt)
    state.spawnTimer = state.spawnTimer - dt
    if state.spawnTimer <= 0 then
      spawnWave(state)
      state.spawnTimer = math.max(1.05, 1.75 - (state.level - 1) * 0.14)
    end
  end

  -- Update path ends
  for i = #state.pathEnds, 1, -1 do
    local pe = state.pathEnds[i]
    pe.x = pe.x - moveSpeed * dt
    if pe.x + pe.width < -60 then
      table.remove(state.pathEnds, i)
    end
  end

  -- Update obstacles & detect clean leaps
  for i = #state.obstacles, 1, -1 do
    local ob = state.obstacles[i]
    ob.x = ob.x - moveSpeed * dt
    if not ob.cleared and ob.lane == p.lane and ob.x < p.x - 16 then
      ob.cleared = true
      World.spawnSparkles(state, p.x, p.y - p.z - 10, 8)
      Audio.playClearObstacle()
    end
    if ob.x < -70 then
      table.remove(state.obstacles, i)
    end
  end

  -- Update carrots & check collection
  for i = #state.carrots, 1, -1 do
    local c = state.carrots[i]
    c.x = c.x - moveSpeed * dt
    local cy = World.LANE_Y[c.lane]
    local dx = math.abs(c.x - (p.x + 16))
    local dy = math.abs(cy - p.y)
    if not c.collected and dx < 42 and dy < 32 and p.z < 72 then
      c.collected = true
      state.carrotsCollected = state.carrotsCollected + 1
      p.happyTimer = 0.55
      World.spawnSparkles(state, c.x, cy - 16, c.golden and 18 or 12)
      Audio.playCarrot(state.carrotsCollected, c.golden)
      table.remove(state.carrots, i)

      if state.carrotsCollected >= World.GOAL then
        state.mode = "win"
        state.winTimer = 0
        p.waiting = false
        spawnWinConfetti(state)
        Audio.playWin()
        return
      end
    elseif c.x < -40 then
      table.remove(state.carrots, i)
    end
  end
end

return World
