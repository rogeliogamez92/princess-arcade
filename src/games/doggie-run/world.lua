-- world.lua: Maze layouts, smart diagonal-assist puppy movement, kibble & running treats AI

local World = {}

World.TILE = 68
World.COLS = 9
World.ROWS = 6
World.OFFSET_X = 14
World.OFFSET_Y = 58

-- Squared, wide, full-screen garden hedge mazes (no wasted outer wall ring!)
local MAZES = {
  -- Level 1: Simple, huge single-loop garden (19 kibble, 1 stationary chicken leg)
  {
    "P.......S",
    ".#######.",
    ".#######.",
    ".#######.",
    ".#######.",
    ".........",
  },
  -- Level 2: Wide 2-loop figure-8 garden (2 slow-waddling treats)
  {
    "P.......S",
    ".###.###.",
    ".###.###.",
    ".###.###.",
    ".###.###.",
    "S........",
  },
  -- Level 3: Wide 3-loop courtyard garden (3 treats)
  {
    "P...#...S",
    ".##.#.##.",
    ".........",
    ".##.#.##.",
    ".##.#.##.",
    "S...#...S",
  },
  -- Level 4+: Open 4-pillar garden (4 treats)
  {
    "P.......S",
    ".##.#.##.",
    "....S....",
    ".##.#.##.",
    ".##.#.##.",
    "S.......S",
  },
}

local function tileCenter(col, row)
  return World.OFFSET_X + (col - 0.5) * World.TILE,
         World.OFFSET_Y + (row - 0.5) * World.TILE
end

local function worldToTile(x, y)
  local col = math.floor((x - World.OFFSET_X) / World.TILE) + 1
  local row = math.floor((y - World.OFFSET_Y) / World.TILE) + 1
  return col, row
end

function World.tileCenter(col, row)
  return tileCenter(col, row)
end

function World.isWall(state, col, row)
  if col < 1 or col > World.COLS or row < 1 or row > World.ROWS then
    return true
  end
  return state.grid[row][col] == "#"
end

