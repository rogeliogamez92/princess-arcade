-- draw.lua: Lush storybook enchanted boulevard, recognizable princess convertible, fairy-tale cars & HUD

local World = require("world")

local Draw = {}

local PLUM = { 0.24, 0.14, 0.28 }

local function drawHeart(x, y, size, r, g, b, a)
  love.graphics.push()
  love.graphics.translate(x, y)
  love.graphics.setColor(r, g, b, a or 1)
  love.graphics.circle("fill", -size * 0.34, -size * 0.18, size * 0.42)
  love.graphics.circle("fill",  size * 0.34, -size * 0.18, size * 0.42)
  love.graphics.polygon("fill",
    -size * 0.72, -size * 0.04,
     size * 0.72, -size * 0.04,
     0, size * 0.84
  )
  love.graphics.pop()
end

local function drawStar(x, y, outerR, innerR, rot, r, g, b, a)
  love.graphics.setColor(r, g, b, a or 1)
  local baseRot = (rot or 0) - math.pi * 0.5
  local step = math.pi / 5
  for i = 0, 9 do
    local a1 = baseRot + i * step
    local a2 = baseRot + (i + 1) * step
    local r1 = (i % 2 == 0) and outerR or innerR
    local r2 = ((i + 1) % 2 == 0) and outerR or innerR
    love.graphics.polygon("fill",
      x, y,
      x + math.cos(a1) * r1, y + math.sin(a1) * r1,
      x + math.cos(a2) * r2, y + math.sin(a2) * r2
    )
  end
end

local function drawCrown(x, y, s, a)
  love.graphics.push()
  love.graphics.translate(x, y)
  love.graphics.scale(s, s)
  -- Dark plum outline
  love.graphics.setColor(PLUM[1], PLUM[2], PLUM[3], a or 1)
  love.graphics.polygon("fill",
    -13, 8, -16, -7, -6, -1, 0, -12, 6, -1, 16, -7, 13, 8
  )
  -- Golden crown body
  love.graphics.setColor(1.00, 0.84, 0.28, a or 1)
  love.graphics.polygon("fill",
    -11, 6, -13, -5, -5, 1, 0, -9, 5, 1, 13, -5, 11, 6
  )
  -- Highlight band
  love.graphics.setColor(1.00, 0.95, 0.65, a or 1)
  love.graphics.rectangle("fill", -10, 2.5, 20, 2.5, 1, 1)
  -- Little crown pearls at tips
  love.graphics.circle("fill", -13, -6, 2.0)
  love.graphics.circle("fill",   0, -10, 2.3)
  love.graphics.circle("fill",  13, -6, 2.0)
  -- Pink center gem
  love.graphics.setColor(1.00, 0.45, 0.72, a or 1)
  love.graphics.circle("fill", 0, 2, 2.7)
  love.graphics.pop()
end

local function drawMusicNote(x, y, s, col, a)
  love.graphics.push()
  love.graphics.translate(x, y)
  love.graphics.setColor(col[1], col[2], col[3], a or 1)
  love.graphics.ellipse("fill", -s * 0.2, s * 0.35, s * 0.42, s * 0.30)
  love.graphics.setLineWidth(2.6)
  love.graphics.line(s * 0.15, s * 0.32, s * 0.15, -s * 0.65)
  love.graphics.line(s * 0.15, -s * 0.65, s * 0.65, -s * 0.42)
  love.graphics.setLineWidth(1)
  love.graphics.pop()
end

local function drawRose(x, y, col)
  love.graphics.setColor(PLUM[1], PLUM[2], PLUM[3], 0.45)
  love.graphics.circle("fill", x, y, 7.2)
  love.graphics.setColor(col[1], col[2], col[3])
  love.graphics.circle("fill", x - 2.5, y - 1.5, 4.2)
  love.graphics.circle("fill", x + 2.5, y - 1.5, 4.2)
  love.graphics.circle("fill", x, y + 2.2, 4.2)
  love.graphics.setColor(1.00, 0.94, 0.72)
  love.graphics.circle("fill", x, y, 2.2)
end

