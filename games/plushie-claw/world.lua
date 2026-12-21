-- world.lua: Claw state machine, guided/free-aim levels, plushies, filler trinkets & particles

local World = {}

World.W = 640
World.H = 480

-- Cabinet layout coordinates (full-screen real estate)
World.CAB_LEFT = 14
World.CAB_RIGHT = 626
World.CAB_TOP = 42
World.CAB_BOTTOM = 468

World.RAIL_Y = 82
World.CLAW_MIN_X = 140
World.CLAW_MAX_X = 576
World.CHUTE_X = 64
World.CHUTE_TOP_Y = 324
World.FLOOR_Y = 442

World.PLUSHIE_TYPES = {
  "unicorn", "bunny", "kitten", "bear", "doll",
  "puppy", "butterfly", "mermaid", "cupcake", "panda",
}
World.FILLER_TYPES = { "ball", "star", "bow", "candy" }

local CONFETTI_COLORS = {
  { 1.00, 0.52, 0.76 },
  { 1.00, 0.86, 0.36 },
  { 0.62, 0.88, 1.00 },
  { 0.78, 0.62, 1.00 },
  { 0.58, 0.96, 0.74 },
  { 1.00, 0.72, 0.44 },
}

local function spawnBurst(state, x, y, count, kind)
  for _ = 1, count do
    local a = love.math.random() * math.pi * 2
    local spd = 45 + love.math.random() * 115
    local col = CONFETTI_COLORS[love.math.random(1, #CONFETTI_COLORS)]
    table.insert(state.particles, {
      x = x,
      y = y,
      vx = math.cos(a) * spd,
      vy = math.sin(a) * spd - 45,
      size = 4 + love.math.random() * 5,
      life = 0,
      maxLife = 0.55 + love.math.random() * 0.45,
      rot = love.math.random() * math.pi * 2,
      vrot = (love.math.random() - 0.5) * 8,
      color = col,
      kind = kind or (love.math.random() < 0.5 and "star" or "heart"),
    })
  end
end

local function spawnWinConfetti(state)
  state.confetti = {}
  for _ = 1, 56 do
    local col = CONFETTI_COLORS[love.math.random(1, #CONFETTI_COLORS)]
    table.insert(state.confetti, {
      x = love.math.random(40, World.W - 40),
      y = love.math.random(-260, -10),
      vx = (love.math.random() - 0.5) * 60,
      vy = 65 + love.math.random() * 95,
      size = 5 + love.math.random() * 6,
      rot = love.math.random() * math.pi * 2,
      vrot = (love.math.random() - 0.5) * 7,
      color = col,
      shape = love.math.random() < 0.45 and "star" or "petal",
    })
  end
end

local function pickShuffledTypes(pool, count)
  local copy = {}
  for i, v in ipairs(pool) do copy[i] = v end
  for i = #copy, 2, -1 do
    local j = love.math.random(1, i)
    copy[i], copy[j] = copy[j], copy[i]
  end
  local out = {}
  for i = 1, count do
    out[i] = copy[((i - 1) % #copy) + 1]
  end
  return out
end

local function setupLevel(state, level)
  state.level = level
  state.assistEnabled = (level <= 2)
  state.items = {}
  state.collectedPlushies = {}
  state.collectedCount = 0
  state.particles = {}
  state.confetti = {}
  state.princessHappyTimer = 0

  -- Determine plushie & filler counts per level:
  -- Level 1: 1 plushie (auto-stop assist ON)
  -- Level 2: 2 plushies (auto-stop assist ON)
  -- Level 3: 1 plushie (auto-stop assist OFF — free aim!)
  -- Level 4: 2 plushies (free aim)
  -- Level 5+: gradual ramp-up with cute filler trinkets
  local plushieCount, fillerCount
  if level == 1 then
    plushieCount, fillerCount = 1, 0
  elseif level == 2 then
    plushieCount, fillerCount = 2, 0
  elseif level == 3 then
    plushieCount, fillerCount = 1, 0
  elseif level == 4 then
    plushieCount, fillerCount = 2, 0
  elseif level == 5 then
    plushieCount, fillerCount = 3, 2
  elseif level == 6 then
    plushieCount, fillerCount = 4, 3
  else
    plushieCount, fillerCount = 5, 4
  end

  state.targetCount = plushieCount

  -- Place plushies cleanly across the prize floor (away from the left chute)
  local plushTypes = pickShuffledTypes(World.PLUSHIE_TYPES, plushieCount)
  local minX = 196
  local maxX = 556
  for i = 1, plushieCount do
    local px
    if plushieCount == 1 then
      px = love.math.random(300, 490)
    else
      local frac = (i - 1) / (plushieCount - 1)
      px = minX + frac * (maxX - minX) + love.math.random(-14, 14)
      px = math.max(minX, math.min(maxX, px))
    end
    table.insert(state.items, {
      id = i,
      isPlushie = true,
      kind = plushTypes[i],
      x = px,
      y = World.FLOOR_Y - 36,
      baseY = World.FLOOR_Y - 36,
      radius = 36,
      bobPhase = love.math.random() * math.pi * 2,
      state = "floor", -- floor | grabbed | falling | won
      vy = 0,
      rot = 0,
    })
  end

  -- Place small filler trinkets in gaps (Level 5+)
  local fillerTypes = pickShuffledTypes(World.FILLER_TYPES, fillerCount)
  for i = 1, fillerCount do
    local fx = 175 + ((i - 0.5) / math.max(1, fillerCount)) * 395 + love.math.random(-16, 16)
    fx = math.max(166, math.min(572, fx))
    table.insert(state.items, {
      id = 100 + i,
      isPlushie = false,
      kind = fillerTypes[i],
      x = fx,
      y = World.FLOOR_Y - 16,
      baseY = World.FLOOR_Y - 16,
      radius = 18,
      bobPhase = love.math.random() * math.pi * 2,
      state = "floor",
      vy = 0,
      rot = (love.math.random() - 0.5) * 0.4,
    })
  end

  -- Reset claw on the left side of the rail so the player moves right to aim
  state.claw = {
    x = 160,
    y = World.RAIL_Y + 34,
    phase = "aim", -- aim | dropping | closing | lifting | carrying | releasing | returning
    openAmount = 1.0, -- 1 = wide open, 0 = closed
    timer = 0,
    targetDropY = World.FLOOR_Y - 32,
    grabbed = nil,
    lockedTarget = nil,
    lockDir = 0,
    lockReleased = false,
    lastReleasedTarget = nil,
    speed = level <= 2 and 165 or 180,
  }
end

function World.newState()
  local state = {
    mode = "intro", -- intro | playing | win
    time = 0,
    introTimer = 0,
    winTimer = 0,
    level = 1,
    assistEnabled = true,
    items = {},
    collectedPlushies = {},
    collectedCount = 0,
    targetCount = 1,
    particles = {},
    confetti = {},
    princessHappyTimer = 0,
    claw = nil,
  }
  setupLevel(state, 1)
  return state
end

function World.startNextLevel(state)
  state.mode = "playing"
  state.winTimer = 0
  setupLevel(state, state.level + 1)
end

local function findItemUnderClaw(state, cx, grabRadiusPlushie, grabRadiusFiller)
  local bestPlushie, bestPlushDist = nil, grabRadiusPlushie
  local bestFiller, bestFillerDist = nil, grabRadiusFiller

  for _, item in ipairs(state.items) do
    if item.state == "floor" then
      local dx = math.abs(item.x - cx)
      if item.isPlushie then
        if dx <= bestPlushDist then
          bestPlushDist = dx
          bestPlushie = item
        end
      else
        if dx <= bestFillerDist then
          bestFillerDist = dx
          bestFiller = item
        end
      end
    end
  end

  return bestPlushie or bestFiller
end

function World.triggerDrop(state, Audio)
  if state.mode ~= "playing" then return end
  local claw = state.claw
  if claw.phase ~= "aim" then return end

  claw.phase = "dropping"
  claw.timer = 0
  claw.openAmount = 1.0

  -- Determine how far down the claw should go
  local hitItem = claw.lockedTarget
  if not hitItem or hitItem.state ~= "floor" then
    hitItem = findItemUnderClaw(state, claw.x, 28, 22)
  end

  if hitItem then
    claw.targetDropY = hitItem.y - (hitItem.isPlushie and 28 or 20)
  else
    claw.targetDropY = World.FLOOR_Y - 34
  end

  claw.lockedTarget = nil
  claw.lastReleasedTarget = nil
  Audio.play(Audio.dropStart)
end

local function updateParticles(state, dt)
  for i = #state.particles, 1, -1 do
    local p = state.particles[i]
    p.life = p.life + dt
    p.x = p.x + p.vx * dt
    p.y = p.y + p.vy * dt
    p.vy = p.vy + 160 * dt
    p.rot = p.rot + p.vrot * dt
    if p.life >= p.maxLife then
      table.remove(state.particles, i)
    end
  end
end

local function updateConfetti(state, dt)
  for _, c in ipairs(state.confetti) do
    c.x = c.x + c.vx * dt + math.sin(state.time * 3 + c.rot) * 18 * dt
    c.y = c.y + c.vy * dt
    c.rot = c.rot + c.vrot * dt
    if c.y > World.H + 20 then
      c.y = -18
      c.x = love.math.random(40, World.W - 40)
    end
  end
end

function World.update(state, dt, moveDir, Audio)
  state.time = state.time + dt
  if state.princessHappyTimer > 0 then
    state.princessHappyTimer = math.max(0, state.princessHappyTimer - dt)
  end

  updateParticles(state, dt)

  if state.mode == "intro" then
    Audio.setWhirr(false)
    state.introTimer = state.introTimer + dt
    if state.introTimer >= 3.8 then
      state.mode = "playing"
    end
    return
  end

  if state.mode == "win" then
    Audio.setWhirr(false)
    state.winTimer = state.winTimer + dt
    updateConfetti(state, dt)
    if state.winTimer >= 3.2 then
      World.startNextLevel(state)
    end
    return
  end

  -- Update falling items (into the prize chute)
  for _, item in ipairs(state.items) do
    if item.state == "falling" then
      item.vy = item.vy + 620 * dt
      item.y = item.y + item.vy * dt
      item.rot = item.rot + 2.0 * dt
      if item.y >= World.CHUTE_TOP_Y + 72 then
        item.state = "won"
        if item.isPlushie then
          spawnBurst(state, World.CHUTE_X, World.CHUTE_TOP_Y + 18, 18, "heart")
          if state.collectedCount >= state.targetCount then
            state.mode = "win"
            state.winTimer = 0
            spawnWinConfetti(state)
            Audio.playWin()
            return
          end
        end
      end
    end
  end

  local claw = state.claw
  local whirrOn = false

  if claw.phase == "aim" then
    -- Validate locked target still exists on the floor
    if claw.lockedTarget and claw.lockedTarget.state ~= "floor" then
      claw.lockedTarget = nil
    end

    if state.assistEnabled and claw.lockedTarget then
      -- On Level 1 (only 1 target), stay parked on the sweet spot until player presses A.
      -- On Level 2 (2 targets), stay parked while holding the same direction;
      -- if the player releases and presses again, let them glide to the other plushie!
      if state.targetCount > 1 then
        if moveDir == 0 then
          claw.lockReleased = true
        elseif claw.lockReleased or moveDir ~= claw.lockDir then
          claw.lastReleasedTarget = claw.lockedTarget
          claw.lockedTarget = nil
          claw.lockReleased = false
        end
      end
    end

    if not claw.lockedTarget and moveDir ~= 0 then
      whirrOn = true
      local prevX = claw.x
      local nextX = math.max(World.CLAW_MIN_X, math.min(World.CLAW_MAX_X, claw.x + moveDir * claw.speed * dt))

      -- Clear lastReleasedTarget once we've moved comfortably away from it
      if claw.lastReleasedTarget and math.abs(nextX - claw.lastReleasedTarget.x) > 26 then
        claw.lastReleasedTarget = nil
      end

      -- Guided auto-stop on Levels 1 & 2 when reaching a plushie's sweet spot
      local snapped = nil
      if state.assistEnabled then
        for _, item in ipairs(state.items) do
          if item.isPlushie and item.state == "floor" and item ~= claw.lastReleasedTarget then
            local crossed = (prevX <= item.x and nextX >= item.x) or (prevX >= item.x and nextX <= item.x)
            local near = math.abs(nextX - item.x) <= 9
            if crossed or near then
              snapped = item
              break
            end
          end
        end
      end

      if snapped then
        claw.x = snapped.x
        claw.lockedTarget = snapped
        claw.lockDir = moveDir
        claw.lockReleased = false
        whirrOn = false
        Audio.play(Audio.lockChime)
        spawnBurst(state, claw.x, claw.y + 18, 8, "star")
      else
        claw.x = nextX
      end
    end

  elseif claw.phase == "dropping" then
    whirrOn = true
    claw.y = claw.y + 210 * dt
    if claw.y >= claw.targetDropY then
      claw.y = claw.targetDropY
      claw.phase = "closing"
      claw.timer = 0
      Audio.play(Audio.click)
    end

  elseif claw.phase == "closing" then
    claw.timer = claw.timer + dt
    claw.openAmount = math.max(0, 1.0 - claw.timer / 0.22)
    if claw.timer >= 0.22 then
      claw.openAmount = 0
      -- Check if we caught a plushie or filler trinket!
      local caught = findItemUnderClaw(state, claw.x, 36, 26)
      if caught then
        caught.state = "grabbed"
        caught.x = claw.x
        caught.y = claw.y + (caught.isPlushie and 34 or 24)
        claw.grabbed = caught
        spawnBurst(state, caught.x, caught.y, caught.isPlushie and 12 or 6, "star")
      end
      claw.phase = "lifting"
      claw.timer = 0
    end

  elseif claw.phase == "lifting" then
    whirrOn = true
    local liftSpeed = claw.grabbed and 195 or 250
    claw.y = claw.y - liftSpeed * dt
    if claw.grabbed then
      claw.grabbed.x = claw.x
      claw.grabbed.y = claw.y + (claw.grabbed.isPlushie and 34 or 24)
    end
    if claw.y <= World.RAIL_Y + 34 then
      claw.y = World.RAIL_Y + 34
      if claw.grabbed then
        claw.phase = "carrying"
      else
        claw.openAmount = 1.0
        claw.phase = "aim"
      end
      claw.timer = 0
    end

  elseif claw.phase == "carrying" then
    whirrOn = true
    local dx = World.CHUTE_X - claw.x
    local step = 225 * dt
    if math.abs(dx) <= step then
      claw.x = World.CHUTE_X
      claw.phase = "releasing"
      claw.timer = 0
      Audio.play(Audio.click)
    else
      claw.x = claw.x + (dx > 0 and step or -step)
    end
    if claw.grabbed then
      claw.grabbed.x = claw.x
      claw.grabbed.y = claw.y + (claw.grabbed.isPlushie and 34 or 24)
    end

  elseif claw.phase == "releasing" then
    claw.timer = claw.timer + dt
    claw.openAmount = math.min(1.0, claw.timer / 0.16)
    if claw.timer >= 0.16 then
      claw.openAmount = 1.0
      local item = claw.grabbed
      claw.grabbed = nil
      if item then
        item.state = "falling"
        item.vy = 20
        if item.isPlushie then
          state.collectedCount = state.collectedCount + 1
          table.insert(state.collectedPlushies, item.kind)
          state.princessHappyTimer = 1.35
          spawnBurst(state, World.CHUTE_X, World.CHUTE_TOP_Y - 12, 18, "heart")
          Audio.playCatch(state.collectedCount)
        else
          spawnBurst(state, World.CHUTE_X, World.CHUTE_TOP_Y - 12, 8, "star")
          Audio.play(Audio.bloop)
        end
      end

      -- Wait for the final plushie to actually fall into the chute before winning!
      if state.collectedCount >= state.targetCount then
        claw.phase = "waiting_win"
        claw.timer = 0
      else
        claw.phase = "returning"
        claw.timer = 0
      end
    end

  elseif claw.phase == "waiting_win" then
    -- Claw waits peacefully above the chute while the last plushie falls in
    claw.timer = claw.timer + dt

  elseif claw.phase == "returning" then
    whirrOn = true
    local targetX = 160
    local dx = targetX - claw.x
    local step = 240 * dt
    if math.abs(dx) <= step then
      claw.x = targetX
      claw.phase = "aim"
    else
      claw.x = claw.x + (dx > 0 and step or -step)
    end
  end

  Audio.setWhirr(whirrOn)
end

return World
