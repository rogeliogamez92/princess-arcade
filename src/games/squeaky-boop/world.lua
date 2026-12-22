-- Squeaky Boop: World state, 3/4/5-spot layout, critter spawning, boop detection & particles
local World = {}

World.W = 640
World.H = 480
World.GOAL = 10
World.SPOT_Y = 356

local CRITTER_KINDS = {
  "mole", "kitten", "bunny", "unicorn",
  "puppy", "fox", "hedgehog", "bear",
  "chipmunk", "duckling", "owl", "panda",
}

local SPOT_LAYOUTS = {
  [3] = { 160, 320, 480 },
  [4] = { 122, 254, 386, 518 },
  [5] = { 96, 208, 320, 432, 544 },
}

local CONFETTI_COLORS = {
  { 1.00, 0.56, 0.78 },
  { 1.00, 0.84, 0.36 },
  { 0.62, 0.88, 1.00 },
  { 0.78, 0.62, 1.00 },
  { 0.58, 0.94, 0.72 },
  { 1.00, 0.70, 0.54 },
}

local function levelConfig(level)
  if level == 1 then
    return 3, false, 999
  elseif level == 2 then
    return 4, false, 999
  elseif level == 3 then
    return 5, false, 999
  elseif level == 4 then
    return 3, true, 4.5
  elseif level == 5 then
    return 4, true, 3.8
  else
    local linger = math.max(2.4, 3.4 - (level - 6) * 0.22)
    return 5, true, linger
  end
end