local function drawBoulevard(state)
  local W, H = World.WIDTH, World.HEIGHT
  local rl, rr = World.ROAD_LEFT, World.ROAD_RIGHT
  local dist = state.roadDist

  -- Lush cozy meadow borders
  love.graphics.setColor(0.27, 0.44, 0.36)
  love.graphics.rectangle("fill", 0, 0, rl, H)
  love.graphics.rectangle("fill", rr, 0, W - rr, H)

  -- Soft inner garden terrace strip
  love.graphics.setColor(0.33, 0.51, 0.41)
  love.graphics.rectangle("fill", rl - 28, 0, 28, H)
  love.graphics.rectangle("fill", rr, 0, 28, H)

  -- Beveled pastel stone curbs
  love.graphics.setColor(0.56, 0.45, 0.58)
  love.graphics.rectangle("fill", rl - 12, 0, 12, H)
  love.graphics.rectangle("fill", rr, 0, 12, H)
  love.graphics.setColor(0.70, 0.58, 0.72)
  love.graphics.rectangle("fill", rl - 10, 0, 4, H)
  love.graphics.rectangle("fill", rr + 2, 0, 4, H)

  -- Muted slate-plum cobblestone boulevard
  love.graphics.setColor(0.28, 0.23, 0.35)
  love.graphics.rectangle("fill", rl, 0, rr - rl, H)

  -- Subtle edge shading along road borders
  love.graphics.setColor(0.22, 0.17, 0.28, 0.6)
  love.graphics.rectangle("fill", rl, 0, 8, H)
  love.graphics.rectangle("fill", rr - 8, 0, 8, H)

  -- World-anchored cobblestones (zero flicker, strictly inside road bounds!)
  local cobbleStep = 36
  local firstCobbleTile = math.floor((-40 - dist) / cobbleStep)
  local lastCobbleTile = math.ceil((H + 40 - dist) / cobbleStep)
  for tile = firstCobbleTile, lastCobbleTile do
    local y = tile * cobbleStep + dist
    local rowOffset = (tile % 2 == 0) and 0 or 26
    love.graphics.setColor(0.33, 0.27, 0.41, 0.55)
    for col = 0, 4 do
      local x = rl + 16 + col * 58 + rowOffset
      if x + 28 < rr - 8 then
        love.graphics.rectangle("fill", x, y, 28, 12, 5, 5)
      end
    end
  end

  -- World-anchored golden dashed lane dividers
  local dashStep = 64
  local firstDash = math.floor((-64 - dist) / dashStep)
  local lastDash = math.ceil((H + 64 - dist) / dashStep)
  local div1 = rl + (rr - rl) / 3
  local div2 = rl + 2 * (rr - rl) / 3
  love.graphics.setColor(0.98, 0.87, 0.52, 0.74)
  for tile = firstDash, lastDash do
    local y = tile * dashStep + dist
    love.graphics.rectangle("fill", div1 - 3, y, 6, 30, 3, 3)
    love.graphics.rectangle("fill", div2 - 3, y, 6, 30, 3, 3)
  end

  -- World-anchored rose hedges, glowing fairy lanterns & castle flags (zero flicker!)
  local propStep = 76
  local firstProp = math.floor((-80 - dist) / propStep)
  local lastProp = math.ceil((H + 80 - dist) / propStep)
  for tile = firstProp, lastProp do
    local y = tile * propStep + dist
    local isEven = (tile % 2 == 0)

    for _, side in ipairs({ -1, 1 }) do
      local bx = (side == -1) and (rl - 64) or (rr + 64)
      local lx = (side == -1) and (rl - 24) or (rr + 24)

      -- Lush scalloped rose hedge (shadow + base + highlight puffs)
      love.graphics.setColor(0.18, 0.32, 0.25, 0.65)
      love.graphics.circle("fill", bx + 3, y + 5, 28)
      love.graphics.setColor(0.21, 0.37, 0.29)
      love.graphics.circle("fill", bx - 12, y - 8, 18)
      love.graphics.circle("fill", bx + 12, y - 6, 17)
      love.graphics.circle("fill", bx - 10, y + 10, 17)
      love.graphics.circle("fill", bx + 11, y + 10, 16)
      love.graphics.setColor(0.28, 0.46, 0.36)
      love.graphics.circle("fill", bx - 4, y - 4, 21)

      -- Detailed pastel roses
      local roseCol = ((tile + (side == 1 and 1 or 0)) % 2 == 0)
        and { 1.00, 0.58, 0.78 } or { 0.85, 0.70, 0.98 }
      drawRose(bx - 11, y - 7, roseCol)
      drawRose(bx + 10, y + 3, roseCol)
      drawRose(bx - 2, y + 12, { 1.00, 0.88, 0.62 })

      if isEven then
        -- Ornate glowing fairy streetlamp
        local glow = 0.22 + 0.08 * math.sin(state.time * 3 + tile)
        love.graphics.setColor(1.00, 0.90, 0.55, glow)
        love.graphics.circle("fill", lx, y, 24)
        love.graphics.setColor(1.00, 0.92, 0.62, glow * 1.4)
        love.graphics.circle("fill", lx, y, 14)
        love.graphics.setColor(PLUM)
        love.graphics.circle("fill", lx, y, 8.5)
        love.graphics.setColor(1.00, 0.93, 0.64)
        love.graphics.circle("fill", lx, y, 6)
        love.graphics.setColor(1, 1, 0.92)
        love.graphics.circle("fill", lx - 1.5, y - 1.5, 2.2)
      else
        -- Waving royal castle pennant flag
        local fx = (side == -1) and (rl - 126) or (rr + 126)
        local wave = math.sin(state.time * 4.5 + tile) * 3
        love.graphics.setColor(PLUM)
        love.graphics.rectangle("fill", fx - 3, y - 18, 6, 34, 2, 2)
        love.graphics.setColor(0.92, 0.84, 0.68)
        love.graphics.rectangle("fill", fx - 1.5, y - 16, 3, 30, 1, 1)
        -- Golden finial ball
        love.graphics.setColor(1.00, 0.86, 0.36)
        love.graphics.circle("fill", fx, y - 18, 4)
        -- Fluttering pastel pennant
        local flagDir = (side == -1) and 1 or -1
        love.graphics.setColor(PLUM)
        love.graphics.polygon("fill",
          fx + flagDir * 2, y - 16,
          fx + flagDir * 28, y - 8 + wave,
          fx + flagDir * 2, y + 1
        )
        love.graphics.setColor(1.00, 0.64, 0.82)
        love.graphics.polygon("fill",
          fx + flagDir * 3, y - 14,
          fx + flagDir * 24, y - 8 + wave,
          fx + flagDir * 3, y - 1
        )
      end
    end
  end
