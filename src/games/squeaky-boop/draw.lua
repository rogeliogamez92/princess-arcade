-- Squeaky Boop: Cozy pastel mushroom glade, fairy + squeaky hammer, critters, HUD, intro & win
local Draw = {}

local W, H = 640, 480
local OUTLINE = { 0.26, 0.16, 0.28 }
local bgImage = nil
local bgChecked = false
local critterSheet = nil
local critterQuads = nil
local critterChecked = false
local fairySheet = nil
local fairyQuads = nil
local fairyChecked = false

local CRITTER_INDEX = {
  mole = 1, kitten = 2, bunny = 3, unicorn = 4,
  puppy = 5, fox = 6, hedgehog = 7, bear = 8,
  chipmunk = 9, duckling = 10, owl = 11, panda = 12,
}

local function getBgImage()
  if not bgChecked then
    bgChecked = true
    if love.filesystem.getInfo("assets/bg.png") then
      local ok, img = pcall(love.graphics.newImage, "assets/bg.png")
      if ok and img then
        bgImage = img
      end
    end
  end
  return bgImage
end

local function getCritterSheet()
  if not critterChecked then
    critterChecked = true
    if love.filesystem.getInfo("assets/critters.png") then
      local ok, img = pcall(love.graphics.newImage, "assets/critters.png")
      if ok and img then
        critterSheet = img
        critterQuads = {}
        local cw, ch = 128, 128
        local iw, ih = img:getWidth(), img:getHeight()
        for r = 0, 2 do
          for c = 0, 3 do
            critterQuads[#critterQuads + 1] = love.graphics.newQuad(c * cw, r * ch, cw, ch, iw, ih)
          end
        end
      end
    end
  end
  return critterSheet, critterQuads
end

local function getFairySheet()
  if not fairyChecked then
    fairyChecked = true
    if love.filesystem.getInfo("assets/fairy.png") then
      local ok, img = pcall(love.graphics.newImage, "assets/fairy.png")
      if ok and img then
        fairySheet = img
        fairyQuads = {}
        local cw, ch = 256, 256
        local iw, ih = img:getWidth(), img:getHeight()
        for c = 0, 3 do
          fairyQuads[c + 1] = love.graphics.newQuad(c * cw, 0, cw, ch, iw, ih)
        end
      end
    end
  end
  return fairySheet, fairyQuads
end

local function setColor(c, a)
  love.graphics.setColor(c[1], c[2], c[3], a or c[4] or 1)
end

-- Convex-safe 4-point sparkle star (4 triangles fanning from center)
local function drawStar4(x, y, r, rot, col, alpha)
  love.graphics.push()
  love.graphics.translate(x, y)
  love.graphics.rotate(rot or 0)
  love.graphics.setColor(col[1], col[2], col[3], alpha or 1)
  local inner = r * 0.26
  local pts = {
    { 0, -r }, { inner, -inner },
    { r, 0 }, { inner, inner },
    { 0, r }, { -inner, inner },
    { -r, 0 }, { -inner, -inner },
  }
  for i = 1, 8 do
    local p1 = pts[i]
    local p2 = pts[(i % 8) + 1]
    love.graphics.polygon("fill", 0, 0, p1[1], p1[2], p2[1], p2[2])
  end
  love.graphics.pop()
end

-- Convex-safe 5-point star (10 triangles fanning from center)
local function drawStar5(x, y, outerR, innerR, rot)
  local pts = {}
  for i = 0, 9 do
    local a = (rot or -math.pi * 0.5) + i * math.pi / 5
    local r = (i % 2 == 0) and outerR or innerR
    pts[i + 1] = { x + math.cos(a) * r, y + math.sin(a) * r }
  end
  for i = 1, 10 do
    local p1 = pts[i]
    local p2 = pts[(i % 10) + 1]
    love.graphics.polygon("fill", x, y, p1[1], p1[2], p2[1], p2[2])
  end
end

local function drawHeart(x, y, s, col, alpha)
  love.graphics.push()
  love.graphics.translate(x, y)
  love.graphics.setColor(col[1], col[2], col[3], alpha or 1)
  love.graphics.circle("fill", -s * 0.34, -s * 0.18, s * 0.38)
  love.graphics.circle("fill", s * 0.34, -s * 0.18, s * 0.38)
  love.graphics.polygon("fill", -s * 0.68, -s * 0.05, s * 0.68, -s * 0.05, 0, s * 0.72)
  love.graphics.pop()
end

local function drawCrown(x, y, s)
  love.graphics.push()
  love.graphics.translate(x, y)
  love.graphics.scale(s, s)
  love.graphics.setColor(1.00, 0.84, 0.28)
  love.graphics.polygon("fill", -11, 4, -13, -7, -5, -1, 0, -10, 5, -1, 13, -7, 11, 4)
  love.graphics.setColor(OUTLINE)
  love.graphics.setLineWidth(1.6)
  love.graphics.polygon("line", -11, 4, -13, -7, -5, -1, 0, -10, 5, -1, 13, -7, 11, 4)
  -- Tiny pink center gem
  love.graphics.setColor(1.00, 0.48, 0.72)
  love.graphics.circle("fill", 0, -1, 2.3)
  love.graphics.pop()
end

local function drawBackdrop(state)
  local t = state.time
  local bg = getBgImage()
  if bg then
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.draw(bg, 0, 0, 0, W / bg:getWidth(), H / bg:getHeight())
  else
    -- Soft, eye-friendly lavender-rose dusk sky bands (fallback when assets/bg.png is not present)
    local bands = {
      { 0,   0.36, 0.28, 0.48 },
      { 55,  0.46, 0.35, 0.56 },
      { 125, 0.58, 0.44, 0.64 },
      { 195, 0.72, 0.56, 0.68 },
      { 250, 0.80, 0.66, 0.70 },
    }
    for i = 1, #bands do
      local y0 = bands[i][1]
      local y1 = (i < #bands) and bands[i + 1][1] or 310
      love.graphics.setColor(bands[i][2], bands[i][3], bands[i][4])
      love.graphics.rectangle("fill", 0, y0, W, y1 - y0 + 2)
    end

    -- Soft distant sage-lavender hills
    love.graphics.setColor(0.42, 0.54, 0.48)
    love.graphics.ellipse("fill", 140, 290, 230, 72)
    love.graphics.ellipse("fill", 500, 286, 250, 78)

    -- Cozy mid meadow hill
    love.graphics.setColor(0.38, 0.56, 0.44)
    love.graphics.ellipse("fill", 320, 340, 420, 110)

    -- Foreground cozy garden clearing
    love.graphics.setColor(0.34, 0.52, 0.40)
    love.graphics.rectangle("fill", 0, 308, W, H - 308)

    -- Soft sunlit glade patch where the mushroom holes sit
    love.graphics.setColor(0.42, 0.60, 0.46, 0.75)
    love.graphics.ellipse("fill", W * 0.5, 366, 290, 62)

    -- Decorative giant storybook mushrooms at left and right edges
    local deco = {
      { x = 36,  y = 312, s = 0.95, cap = { 0.94, 0.48, 0.64 } },
      { x = 604, y = 310, s = 1.00, cap = { 0.76, 0.54, 0.92 } },
      { x = 52,  y = 438, s = 0.72, cap = { 0.96, 0.68, 0.44 } },
      { x = 588, y = 442, s = 0.75, cap = { 0.94, 0.48, 0.64 } },
    }
    for _, m in ipairs(deco) do
      love.graphics.push()
      love.graphics.translate(m.x, m.y)
      love.graphics.scale(m.s, m.s)
      love.graphics.setColor(0.95, 0.90, 0.82)
      love.graphics.rectangle("fill", -11, -10, 22, 30, 8, 8)
      love.graphics.setColor(OUTLINE)
      love.graphics.setLineWidth(2)
      love.graphics.rectangle("line", -11, -10, 22, 30, 8, 8)
      setColor(m.cap)
      love.graphics.arc("fill", 0, -6, 30, math.pi, math.pi * 2)
      love.graphics.ellipse("fill", 0, -6, 30, 8)
      love.graphics.setColor(OUTLINE)
      love.graphics.arc("line", "open", 0, -6, 30, math.pi, math.pi * 2)
      love.graphics.setColor(1.0, 0.96, 0.92, 0.9)
      love.graphics.circle("fill", -13, -18, 4.5)
      love.graphics.circle("fill", 4, -24, 5.2)
      love.graphics.circle("fill", 16, -15, 3.8)
      love.graphics.pop()
    end
  end

  -- Twinkling twilight sky stars (6 subtle crisp 4-point stars)
  local skyStars = {
    { 72, 62, 4.5 }, { 188, 96, 3.8 }, { 318, 74, 4.2 },
    { 462, 88, 4.6 }, { 564, 58, 4.0 }, { 592, 132, 3.6 },
  }
  for i, s in ipairs(skyStars) do
    local tw = 0.35 + 0.45 * math.sin(t * 2.0 + i * 1.4)
    drawStar4(s[1], s[2], s[3], 0, { 1.0, 0.96, 0.82 }, tw)
  end

  -- Swaying pastel wildflowers
  for _, fl in ipairs(state.flowers) do
    local sway = math.sin(t * 2.0 + fl.phase) * 2.5
    local fx, fy = fl.x + sway, fl.y
    local s = fl.scale
    love.graphics.setColor(0.28, 0.48, 0.34)
    love.graphics.setLineWidth(2)
    love.graphics.line(fl.x, fl.y + 8 * s, fx, fy)
    setColor(fl.color)
    for k = 0, 4 do
      local a = k * (math.pi * 2 / 5)
      love.graphics.circle("fill", fx + math.cos(a) * 4.2 * s, fy + math.sin(a) * 4.2 * s, 3.0 * s)
    end
    love.graphics.setColor(1.0, 0.90, 0.44)
    love.graphics.circle("fill", fx, fy, 2.4 * s)
  end

  -- Gentle glowing fireflies (using crisp tiny 4-point star sparkles)
  for _, ff in ipairs(state.fireflies) do
    local fx = ff.x + math.sin(t * ff.speed + ff.phase) * ff.driftX
    local fy = ff.y + math.cos(t * ff.speed * 0.8 + ff.phase) * ff.driftY
    local pulse = 0.45 + 0.55 * math.sin(t * 3.2 + ff.phase)
    drawStar4(fx, fy, ff.radius * 2.2, t * 0.8, { 1.0, 0.96, 0.66 }, pulse * 0.85)
  end
end

local function drawCritter(kind, x, y, wavePhase, isBooped, wiggleX, squash)
  local sheet, quads = getCritterSheet()
  if sheet and quads then
    local idx = CRITTER_INDEX[kind] or 1
    local quad = quads[idx]
    local bob = math.sin(wavePhase) * 2.4
    local sx = (1 + squash * 0.26) * 0.90
    local sy = (1 - squash * 0.22) * 0.90
    local tilt = isBooped and math.sin(wavePhase * 4) * 0.08 or math.sin(wavePhase * 0.8) * 0.03

    love.graphics.push()
    love.graphics.translate(x + wiggleX, y + 8 + bob)
    love.graphics.rotate(tilt)
    if isBooped then
      love.graphics.setColor(1.0, 0.94, 0.98, 1)
    else
      love.graphics.setColor(1, 1, 1, 1)
    end
    love.graphics.draw(sheet, quad, 0, 0, 0, sx, sy, 64, 124)
    if isBooped then
      drawHeart(-26, -74, 7.5, { 1.0, 0.48, 0.72 }, 0.95)
      drawHeart(26, -70, 6.5, { 1.0, 0.62, 0.82 }, 0.95)
    end
    love.graphics.pop()
    return
  end

  love.graphics.push()
  love.graphics.translate(x + wiggleX, y)
  local sx = 1 + squash * 0.24
  local sy = 1 - squash * 0.22
  love.graphics.scale(sx, sy)
  local bob = math.sin(wavePhase) * 2.2

  if kind == "mole" then
    -- Cozy cocoa-brown round mole
    love.graphics.setColor(0.56, 0.39, 0.30)
    love.graphics.ellipse("fill", 0, -24 + bob, 27, 30)
    love.graphics.setColor(OUTLINE)
    love.graphics.setLineWidth(2.4)
    love.graphics.ellipse("line", 0, -24 + bob, 27, 30)
    -- Soft tan muzzle
    love.graphics.setColor(0.86, 0.72, 0.60)
    love.graphics.ellipse("fill", 0, -16 + bob, 14, 10)
    -- Cute pink nose
    love.graphics.setColor(1.0, 0.54, 0.70)
    love.graphics.ellipse("fill", 0, -19 + bob, 5.5, 4)
    -- Little pink flower on head
    love.graphics.setColor(1.0, 0.66, 0.82)
    for k = 0, 4 do
      local a = k * (math.pi * 2 / 5)
      love.graphics.circle("fill", math.cos(a) * 5, -53 + bob + math.sin(a) * 5, 3.6)
    end
    love.graphics.setColor(1.0, 0.90, 0.40)
    love.graphics.circle("fill", 0, -53 + bob, 3)

  elseif kind == "kitten" then
    -- Pastel peach-cream kitten
    -- Pointy ears
    love.graphics.setColor(0.98, 0.84, 0.70)
    love.graphics.polygon("fill", -22, -34 + bob, -18, -56 + bob, -4, -44 + bob)
    love.graphics.polygon("fill", 22, -34 + bob, 18, -56 + bob, 4, -44 + bob)
    love.graphics.setColor(OUTLINE)
    love.graphics.setLineWidth(2.2)
    love.graphics.polygon("line", -22, -34 + bob, -18, -56 + bob, -4, -44 + bob)
    love.graphics.polygon("line", 22, -34 + bob, 18, -56 + bob, 4, -44 + bob)
    -- Inner pink ears
    love.graphics.setColor(1.0, 0.66, 0.78)
    love.graphics.polygon("fill", -18, -38 + bob, -16, -50 + bob, -8, -43 + bob)
    love.graphics.polygon("fill", 18, -38 + bob, 16, -50 + bob, 8, -43 + bob)
    -- Head & body
    love.graphics.setColor(0.98, 0.84, 0.70)
    love.graphics.ellipse("fill", 0, -24 + bob, 27, 28)
    love.graphics.setColor(OUTLINE)
    love.graphics.ellipse("line", 0, -24 + bob, 27, 28)
    -- Whiskers
    love.graphics.setLineWidth(1.6)
    love.graphics.line(-24, -20 + bob, -14, -19 + bob)
    love.graphics.line(-24, -15 + bob, -14, -16 + bob)
    love.graphics.line(24, -20 + bob, 14, -19 + bob)
    love.graphics.line(24, -15 + bob, 14, -16 + bob)
    -- Tiny pink nose
    love.graphics.setColor(1.0, 0.50, 0.68)
    love.graphics.polygon("fill", -3.5, -20 + bob, 3.5, -20 + bob, 0, -16 + bob)

  elseif kind == "bunny" then
    -- Soft cream bunny with tall ears
    local earWiggle = math.sin(wavePhase * 1.4) * 0.08
    for _, side in ipairs({ -1, 1 }) do
      love.graphics.push()
      love.graphics.translate(side * 11, -44 + bob)
      love.graphics.rotate(side * 0.14 + earWiggle)
      love.graphics.setColor(0.98, 0.96, 0.94)
      love.graphics.ellipse("fill", 0, -14, 8, 19)
      love.graphics.setColor(OUTLINE)
      love.graphics.setLineWidth(2.2)
      love.graphics.ellipse("line", 0, -14, 8, 19)
      love.graphics.setColor(1.0, 0.70, 0.82)
      love.graphics.ellipse("fill", 0, -14, 4.2, 13)
      love.graphics.pop()
    end
    -- Head & body
    love.graphics.setColor(0.98, 0.96, 0.94)
    love.graphics.ellipse("fill", 0, -24 + bob, 26, 27)
    love.graphics.setColor(OUTLINE)
    love.graphics.setLineWidth(2.4)
    love.graphics.ellipse("line", 0, -24 + bob, 26, 27)
    -- Tiny pink nose
    love.graphics.setColor(1.0, 0.54, 0.72)
    love.graphics.circle("fill", 0, -18 + bob, 3.5)

  else -- "unicorn"
    -- Pastel pearl-white baby unicorn
    -- Ears
    love.graphics.setColor(0.99, 0.96, 1.0)
    love.graphics.polygon("fill", -20, -36 + bob, -16, -54 + bob, -6, -44 + bob)
    love.graphics.polygon("fill", 20, -36 + bob, 16, -54 + bob, 6, -44 + bob)
    love.graphics.setColor(OUTLINE)
    love.graphics.setLineWidth(2.0)
    love.graphics.polygon("line", -20, -36 + bob, -16, -54 + bob, -6, -44 + bob)
    love.graphics.polygon("line", 20, -36 + bob, 16, -54 + bob, 6, -44 + bob)
    -- Golden spiral horn
    love.graphics.setColor(1.0, 0.86, 0.34)
    love.graphics.polygon("fill", -6, -46 + bob, 6, -46 + bob, 0, -68 + bob)
    love.graphics.setColor(OUTLINE)
    love.graphics.polygon("line", -6, -46 + bob, 6, -46 + bob, 0, -68 + bob)
    -- Head & body
    love.graphics.setColor(0.99, 0.96, 1.0)
    love.graphics.ellipse("fill", 0, -24 + bob, 26, 27)
    love.graphics.setColor(OUTLINE)
    love.graphics.setLineWidth(2.4)
    love.graphics.ellipse("line", 0, -24 + bob, 26, 27)
    -- Rainbow mane tuft
    love.graphics.setColor(1.0, 0.56, 0.78)
    love.graphics.circle("fill", -9, -45 + bob, 6)
    love.graphics.setColor(0.76, 0.64, 1.0)
    love.graphics.circle("fill", 0, -47 + bob, 6.5)
    love.graphics.setColor(0.60, 0.90, 1.0)
    love.graphics.circle("fill", 9, -45 + bob, 6)
  end

  -- Expressive eyes & rosy cheeks (shared across all 4 critters)
  love.graphics.setColor(1.0, 0.56, 0.72, isBooped and 0.75 or 0.48)
  love.graphics.ellipse("fill", -14, -20 + bob, 5.5, 3.5)
  love.graphics.ellipse("fill", 14, -20 + bob, 5.5, 3.5)

  if isBooped then
    -- Happy giggling ^ ^ eyes!
    love.graphics.setColor(OUTLINE)
    love.graphics.setLineWidth(2.6)
    love.graphics.arc("line", "open", -10, -26 + bob, 5, math.pi * 1.15, math.pi * 1.85)
    love.graphics.arc("line", "open", 10, -26 + bob, 5, math.pi * 1.15, math.pi * 1.85)
    -- Big happy open smile
    love.graphics.setColor(1.0, 0.44, 0.62)
    love.graphics.arc("fill", 0, -14 + bob, 6, 0, math.pi)
  else
    -- Glossy big eyes
    love.graphics.setColor(0.16, 0.12, 0.20)
    love.graphics.circle("fill", -10, -27 + bob, 4.8)
    love.graphics.circle("fill", 10, -27 + bob, 4.8)
    love.graphics.setColor(1, 1, 1)
    love.graphics.circle("fill", -11.5, -28.8 + bob, 1.9)
    love.graphics.circle("fill", 8.5, -28.8 + bob, 1.9)
    -- Cheerful smile
    love.graphics.setColor(OUTLINE)
    love.graphics.setLineWidth(2.0)
    love.graphics.arc("line", "open", 0, -16 + bob, 5, 0.2, math.pi - 0.2)
  end

  love.graphics.pop()
end

local function drawSpot(spot, isSelected, canHide, t)
  local x, y = spot.x, spot.y

  -- Soft ground contact shadow under the burrow mound
  love.graphics.setColor(0.24, 0.34, 0.28, 0.38)
  love.graphics.ellipse("fill", x, y + 14, 54, 18)

  -- Warm golden selection ring around the chosen burrow
  if isSelected then
    local pulse = 1 + 0.04 * math.sin(t * 6)
    love.graphics.setColor(1.0, 0.90, 0.44, 0.90)
    love.graphics.setLineWidth(3.2)
    love.graphics.ellipse("line", x, y + 6, 54 * pulse, 21 * pulse)
    drawStar4(x - 52 * pulse, y + 2, 5.5, t * 2, { 1.0, 0.94, 0.56 }, 0.9)
    drawStar4(x + 52 * pulse, y + 2, 5.5, -t * 2, { 1.0, 0.94, 0.56 }, 0.9)
  end

  -- Back earthy burrow rim
  love.graphics.setColor(0.46, 0.36, 0.34)
  love.graphics.ellipse("fill", x, y + 4, 49, 18)
  love.graphics.setColor(OUTLINE)
  love.graphics.setLineWidth(2.2)
  love.graphics.ellipse("line", x, y + 4, 49, 18)

  -- Cozy deep dark-earth burrow opening
  love.graphics.setColor(0.18, 0.14, 0.22)
  love.graphics.ellipse("fill", x, y + 5, 41, 13)
  love.graphics.setColor(0.12, 0.09, 0.16)
  love.graphics.ellipse("fill", x, y + 7, 35, 9)

  -- Pop-up critter clipped cleanly behind the front burrow lip (zero gap)
  if spot.pop > 0.01 then
    love.graphics.setScissor(x - 68, y - 144, 136, 162)
    local critterY = y + 72 * (1 - spot.pop) + 14
    local wiggleX = 0
    if spot.state == "up" and canHide and spot.lingerTimer < 1.1 then
      wiggleX = math.sin(t * 28) * 3.5
    end
    drawCritter(spot.kind, x, critterY, spot.wavePhase, spot.state == "booped", wiggleX, spot.squash)
    love.graphics.setScissor()
  end

  -- Front earthy dirt lip + soft mossy grass rim (hides bottom of critter cleanly)
  love.graphics.setColor(0.52, 0.41, 0.36)
  love.graphics.arc("fill", x, y + 6, 48, 0.06, math.pi - 0.06)
  love.graphics.setColor(0.44, 0.58, 0.42)
  love.graphics.arc("fill", x, y + 9, 46, 0.12, math.pi - 0.12)
  love.graphics.setColor(0.52, 0.66, 0.48, 0.75)
  love.graphics.ellipse("fill", x - 14, y + 18, 16, 5)
  love.graphics.ellipse("fill", x + 15, y + 17, 14, 4.5)

  -- Storybook dark-plum outline on the front lip
  love.graphics.setColor(OUTLINE)
  love.graphics.setLineWidth(2.2)
  love.graphics.arc("line", "open", x, y + 6, 48, 0.08, math.pi - 0.08)

  -- Cute grass tufts on left and right edges of the burrow
  love.graphics.setColor(0.42, 0.58, 0.42)
  love.graphics.polygon("fill", x - 44, y + 10, x - 49, y - 1, x - 39, y + 8)
  love.graphics.polygon("fill", x - 38, y + 12, x - 41, y + 1, x - 32, y + 11)
  love.graphics.polygon("fill", x + 44, y + 10, x + 49, y - 1, x + 39, y + 8)
  love.graphics.setColor(OUTLINE)
  love.graphics.setLineWidth(1.6)
  love.graphics.line(x - 44, y + 10, x - 49, y - 1, x - 39, y + 8)
  love.graphics.line(x + 44, y + 10, x + 49, y - 1, x + 39, y + 8)

  -- Tiny cozy garden pebbles on the front mound
  love.graphics.setColor(0.76, 0.70, 0.66)
  love.graphics.ellipse("fill", x - 22, y + 21, 5.5, 3.2)
  love.graphics.ellipse("fill", x + 12, y + 22, 4.2, 2.6)
  love.graphics.setColor(OUTLINE)
  love.graphics.setLineWidth(1.4)
  love.graphics.ellipse("line", x - 22, y + 21, 5.5, 3.2)
  love.graphics.ellipse("line", x + 12, y + 22, 4.2, 2.6)

  -- Cute tiny spotted mushroom on the side of each burrow
  local mx = x + 36
  local my = y + 11
  love.graphics.setColor(0.95, 0.90, 0.82)
  love.graphics.rectangle("fill", mx - 4, my - 4, 8, 10, 3, 3)
  love.graphics.setColor(OUTLINE)
  love.graphics.setLineWidth(1.6)
  love.graphics.rectangle("line", mx - 4, my - 4, 8, 10, 3, 3)
  local capCols = {
    { 0.90, 0.52, 0.64 },
    { 0.74, 0.56, 0.86 },
    { 0.92, 0.68, 0.46 },
    { 0.58, 0.78, 0.90 },
    { 0.90, 0.54, 0.72 },
  }
  setColor(capCols[((spot.mushroomHue - 1) % #capCols) + 1])
  love.graphics.arc("fill", mx, my - 3, 12, math.pi, math.pi * 2)
  love.graphics.setColor(OUTLINE)
  love.graphics.arc("line", "open", mx, my - 3, 12, math.pi, math.pi * 2)
  love.graphics.setColor(1, 0.96, 0.92)
  love.graphics.circle("fill", mx - 4, my - 8, 2.0)
  love.graphics.circle("fill", mx + 3, my - 10, 2.2)
end

-- Consistent Princess Fairy (uses assets/fairy.png 1x4 strip when present)
local function drawFairy(x, y, t, hammerTimer, hop, isDancing)
  local sheet, quads = getFairySheet()
  if sheet and quads then
    local frame = 1
    if hammerTimer > 0 then
      -- Frame 2: wind-up, Frame 3: boop impact
      frame = (hammerTimer > 0.22) and 2 or 3
    elseif isDancing then
      -- Joyful celebration alternating Frame 4 (cheer) and Frame 1 (smile)
      frame = (math.floor(t * 2.4) % 2 == 0) and 4 or 1
    end

    local floatY = math.sin(t * 3.6) * 5 - hop * 14
    local tilt = math.sin(t * 2.2) * 0.03
    if isDancing then
      floatY = -math.abs(math.sin(t * 6.5)) * 18
      tilt = math.sin(t * 7.5) * 0.07
    end

    love.graphics.push()
    love.graphics.translate(x, y + 84 + floatY)
    love.graphics.rotate(tilt)
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.draw(sheet, quads[frame], 0, 0, 0, 1.14, 1.14, 128, 250)
    love.graphics.pop()
    return
  end

  love.graphics.push()
  local floatY = math.sin(t * 3.6) * 5 - hop * 14
  local danceTilt = isDancing and math.sin(t * 9) * 0.12 or 0
  if isDancing then
    floatY = -math.abs(math.sin(t * 6.5)) * 18
  end
  love.graphics.translate(x, y + floatY)
  love.graphics.rotate(danceTilt)

  -- Fluttering iridescent fairy wings
  local wingFlap = math.sin(t * 14) * 0.22
  for _, side in ipairs({ -1, 1 }) do
    love.graphics.push()
    love.graphics.translate(side * 12, -4)
    love.graphics.rotate(side * (0.25 + wingFlap))
    love.graphics.setColor(0.86, 0.94, 1.0, 0.72)
    love.graphics.ellipse("fill", side * 20, -10, 22, 13)
    love.graphics.ellipse("fill", side * 14, 8, 14, 9)
    love.graphics.setColor(1.0, 0.78, 0.92, 0.85)
    love.graphics.setLineWidth(1.8)
    love.graphics.ellipse("line", side * 20, -10, 22, 13)
    love.graphics.pop()
  end

  -- Dark wavy espresso/black hair (back)
  love.graphics.setColor(0.16, 0.12, 0.14)
  love.graphics.ellipse("fill", 0, -24, 24, 26)
  love.graphics.circle("fill", -16, -6, 11)
  love.graphics.circle("fill", 16, -6, 11)

  -- Pastel pink princess gown
  love.graphics.setColor(0.98, 0.62, 0.80)
  love.graphics.polygon("fill", -14, -4, 14, -4, 24, 28, -24, 28)
  love.graphics.setColor(1.0, 0.80, 0.90)
  love.graphics.polygon("fill", -8, -4, 8, -4, 13, 28, -13, 28)
  love.graphics.setColor(OUTLINE)
  love.graphics.setLineWidth(2.2)
  love.graphics.polygon("line", -14, -4, 14, -4, 24, 28, -24, 28)

  -- Head (warm tan skin)
  love.graphics.setColor(0.84, 0.62, 0.46)
  love.graphics.circle("fill", 0, -26, 20)
  love.graphics.setColor(OUTLINE)
  love.graphics.setLineWidth(2.2)
  love.graphics.circle("line", 0, -26, 20)

  -- Dark bangs & glossy highlight
  love.graphics.setColor(0.18, 0.13, 0.15)
  love.graphics.arc("fill", 0, -28, 20.5, math.pi * 1.05, math.pi * 1.95)
  love.graphics.setColor(0.36, 0.28, 0.30, 0.75)
  love.graphics.arc("line", "open", 0, -30, 14, math.pi * 1.2, math.pi * 1.75)

  -- Big expressive glossy eyes + rosy cheeks
  love.graphics.setColor(1.0, 0.52, 0.68, 0.55)
  love.graphics.ellipse("fill", -11, -21, 4.5, 2.8)
  love.graphics.ellipse("fill", 11, -21, 4.5, 2.8)

  love.graphics.setColor(0.14, 0.10, 0.16)
  love.graphics.circle("fill", -7.5, -26, 4.2)
  love.graphics.circle("fill", 7.5, -26, 4.2)
  love.graphics.setColor(1, 1, 1)
  love.graphics.circle("fill", -8.8, -27.5, 1.7)
  love.graphics.circle("fill", 6.2, -27.5, 1.7)

  -- Joyful smile
  love.graphics.setColor(OUTLINE)
  love.graphics.setLineWidth(2.0)
  love.graphics.arc("line", "open", 0, -19, 4.5, 0.2, math.pi - 0.2)

  -- Tiny golden crown
  drawCrown(0, -49, 0.92)

  -- Chunky pastel-pink star squeaky hammer (held to the right so it never covers her face)
  local swingAngle = 0.35
  if hammerTimer > 0 then
    -- Smooth bouncy swing down and back up
    local p = 1 - (hammerTimer / 0.30)
    swingAngle = 0.35 + math.sin(p * math.pi) * 1.35
  elseif isDancing then
    swingAngle = 0.35 + math.sin(t * 10) * 0.30
  end

  love.graphics.push()
  love.graphics.translate(22, 4)
  love.graphics.rotate(swingAngle)
  -- Handle
  love.graphics.setColor(1.0, 0.86, 0.40)
  love.graphics.rectangle("fill", -4, -36, 8, 38, 4, 4)
  love.graphics.setColor(OUTLINE)
  love.graphics.setLineWidth(2.0)
  love.graphics.rectangle("line", -4, -36, 8, 38, 4, 4)
  -- Squeaky mallet head
  love.graphics.setColor(1.0, 0.54, 0.78)
  love.graphics.rectangle("fill", -22, -52, 44, 24, 10, 10)
  love.graphics.setColor(1.0, 0.86, 0.42)
  love.graphics.rectangle("fill", -24, -50, 7, 20, 3, 3)
  love.graphics.rectangle("fill", 17, -50, 7, 20, 3, 3)
  love.graphics.setColor(OUTLINE)
  love.graphics.rectangle("line", -22, -52, 44, 24, 10, 10)
  -- Star emblem on mallet
  love.graphics.setColor(1.0, 0.94, 0.48)
  drawStar5(0, -40, 8, 3.6, -math.pi * 0.5)
  love.graphics.pop()

  love.graphics.pop()
end

local function drawHUD(state)
  -- Wordless 10-star progress bar across top center
  local total = 10
  local spacing = 34
  local startX = W * 0.5 - ((total - 1) * spacing) * 0.5
  local y = 30

  -- Soft pill backdrop
  love.graphics.setColor(0.22, 0.16, 0.30, 0.48)
  love.graphics.rectangle("fill", startX - 24, y - 18, (total - 1) * spacing + 48, 36, 18, 18)

  for i = 1, total do
    local sx = startX + (i - 1) * spacing
    if i <= state.boops then
      local pulse = (i == state.boops) and (1 + 0.12 * math.sin(state.time * 8)) or 1
      love.graphics.setColor(1.0, 0.86, 0.32)
      drawStar5(sx, y, 12.5 * pulse, 5.8 * pulse, -math.pi * 0.5)
      love.graphics.setColor(1.0, 0.98, 0.82)
      drawStar5(sx, y, 6.0 * pulse, 2.8 * pulse, -math.pi * 0.5)
    else
      love.graphics.setColor(0.56, 0.46, 0.68, 0.65)
      drawStar5(sx, y, 10.5, 4.8, -math.pi * 0.5)
    end
  end

  -- Tiny level crowns at top-left (up to 6 shown cleanly)
  local crowns = math.min(state.level, 6)
  for i = 1, crowns do
    drawCrown(26 + (i - 1) * 24, 30, 0.72)
  end
end

local function drawParticles(state)
  for _, p in ipairs(state.particles) do
    local alpha = 1 - (p.life / p.maxLife)
    if p.kind == "heart" then
      drawHeart(p.x, p.y, p.size, p.color, alpha)
    elseif p.kind == "star" then
      drawStar4(p.x, p.y, p.size, p.rot, p.color, alpha)
    elseif p.kind == "confetti" then
      love.graphics.push()
      love.graphics.translate(p.x, p.y)
      love.graphics.rotate(p.rot)
      love.graphics.setColor(p.color[1], p.color[2], p.color[3], alpha)
      love.graphics.rectangle("fill", -p.size * 0.5, -p.size * 0.28, p.size, p.size * 0.56, 2, 2)
      love.graphics.pop()
    else
      love.graphics.setColor(p.color[1], p.color[2], p.color[3], alpha)
      love.graphics.circle("fill", p.x, p.y, p.size * 0.45)
    end
  end
end

local function drawIntro(state)
  drawBackdrop(state)
  local t = state.introTimer
  -- Showcase 3 mushroom spots with mole, kitten, bunny & unicorn peeking out happily
  local showcase = {
    { x = 160, y = 362, kind = "mole",    hue = 1 },
    { x = 320, y = 362, kind = "unicorn", hue = 2 },
    { x = 480, y = 362, kind = "bunny",   hue = 3 },
  }
  for i, sc in ipairs(showcase) do
    local pop = math.min(1, math.max(0, (t - 0.15 * i) * 1.8))
    local fakeSpot = {
      x = sc.x, y = sc.y,
      state = "up",
      kind = sc.kind,
      pop = pop,
      lingerTimer = 99,
      wavePhase = state.time * 4.5 + i,
      squash = 0,
      mushroomHue = sc.hue,
    }
    drawSpot(fakeSpot, i == 2, false, state.time)
  end

  -- Smiling fairy hovering proudly above center with gentle sparkles
  local fx = W * 0.5 + math.sin(state.time * 1.6) * 26
  drawFairy(fx, 198, state.time, 0, 0, true)

  for i = 1, 6 do
    local a = state.time * 1.4 + i * (math.pi * 2 / 6)
    local sx = fx + math.cos(a) * 68
    local sy = 190 + math.sin(a) * 34
    drawStar4(sx, sy, 6, state.time * 2, { 1.0, 0.92, 0.56 }, 0.85)
  end
end

function Draw.render(state)
  if state.mode == "intro" then
    drawIntro(state)
    return
  end

  drawBackdrop(state)

  -- Draw all mushroom spots and critters
  for i, sp in ipairs(state.spots) do
    local isSel = (state.mode == "playing") and (i == state.selectedSpot)
    drawSpot(sp, isSel, state.canHide, state.time)
  end

  -- Draw the fairy hovering above the selected spot (or dancing in center on win)
  local fairyY = (state.mode == "win") and 196 or 212
  drawFairy(state.fairyX, fairyY, state.time, state.hammerTimer, state.fairyHop, state.mode == "win")

  -- Draw sparkles, hearts, and confetti
  drawParticles(state)

  -- Draw wordless HUD
  drawHUD(state)
end

return Draw