local function buildSpots(count)
  local xs = SPOT_LAYOUTS[count] or SPOT_LAYOUTS[3]
  local spots = {}
  for i = 1, count do
    spots[i] = {
      index = i,
      x = xs[i],
      y = World.SPOT_Y,
      state = "empty", -- empty, rising, up, booped, hiding
      kind = CRITTER_KINDS[((i - 1) % #CRITTER_KINDS) + 1],
      pop = 0,         -- 0 = hidden, 1 = fully popped up
      lingerTimer = 0,
      lingerMax = 4.5,
      boopTimer = 0,
      wavePhase = love.math.random() * math.pi * 2,
      squash = 0,
      mushroomHue = i,
    }
  end
  return spots
end

local function buildFireflies()
  local list = {}
  for i = 1, 6 do
    list[i] = {
      x = love.math.random(30, World.W - 30),
      y = love.math.random(50, 290),
      phase = love.math.random() * math.pi * 2,
      speed = 0.6 + love.math.random() * 0.8,
      radius = 2.0 + love.math.random() * 2.2,
      driftX = 12 + love.math.random() * 18,
      driftY = 6 + love.math.random() * 10,
    }
  end
  return list
end

local function buildFlowers()
  local list = {}
  local palette = {
    { 1.00, 0.72, 0.86 },
    { 1.00, 0.90, 0.52 },
    { 0.82, 0.74, 1.00 },
    { 0.74, 0.92, 1.00 },
  }
  for i = 1, 22 do
    list[i] = {
      x = 18 + (i - 1) * 29 + love.math.random(-8, 8),
      y = love.math.random(286, 464),
      color = palette[((i - 1) % #palette) + 1],
      scale = 0.65 + love.math.random() * 0.45,
      phase = love.math.random() * math.pi * 2,
    }
  end
  return list
end

local function spawnBurst(state, x, y, count, includeHearts)
  for _ = 1, count do
    local ang = love.math.random() * math.pi * 2
    local spd = 55 + love.math.random() * 145
    local col = CONFETTI_COLORS[love.math.random(#CONFETTI_COLORS)]
    local ptype = "star"
    if includeHearts and love.math.random() < 0.45 then
      ptype = "heart"
    elseif love.math.random() < 0.28 then
      ptype = "dot"
    end
    state.particles[#state.particles + 1] = {
      x = x + love.math.random(-14, 14),
      y = y + love.math.random(-10, 10),
      vx = math.cos(ang) * spd,
      vy = math.sin(ang) * spd - 65,
      size = 5 + love.math.random() * 6,
      life = 0,
      maxLife = 0.55 + love.math.random() * 0.45,
      color = col,
      kind = ptype,
      rot = love.math.random() * math.pi * 2,
      vrot = (love.math.random() - 0.5) * 7,
    }
  end
end

local function spawnWinConfetti(state, count)
  for _ = 1, count do
    local col = CONFETTI_COLORS[love.math.random(#CONFETTI_COLORS)]
    local kind = (love.math.random() < 0.35) and "heart" or ((love.math.random() < 0.5) and "star" or "confetti")
    state.particles[#state.particles + 1] = {
      x = love.math.random(24, World.W - 24),
      y = love.math.random(-40, 80),
      vx = (love.math.random() - 0.5) * 65,
      vy = 55 + love.math.random() * 85,
      size = 6 + love.math.random() * 6,
      life = 0,
      maxLife = 1.8 + love.math.random() * 1.2,
      color = col,
      kind = kind,
      rot = love.math.random() * math.pi * 2,
      vrot = (love.math.random() - 0.5) * 6,
    }
  end
end

local function pickCritterKind(state)
  local idx = love.math.random(#CRITTER_KINDS)
  local kind = CRITTER_KINDS[idx]
  if kind == state.lastKind then
    idx = (idx % #CRITTER_KINDS) + 1
    kind = CRITTER_KINDS[idx]
  end
  state.lastKind = kind
  return kind
end

local function spawnCritter(state, Audio)
  local candidates = {}
  for i, sp in ipairs(state.spots) do
    if sp.state == "empty" then
      candidates[#candidates + 1] = i
    end
  end
  if #candidates == 0 then return end

  -- Avoid popping in the exact same spot twice in a row when possible
  if #candidates > 1 and state.lastSpot then
    local filtered = {}
    for _, idx in ipairs(candidates) do
      if idx ~= state.lastSpot then
        filtered[#filtered + 1] = idx
      end
    end
    if #filtered > 0 then
      candidates = filtered
    end
  end

  local pick = candidates[love.math.random(#candidates)]
  local sp = state.spots[pick]
  sp.state = "rising"
  sp.pop = 0
  sp.kind = pickCritterKind(state)
  sp.lingerMax = state.lingerTime
  sp.lingerTimer = state.lingerTime
  sp.boopTimer = 0
  sp.squash = 0
  state.lastSpot = pick

  if Audio then
    Audio.play(Audio.popup, 0.96 + love.math.random() * 0.08)
  end
end

local function setupLevel(state, level)
  local count, canHide, linger = levelConfig(level)
  state.level = level
  state.boops = 0
  state.canHide = canHide
  state.lingerTime = linger
  state.spots = buildSpots(count)
  state.selectedSpot = math.ceil(count / 2)
  state.fairyX = state.spots[state.selectedSpot].x
  state.fairyTargetX = state.fairyX
  state.hammerTimer = 0
  state.fairyHop = 0
  state.spawnTimer = 0.25
  state.lastSpot = nil
  state.winTimer = 0
  state.confettiTimer = 0
end

function World.newState()
  local state = {
    mode = "intro", -- intro, playing, win
    time = 0,
    introTimer = 0,
    winTimer = 0,
    confettiTimer = 0,
    level = 1,
    boops = 0,
    canHide = false,
    lingerTime = 999,
    spots = {},
    selectedSpot = 2,
    fairyX = 320,
    fairyTargetX = 320,
    hammerTimer = 0,
    fairyHop = 0,
    spawnTimer = 0.25,
    lastSpot = nil,
    lastKind = nil,
    particles = {},
    fireflies = buildFireflies(),
    flowers = buildFlowers(),
  }
  setupLevel(state, 1)
  return state
end

function World.startNextLevel(state)
  state.mode = "playing"
  setupLevel(state, state.level + 1)
end

function World.moveSpot(state, delta, Audio)
  if state.mode ~= "playing" then return end
  local nextIdx = math.max(1, math.min(#state.spots, state.selectedSpot + delta))
  if nextIdx ~= state.selectedSpot then
    state.selectedSpot = nextIdx
    state.fairyTargetX = state.spots[nextIdx].x
    if Audio then
      Audio.play(Audio.step, 0.95 + nextIdx * 0.04)
    end
  end
end

function World.triggerBoop(state, Audio)
  if state.mode ~= "playing" then return end
  -- Start bouncy hammer swing
  state.hammerTimer = 0.30
  state.fairyHop = 1.0

  local sp = state.spots[state.selectedSpot]
  if sp and (sp.state == "up" or (sp.state == "rising" and sp.pop >= 0.35)) then
    sp.state = "booped"
    sp.boopTimer = 0.44
    sp.squash = 1.0
    state.boops = state.boops + 1

    spawnBurst(state, sp.x, sp.y - 42, 18, true)

    if Audio then
      Audio.play(Audio.squeak, 0.96 + love.math.random() * 0.10)
      Audio.playChime(state.boops)
    end

    if state.boops >= World.GOAL then
      state.mode = "win"
      state.winTimer = 0
      state.confettiTimer = 0
      -- Pop all critters up to cheer together!
      for i, spot in ipairs(state.spots) do
        spot.state = "up"
        spot.pop = 1.0
        spot.kind = CRITTER_KINDS[((i - 1) % #CRITTER_KINDS) + 1]
        spot.squash = 0.4
      end
      spawnWinConfetti(state, 36)
      if Audio then
        Audio.play(Audio.win)
        Audio.playWinVoice()
      end
    else
      if Audio then
        Audio.playBoopVoice(sp.kind)
      end
    end
  else
    -- Playful soft squeak & tiny sparkles even on an empty spot (zero penalty!)
    spawnBurst(state, sp.x, sp.y - 16, 6, false)
    if Audio then
      Audio.play(Audio.whiff, 0.96 + love.math.random() * 0.08)
    end
  end
end

function World.update(state, dt, Audio)
  dt = math.min(dt, 0.05)
  state.time = state.time + dt

  -- Update particles
  for i = #state.particles, 1, -1 do
    local p = state.particles[i]
    p.life = p.life + dt
    if p.life >= p.maxLife then
      table.remove(state.particles, i)
    else
      p.x = p.x + p.vx * dt
      p.y = p.y + p.vy * dt
      p.vy = p.vy + (p.kind == "confetti" and 45 or 190) * dt
      p.rot = p.rot + p.vrot * dt
    end
  end

  if state.mode == "intro" then
    state.introTimer = state.introTimer + dt
    if state.introTimer >= 3.8 then
      state.mode = "playing"
    end
    return
  end

  if state.mode == "win" then
    state.winTimer = state.winTimer + dt
    state.confettiTimer = state.confettiTimer + dt
    if state.confettiTimer >= 0.28 then
      state.confettiTimer = 0
      spawnWinConfetti(state, 10)
    end
    -- Ease fairy toward center for victory dance
    state.fairyX = state.fairyX + (World.W * 0.5 - state.fairyX) * math.min(1, dt * 6)
    for _, sp in ipairs(state.spots) do
      sp.wavePhase = sp.wavePhase + dt * 7.5
      sp.squash = math.max(0, sp.squash - dt * 2.5)
    end
    if state.winTimer >= 3.1 then
      World.startNextLevel(state)
    end
    return
  end

  -- Playing mode
  state.fairyX = state.fairyX + (state.fairyTargetX - state.fairyX) * math.min(1, dt * 15)
  if state.hammerTimer > 0 then
    state.hammerTimer = math.max(0, state.hammerTimer - dt)
  end
  if state.fairyHop > 0 then
    state.fairyHop = math.max(0, state.fairyHop - dt * 3.8)
  end

  local activeCount = 0
  for _, sp in ipairs(state.spots) do
    sp.wavePhase = sp.wavePhase + dt * 4.5
    if sp.squash > 0 then
      sp.squash = math.max(0, sp.squash - dt * 3.2)
    end

    if sp.state == "rising" then
      activeCount = activeCount + 1
      sp.pop = math.min(1, sp.pop + dt * 4.2)
      if sp.pop >= 1 then
        sp.state = "up"
      end
    elseif sp.state == "up" then
      activeCount = activeCount + 1
      if state.canHide then
        sp.lingerTimer = sp.lingerTimer - dt
        if sp.lingerTimer <= 0 then
          sp.state = "hiding"
          if Audio then
            Audio.play(Audio.hide, 0.96 + love.math.random() * 0.08)
          end
        end
      end
    elseif sp.state == "booped" then
      sp.boopTimer = sp.boopTimer - dt
      if sp.boopTimer <= 0 then
        sp.state = "hiding"
      end
    elseif sp.state == "hiding" then
      sp.pop = math.max(0, sp.pop - dt * 4.8)
      if sp.pop <= 0 then
        sp.state = "empty"
      end
    end
  end

  if activeCount == 0 then
    state.spawnTimer = state.spawnTimer - dt
    if state.spawnTimer <= 0 then
      spawnCritter(state, Audio)
      state.spawnTimer = state.canHide and 0.30 or 0.36
    end
  end
end

return World