end

local function drawCollectible(item, time)
  local bob = math.sin(item.phase) * 4
  local x, y = item.x, item.y + bob

  local pulse = 1 + 0.12 * math.sin(time * 5 + item.phase)
  love.graphics.setColor(1.00, 0.90, 0.65, 0.24)
  love.graphics.circle("fill", x, y, 23 * pulse)

  if item.kind == "star" then
    local rot = math.sin(item.phase * 0.6) * 0.22
    drawStar(x, y, 17, 8, rot, PLUM[1], PLUM[2], PLUM[3], 0.92)
    drawStar(x, y, 14.5, 6.8, rot, 1.00, 0.86, 0.32, 1)
    drawStar(x, y, 8.5, 4.0, rot, 1.00, 0.96, 0.72, 0.92)
  elseif item.kind == "butterfly" then
    local flap = 0.72 + 0.28 * math.abs(math.sin(time * 9 + item.phase))
    love.graphics.push()
    love.graphics.translate(x, y)
    -- Upper wings
    love.graphics.setColor(PLUM)
    love.graphics.ellipse("fill", -9 * flap, -4, 9 * flap, 8)
    love.graphics.ellipse("fill",  9 * flap, -4, 9 * flap, 8)
    love.graphics.setColor(0.84, 0.64, 1.00)
    love.graphics.ellipse("fill", -9 * flap, -4, 7.2 * flap, 6.2)
    love.graphics.ellipse("fill",  9 * flap, -4, 7.2 * flap, 6.2)
    -- Lower wings
    love.graphics.setColor(PLUM)
    love.graphics.ellipse("fill", -7 * flap, 5, 6.5 * flap, 6)
    love.graphics.ellipse("fill",  7 * flap, 5, 6.5 * flap, 6)
    love.graphics.setColor(1.00, 0.66, 0.86)
    love.graphics.ellipse("fill", -7 * flap, 5, 5.0 * flap, 4.5)
    love.graphics.ellipse("fill",  7 * flap, 5, 5.0 * flap, 4.5)
    -- Wing sparkles
    love.graphics.setColor(1.00, 0.94, 0.65)
    love.graphics.circle("fill", -9 * flap, -4, 2.2)
    love.graphics.circle("fill",  9 * flap, -4, 2.2)
    -- Cute body
    love.graphics.setColor(PLUM)
    love.graphics.ellipse("fill", 0, 1, 2.6, 9)
    love.graphics.pop()
  elseif item.kind == "cupcake" then
    -- Cupcake wrapper
    love.graphics.setColor(PLUM)
    love.graphics.polygon("fill", x - 12, y + 1, x + 12, y + 1, x + 9, y + 15, x - 9, y + 15)
    love.graphics.setColor(1.00, 0.80, 0.50)
    love.graphics.polygon("fill", x - 10, y + 2, x + 10, y + 2, x + 7.5, y + 13, x - 7.5, y + 13)
    -- Swirled pink frosting
    love.graphics.setColor(PLUM)
    love.graphics.circle("fill", x - 6, y - 1, 7.5)
    love.graphics.circle("fill", x + 6, y - 1, 7.5)
    love.graphics.circle("fill", x, y - 6, 8.5)
    love.graphics.setColor(1.00, 0.60, 0.82)
    love.graphics.circle("fill", x - 5.5, y - 1, 6)
    love.graphics.circle("fill", x + 5.5, y - 1, 6)
    love.graphics.circle("fill", x, y - 6, 7)
    -- Sprinkles & cherry
    love.graphics.setColor(1.00, 0.92, 0.45)
    love.graphics.circle("fill", x - 4, y - 3, 1.5)
    love.graphics.setColor(0.62, 0.94, 0.86)
    love.graphics.circle("fill", x + 4, y - 2, 1.5)
    love.graphics.setColor(1.00, 0.30, 0.46)
    love.graphics.circle("fill", x, y - 13, 3.8)
    love.graphics.setColor(1, 0.82, 0.88)
    love.graphics.circle("fill", x - 1, y - 14, 1.2)
  elseif item.kind == "icecream" then
    -- Waffle cone
    love.graphics.setColor(PLUM)
    love.graphics.polygon("fill", x - 10, y - 1, x + 10, y - 1, x, y + 17)
    love.graphics.setColor(0.95, 0.76, 0.46)
    love.graphics.polygon("fill", x - 8, y, x + 8, y, x, y + 14.5)
    -- Pastel mint & pink double scoop
    love.graphics.setColor(PLUM)
    love.graphics.circle("fill", x, y - 5, 11)
    love.graphics.setColor(0.60, 0.94, 0.84)
    love.graphics.circle("fill", x, y - 5, 9)
    love.graphics.setColor(1.00, 0.74, 0.88)
    love.graphics.circle("fill", x, y - 10, 6.5)
    love.graphics.setColor(1.00, 0.32, 0.48)
    love.graphics.circle("fill", x, y - 16, 3.2)
  elseif item.kind == "rose" then
    -- Green leaves
    love.graphics.setColor(0.32, 0.76, 0.46)
    love.graphics.ellipse("fill", x - 11, y + 6, 7, 4)
    love.graphics.ellipse("fill", x + 11, y + 6, 7, 4)
    -- Blooming layered pink rose
    love.graphics.setColor(PLUM)
    love.graphics.circle("fill", x, y, 13.5)
    love.graphics.setColor(1.00, 0.46, 0.70)
    love.graphics.circle("fill", x - 4, y - 3, 7.5)
    love.graphics.circle("fill", x + 4, y - 3, 7.5)
    love.graphics.circle("fill", x, y + 4, 7.5)
    love.graphics.setColor(1.00, 0.72, 0.86)
    love.graphics.circle("fill", x, y - 1, 6)
    love.graphics.setColor(1.00, 0.92, 0.56)
    love.graphics.circle("fill", x, y - 1, 2.5)
  elseif item.kind == "tulip" then
    -- Green stem & leaves
    love.graphics.setColor(0.32, 0.76, 0.46)
    love.graphics.rectangle("fill", x - 2, y + 2, 4, 13, 2, 2)
    love.graphics.ellipse("fill", x - 8, y + 10, 6, 3)
    love.graphics.ellipse("fill", x + 8, y + 10, 6, 3)
    -- Lavender tulip petals
    love.graphics.setColor(PLUM)
    love.graphics.circle("fill", x, y - 2, 12)
    love.graphics.setColor(0.80, 0.62, 1.00)
    love.graphics.circle("fill", x - 5, y - 3, 6.5)
    love.graphics.circle("fill", x + 5, y - 3, 6.5)
    love.graphics.circle("fill", x, y - 5, 7)
    love.graphics.setColor(0.94, 0.86, 1.00)
    love.graphics.ellipse("fill", x, y - 6, 3.5, 5)
  else
    drawCrown(x, y, 1.25, 1)
  end
