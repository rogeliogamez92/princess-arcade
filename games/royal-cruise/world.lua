-- world.lua: 3-lane royal boulevard, collectibles, fairy-tale traffic, horn-scoot & road terrain

local World = {}

World.WIDTH = 640
World.HEIGHT = 480
World.ROAD_LEFT = 166
World.ROAD_RIGHT = 474
World.LANE_X = { 218, 320, 422 }
World.PLAYER_Y = 368
World.GOAL = 10

local CAR_TYPES = { "unicorn", "icecream", "ducky", "cupcake" }
local TERRAIN_TYPES = { "puddle", "cones" }

local function pickCollectibleKind()
  local r = love.math.random()
  if r < 0.70 then
    return "star"
  elseif r < 0.80 then
    return "butterfly"
  elseif r < 0.85 then
    return "rose"
  elseif r < 0.90 then
    return "tulip"
  elseif r < 0.93 then
    return "cupcake"
  elseif r < 0.96 then
    return "icecream"
  else
    return "crown"
  end
end

local SPARKLE_COLORS = {
  { 1.00, 0.88, 0.45 }, -- gold
  { 1.00, 0.65, 0.84 }, -- pink
  { 0.78, 0.68, 1.00 }, -- lavender
  { 0.62, 0.94, 0.86 }, -- mint
  { 1.00, 0.96, 0.86 }, -- cream
}

local function levelSpeed(level)
  return math.min(215, 118 + (level - 1) * 24)
end

local function spawnParticle(state, p)
  if #state.particles > 180 then
    table.remove(state.particles, 1)
  end
  table.insert(state.particles, p)
end

