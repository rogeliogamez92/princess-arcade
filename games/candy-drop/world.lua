-- world.lua: 3-lane Match-3 grid, smart anti-block spawner, drop physics & particles for Candy Drop

local World = {}

World.W = 640
World.H = 480

World.NUM_LANES = 3
World.MAX_ROWS = 5
World.GOAL_POPS = 10
World.WILD = 5

function World.goalForLevel(level)
  if (level or 1) <= 1 then return 5 end
  return World.GOAL_POPS
end

World.LANE_X = { 200, 320, 440 }
World.TUBE_W = 94
World.TUBE_TOP = 192
World.TUBE_BOTTOM = 462
World.ROW_H = 51

World.PRINCESS_Y = 144
World.HELD_CANDY_Y = 106

World.CANDY_COLORS = {
  [1] = { 0.98, 0.48, 0.66 }, -- Pink Heart
  [2] = { 1.00, 0.84, 0.32 }, -- Sunny Star
  [3] = { 0.48, 0.90, 0.74 }, -- Mint Cupcake
  [4] = { 0.76, 0.56, 0.98 }, -- Lavender Gem
  [5] = { 1.00, 0.72, 0.92 }, -- Rainbow Wild
}

function World.rowY(row)
  return World.TUBE_BOTTOM - 28 - (row - 1) * World.ROW_H
end

function World.numColorsForLevel(level)
  if level <= 1 then return 2 end
  if level == 2 then return 3 end
  return 4
end

function World.init(level)
  local w = {
    level = level or 1,
    goalPops = World.goalForLevel(level or 1),
    pops = 0,
    time = 0,
    idleTime = 0,
    lane = 2,
    princessX = World.LANE_X[2],
    princessPose = 1, -- 1=idle, 2=drop, 3=dance1, 4=dance2
    poseTimer = 0,
    boingTimer = 0,
    boingLane = nil,
    grid = { {}, {}, {} }, -- grid[lane][row] = { color, y, squish, scale }
    falling = nil,         -- { lane, targetRow, color, x, y, vy, duration, elapsed }
    cascadeTimer = 0,
    chainCount = 0,
    heldCandy = 1,
    heldScale = 1,
    particles = {},
    confetti = {},
    popFlashes = {},
    levelComplete = false,
  }

  -- Level 1: pre-seed center lane with 2 matching Pink Hearts so her very first drop pops!
  if w.level == 1 then
    w.grid[2][1] = { color = 1, y = World.rowY(1), squish = 0 }
    w.grid[2][2] = { color = 1, y = World.rowY(2), squish = 0 }
    w.heldCandy = 1
    w.lane = 2
    w.princessX = World.LANE_X[2]
  else
    -- Seed 2 gentle starter candies on the bottom for visual warmth
    local nc = World.numColorsForLevel(w.level)
    local c1 = love.math.random(1, nc)
    w.grid[1][1] = { color = c1, y = World.rowY(1), squish = 0 }
    w.grid[3][1] = { color = c1, y = World.rowY(1), squish = 0 }
    w.heldCandy = c1
  end

  return w
end

local function colorsMatch(a, b)
  if not a or not b then return false end
  if a == World.WILD or b == World.WILD then return true end
  return a == b
end

local function tripleMatches(a, b, c)
  if not a or not b or not c then return false end
  local base = nil
  for _, v in ipairs({ a, b, c }) do
    if v ~= World.WILD then
      if not base then
        base = v
      elseif base ~= v then
        return false
      end
    end
  end
  return true
end

function World.findMatchLaneForColor(w, color)
  -- Check vertical 2-on-top first
  for l = 1, World.NUM_LANES do
    local col = w.grid[l]
    local h = #col
    if h >= 2 and h < World.MAX_ROWS then
      if tripleMatches(col[h - 1].color, col[h].color, color) then
        return l
      end
    end
  end
  -- Check horizontal row match
  for l = 1, World.NUM_LANES do
    local r = #w.grid[l] + 1
    if r <= World.MAX_ROWS then
      local vals = {}
      local ok = true
      for ol = 1, World.NUM_LANES do
        if ol == l then
          vals[ol] = color
        elseif w.grid[ol][r] then
          vals[ol] = w.grid[ol][r].color
        else
          ok = false
          break
        end
      end
      if ok and tripleMatches(vals[1], vals[2], vals[3]) then
        return l
      end
    end
  end
  return nil
end

function World.getHintLane(w)
  if w.falling or w.cascadeTimer > 0 or w.levelComplete then return nil end
  if w.level == 1 then
    return World.findMatchLaneForColor(w, w.heldCandy)
  elseif w.level == 2 and w.idleTime >= 3.2 then
    return World.findMatchLaneForColor(w, w.heldCandy)
  end
  return nil
end