end

local function drawTerrain(tr, time)
  local x, y = tr.x, tr.y
  if tr.kind == "puddle" then
    -- Shimmering pastel rainbow puddle with little bubbles
    love.graphics.setColor(PLUM[1], PLUM[2], PLUM[3], 0.55)
    love.graphics.ellipse("fill", x, y + 2, 37, 22)
    love.graphics.setColor(0.42, 0.78, 0.96, 0.92)
    love.graphics.ellipse("fill", x, y, 34, 19)
    love.graphics.setColor(0.68, 0.92, 1.00, 0.85)
    love.graphics.ellipse("fill", x - 6, y - 4, 22, 10)
    -- Little floating shimmer highlights
    local shimmer = math.sin(time * 4 + tr.phase) * 3
    love.graphics.setColor(1, 1, 1, 0.8)
    love.graphics.ellipse("fill", x - 10 + shimmer, y - 5, 8, 3)
    love.graphics.circle("fill", x + 14, y + 4, 3)
    love.graphics.circle("fill", x + 19, y - 2, 2)
  else
    -- Cute pink-and-gold royal road cones with flower garland
    for _, ox in ipairs({ -20, 0, 20 }) do
      local cx = x + ox
      love.graphics.setColor(PLUM)
      love.graphics.ellipse("fill", cx, y + 10, 11, 5.5)
      love.graphics.polygon("fill", cx - 9, y + 10, cx + 9, y + 10, cx, y - 14)
      love.graphics.setColor(1.00, 0.54, 0.76)
      love.graphics.polygon("fill", cx - 7, y + 9, cx + 7, y + 9, cx, y - 11)
      -- Golden stripe
      love.graphics.setColor(1.00, 0.88, 0.42)
      love.graphics.polygon("fill", cx - 4.5, y + 1, cx + 4.5, y + 1, cx + 3, y - 4, cx - 3, y - 4)
    end
  end
end