local function spawnParticles(state, x, y, count, colors, speedMin, speedMax, sizeMin, sizeMax, kind)
  for _ = 1, count do
    local angle = love.math.random() * math.pi * 2
    local spd = speedMin + love.math.random() * (speedMax - speedMin)
    local col = colors[love.math.random(1, #colors)]
    state.particles[#state.particles + 1] = {
      x = x,
      y = y,
      vx = math.cos(angle) * spd,
      vy = math.sin(angle) * spd - 20,
      life = 0,
      maxLife = 0.45 + love.math.random() * 0.45,
      size = sizeMin + love.math.random() * (sizeMax - sizeMin),
      color = col,
      kind = kind or "sparkle",
      rot = love.math.random() * math.pi * 2,
      vrot = (love.math.random() - 0.5) * 6,
    }
  end
end

local function loadLevel(state, level)
  state.level = level
  local layoutIdx
  if level <= #MAZES then
    layoutIdx = level
  else
    layoutIdx = ((level - 2) % (#MAZES - 1)) + 2
  end
  local layout = MAZES[layoutIdx]

  state.grid = {}
  state.kibble = {}
  state.kibbleTotal = 0
  state.kibbleEaten = 0
  state.runners = {}
  state.particles = {}
  state.flowers = {}
  state.comboCount = 0

  local spawnPoints = {}
  local puppyCol, puppyRow = 2, 2

  for r = 1, World.ROWS do
    state.grid[r] = {}
    local line = layout[r]
    for c = 1, World.COLS do
      local ch = line:sub(c, c)
      if ch == "#" then
        state.grid[r][c] = "#"
        -- Decorative deterministic-ish pastel flowers on hedges
        if (r + c) % 2 == 0 or (r * 3 + c) % 5 == 0 then
          state.flowers[#state.flowers + 1] = {
            col = c,
            row = r,
            ox = ((r * 17 + c * 31) % 24) - 12,
            oy = ((r * 23 + c * 13) % 20) - 10,
            colorIdx = ((r + c * 2) % 4) + 1,
            phase = (r * 0.7 + c * 1.1),
          }
        end
      else
        state.grid[r][c] = "."
        if ch == "P" then
          puppyCol, puppyRow = c, r
        else
          local cx, cy = tileCenter(c, r)
          state.kibble[#state.kibble + 1] = {
            x = cx,
            y = cy,
            col = c,
            row = r,
            eaten = false,
            isBiscuit = ((c + r) % 5 == 0),
            bobPhase = c * 0.6 + r * 0.9,
          }
          state.kibbleTotal = state.kibbleTotal + 1
          if ch == "S" then
            spawnPoints[#spawnPoints + 1] = { col = c, row = r }
          end
        end
      end
    end
  end

  local px, py = tileCenter(puppyCol, puppyRow)
  state.puppy = {
    x = px,
    y = py,
    dirX = 1,
    dirY = 0,
    facing = 1, -- 1 = right, -1 = left
    moving = false,
    walkPhase = 0,
    chompTimer = 0,
    hopTimer = 0,
    zoomiesTimer = 0,
    tailPhase = 0,
  }

  -- Determine number of running steaks & chicken legs (gentle ramp)
  local runnerCount = math.min(#spawnPoints, math.min(4, level))
  if runnerCount < 1 then runnerCount = 1 end

  -- Level 1: food stays still (gentle wiggle); Level 2+: slowly starts scurrying
  local runnerSpeed = 0
  if level == 2 then
    runnerSpeed = 36
  elseif level >= 3 then
    runnerSpeed = math.min(76, 48 + (level - 3) * 10)
  end

  local treatKinds = { "drumstick", "steak", "salmon", "carrot", "apple" }
  for i = 1, runnerCount do
    local sp = spawnPoints[((i - 1) % #spawnPoints) + 1]
    local rx, ry = tileCenter(sp.col, sp.row)
    local kindIdx = ((level + i - 2) % #treatKinds) + 1
    local kind = treatKinds[kindIdx]
    state.runners[#state.runners + 1] = {
      x = rx,
      y = ry,
      col = sp.col,
      row = sp.row,
      targetCol = sp.col,
      targetRow = sp.row,
      dirX = 0,
      dirY = 0,
      facing = -1,
      speed = runnerSpeed,
      kind = kind,
      legPhase = i * 1.4,
      respawnTimer = 0,
      active = true,
    }
  end
end

function World.newState()
  local state = {
    mode = "intro",
    time = 0,
    introTimer = 0,
    winTimer = 0,
    level = 1,
    treatsCaught = 0,
    confetti = {},
  }
  loadLevel(state, 1)
  return state
end

function World.startNextLevel(state)
  state.mode = "playing"
  state.winTimer = 0
  state.confetti = {}
  loadLevel(state, state.level + 1)
end

function World.triggerBark(state, Audio)
  if state.mode ~= "playing" then return end
  local p = state.puppy
  if p.hopTimer <= 0.05 then
    p.hopTimer = 0.36
    p.chompTimer = 0.25
    Audio.playYip()
    spawnParticles(state, p.x, p.y - 16, 6, {
      { 1.0, 0.88, 0.45 },
      { 1.0, 0.65, 0.80 },
      { 0.72, 0.92, 1.0 },
    }, 35, 85, 4, 7, "heart")
  end
end

local function canMoveInDir(state, x, y, dx, dy)
  local col, row = worldToTile(x, y)
  local cx, cy = tileCenter(col, row)
  local nextCol, nextRow = col + dx, row + dy

  if not World.isWall(state, nextCol, nextRow) then
    return true
  end

  -- Even if next tile is a wall, allow moving up to the current tile's center
  if dx > 0 and x < cx - 1 then return true end
  if dx < 0 and x > cx + 1 then return true end
  if dy > 0 and y < cy - 1 then return true end
  if dy < 0 and y > cy + 1 then return true end

  return false
end

local function updatePuppyMovement(state, dt, ix, iy)
  local p = state.puppy
  local baseSpeed = 136
  if p.zoomiesTimer > 0 then
    baseSpeed = 172
  end

  local mag = math.sqrt(ix * ix + iy * iy)
  if mag < 0.15 then
    p.moving = false
    return
  end

  -- Smart Diagonal-Assist:
  -- Pick primary axis (stronger input) and secondary axis (if diagonal).
  -- If primary is blocked by a hedge, automatically glide along secondary!
  local primX, primY = 0, 0
  local secX, secY = 0, 0

  if math.abs(ix) >= math.abs(iy) then
    primX = (ix > 0) and 1 or -1
    if math.abs(iy) > 0.20 then
      secY = (iy > 0) and 1 or -1
    end
  else
    primY = (iy > 0) and 1 or -1
    if math.abs(ix) > 0.20 then
      secX = (ix > 0) and 1 or -1
    end
  end

  local moveX, moveY = 0, 0
  if canMoveInDir(state, p.x, p.y, primX, primY) then
    moveX, moveY = primX, primY
  elseif (secX ~= 0 or secY ~= 0) and canMoveInDir(state, p.x, p.y, secX, secY) then
    moveX, moveY = secX, secY
  end

  if moveX == 0 and moveY == 0 then
    p.moving = false
    return
  end

  p.moving = true
  p.dirX = moveX
  p.dirY = moveY
  if moveX ~= 0 then
    p.facing = moveX
  end

  local step = baseSpeed * dt
  local col, row = worldToTile(p.x, p.y)
  local cx, cy = tileCenter(col, row)

  if moveX ~= 0 then
    -- Gently center Y into the lane (corner sliding)
    local dy = cy - p.y
    local align = math.min(math.abs(dy), step * 0.95)
    if dy > 0 then p.y = p.y + align elseif dy < 0 then p.y = p.y - align end

    local newX = p.x + moveX * step
    if World.isWall(state, col + moveX, row) then
      if moveX > 0 and newX > cx then newX = cx end
      if moveX < 0 and newX < cx then newX = cx end
    end
    p.x = newX
  else
    -- Gently center X into the lane (corner sliding)
    local dx = cx - p.x
    local align = math.min(math.abs(dx), step * 0.95)
    if dx > 0 then p.x = p.x + align elseif dx < 0 then p.x = p.x - align end

    local newY = p.y + moveY * step
    if World.isWall(state, col, row + moveY) then
      if moveY > 0 and newY > cy then newY = cy end
      if moveY < 0 and newY < cy then newY = cy end
    end
    p.y = newY
  end

  p.walkPhase = p.walkPhase + dt * (p.zoomiesTimer > 0 and 15 or 11)
end

local function pickNextRunnerTile(state, r)
  local dirs = {
    { dx = 1, dy = 0 },
    { dx = -1, dy = 0 },
    { dx = 0, dy = 1 },
    { dx = 0, dy = -1 },
  }
  local valid = {}
  local nonReverse = {}
  for _, d in ipairs(dirs) do
    local nc, nr = r.col + d.dx, r.row + d.dy
    if not World.isWall(state, nc, nr) then
      valid[#valid + 1] = d
      if not (d.dx == -r.dirX and d.dy == -r.dirY) then
        nonReverse[#nonReverse + 1] = d
      end
    end
  end

  local pool = (#nonReverse > 0) and nonReverse or valid
  if #pool == 0 then
    r.dirX, r.dirY = 0, 0
    return
  end

  -- Slightly prefer running away from puppy if more than 1 option, but stay playful & random
  local chosen = pool[love.math.random(1, #pool)]
  if #pool > 1 and love.math.random() < 0.55 then
    local bestDist = -1
    for _, d in ipairs(pool) do
      local tx, ty = tileCenter(r.col + d.dx, r.row + d.dy)
      local dist = (tx - state.puppy.x)^2 + (ty - state.puppy.y)^2
      if dist > bestDist then
        bestDist = dist
        chosen = d
      end
    end
  end

  r.dirX = chosen.dx
  r.dirY = chosen.dy
  r.targetCol = r.col + chosen.dx
  r.targetRow = r.row + chosen.dy
  if chosen.dx ~= 0 then
    r.facing = chosen.dx
  end
end

local function respawnRunner(state, r)
  -- Find an open tile far from the puppy
  local bestCol, bestRow = 2, 2
  local bestDist = -1
  for row = 1, World.ROWS do
    for col = 1, World.COLS do
      if not World.isWall(state, col, row) then
        local cx, cy = tileCenter(col, row)
        local d = (cx - state.puppy.x)^2 + (cy - state.puppy.y)^2
        if d > bestDist then
          bestDist = d
          bestCol, bestRow = col, row
        end
      end
    end
  end
  r.col = bestCol
  r.row = bestRow
  r.targetCol = bestCol
  r.targetRow = bestRow
  r.x, r.y = tileCenter(bestCol, bestRow)
  r.dirX, r.dirY = 0, 0
  r.active = true
  spawnParticles(state, r.x, r.y, 8, {
    { 1.0, 0.92, 0.65 },
    { 1.0, 0.72, 0.85 },
  }, 25, 65, 3, 6, "sparkle")
end

local function triggerWin(state, Audio)
  state.mode = "win"
  state.winTimer = 0
  Audio.play(Audio.win)
  Audio.playDoubleYip()
  Audio.playWinVoice()

  -- Spawn cheerful confetti & hearts
  state.confetti = {}
  local palette = {
    { 1.0, 0.68, 0.82 },
    { 1.0, 0.88, 0.45 },
    { 0.72, 0.90, 1.0 },
    { 0.78, 0.95, 0.72 },
    { 0.86, 0.74, 1.0 },
  }
  for _ = 1, 55 do
    state.confetti[#state.confetti + 1] = {
      x = love.math.random(20, 620),
      y = love.math.random(-140, -10),
      vx = (love.math.random() - 0.5) * 60,
      vy = 65 + love.math.random() * 85,
      size = 5 + love.math.random() * 5,
      rot = love.math.random() * math.pi * 2,
      vrot = (love.math.random() - 0.5) * 6,
      color = palette[love.math.random(1, #palette)],
      shape = love.math.random(1, 3), -- 1=rect, 2=heart, 3=bone/star
    }
  end
end

function World.update(state, dt, Audio, ix, iy)
  state.time = state.time + dt

  if state.mode == "intro" then
    state.introTimer = state.introTimer + dt
    if state.introTimer >= 3.8 then
      state.mode = "playing"
    end
    return
  end

  if state.mode == "win" then
    state.winTimer = state.winTimer + dt
    for _, c in ipairs(state.confetti) do
      c.x = c.x + c.vx * dt + math.sin(state.time * 3 + c.rot) * 18 * dt
      c.y = c.y + c.vy * dt
      c.rot = c.rot + c.vrot * dt
      if c.y > 500 then
        c.y = -20
        c.x = love.math.random(20, 620)
      end
    end
    if state.winTimer >= 3.2 then
      World.startNextLevel(state)
    end
    return
  end

  -- Playing mode
  local p = state.puppy
  p.tailPhase = p.tailPhase + dt * (p.moving and 14 or 8)
  if p.chompTimer > 0 then p.chompTimer = math.max(0, p.chompTimer - dt) end
  if p.hopTimer > 0 then p.hopTimer = math.max(0, p.hopTimer - dt) end
  if p.zoomiesTimer > 0 then
    p.zoomiesTimer = math.max(0, p.zoomiesTimer - dt)
    if p.moving and love.math.random() < dt * 16 then
      spawnParticles(state, p.x, p.y + 6, 1, {
        { 1.0, 0.88, 0.45 },
        { 1.0, 0.68, 0.84 },
        { 0.72, 0.92, 1.0 },
      }, 10, 30, 3, 5, "sparkle")
    end
  end

  updatePuppyMovement(state, dt, ix or 0, iy or 0)

  -- Collect kibble
  for _, k in ipairs(state.kibble) do
    if not k.eaten then
      local dx = p.x - k.x
      local dy = p.y - k.y
      if dx * dx + dy * dy <= 30 * 30 then
        k.eaten = true
        state.kibbleEaten = state.kibbleEaten + 1
        state.comboCount = state.comboCount + 1
        p.chompTimer = 0.22
        Audio.playCrunch(state.comboCount)
        spawnParticles(state, k.x, k.y, 6, {
          { 0.96, 0.78, 0.48 },
          { 1.0, 0.92, 0.62 },
          { 1.0, 0.76, 0.86 },
        }, 30, 80, 3, 6, "sparkle")

        if state.kibbleEaten >= state.kibbleTotal then
          triggerWin(state, Audio)
          return
        end
      end
    end
  end

  -- Update running steaks & chicken legs (no respawn once caught!)
  for _, r in ipairs(state.runners) do
    if r.active then
      if r.speed > 0 then
        r.legPhase = r.legPhase + dt * 11
        if r.col == r.targetCol and r.row == r.targetRow then
          pickNextRunnerTile(state, r)
        end
        local tx, ty = tileCenter(r.targetCol, r.targetRow)
        local dx = tx - r.x
        local dy = ty - r.y
        local dist = math.sqrt(dx * dx + dy * dy)
        local step = r.speed * dt
        if dist <= step then
          r.x, r.y = tx, ty
          r.col, r.row = r.targetCol, r.targetRow
        else
          r.x = r.x + (dx / dist) * step
          r.y = r.y + (dy / dist) * step
        end
      else
        -- Stationary on Level 1: gentle happy bounce in place
        r.legPhase = r.legPhase + dt * 5
      end

      -- Check if puppy caught the steak / chicken leg!
      local pdx = p.x - r.x
      local pdy = p.y - r.y
      if pdx * pdx + pdy * pdy <= 36 * 36 then
        r.active = false
        state.treatsCaught = state.treatsCaught + 1
        p.chompTimer = 0.35
        p.hopTimer = 0.30
        p.zoomiesTimer = 2.4
        Audio.play(Audio.bigChomp)
        Audio.playFoodVoice()
        spawnParticles(state, r.x, r.y, 14, {
          { 1.0, 0.62, 0.76 },
          { 1.0, 0.88, 0.45 },
          { 1.0, 0.76, 0.56 },
          { 0.74, 0.94, 1.0 },
        }, 45, 135, 5, 9, "heart")
      end
    end
  end

  -- Update particles
  for i = #state.particles, 1, -1 do
    local pt = state.particles[i]
    pt.life = pt.life + dt
    if pt.life >= pt.maxLife then
      table.remove(state.particles, i)
    else
      pt.x = pt.x + pt.vx * dt
      pt.y = pt.y + pt.vy * dt
      pt.vy = pt.vy + 90 * dt
      pt.rot = pt.rot + pt.vrot * dt
    end
  end
end

return World
