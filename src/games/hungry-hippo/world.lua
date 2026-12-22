-- world.lua: Game state, hippo chomp physics, two-colored balls, and celebrations

local World = {}

World.SCREEN_W = 640
World.SCREEN_H = 480

-- Full-screen playfield (640x480)
World.ARENA = {
  x = 0,
  y = 0,
  w = 640,
  h = 480,
}

World.ROUND_GOAL = 8
local BALL_RADIUS = 19

local CONFETTI_COLORS = {
  { 1.00, 0.45, 0.62 },
  { 0.42, 0.84, 1.00 },
  { 1.00, 0.86, 0.35 },
  { 0.78, 0.55, 1.00 },
  { 0.48, 0.94, 0.72 },
}

local function clamp(v, lo, hi)
  if v < lo then return lo end
  if v > hi then return hi end
  return v
end

local function speedRangeForRound(round)
  -- Very gentle start, slow ramp-up, comfortable cap for a 4-year-old
  local bonus = math.min(round - 1, 6) * 8
  return 58 + bonus, 92 + bonus
end

local function spawnBall(kind, round, spawnAtTop)
  local a = World.ARENA
  local pad = BALL_RADIUS + 18
  local x = love.math.random(a.x + pad, a.x + a.w - pad)
  local y
  if spawnAtTop then
    y = love.math.random(a.y + pad, a.y + 115)
  else
    y = love.math.random(a.y + pad, a.y + a.h - 135)
  end

  local minSpd, maxSpd = speedRangeForRound(round)
  local spd = love.math.random(minSpd, maxSpd)
  local angle = love.math.random() * math.pi * 2
  if spawnAtTop then
    -- Drift gently downward into the arena
    angle = math.pi * 0.25 + love.math.random() * math.pi * 0.5
  end

  return {
    kind = kind, -- "pink" (target) or "blue" (silly bounce-back)
    x = x,
    y = y,
    vx = math.cos(angle) * spd,
    vy = math.sin(angle) * spd,
    r = BALL_RADIUS,
    scale = spawnAtTop and 0.15 or 1.0,
    wobble = love.math.random() * math.pi * 2,
    spitCooldown = 0,
  }
end

local function populateBalls(state)
  state.balls = {}
  local pinkCount = 5
  local blueCount = 4
  for _ = 1, pinkCount do
    table.insert(state.balls, spawnBall("pink", state.round, false))
  end
  for _ = 1, blueCount do
    table.insert(state.balls, spawnBall("blue", state.round, false))
  end
end

local function spawnSparkles(state, x, y, color, count)
  for _ = 1, count do
    local ang = love.math.random() * math.pi * 2
    local spd = love.math.random(45, 165)
    table.insert(state.particles, {
      x = x,
      y = y,
      vx = math.cos(ang) * spd,
      vy = math.sin(ang) * spd - 20,
      size = love.math.random(4, 8),
      color = color,
      life = 0,
      maxLife = 0.45 + love.math.random() * 0.35,
      shape = (love.math.random() < 0.5) and "star" or "circle",
    })
  end
end