local function drawFairyCar(car, time)
  local x, y = car.x, car.y
  local wiggle = 0
  if car.wiggleTimer > 0 then
    wiggle = math.sin(car.wiggleTimer * 32) * 0.16
  end
  local scaleX, scaleY = 1, 1
  if car.boingTimer > 0 then
    local b = math.sin(car.boingTimer * 26) * 0.16
    scaleX = 1 + b
    scaleY = 1 - b
  end

  love.graphics.push()
  love.graphics.translate(x, y)
  love.graphics.rotate(wiggle)
  love.graphics.scale(scaleX, scaleY)

  -- Ground shadow
  love.graphics.setColor(0.12, 0.08, 0.18, 0.42)
  love.graphics.ellipse("fill", 0, 7, 29, 39)

  -- Cute rounded wheels with hubcaps
  love.graphics.setColor(PLUM)
  love.graphics.rectangle("fill", -29, -24, 8, 16, 4, 4)
  love.graphics.rectangle("fill",  21, -24, 8, 16, 4, 4)
  love.graphics.rectangle("fill", -29,  10, 8, 16, 4, 4)
  love.graphics.rectangle("fill",  21,  10, 8, 16, 4, 4)

  -- Body & roof colors by fairy-tale car type
  local bodyCol = { 0.80, 0.68, 0.98 }
  local roofCol = { 0.93, 0.87, 1.00 }
  local trimCol = { 1.00, 0.88, 0.46 }
  if car.kind == "icecream" then
    bodyCol = { 0.56, 0.90, 0.82 }
    roofCol = { 1.00, 0.88, 0.94 }
    trimCol = { 1.00, 0.64, 0.82 }
  elseif car.kind == "ducky" then
    bodyCol = { 1.00, 0.87, 0.38 }
    roofCol = { 1.00, 0.94, 0.68 }
    trimCol = { 1.00, 0.62, 0.25 }
  elseif car.kind == "cupcake" then
    bodyCol = { 1.00, 0.72, 0.64 }
    roofCol = { 1.00, 0.90, 0.95 }
    trimCol = { 1.00, 0.56, 0.78 }
  end

  -- Sculpted outline + main body
  love.graphics.setColor(PLUM)
  love.graphics.rectangle("fill", -26, -36, 52, 72, 18, 18)
  love.graphics.setColor(bodyCol)
  love.graphics.rectangle("fill", -23, -33, 46, 66, 16, 16)

  -- Glossy side highlight
  love.graphics.setColor(1, 1, 1, 0.28)
  love.graphics.rectangle("fill", -19, -26, 6, 48, 3, 3)

  -- Front & rear pastel bumpers
  love.graphics.setColor(trimCol)
  love.graphics.rectangle("fill", -16, -35, 32, 5, 3, 3)
  love.graphics.rectangle("fill", -16,  30, 32, 5, 3, 3)

  -- Windshield & rear window
  love.graphics.setColor(0.76, 0.93, 1.00, 0.9)
  love.graphics.rectangle("fill", -16, -21, 32, 11, 5, 5)
  love.graphics.rectangle("fill", -14,  15, 28,  8, 4, 4)

  -- Roof cabin
  love.graphics.setColor(PLUM)
  love.graphics.rectangle("fill", -17, -12, 34, 28, 11, 11)
  love.graphics.setColor(roofCol)
  love.graphics.rectangle("fill", -15, -10, 30, 24, 9, 9)

  -- Theme-specific storybook details
  if car.kind == "unicorn" then
    -- Cute unicorn ears
    love.graphics.setColor(PLUM)
    love.graphics.polygon("fill", -15, -24, -9, -32, -5, -22)
    love.graphics.polygon("fill",  15, -24,  9, -32,  5, -22)
    love.graphics.setColor(1.00, 0.78, 0.90)
    love.graphics.polygon("fill", -13, -24, -9, -29, -7, -23)
    love.graphics.polygon("fill",  13, -24,  9, -29,  7, -23)
    -- Golden spiraled horn
    love.graphics.setColor(PLUM)
    love.graphics.polygon("fill", -5, -23, 5, -23, 0, -40)
    love.graphics.setColor(1.00, 0.88, 0.36)
    love.graphics.polygon("fill", -3.5, -24, 3.5, -24, 0, -37)
    -- Rainbow roof stripe
    love.graphics.setColor(1.00, 0.58, 0.80)
    love.graphics.rectangle("fill", -6, -8, 4, 20, 2, 2)
    love.graphics.setColor(1.00, 0.88, 0.42)
    love.graphics.rectangle("fill", -2, -8, 4, 20, 2, 2)
    love.graphics.setColor(0.60, 0.92, 0.98)
    love.graphics.rectangle("fill",  2, -8, 4, 20, 2, 2)
  elseif car.kind == "icecream" then
    -- Waffle cone + pastel scoop + cherry on roof
    love.graphics.setColor(0.92, 0.74, 0.48)
    love.graphics.polygon("fill", -7, 2, 7, 2, 0, 14)
    love.graphics.setColor(PLUM)
    love.graphics.circle("fill", 0, -1, 10)
    love.graphics.setColor(1.00, 0.68, 0.84)
    love.graphics.circle("fill", 0, -1, 8.2)
    love.graphics.setColor(1.00, 0.34, 0.52)
    love.graphics.circle("fill", 0, -8, 3.5)
  elseif car.kind == "ducky" then
    -- Cute orange duck bill at front & little side wings
    love.graphics.setColor(PLUM)
    love.graphics.ellipse("fill", 0, -34, 11, 5.5)
    love.graphics.setColor(1.00, 0.60, 0.24)
    love.graphics.ellipse("fill", 0, -34, 9, 4)
    love.graphics.setColor(1.00, 0.80, 0.30)
    love.graphics.ellipse("fill", -21, 2, 5, 13)
    love.graphics.ellipse("fill",  21, 2, 5, 13)
  elseif car.kind == "cupcake" then
    -- Frosting swirl + sprinkles + cherry
    love.graphics.setColor(PLUM)
    love.graphics.circle("fill", 0, 2, 12)
    love.graphics.setColor(1.00, 0.62, 0.82)
    love.graphics.circle("fill", 0, 2, 10)
    love.graphics.setColor(1.00, 0.88, 0.42)
    love.graphics.circle("fill", -4, -1, 1.8)
    love.graphics.setColor(0.62, 0.94, 0.86)
    love.graphics.circle("fill",  5,  3, 1.8)
    love.graphics.setColor(1.00, 0.34, 0.50)
    love.graphics.circle("fill", 0, 2, 3.6)
  end

  -- Glowing rear taillights
  love.graphics.setColor(1.00, 0.52, 0.64)
  love.graphics.circle("fill", -15, 29, 4)
  love.graphics.circle("fill",  15, 29, 4)

  love.graphics.pop()