function World.spawnBurst(state, x, y, count, kind)
  for _ = 1, count do
    local ang = love.math.random() * math.pi * 2
    local spd = 35 + love.math.random() * 105
    local col = SPARKLE_COLORS[love.math.random(1, #SPARKLE_COLORS)]
    spawnParticle(state, {
      x = x + (love.math.random() - 0.5) * 16,
      y = y + (love.math.random() - 0.5) * 16,
      vx = math.cos(ang) * spd,
      vy = math.sin(ang) * spd - 25,
      size = 4 + love.math.random() * 5,
      life = 0,
      maxLife = 0.55 + love.math.random() * 0.45,
      color = col,
      kind = kind or "sparkle",
      rot = love.math.random() * math.pi * 2,
      vrot = (love.math.random() - 0.5) * 5,
    })
  end
end

function World.spawnHornNotes(state, x, y)
  local noteColors = {
    { 1.00, 0.58, 0.82 },
    { 1.00, 0.86, 0.40 },
    { 0.76, 0.68, 1.00 },
    { 0.60, 0.94, 0.86 },
  }
  for i = 1, 6 do
    local spread = (i - 3.5) * 18
    spawnParticle(state, {
      x = x + spread * 0.4,
      y = y - 34,
      vx = spread * 1.1 + (love.math.random() - 0.5) * 20,
      vy = -95 - love.math.random() * 45,
      size = 7 + love.math.random() * 4,
      life = 0,
      maxLife = 0.75 + love.math.random() * 0.25,
      color = noteColors[(i % #noteColors) + 1],
      kind = (i % 2 == 0) and "heart" or "note",
      rot = (love.math.random() - 0.5) * 0.4,
      vrot = (love.math.random() - 0.5) * 1.8,
    })
  end
end

function World.newState()
  local state = {
    mode = "intro", -- "intro", "playing", "win"
    time = 0,
    introTimer = 0,
    winTimer = 0,
    level = 1,
    collected = 0,
    roadDist = 0,
    roadSpeed = levelSpeed(1),
    currentSpeed = levelSpeed(1),
    blockedBy = nil, -- nil, "car", or "terrain"
    collectSpawnTimer = 0.5,
    carSpawnTimer = 2.4,
    terrainSpawnTimer = 3.6,
    lastCollectLane = 2,
    player = {
      lane = 2,
      x = World.LANE_X[2],
      y = World.PLAYER_Y,
      tilt = 0,
      hornTimer = 0,
      hornCooldown = 0,
      boingTimer = 0,
      happyTimer = 0,
    },
    collectibles = {},
    cars = {},
    terrains = {},
    particles = {},
    confetti = {},
  }
  return state
end

function World.startNextLevel(state)
  state.level = state.level + 1
  state.collected = 0
  state.mode = "playing"
  state.winTimer = 0
  state.roadSpeed = levelSpeed(state.level)
  state.currentSpeed = state.roadSpeed
  state.blockedBy = nil
  state.collectibles = {}
  state.cars = {}
  state.terrains = {}
  state.confetti = {}
  state.collectSpawnTimer = 0.45
  state.carSpawnTimer = math.max(1.4, 2.3 - (state.level - 1) * 0.2)
  state.terrainSpawnTimer = math.max(2.2, 3.4 - (state.level - 1) * 0.25)
  state.player.boingTimer = 0
  state.player.hornTimer = 0
  state.player.happyTimer = 0.6
end

function World.changeLane(state, delta, Audio)
  if state.mode ~= "playing" then return end
  local p = state.player
  local newLane = math.max(1, math.min(3, p.lane + delta))
  if newLane ~= p.lane then
    p.lane = newLane
    p.tilt = delta * 0.22
    if Audio then Audio.play(Audio.lane) end
    World.spawnBurst(state, p.x, p.y + 26, 4, "sparkle")
  end
end

local function isLaneBlockedNearY(state, lane, y, ignoreCar)
  for _, other in ipairs(state.cars) do
    if other ~= ignoreCar and other.lane == lane and math.abs(other.y - y) < 110 then
      return true
    end
  end
  for _, tr in ipairs(state.terrains) do
    if tr.lane == lane and math.abs(tr.y - y) < 95 then
      return true
    end
  end
  return false
end

local function findOpenLaneForCar(state, car)
  local candidates = {}
  if car.lane == 2 then
    candidates = love.math.random() < 0.5 and { 1, 3 } or { 3, 1 }
  elseif car.lane == 1 then
    candidates = { 2, 3 }
  else
    candidates = { 2, 1 }
  end

  for _, lane in ipairs(candidates) do
    if not isLaneBlockedNearY(state, lane, car.y, car) then
      return lane
    end
  end
  return candidates[1]
end

function World.triggerHorn(state, Audio)
  if state.mode ~= "playing" then return end
  local p = state.player
  if p.hornCooldown > 0 then return end

  p.hornCooldown = 0.26
  p.hornTimer = 0.48
  p.happyTimer = 0.45
  if Audio then Audio.playHorn() end
  World.spawnHornNotes(state, p.x, p.y)

  -- Beeping moves only the closest car directly in front of the princess when it is close!
  local closestCar = nil
  local closestDist = 155
  for _, car in ipairs(state.cars) do
    if car.lane == p.lane and car.y < p.y - 15 then
      local dist = p.y - car.y
      if dist <= closestDist then
        closestDist = dist
        closestCar = car
      end
    end
  end

  if closestCar then
    local newLane = findOpenLaneForCar(state, closestCar)
    if newLane ~= closestCar.lane then
      closestCar.scootDir = newLane > closestCar.lane and 1 or -1
      closestCar.lane = newLane
      closestCar.wiggleTimer = 0.55
      World.spawnBurst(state, closestCar.x, closestCar.y, 6, "sparkle")
    end
  end
end

local function spawnCollectible(state)
  local openLanes = {}
  for lane = 1, 3 do
    if not isLaneBlockedNearY(state, lane, 20, nil) then
      table.insert(openLanes, lane)
    end
  end
  if #openLanes == 0 then
    openLanes = { 1, 2, 3 }
  end

  local lane = openLanes[love.math.random(1, #openLanes)]
  if #openLanes > 1 and lane == state.lastCollectLane and love.math.random() < 0.55 then
    lane = openLanes[love.math.random(1, #openLanes)]
  end
  state.lastCollectLane = lane

  local kind = pickCollectibleKind()
  table.insert(state.collectibles, {
    lane = lane,
    x = World.LANE_X[lane],
    y = -32,
    kind = kind,
    phase = love.math.random() * math.pi * 2,
  })
end

local function spawnTraffic(state)
  local count = 1
  if state.level >= 3 and love.math.random() < 0.35 then
    count = 2
  end

  local lanes = { 1, 2, 3 }
  for i = 3, 2, -1 do
    local j = love.math.random(1, i)
    lanes[i], lanes[j] = lanes[j], lanes[i]
  end

  for i = 1, count do
    local lane = lanes[i]
    if not isLaneBlockedNearY(state, lane, 20, nil) then
      local kind = CAR_TYPES[love.math.random(1, #CAR_TYPES)]
      local yOffset = (i == 2) and -95 or 0
      table.insert(state.cars, {
        lane = lane,
        x = World.LANE_X[lane],
        y = -62 + yOffset,
        kind = kind,
        speedMult = 0.62 + love.math.random() * 0.14,
        wiggleTimer = 0,
        boingTimer = 0,
        bobPhase = love.math.random() * math.pi * 2,
      })
    end
  end
end

local function spawnTerrain(state)
  -- Always keep at least 1 lane completely open
  local openLanes = {}
  for lane = 1, 3 do
    if not isLaneBlockedNearY(state, lane, 10, nil) then
      table.insert(openLanes, lane)
    end
  end
  if #openLanes < 2 then return end

  local lane = openLanes[love.math.random(1, #openLanes)]
  local kind = TERRAIN_TYPES[love.math.random(1, #TERRAIN_TYPES)]
  table.insert(state.terrains, {
    lane = lane,
    x = World.LANE_X[lane],
    y = -44,
    kind = kind,
    phase = love.math.random() * math.pi * 2,
  })
end

local function startWinCelebration(state, Audio)
  state.mode = "win"
  state.winTimer = 0
  state.blockedBy = nil
  state.confetti = {}
  if Audio then Audio.playWin() end
  World.spawnBurst(state, state.player.x, state.player.y - 20, 20, "sparkle")

  for _ = 1, 46 do
    local col = SPARKLE_COLORS[love.math.random(1, #SPARKLE_COLORS)]
    table.insert(state.confetti, {
      x = love.math.random(40, World.WIDTH - 40),
      y = love.math.random(-140, -10),
      vx = (love.math.random() - 0.5) * 50,
      vy = 65 + love.math.random() * 75,
      size = 5 + love.math.random() * 5,
      color = col,
      rot = love.math.random() * math.pi * 2,
      vrot = (love.math.random() - 0.5) * 6,
      kind = (love.math.random() < 0.35) and "heart" or "petal",
    })
  end
end

local function updateParticles(state, dt)
  for i = #state.particles, 1, -1 do
    local pt = state.particles[i]
    pt.life = pt.life + dt
    if pt.life >= pt.maxLife then
      table.remove(state.particles, i)
    else
      pt.x = pt.x + pt.vx * dt
      pt.y = pt.y + pt.vy * dt
      pt.rot = pt.rot + pt.vrot * dt
      if pt.kind == "sparkle" then
        pt.vy = pt.vy + 40 * dt
      end
    end
  end
end

function World.update(state, dt, Audio)
  state.time = state.time + dt

  if state.mode == "intro" then
    state.introTimer = state.introTimer + dt
    state.roadDist = state.roadDist + 45 * dt
    if love.math.random() < dt * 4.5 then
      World.spawnBurst(
        state,
        World.WIDTH * 0.5 + (love.math.random() - 0.5) * 140,
        World.PLAYER_Y - 15 + (love.math.random() - 0.5) * 60,
        1,
        "sparkle"
      )
    end
    updateParticles(state, dt)
    if state.introTimer >= 3.8 then
      state.mode = "playing"
    end
    return
  end

  if state.mode == "win" then
    state.winTimer = state.winTimer + dt
    state.roadDist = state.roadDist + 55 * dt
    state.player.x = state.player.x + (World.LANE_X[2] - state.player.x) * math.min(1, dt * 6)
    state.player.tilt = math.sin(state.winTimer * 8) * 0.12

    for _, c in ipairs(state.confetti) do
      c.x = c.x + (c.vx + math.sin(state.time * 3 + c.rot) * 20) * dt
      c.y = c.y + c.vy * dt
      c.rot = c.rot + c.vrot * dt
      if c.y > World.HEIGHT + 20 then
        c.y = -20
        c.x = love.math.random(40, World.WIDTH - 40)
      end
    end
    if love.math.random() < dt * 8 then
      World.spawnBurst(state, state.player.x, state.player.y - 24, 2, "sparkle")
    end
    updateParticles(state, dt)
    if state.winTimer >= 3.2 then
      World.startNextLevel(state)
    end
    return
  end

  -- Playing state
  local p = state.player
  local targetX = World.LANE_X[p.lane]
  p.x = p.x + (targetX - p.x) * math.min(1, dt * 13)
  p.tilt = p.tilt * math.max(0, 1 - dt * 9)
  if p.hornTimer > 0 then p.hornTimer = math.max(0, p.hornTimer - dt) end
  if p.hornCooldown > 0 then p.hornCooldown = math.max(0, p.hornCooldown - dt) end
  if p.boingTimer > 0 then p.boingTimer = math.max(0, p.boingTimer - dt) end
  if p.happyTimer > 0 then p.happyTimer = math.max(0, p.happyTimer - dt) end

  -- Check if a car or unavoidable terrain obstacle is directly ahead of the princess
  local blockedBy = nil
  for _, car in ipairs(state.cars) do
    if math.abs(car.x - p.x) < 42 and car.y >= p.y - 96 and car.y < p.y - 20 then
      blockedBy = "car"
      break
    end
  end
  if not blockedBy then
    for _, tr in ipairs(state.terrains) do
      if math.abs(tr.x - p.x) < 42 and tr.y >= p.y - 82 and tr.y < p.y - 16 then
        blockedBy = "terrain"
        break
      end
    end
  end

  -- Gently slow down and wait when blocked, or smoothly accelerate when clear!
  if blockedBy then
    if not state.blockedBy and Audio then
      Audio.playBoing()
      p.boingTimer = 0.35
    end
    state.currentSpeed = math.max(0, state.currentSpeed - state.roadSpeed * 5.5 * dt)
  else
    state.currentSpeed = math.min(state.roadSpeed, state.currentSpeed + state.roadSpeed * 3.5 * dt)
  end
  state.blockedBy = blockedBy

  local effSpeed = state.currentSpeed
  state.roadDist = state.roadDist + effSpeed * dt

  -- Only advance spawn timers while cruising
  if effSpeed > 25 then
    state.collectSpawnTimer = state.collectSpawnTimer - dt
    if state.collectSpawnTimer <= 0 then
      spawnCollectible(state)
      state.collectSpawnTimer = math.max(0.85, 1.45 - (state.level - 1) * 0.1)
    end

    state.carSpawnTimer = state.carSpawnTimer - dt
    if state.carSpawnTimer <= 0 then
      spawnTraffic(state)
      local baseInterval = math.max(1.5, 2.75 - (state.level - 1) * 0.28)
      state.carSpawnTimer = baseInterval + love.math.random() * 0.55
    end

    state.terrainSpawnTimer = state.terrainSpawnTimer - dt
    if state.terrainSpawnTimer <= 0 then
      spawnTerrain(state)
      local baseTerrain = math.max(2.3, 3.8 - (state.level - 1) * 0.25)
      state.terrainSpawnTimer = baseTerrain + love.math.random() * 0.8
    end
  end

  -- Update collectibles & check pickup
  for i = #state.collectibles, 1, -1 do
    local item = state.collectibles[i]
    item.y = item.y + effSpeed * 0.88 * dt
    item.phase = item.phase + dt * 4.5

    local dx = item.x - p.x
    local dy = item.y - p.y
    if dx * dx + dy * dy < 46 * 46 then
      table.remove(state.collectibles, i)
      state.collected = state.collected + 1
      p.happyTimer = 0.65
      World.spawnBurst(state, item.x, item.y, item.kind == "crown" and 14 or 9, "sparkle")
      if Audio then
        Audio.playCollect(state.collected, item.kind)
      end
      if state.collected >= World.GOAL then
        startWinCelebration(state, Audio)
        return
      end
    elseif item.y > World.HEIGHT + 40 then
      table.remove(state.collectibles, i)
    end
  end

  -- Update road terrain obstacles (never move on horn!)
  for i = #state.terrains, 1, -1 do
    local tr = state.terrains[i]
    tr.y = tr.y + effSpeed * dt
    tr.phase = tr.phase + dt * 3.5
    if tr.y > World.HEIGHT + 60 then
      table.remove(state.terrains, i)
    end
  end

  -- Update fairy-tale traffic cars
  for i = #state.cars, 1, -1 do
    local car = state.cars[i]
    car.y = car.y + effSpeed * car.speedMult * dt
    car.bobPhase = car.bobPhase + dt * 6

    local carTargetX = World.LANE_X[car.lane]
    car.x = car.x + (carTargetX - car.x) * math.min(1, dt * 8.5)

    if car.wiggleTimer > 0 then car.wiggleTimer = math.max(0, car.wiggleTimer - dt) end
    if car.boingTimer > 0 then car.boingTimer = math.max(0, car.boingTimer - dt) end

    if car.y > World.HEIGHT + 90 then
      table.remove(state.cars, i)
    end
  end

  updateParticles(state, dt)
end

return World