local function spawnCelebration(state)
  for _ = 1, 55 do
    local c = CONFETTI_COLORS[love.math.random(#CONFETTI_COLORS)]
    table.insert(state.confetti, {
      x = love.math.random(80, 560),
      y = love.math.random(-140, -10),
      vx = love.math.random(-45, 45),
      vy = love.math.random(80, 175),
      rot = love.math.random() * math.pi * 2,
      vrot = love.math.random(-6, 6),
      w = love.math.random(7, 12),
      h = love.math.random(5, 9),
      color = c,
      life = 0,
      maxLife = 2.4 + love.math.random() * 0.8,
    })
  end

  for i = 1, 7 do
    local c = CONFETTI_COLORS[((i - 1) % #CONFETTI_COLORS) + 1]
    table.insert(state.balloons, {
      x = 95 + (i - 1) * 75 + love.math.random(-15, 15),
      y = 510 + love.math.random(0, 70),
      vy = -love.math.random(95, 145),
      phase = love.math.random() * math.pi * 2,
      color = c,
      r = love.math.random(18, 24),
    })
  end
end

function World.newState()
  local state = {
    mode = "intro",
    introTimer = 0,
    bgTime = 0,
    round = 1,
    roundScore = 0,
    totalEaten = 0,
    celebrateTimer = 0,
    hippo = {
      x = 320,
      baseX = 320,
      baseY = 398,
      tilt = 0,          -- gentle left/right tilt angle in radians
      maxTilt = 0.44,    -- ~25 degrees left or right
      tiltIdleTimer = 0, -- brief pause before slowly returning to center
      reach = 0,
      maxReach = 215,
      state = "idle", -- "idle", "lunging", "holding", "retracting"
      holdTimer = 0,
      chompBuffer = 0,
      biteSoundPlayed = false,
      mouthOpen = 0,
      happyTimer = 0,
      sillyTimer = 0,
      lookX = 320,
      lookY = 200,
    },
    balls = {},
    particles = {},
    confetti = {},
    balloons = {},
  }
  populateBalls(state)
  return state
end

function World.triggerChomp(state)
  if state.celebrateTimer > 0 then
    -- Allow skipping celebration after 0.4s
    if state.celebrateTimer < 2.6 then
      state.celebrateTimer = 0
      state.round = state.round + 1
      state.roundScore = 0
      populateBalls(state)
    end
    return
  end
  state.hippo.chompBuffer = 0.16
end

local function updateBalls(state, dt)
  local a = World.ARENA
  local minSpd, maxSpd = speedRangeForRound(state.round)

  for _, b in ipairs(state.balls) do
    if b.scale < 1 then
      b.scale = math.min(1, b.scale + dt * 4.5)
    end
    if b.spitCooldown > 0 then
      b.spitCooldown = math.max(0, b.spitCooldown - dt)
    end
    b.wobble = b.wobble + dt * 3.2

    -- Gentle assist: nudge pink balls slightly toward hippo's horizontal corridor
    -- so 1-button play always has fun opportunities to chomp!
    if b.kind == "pink" and state.mode == "playing" then
      local dx = state.hippo.x - b.x
      if math.abs(dx) > 45 then
        b.vx = b.vx + (dx > 0 and 1 or -1) * 14 * dt
      end
    end

    -- Keep ball speed in a cozy, predictable range
    local spd = math.sqrt(b.vx * b.vx + b.vy * b.vy)
    if spd < minSpd and spd > 0.01 then
      local k = minSpd / spd
      b.vx, b.vy = b.vx * k, b.vy * k
    elseif spd > maxSpd * 1.25 then
      local k = (maxSpd * 1.25) / spd
      b.vx, b.vy = b.vx * k, b.vy * k
    end

    b.x = b.x + b.vx * dt
    b.y = b.y + b.vy * dt

    -- Bounce off arena walls
    local left = a.x + b.r + 8
    local right = a.x + a.w - b.r - 8
    local top = a.y + b.r + 8
    local bottom = a.y + a.h - b.r - 12

    if b.x < left then
      b.x = left
      b.vx = math.abs(b.vx)
    elseif b.x > right then
      b.x = right
      b.vx = -math.abs(b.vx)
    end

    if b.y < top then
      b.y = top
      b.vy = math.abs(b.vy)
    elseif b.y > bottom then
      b.y = bottom
      b.vy = -math.abs(b.vy)
    end
  end

  -- Soft ball-to-ball elastic collisions
  for i = 1, #state.balls do
    for j = i + 1, #state.balls do
      local b1, b2 = state.balls[i], state.balls[j]
      local dx = b2.x - b1.x
      local dy = b2.y - b1.y
      local distSq = dx * dx + dy * dy
      local minDist = b1.r + b2.r + 2
      if distSq > 0.001 and distSq < minDist * minDist then
        local dist = math.sqrt(distSq)
        local nx, ny = dx / dist, dy / dist
        local overlap = (minDist - dist) * 0.5
        b1.x = b1.x - nx * overlap
        b1.y = b1.y - ny * overlap
        b2.x = b2.x + nx * overlap
        b2.y = b2.y + ny * overlap

        local rvx = b2.vx - b1.vx
        local rvy = b2.vy - b1.vy
        local velAlongNormal = rvx * nx + rvy * ny
        if velAlongNormal < 0 then
          local impulse = -velAlongNormal
          b1.vx = b1.vx - impulse * nx
          b1.vy = b1.vy - impulse * ny
          b2.vx = b2.vx + impulse * nx
          b2.vy = b2.vy + impulse * ny
        end
      end
    end
  end
end

local function getHippoHeadPos(h)
  -- Head tilts slightly left/right and lunges along the tilt angle
  local hx = h.baseX + math.sin(h.tilt) * (26 + h.reach)
  local hy = h.baseY - math.cos(h.tilt) * h.reach
  return hx, hy
end

local function updateHippoEyes(state)
  local h = state.hippo
  local headX, headY = getHippoHeadPos(h)
  local bestDist = math.huge
  local tx, ty = headX, headY - 120
  for _, b in ipairs(state.balls) do
    local dx = b.x - headX
    local dy = b.y - headY
    local d = dx * dx + dy * dy
    -- Prefer looking at nearby pink balls
    if b.kind == "pink" then d = d * 0.55 end
    if d < bestDist then
      bestDist = d
      tx, ty = b.x, b.y
    end
  end
  h.lookX = tx
  h.lookY = ty
end

local function updateParticles(state, dt)
  for i = #state.particles, 1, -1 do
    local p = state.particles[i]
    p.life = p.life + dt
    p.x = p.x + p.vx * dt
    p.y = p.y + p.vy * dt
    p.vy = p.vy + 120 * dt
    if p.life >= p.maxLife then
      table.remove(state.particles, i)
    end
  end

  for i = #state.confetti, 1, -1 do
    local c = state.confetti[i]
    c.life = c.life + dt
    c.x = c.x + c.vx * dt + math.sin(c.life * 5) * 18 * dt
    c.y = c.y + c.vy * dt
    c.rot = c.rot + c.vrot * dt
    if c.life >= c.maxLife or c.y > World.SCREEN_H + 30 then
      table.remove(state.confetti, i)
    end
  end

  for i = #state.balloons, 1, -1 do
    local bl = state.balloons[i]
    bl.y = bl.y + bl.vy * dt
    bl.x = bl.x + math.sin(state.bgTime * 2.5 + bl.phase) * 22 * dt
    if bl.y < -60 then
      table.remove(state.balloons, i)
    end
  end
end

function World.updateIntro(state, dt)
  updateBalls(state, dt)
  -- Playful, instruction-free 3.8s showcase: hippo wiggles & does cute mini-chomps
  local h = state.hippo
  h.tilt = math.sin(state.introTimer * 3.0) * 0.24
  h.reach = math.max(0, math.sin(state.introTimer * 4.6) * 44)
  h.mouthOpen = math.max(0, math.sin(state.introTimer * 4.6))
  h.happyTimer = 0.4
  updateHippoEyes(state)
end

function World.update(state, dt, inputX, Audio)
  local h = state.hippo

  if h.chompBuffer > 0 then
    h.chompBuffer = math.max(0, h.chompBuffer - dt)
  end
  if h.happyTimer > 0 then
    h.happyTimer = math.max(0, h.happyTimer - dt)
  end
  if h.sillyTimer > 0 then
    h.sillyTimer = math.max(0, h.sillyTimer - dt)
  end

  if state.celebrateTimer > 0 then
    state.celebrateTimer = math.max(0, state.celebrateTimer - dt)
    -- Joyful dancing hippo animation!
    local danceT = 3.0 - state.celebrateTimer
    h.tilt = math.sin(danceT * 9.5) * 0.34
    h.reach = 28 + math.abs(math.sin(danceT * 9.5)) * 46
    h.mouthOpen = math.max(0, math.sin(danceT * 9.5)) * 0.65
    h.happyTimer = 0.6
    h.state = "idle"
    if state.celebrateTimer == 0 then
      state.round = state.round + 1
      state.roundScore = 0
      h.tilt = 0
      h.reach = 0
      h.mouthOpen = 0
      populateBalls(state)
    end
    updateBalls(state, dt)
    updateParticles(state, dt)
    return
  end

  -- Gentle left/right head tilt with slow return to center after a pause
  if math.abs(inputX) > 0.05 then
    h.tilt = clamp(h.tilt + inputX * 1.45 * dt, -h.maxTilt, h.maxTilt)
    h.tiltIdleTimer = 1.4
  else
    if h.tiltIdleTimer > 0 then
      h.tiltIdleTimer = math.max(0, h.tiltIdleTimer - dt)
    elseif math.abs(h.tilt) > 0.001 then
      local returnStep = 0.38 * dt
      if h.tilt > 0 then
        h.tilt = math.max(0, h.tilt - returnStep)
      else
        h.tilt = math.min(0, h.tilt + returnStep)
      end
    end
  end
  h.x = h.baseX + math.sin(h.tilt) * (26 + h.reach)

  -- Hippo lunge & chomp state machine
  if h.state == "idle" then
    h.mouthOpen = math.max(0, h.mouthOpen - dt * 6)
    if h.chompBuffer > 0 and state.celebrateTimer == 0 then
      h.chompBuffer = 0
      h.biteSoundPlayed = false
      h.state = "lunging"
      Audio.play(Audio.chomp)
    end
  elseif h.state == "lunging" then
    h.reach = h.reach + 690 * dt
    h.mouthOpen = math.min(1, h.mouthOpen + dt * 9)
    if h.reach >= h.maxReach then
      h.reach = h.maxReach
      h.state = "holding"
      h.holdTimer = 0.09
    end
  elseif h.state == "holding" then
    h.holdTimer = h.holdTimer - dt
    h.mouthOpen = math.max(0.15, h.mouthOpen - dt * 8)
    if h.holdTimer <= 0 then
      h.state = "retracting"
    end
  elseif h.state == "retracting" then
    h.reach = h.reach - 520 * dt
    h.mouthOpen = math.max(0, h.mouthOpen - dt * 7)
    if h.reach <= 0 then
      h.reach = 0
      h.state = "idle"
    end
  end

  updateBalls(state, dt)

  -- Check ball chomping while lunging or holding
  if (h.state == "lunging" or h.state == "holding") and state.celebrateTimer == 0 then
    local headX, headY = getHippoHeadPos(h)
    local snoutX = headX + math.sin(h.tilt) * 38
    local snoutY = headY - math.cos(h.tilt) * 38
    local chompRadius = 60

    for i = #state.balls, 1, -1 do
      local b = state.balls[i]
      local dx = b.x - snoutX
      local dy = b.y - snoutY
      local hitDist = chompRadius + b.r
      if dx * dx + dy * dy <= hitDist * hitDist then
        if b.kind == "pink" then
          -- Yummy matching pink ball!
          spawnSparkles(state, b.x, b.y, { 1.0, 0.52, 0.68 }, 12)
          spawnSparkles(state, b.x, b.y, { 1.0, 0.90, 0.45 }, 6)
          table.remove(state.balls, i)
          table.insert(state.balls, spawnBall("pink", state.round, true))

          state.roundScore = state.roundScore + 1
          state.totalEaten = state.totalEaten + 1
          h.happyTimer = 0.65

          if state.roundScore >= World.ROUND_GOAL then
            state.celebrateTimer = 3.0
            h.biteSoundPlayed = true
            Audio.playWin()
            spawnCelebration(state)
          elseif not h.biteSoundPlayed then
            h.biteSoundPlayed = true
            Audio.playEat(state.roundScore)
          end
        elseif b.spitCooldown <= 0 then
          -- Gentle, silly bounce-back for blue balls (no fail, no penalty!)
          b.spitCooldown = 0.45
          local ang = -math.pi * 0.5 + (love.math.random() - 0.5) * 1.1
          b.vx = math.cos(ang) * 155
          b.vy = math.sin(ang) * 155
          b.y = snoutY - hitDist - 4
          h.sillyTimer = 0.50
          spawnSparkles(state, b.x, b.y, { 0.42, 0.85, 1.0 }, 8)
          Audio.play(Audio.bloop)
        end
      end
    end
  end

  updateHippoEyes(state)
  updateParticles(state, dt)
end

return World