end

local function drawPrincessConvertible(state)
  local p = state.player
  local x = p.x
  local y = p.y + (p.bumpOffsetY or 0)
  local bob = math.sin(state.time * 7) * 1.8
  if state.mode == "win" then
    bob = -math.abs(math.sin(state.winTimer * 8)) * 10
  end

  local scaleX, scaleY = 1, 1
  if p.boingTimer > 0 then
    local b = math.sin(p.boingTimer * 26) * 0.16
    scaleX = 1 + b
    scaleY = 1 - b
  elseif p.hornTimer > 0 then
    local h = math.sin(p.hornTimer * 24) * 0.06
    scaleX = 1 + h
    scaleY = 1 - h * 0.5
  end

  love.graphics.push()
  love.graphics.translate(x, y + bob)
  love.graphics.rotate(p.tilt)
  love.graphics.scale(scaleX, scaleY)

  -- Soft warm headlight beams ahead
  love.graphics.setColor(1.00, 0.95, 0.72, 0.14)
  love.graphics.polygon("fill", -16, -40, -32, -82, -2, -82)
  love.graphics.polygon("fill",  16, -40,   2, -82, 32, -82)

  -- Fluttering rainbow ribbons trailing behind the convertible
  local ribbonColors = {
    { 1.00, 0.56, 0.78, 0.90 },
    { 1.00, 0.86, 0.44, 0.90 },
    { 0.62, 0.92, 0.98, 0.90 },
  }
  love.graphics.setLineWidth(4.5)
  for i, col in ipairs(ribbonColors) do
    local rx = (i - 2) * 11
    local sway1 = math.sin(state.time * 10 + i * 1.2) * 6
    local sway2 = math.sin(state.time * 10 + i * 1.2 - 1.2) * 11
    love.graphics.setColor(col)
    love.graphics.line(rx, 38, rx + sway1, 54, rx + sway2, 68)
  end
  love.graphics.setLineWidth(1)

  -- Ground shadow
  love.graphics.setColor(0.12, 0.08, 0.18, 0.45)
  love.graphics.ellipse("fill", 0, 8, 34, 46)

  -- Wheels
  love.graphics.setColor(PLUM)
  love.graphics.rectangle("fill", -35, -28, 9, 18, 4, 4)
  love.graphics.rectangle("fill",  26, -28, 9, 18, 4, 4)
  love.graphics.rectangle("fill", -35,  14, 9, 18, 4, 4)
  love.graphics.rectangle("fill",  26,  14, 9, 18, 4, 4)

  -- Side mirrors
  love.graphics.setColor(PLUM)
  love.graphics.circle("fill", -30, -10, 5.5)
  love.graphics.circle("fill",  30, -10, 5.5)
  love.graphics.setColor(1.00, 0.72, 0.86)
  love.graphics.circle("fill", -30, -10, 3.5)
  love.graphics.circle("fill",  30, -10, 3.5)

  -- Sculpted pastel-pink royal convertible body
  love.graphics.setColor(PLUM)
  love.graphics.rectangle("fill", -31, -44, 62, 86, 22, 22)
  love.graphics.setColor(1.00, 0.62, 0.82)
  love.graphics.rectangle("fill", -28, -41, 56, 80, 19, 19)

  -- Soft fender highlights
  love.graphics.setColor(1.00, 0.82, 0.92, 0.72)
  love.graphics.rectangle("fill", -24, -34, 7, 64, 4, 4)
  love.graphics.rectangle("fill",  17, -34, 7, 64, 4, 4)

  -- Golden front & rear royal bumpers
  love.graphics.setColor(PLUM)
  love.graphics.rectangle("fill", -18, -45, 36, 7, 4, 4)
  love.graphics.setColor(1.00, 0.88, 0.46)
  love.graphics.rectangle("fill", -16, -43.5, 32, 4, 2, 2)
  love.graphics.rectangle("fill", -18,  36, 36, 4.5, 2, 2)

  -- Heart-shaped headlights!
  drawHeart(-17, -37, 7.5, 1.00, 0.95, 0.62, 1)
  drawHeart( 17, -37, 7.5, 1.00, 0.95, 0.62, 1)

  -- Tiny golden crown hood ornament
  drawCrown(0, -33, 0.56, 1)

  -- Open-top cockpit interior + quilted pink seat
  love.graphics.setColor(PLUM)
  love.graphics.rectangle("fill", -22, -16, 44, 46, 14, 14)
  love.graphics.setColor(0.76, 0.34, 0.58)
  love.graphics.rectangle("fill", -20, -14, 40, 42, 12, 12)
  -- Plush cream seat headrest
  love.graphics.setColor(1.00, 0.90, 0.84)
  love.graphics.rectangle("fill", -15, 14, 30, 11, 5, 5)

  -- Curved glossy windshield (in front of the princess)
  love.graphics.setColor(PLUM)
  love.graphics.arc("fill", 0, -13, 21, math.pi, 0)
  love.graphics.setColor(0.80, 0.96, 1.00, 0.92)
  love.graphics.arc("fill", 0, -13, 18.5, math.pi, 0)
  love.graphics.setColor(1, 1, 1, 0.65)
  love.graphics.line(-10, -24, -4, -18)

  -- === RECOGNIZABLE STORYBOOK PRINCESS ===
  local wave = (state.mode == "win" or p.happyTimer > 0) and math.sin(state.time * 16) * 4 or 0

  -- Pink princess dress shoulders & puff sleeves
  love.graphics.setColor(PLUM)
  love.graphics.ellipse("fill", 0, 14, 16, 9)
  love.graphics.setColor(1.00, 0.54, 0.78)
  love.graphics.ellipse("fill", 0, 14, 14, 7.5)
  love.graphics.setColor(1.00, 0.78, 0.90)
  love.graphics.circle("fill", -12, 13, 5.5)
  love.graphics.circle("fill",  12, 13, 5.5)

  -- Flowing dark hair (back curls + outline)
  love.graphics.setColor(PLUM)
  love.graphics.circle("fill", 0, 2, 16.5)
  love.graphics.circle("fill", -12, 7, 8)
  love.graphics.circle("fill",  12, 7, 8)
  love.graphics.setColor(0.16, 0.12, 0.14)
  love.graphics.circle("fill", 0, 2, 14.5)
  love.graphics.circle("fill", -11, 7, 6.5)
  love.graphics.circle("fill",  11, 7, 6.5)

  -- Face (warm tan skin)
  love.graphics.setColor(0.84, 0.62, 0.46)
  love.graphics.circle("fill", 0, 3.5, 11.5)

  -- Dark hair bangs framing forehead
  love.graphics.setColor(0.18, 0.13, 0.15)
  love.graphics.arc("fill", -3, -2, 10, math.pi * 1.05, math.pi * 1.9)
  love.graphics.arc("fill",  5, -2,  9, math.pi * 1.15, math.pi * 1.95)
  -- Soft hair shine
  love.graphics.setColor(0.36, 0.28, 0.30, 0.75)
  love.graphics.ellipse("fill", -5, -7, 4, 1.8)
  love.graphics.ellipse("fill",  5, -7, 4, 1.8)

  -- Rosy cheeks
  love.graphics.setColor(1.00, 0.60, 0.74, 0.78)
  love.graphics.ellipse("fill", -6.8, 5.5, 2.8, 2.0)
  love.graphics.ellipse("fill",  6.8, 5.5, 2.8, 2.0)

  -- Big expressive glossy eyes
  love.graphics.setColor(PLUM)
  love.graphics.circle("fill", -4.3, 2.5, 2.4)
  love.graphics.circle("fill",  4.3, 2.5, 2.4)
  love.graphics.setColor(1, 1, 1)
  love.graphics.circle("fill", -5.0, 1.7, 1.0)
  love.graphics.circle("fill",  3.6, 1.7, 1.0)

  -- Cheerful princess smile
  love.graphics.setColor(0.86, 0.34, 0.50)
  love.graphics.arc("fill", 0, 5.5, 3.6, 0.08 * math.pi, 0.92 * math.pi)

  -- Prominent golden tiara/crown clearly on top of her head!
  drawCrown(0, -12 + wave * 0.2, 0.82, 1)

  -- Waving little hands during win celebration
  if state.mode == "win" then
    love.graphics.setColor(PLUM)
    love.graphics.circle("fill", -18, 2 + wave, 4.8)
    love.graphics.circle("fill",  18, 2 - wave, 4.8)
    love.graphics.setColor(0.84, 0.62, 0.46)
    love.graphics.circle("fill", -18, 2 + wave, 3.5)
    love.graphics.circle("fill",  18, 2 - wave, 3.5)
  end

  -- Soft horn glow ring when honking
  if p.hornTimer > 0 then
    local prog = 1 - (p.hornTimer / 0.48)
    love.graphics.setColor(1.00, 0.90, 0.55, (1 - prog) * 0.75)
    love.graphics.setLineWidth(3)
    love.graphics.circle("line", 0, -40, 14 + prog * 38)
    love.graphics.setLineWidth(1)
  end

  love.graphics.pop()