function World.pickNextCandy(w)
  local nc = World.numColorsForLevel(w.level)

  -- 1. Rainbow Wild safety net if any lane is at max height (5)
  for l = 1, World.NUM_LANES do
    if #w.grid[l] >= World.MAX_ROWS then
      return World.WILD
    end
  end

  -- 2. Clear tall lanes (height >= 3) by spawning the top color of the tallest lane
  local tallestLane, tallestH = nil, 2
  for l = 1, World.NUM_LANES do
    if #w.grid[l] > tallestH then
      tallestH = #w.grid[l]
      tallestLane = l
    end
  end
  if tallestLane then
    local top = w.grid[tallestLane][tallestH]
    if top and top.color ~= World.WILD then
      return top.color
    end
    return World.WILD
  end

  -- 3. Finish vertical pairs first (2 of same color on top)
  for l = 1, World.NUM_LANES do
    local col = w.grid[l]
    local h = #col
    if h >= 2 and h < World.MAX_ROWS then
      local c1, c2 = col[h - 1].color, col[h].color
      if colorsMatch(c1, c2) then
        local target = (c1 ~= World.WILD) and c1 or c2
        if target ~= World.WILD then
          return target
        end
      end
    end
  end

  -- 4. Finish horizontal pairs where the 3rd lane is reachable
  for r = 1, World.MAX_ROWS do
    local present = {}
    local missingLane = nil
    for l = 1, World.NUM_LANES do
      if w.grid[l][r] then
        table.insert(present, w.grid[l][r].color)
      elseif #w.grid[l] == r - 1 then
        missingLane = l
      end
    end
    if #present == 2 and missingLane and colorsMatch(present[1], present[2]) then
      local target = (present[1] ~= World.WILD) and present[1] or present[2]
      if target ~= World.WILD then
        return target
      end
    end
  end

  -- 5. Otherwise pick a color, gently favoring colors already on the board
  local onBoard = {}
  for l = 1, World.NUM_LANES do
    local col = w.grid[l]
    if #col > 0 and col[#col].color ~= World.WILD then
      table.insert(onBoard, col[#col].color)
    end
  end
  if #onBoard > 0 and love.math.random() < 0.55 then
    return onBoard[love.math.random(1, #onBoard)]
  end

  return love.math.random(1, nc)
end

function World.spawnBurst(w, x, y, colorIdx, count)
  local baseCol = World.CANDY_COLORS[colorIdx] or { 1, 0.85, 0.5 }
  for i = 1, (count or 12) do
    local ang = (i / (count or 12)) * math.pi * 2 + love.math.random() * 0.4
    local spd = love.math.random(60, 170)
    local col = baseCol
    if colorIdx == World.WILD then
      local rc = love.math.random(1, 4)
      col = World.CANDY_COLORS[rc]
    end
    table.insert(w.particles, {
      x = x,
      y = y,
      vx = math.cos(ang) * spd,
      vy = math.sin(ang) * spd - 45,
      size = love.math.random(6, 13),
      life = 0,
      maxLife = 0.55 + love.math.random() * 0.35,
      rot = love.math.random() * math.pi * 2,
      vrot = (love.math.random() - 0.5) * 6,
      color = col,
      kind = (i % 3 == 0) and "heart" or "star",
    })
  end
end

function World.spawnWinConfetti(w)
  w.confetti = {}
  local palette = {
    { 1.00, 0.52, 0.72 },
    { 1.00, 0.86, 0.36 },
    { 0.52, 0.92, 0.78 },
    { 0.78, 0.60, 1.00 },
    { 0.56, 0.84, 1.00 },
  }
  for i = 1, 48 do
    table.insert(w.confetti, {
      x = love.math.random(20, World.W - 20),
      y = love.math.random(-140, World.H * 0.6),
      vx = (love.math.random() - 0.5) * 55,
      vy = love.math.random(45, 110),
      size = love.math.random(7, 13),
      rot = love.math.random() * math.pi * 2,
      vrot = (love.math.random() - 0.5) * 5,
      color = palette[((i - 1) % #palette) + 1],
      kind = (i % 4 == 0) and "star" or "ribbon",
    })
  end
end

function World.moveLane(w, dir, audio)
  local nextLane = math.max(1, math.min(World.NUM_LANES, w.lane + dir))
  if nextLane ~= w.lane then
    w.lane = nextLane
    w.idleTime = 0
    if audio then audio.playLane() end
    return true
  end
  return false
end

-- Returns true if dropping the active candy in `lane` should be gently blocked
-- (prevents spamming mismatched candies into one tube when a matching or empty tube is available).
function World.isLaneBlocked(w, lane)
  if w.levelComplete then return false end
  -- Never show a lid on the tube a candy is currently falling into
  if w.falling and w.falling.lane == lane then return false end

  local activeColor = w.falling and w.falling.color or w.heldCandy
  local col = w.grid[lane]
  if not col or #col == 0 then return false end
  if activeColor == World.WILD then return false end

  -- If this tube is full, it's blocked
  if #col >= World.MAX_ROWS then return true end

  -- If the top candy matches activeColor, never block!
  local topColor = col[#col].color
  if colorsMatch(topColor, activeColor) then return false end

  -- Also never block if dropping here completes a horizontal 3-of-a-kind
  local r = #col + 1
  if r <= World.MAX_ROWS then
    local vals = {}
    local ok = true
    for ol = 1, World.NUM_LANES do
      if ol == lane then
        vals[ol] = activeColor
      elseif w.grid[ol][r] then
        vals[ol] = w.grid[ol][r].color
      else
        ok = false
        break
      end
    end
    if ok and tripleMatches(vals[1], vals[2], vals[3]) then
      return false
    end
  end

  -- Otherwise, block this tube ONLY if another tube is empty or has a matching top candy
  for ol = 1, World.NUM_LANES do
    if ol ~= lane then
      local ocol = w.grid[ol]
      if #ocol == 0 then
        return true
      elseif #ocol < World.MAX_ROWS and colorsMatch(ocol[#ocol].color, activeColor) then
        return true
      end
    end
  end
  return false
end

function World.tryDrop(w, audio)
  if w.falling or w.cascadeTimer > 0 or w.levelComplete then
    return false
  end
  w.idleTime = 0

  local col = w.grid[w.lane]
  -- Gently block mismatched/full tube when another open/matching tube is available
  if World.isLaneBlocked(w, w.lane) then
    w.boingTimer = 0.32
    w.boingLane = w.lane
    if audio then audio.playBoing() end
    return false
  end

  local targetRow = math.min(World.MAX_ROWS, #col + 1)
  w.falling = {
    lane = w.lane,
    targetRow = targetRow,
    color = w.heldCandy,
    x = World.LANE_X[w.lane],
    y = World.HELD_CANDY_Y,
    startY = World.HELD_CANDY_Y,
    targetY = World.rowY(targetRow),
    elapsed = 0,
    duration = 0.34,
    isWildClear = (#col >= World.MAX_ROWS and w.heldCandy == World.WILD),
  }
  w.princessPose = 2
  w.poseTimer = 0.42
  w.chainCount = 0
  if audio then audio.playDrop() end
  return true
end

function World.resolveMatches(w, audio)
  local marked = { {}, {}, {} }
  local anyMatch = false
  local hadWild = false

  -- 1. Vertical 3+ in each lane
  for l = 1, World.NUM_LANES do
    local col = w.grid[l]
    for r = 1, #col - 2 do
      if tripleMatches(col[r].color, col[r + 1].color, col[r + 2].color) then
        marked[l][r] = true
        marked[l][r + 1] = true
        marked[l][r + 2] = true
        anyMatch = true
        if col[r].color == World.WILD or col[r + 1].color == World.WILD or col[r + 2].color == World.WILD then
          hadWild = true
        end
      end
    end
  end

  -- 2. Horizontal 3 across all 3 lanes
  for r = 1, World.MAX_ROWS do
    local c1 = w.grid[1][r]
    local c2 = w.grid[2][r]
    local c3 = w.grid[3][r]
    if c1 and c2 and c3 and tripleMatches(c1.color, c2.color, c3.color) then
      marked[1][r] = true
      marked[2][r] = true
      marked[3][r] = true
      anyMatch = true
      if c1.color == World.WILD or c2.color == World.WILD or c3.color == World.WILD then
        hadWild = true
      end
    end
  end

  -- 3. Rainbow Wild fallback: if a Wild is sitting on the board and didn't match, pop it + neighbors in its lane!
  if not anyMatch then
    for l = 1, World.NUM_LANES do
      local col = w.grid[l]
      for r = 1, #col do
        if col[r].color == World.WILD then
          anyMatch = true
          hadWild = true
          marked[l][r] = true
          if r > 1 then marked[l][r - 1] = true end
          if r > 2 then marked[l][r - 2] = true end
          if r < #col then marked[l][r + 1] = true end
        end
      end
    end
  end

  if not anyMatch then
    return false
  end

  -- Remove marked candies & spawn sparkles
  for l = 1, World.NUM_LANES do
    local col = w.grid[l]
    local newCol = {}
    for r = 1, #col do
      if marked[l][r] then
        local px = World.LANE_X[l]
        local py = col[r].y or World.rowY(r)
        World.spawnBurst(w, px, py, hadWild and World.WILD or col[r].color, 14)
        table.insert(w.popFlashes, { x = px, y = py, life = 0, maxLife = 0.32 })
      else
        table.insert(newCol, col[r])
      end
    end
    w.grid[l] = newCol
  end

  w.pops = math.min(w.goalPops, w.pops + 1)
  w.chainCount = w.chainCount + 1
  w.princessPose = (w.pops % 2 == 0) and 4 or 3
  w.poseTimer = 0.55

  if audio then
    audio.playPop(w.pops, hadWild, w.chainCount > 1)
  end

  if w.pops >= w.goalPops then
    w.levelComplete = true
    World.spawnWinConfetti(w)
    if audio then audio.playWin() end
  else
    w.cascadeTimer = 0.24
  end

  return true
end

function World.update(w, dt, audio)
  w.time = w.time + dt
  w.idleTime = w.idleTime + dt

  -- Smooth princess horizontal glide
  local targetX = World.LANE_X[w.lane]
  w.princessX = w.princessX + (targetX - w.princessX) * math.min(1, dt * 14)

  -- Pose timer back to idle
  if w.poseTimer > 0 then
    w.poseTimer = w.poseTimer - dt
    if w.poseTimer <= 0 then
      w.princessPose = 1
    end
  end

  -- Boing timer
  if w.boingTimer > 0 then
    w.boingTimer = math.max(0, w.boingTimer - dt)
  end

  -- Held candy pop-in scale
  if w.heldScale < 1 then
    w.heldScale = math.min(1, w.heldScale + dt * 5.5)
  end

  -- Animate falling candy
  if w.falling then
    local f = w.falling
    f.elapsed = f.elapsed + dt
    local p = math.min(1, f.elapsed / f.duration)
    -- Smooth ease-in-quad fall
    local ease = p * p
    f.y = f.startY + (f.targetY - f.startY) * ease

    if p >= 1 then
      local col = w.grid[f.lane]
      if f.isWildClear then
        -- Wild dropped onto a full lane: clear the top 3 candies in a rainbow burst!
        local clearStart = math.max(1, #col - 2)
        for r = #col, clearStart, -1 do
          World.spawnBurst(w, World.LANE_X[f.lane], World.rowY(r), World.WILD, 14)
          table.remove(col, r)
        end
        w.pops = math.min(w.goalPops, w.pops + 1)
        w.princessPose = 3
        w.poseTimer = 0.55
        if audio then audio.playPop(w.pops, true, false) end
        if w.pops >= w.goalPops then
          w.levelComplete = true
          World.spawnWinConfetti(w)
          if audio then audio.playWin() end
        end
      else
        table.insert(col, {
          color = f.color,
          y = World.rowY(#col + 1),
          squish = 1.0,
        })
        if audio then audio.playSquish() end
        World.resolveMatches(w, audio)
      end

      w.falling = nil
      w.heldCandy = World.pickNextCandy(w)
      w.heldScale = 0.25
    end
  end

  -- Cascade check after gravity settles
  if w.cascadeTimer > 0 then
    w.cascadeTimer = w.cascadeTimer - dt
    if w.cascadeTimer <= 0 and not w.levelComplete then
      if World.resolveMatches(w, audio) then
        -- Re-pick held candy if board changed
        w.heldCandy = World.pickNextCandy(w)
      end
    end
  end

  -- Smooth gravity & squish decay on grid candies
  for l = 1, World.NUM_LANES do
    local col = w.grid[l]
    for r = 1, #col do
      local c = col[r]
      local ty = World.rowY(r)
      if c.y < ty then
        c.y = math.min(ty, c.y + 420 * dt)
        if c.y == ty then
          c.squish = 0.65
        end
      else
        c.y = ty
      end
      if c.squish and c.squish > 0 then
        c.squish = math.max(0, c.squish - dt * 4.2)
      end
    end
  end

  -- Update particles
  for i = #w.particles, 1, -1 do
    local pt = w.particles[i]
    pt.life = pt.life + dt
    if pt.life >= pt.maxLife then
      table.remove(w.particles, i)
    else
      pt.x = pt.x + pt.vx * dt
      pt.y = pt.y + pt.vy * dt
      pt.vy = pt.vy + 240 * dt
      pt.rot = pt.rot + pt.vrot * dt
    end
  end

  -- Update pop flashes
  for i = #w.popFlashes, 1, -1 do
    local fl = w.popFlashes[i]
    fl.life = fl.life + dt
    if fl.life >= fl.maxLife then
      table.remove(w.popFlashes, i)
    end
  end

  -- Update win confetti
  for _, cf in ipairs(w.confetti) do
    cf.x = cf.x + cf.vx * dt
    cf.y = cf.y + cf.vy * dt
    cf.rot = cf.rot + cf.vrot * dt
    if cf.y > World.H + 20 then
      cf.y = -20
      cf.x = love.math.random(20, World.W - 20)
    end
  end
end

return World