end

local function drawParticles(state)
  for _, pt in ipairs(state.particles) do
    local alpha = math.max(0, 1 - pt.life / pt.maxLife)
    if pt.kind == "heart" then
      drawHeart(pt.x, pt.y, pt.size, pt.color[1], pt.color[2], pt.color[3], alpha)
    elseif pt.kind == "note" then
      drawMusicNote(pt.x, pt.y, pt.size, pt.color, alpha)
    else
      drawStar(pt.x, pt.y, pt.size, pt.size * 0.45, pt.rot, pt.color[1], pt.color[2], pt.color[3], alpha)
    end
  end
end

local function drawHUD(state)
  local total = World.GOAL
  local spacing = 26
  local startX = World.WIDTH * 0.5 - ((total - 1) * spacing) * 0.5
  local y = 26

  love.graphics.setColor(0.18, 0.12, 0.24, 0.78)
  love.graphics.rectangle("fill", startX - 24, y - 16, (total - 1) * spacing + 48, 32, 16, 16)
  love.graphics.setColor(1.00, 0.86, 0.56, 0.62)
  love.graphics.setLineWidth(2)
  love.graphics.rectangle("line", startX - 24, y - 16, (total - 1) * spacing + 48, 32, 16, 16)
  love.graphics.setLineWidth(1)

  for i = 1, total do
    local sx = startX + (i - 1) * spacing
    if i <= state.collected then
      -- Blooming pink rose for each collected treasure
      love.graphics.setColor(0.32, 0.76, 0.46)
      love.graphics.ellipse("fill", sx - 7, y + 4, 4.5, 2.5)
      love.graphics.ellipse("fill", sx + 7, y + 4, 4.5, 2.5)
      love.graphics.setColor(1.00, 0.50, 0.74)
      love.graphics.circle("fill", sx, y, 8.5)
      love.graphics.setColor(1.00, 0.76, 0.88)
      love.graphics.circle("fill", sx, y - 0.5, 4.5)
      love.graphics.setColor(1.00, 0.92, 0.56)
      love.graphics.circle("fill", sx, y - 0.5, 2)
    else
      love.graphics.setColor(0.52, 0.42, 0.62, 0.55)
      love.graphics.circle("fill", sx, y, 6.5)
    end
  end
end

local function drawWinOverlay(state)
  for _, c in ipairs(state.confetti) do
    if c.kind == "heart" then
      drawHeart(c.x, c.y, c.size, c.color[1], c.color[2], c.color[3], 0.95)
    else
      love.graphics.push()
      love.graphics.translate(c.x, c.y)
      love.graphics.rotate(c.rot)
      love.graphics.setColor(c.color[1], c.color[2], c.color[3], 0.95)
      love.graphics.ellipse("fill", 0, 0, c.size, c.size * 0.55)
      love.graphics.pop()
    end
  end

  for i = 1, 5 do
    local ang = state.winTimer * 2.4 + (i / 5) * math.pi * 2
    local cx = World.WIDTH * 0.5 + math.cos(ang) * 110
    local cy = 175 + math.sin(ang * 2) * 24
    drawCrown(cx, cy, 1.15 + 0.15 * math.sin(state.winTimer * 6 + i), 0.95)
  end
end

function Draw.render(state)
  drawBoulevard(state)

  if state.mode == "intro" then
    for i = 1, 6 do
      local ang = state.time * 1.6 + (i / 6) * math.pi * 2
      local sx = World.WIDTH * 0.5 + math.cos(ang) * 112
      local sy = World.PLAYER_Y - 10 + math.sin(ang) * 62
      drawStar(sx, sy, 10.5, 4.8, state.time * 2, 1.00, 0.90, 0.45, 0.88)
    end
    drawPrincessConvertible(state)
    drawParticles(state)
    return
  end

  for _, tr in ipairs(state.terrains) do
    drawTerrain(tr, state.time)
  end

  for _, item in ipairs(state.collectibles) do
    drawCollectible(item, state.time)
  end

  for _, car in ipairs(state.cars) do
    drawFairyCar(car, state.time)
  end

  drawPrincessConvertible(state)
  drawParticles(state)
  drawHUD(state)

  if state.mode == "win" then
    drawWinOverlay(state)
  end
end

return Draw
