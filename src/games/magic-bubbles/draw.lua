-- Storybook Enchanted Forest renderer for Magic Bubbles (R36H, 640x480)
-- Lush layered forest, organic trees, fairy lanterns, opaque iridescent mystery bubbles & Fairy Princess
local World = require("world")

local Draw = {}

local skyGradImage = nil
local grassTufts = {}
local wildflowers = {}

-- Crisp 5-point star drawn as 5 convex triangles from center (avoids concave polygon artifacts in LOVE2D)
local function drawStar(x, y, outerR, innerR, rot)
  local angle = rot or -math.pi / 2
  for i = 0, 4 do
    local a0 = angle + i * (math.pi * 2 / 5)
    local a1 = a0 + math.pi / 5
    local a2 = a0 - math.pi / 5
    love.graphics.polygon("fill",
      x, y,
      x + math.cos(a2) * innerR, y + math.sin(a2) * innerR,
      x + math.cos(a0) * outerR, y + math.sin(a0) * outerR,
      x + math.cos(a1) * innerR, y + math.sin(a1) * innerR
    )
  end
end

local function drawGlowingMushroom(x, y, scale, capColor)
  -- Soft ground light pool
  love.graphics.setColor(capColor[1], capColor[2], capColor[3], 0.16)
  love.graphics.ellipse("fill", x, y + 4 * scale, 22 * scale, 8 * scale)
  -- Bioluminescent aura
  love.graphics.setColor(capColor[1], capColor[2], capColor[3], 0.22)
  love.graphics.circle("fill", x, y - 10 * scale, 22 * scale)
  -- Curved stem with shadow
  love.graphics.setColor(0.88, 0.82, 0.72, 1)
  love.graphics.rectangle("fill", x - 5.5 * scale, y - 8 * scale, 11 * scale, 14 * scale, 4 * scale, 4 * scale)
  love.graphics.setColor(0.98, 0.94, 0.86, 1)
  love.graphics.rectangle("fill", x - 4 * scale, y - 8 * scale, 5 * scale, 13 * scale, 3 * scale, 3 * scale)
  -- Cap underside
  love.graphics.setColor(0.75, 0.65, 0.68, 0.9)
  love.graphics.ellipse("fill", x, y - 6 * scale, 15 * scale, 4.5 * scale)
  -- Cap dome
  love.graphics.setColor(capColor[1], capColor[2], capColor[3], 1)
  love.graphics.arc("fill", x, y - 7 * scale, 15.5 * scale, math.pi, math.pi * 2)
  love.graphics.ellipse("fill", x, y - 7 * scale, 15.5 * scale, 4.0 * scale)
  -- Glossy spots
  love.graphics.setColor(1, 0.98, 0.92, 0.9)
  love.graphics.circle("fill", x - 6 * scale, y - 13 * scale, 2.7 * scale)
  love.graphics.circle("fill", x + 4 * scale, y - 15 * scale, 3.1 * scale)
  love.graphics.circle("fill", x + 9 * scale, y - 10 * scale, 2.1 * scale)
end

local function drawOrganicTree(x, baseY, height, trunkW, canopyR, depthTint)
  -- Depth tint: 0 = foreground rich, 1 = distant misty
  local trR = 0.24 + depthTint * 0.04
  local trG = 0.20 + depthTint * 0.14
  local trB = 0.22 + depthTint * 0.12
  local alpha = 1.0 - depthTint * 0.35

  -- Tapered trunk with flared roots
  love.graphics.setColor(trR, trG, trB, alpha)
  love.graphics.polygon("fill",
    x - trunkW * 0.95, baseY + 6,
    x - trunkW * 0.55, baseY - height * 0.45,
    x - trunkW * 0.38, baseY - height,
    x + trunkW * 0.38, baseY - height,
    x + trunkW * 0.55, baseY - height * 0.45,
    x + trunkW * 0.95, baseY + 6
  )
  -- Warm bark highlight on one side
  love.graphics.setColor(trR + 0.10, trG + 0.08, trB + 0.06, alpha * 0.55)
  love.graphics.polygon("fill",
    x - trunkW * 0.45, baseY + 4,
    x - trunkW * 0.28, baseY - height * 0.9,
    x - trunkW * 0.05, baseY - height * 0.9,
    x - trunkW * 0.12, baseY + 4
  )
  -- Branches
  love.graphics.setColor(trR, trG, trB, alpha)
  love.graphics.setLineWidth(math.max(3, trunkW * 0.26))
  love.graphics.line(x - trunkW * 0.15, baseY - height * 0.72, x - canopyR * 0.55, baseY - height * 0.96)
  love.graphics.line(x + trunkW * 0.15, baseY - height * 0.78, x + canopyR * 0.52, baseY - height * 1.02)
  love.graphics.setLineWidth(1)

  -- Multi-layered lush foliage clusters (shadow -> mid -> sunlit highlight)
  local cy = baseY - height
  local clusters = {
    { dx = -canopyR * 0.62, dy = canopyR * 0.18, r = canopyR * 0.66 },
    { dx = canopyR * 0.62, dy = canopyR * 0.16, r = canopyR * 0.68 },
    { dx = -canopyR * 0.32, dy = -canopyR * 0.26, r = canopyR * 0.74 },
    { dx = canopyR * 0.34, dy = -canopyR * 0.24, r = canopyR * 0.72 },
    { dx = 0, dy = -canopyR * 0.44, r = canopyR * 0.76 },
    { dx = 0, dy = canopyR * 0.08, r = canopyR * 0.70 },
  }
  -- Shadow layer
  love.graphics.setColor(0.11 + depthTint * 0.08, 0.27 + depthTint * 0.10, 0.24 + depthTint * 0.10, alpha)
  for _, cl in ipairs(clusters) do
    love.graphics.circle("fill", x + cl.dx, cy + cl.dy + 5, cl.r)
  end
  -- Mid sage-emerald layer
  love.graphics.setColor(0.18 + depthTint * 0.08, 0.40 + depthTint * 0.08, 0.32 + depthTint * 0.08, alpha)
  for _, cl in ipairs(clusters) do
    love.graphics.circle("fill", x + cl.dx, cy + cl.dy, cl.r * 0.92)
  end
  -- Soft sunlit mint-gold rim highlights on upper puffs
  love.graphics.setColor(0.38 + depthTint * 0.06, 0.60 + depthTint * 0.04, 0.44 + depthTint * 0.04, alpha * 0.55)
  love.graphics.circle("fill", x - canopyR * 0.28, cy - canopyR * 0.42, canopyR * 0.46)
  love.graphics.circle("fill", x + canopyR * 0.26, cy - canopyR * 0.38, canopyR * 0.42)
  love.graphics.circle("fill", x, cy - canopyR * 0.58, canopyR * 0.44)
end

local function drawPillowyCloud(x, y, s)
  -- Solid opaque storybook cloud (zero overlapping alpha seams!)
  -- Soft shaded lower body
  love.graphics.setColor(0.32, 0.50, 0.48, 1.0)
  love.graphics.ellipse("fill", x, y + 6 * s, 36 * s, 10 * s)
  love.graphics.circle("fill", x - 22 * s, y + 4 * s, 13 * s)
  love.graphics.circle("fill", x + 22 * s, y + 4 * s, 13 * s)
  -- Smooth creamy-mint upper puffs
  love.graphics.setColor(0.42, 0.62, 0.58, 1.0)
  love.graphics.ellipse("fill", x, y + 2 * s, 32 * s, 10 * s)
  love.graphics.circle("fill", x - 20 * s, y + 1 * s, 12 * s)
  love.graphics.circle("fill", x + 20 * s, y + 1 * s, 12 * s)
  love.graphics.circle("fill", x - 6 * s, y - 6 * s, 16 * s)
  love.graphics.circle("fill", x + 10 * s, y - 4 * s, 13 * s)
end

local function drawFern(x, y, scale, dir)
  love.graphics.push()
  love.graphics.translate(x, y)
  love.graphics.scale(dir * scale, scale)
  love.graphics.setColor(0.18, 0.44, 0.28, 0.92)
  love.graphics.setLineWidth(2)
  love.graphics.line(0, 0, 18, -16)
  love.graphics.setLineWidth(1)
  for i = 1, 5 do
    local t = i / 5
    local fx = 18 * t
    local fy = -16 * t
    local r = (1.15 - t * 0.65) * 6
    love.graphics.ellipse("fill", fx - 3, fy - 2, r, r * 0.45)
    love.graphics.ellipse("fill", fx + 3, fy + 2, r, r * 0.45)
  end
  love.graphics.pop()
end

local function drawFairyDoor(x, y)
  -- Cozy little arched wooden fairy door nestled in the left tree trunk
  love.graphics.setColor(0.38, 0.24, 0.18, 0.95)
  love.graphics.arc("fill", x, y - 10, 10, math.pi, math.pi * 2)
  love.graphics.rectangle("fill", x - 10, y - 10, 20, 16)
  -- Warm glowing little round window
  love.graphics.setColor(1.00, 0.92, 0.54, 0.35)
  love.graphics.circle("fill", x, y - 10, 8)
  love.graphics.setColor(1.00, 0.95, 0.68, 0.95)
  love.graphics.circle("fill", x, y - 10, 4.2)
  -- Tiny brass doorknob
  love.graphics.setColor(1.00, 0.86, 0.36, 1)
  love.graphics.circle("fill", x + 5, y - 1, 1.8)
  -- Door frame
  love.graphics.setColor(0.22, 0.14, 0.14, 0.8)
  love.graphics.setLineWidth(1.5)
  love.graphics.arc("line", "open", x, y - 10, 10, math.pi, math.pi * 2)
  love.graphics.line(x - 10, y - 10, x - 10, y + 6)
  love.graphics.line(x + 10, y - 10, x + 10, y + 6)
  love.graphics.setLineWidth(1)
end

local function buildSkyGradient()
  local h = 64
  local imgData = love.image.newImageData(1, h)
  local stops = {
    { y = 0.00, r = 0.16, g = 0.32, b = 0.34 }, -- rich soft forest emerald
    { y = 0.36, r = 0.24, g = 0.44, b = 0.40 }, -- cozy woodland teal-sage
    { y = 0.70, r = 0.34, g = 0.54, b = 0.44 }, -- warm misty sage
    { y = 1.00, r = 0.40, g = 0.60, b = 0.44 }, -- sunlit moss
  }
  for y = 0, h - 1 do
    local t = y / (h - 1)
    local s1, s2 = stops[1], stops[#stops]
    for i = 1, #stops - 1 do
      if t >= stops[i].y and t <= stops[i + 1].y then
        s1, s2 = stops[i], stops[i + 1]
        break
      end
    end
    local f = (t - s1.y) / math.max(0.0001, s2.y - s1.y)
    imgData:setPixel(0, y,
      s1.r + (s2.r - s1.r) * f,
      s1.g + (s2.g - s1.g) * f,
      s1.b + (s2.b - s1.b) * f,
      1
    )
  end
  local img = love.graphics.newImage(imgData)
  img:setFilter("linear", "linear")
  return img
end

local function drawForestBackground()
  -- Cozy, eye-friendly enchanted forest emerald-to-sage gradient
  love.graphics.setColor(1, 1, 1, 1)
  if skyGradImage then
    love.graphics.draw(skyGradImage, 0, 0, 0, World.W, World.H / skyGradImage:getHeight())
  end

  -- Soft dappled sunbeams filtering diagonally through the upper forest canopy
  love.graphics.setColor(0.92, 0.98, 0.76, 0.055)
  love.graphics.polygon("fill", 120, 0, 200, 0, 310, World.H, 175, World.H)
  love.graphics.polygon("fill", 370, 0, 460, 0, 560, World.H, 435, World.H)

  -- Gentle pastel rainbow arching softly across the forest glade
  local rainbowColors = {
    { 1.00, 0.68, 0.80 },
    { 1.00, 0.84, 0.64 },
    { 1.00, 0.95, 0.66 },
    { 0.70, 0.94, 0.80 },
    { 0.68, 0.86, 1.00 },
    { 0.84, 0.74, 1.00 },
  }
  love.graphics.setLineWidth(8)
  for i, col in ipairs(rainbowColors) do
    love.graphics.setColor(col[1], col[2], col[3], 0.14)
    love.graphics.arc("line", "open", World.W * 0.5, World.H + 60, 345 - (i - 1) * 8, math.pi * 1.12, math.pi * 1.88)
  end
  love.graphics.setLineWidth(1)

  -- Pillowy multi-puff storybook clouds
  drawPillowyCloud(148, 84, 1.05)
  drawPillowyCloud(492, 74, 1.10)
  drawPillowyCloud(325, 114, 0.80)

  -- Distant misty woodland hills
  love.graphics.setColor(0.22, 0.40, 0.36, 0.72)
  love.graphics.ellipse("fill", 120, 412, 225, 92)
  love.graphics.ellipse("fill", 520, 408, 235, 96)
  love.graphics.ellipse("fill", 320, 420, 245, 78)

  -- Visible fairytale castle nestled on the far hill between the trees
  local sx, sy = 320, 354
  -- Pastel lavender-stone castle walls & towers
  love.graphics.setColor(0.62, 0.64, 0.78, 1.0)
  love.graphics.rectangle("fill", sx - 28, sy - 24, 56, 36, 3, 3)
  love.graphics.rectangle("fill", sx - 38, sy - 38, 16, 50, 2, 2)
  love.graphics.rectangle("fill", sx + 22, sy - 38, 16, 50, 2, 2)
  love.graphics.rectangle("fill", sx - 10, sy - 54, 20, 66, 2, 2)
  -- Soft rose-pink pointed fairy spires
  love.graphics.setColor(0.86, 0.54, 0.72, 1.0)
  love.graphics.polygon("fill", sx - 41, sy - 38, sx - 30, sy - 62, sx - 19, sy - 38)
  love.graphics.polygon("fill", sx + 19, sy - 38, sx + 30, sy - 62, sx + 41, sy - 38)
  love.graphics.polygon("fill", sx - 14, sy - 54, sx, sy - 84, sx + 14, sy - 54)
  -- Tiny golden flags on spires
  love.graphics.setColor(1.00, 0.88, 0.36, 1.0)
  love.graphics.polygon("fill", sx, sy - 84, sx + 8, sy - 81, sx, sy - 78)
  -- Arched gate & warm glowing windows
  love.graphics.setColor(0.36, 0.30, 0.44, 0.95)
  love.graphics.arc("fill", sx, sy + 2, 7, math.pi, math.pi * 2)
  love.graphics.rectangle("fill", sx - 7, sy + 2, 14, 10)
  love.graphics.setColor(1.00, 0.94, 0.62, 0.95)
  love.graphics.rectangle("fill", sx - 3, sy - 42, 6, 9, 3, 3)
  love.graphics.rectangle("fill", sx - 33, sy - 28, 5, 8, 2, 2)
  love.graphics.rectangle("fill", sx + 28, sy - 28, 5, 8, 2, 2)

  -- Distant background trees (soft misty)
  drawOrganicTree(145, 420, 155, 16, 46, 0.75)
  drawOrganicTree(248, 428, 132, 14, 38, 0.85)
  drawOrganicTree(398, 428, 138, 15, 40, 0.82)
  drawOrganicTree(505, 420, 162, 16, 48, 0.75)

  -- Framing foreground enchanted trees on left and right edges
  drawOrganicTree(36, 444, 238, 30, 74, 0.0)
  drawOrganicTree(604, 444, 248, 30, 76, 0.0)
  -- Cozy fairy door nestled in the left tree!
  drawFairyDoor(36, 426)

  -- Layered rolling mossy meadow hills
  love.graphics.setColor(0.24, 0.46, 0.34, 0.96)
  love.graphics.ellipse("fill", 140, World.H + 14, 265, 92)
  love.graphics.ellipse("fill", 505, World.H + 16, 270, 95)

  love.graphics.setColor(0.32, 0.56, 0.38, 1.0)
  love.graphics.ellipse("fill", 320, World.H + 24, 355, 78)

  -- Sparkling fairy pond in the bottom-center meadow with lily pads & water-lily
  love.graphics.setColor(0.30, 0.64, 0.68, 0.88)
  love.graphics.ellipse("fill", 320, World.H - 12, 118, 22)
  love.graphics.setColor(0.56, 0.84, 0.86, 0.45)
  love.graphics.ellipse("fill", 314, World.H - 15, 86, 12)
  -- Pond shimmer lines
  love.graphics.setColor(1, 1, 0.94, 0.45)
  love.graphics.ellipse("fill", 290, World.H - 14, 18, 2.2)
  love.graphics.ellipse("fill", 348, World.H - 10, 14, 2.0)
  -- Cute lily pads & pink water-lily
  love.graphics.setColor(0.26, 0.60, 0.36, 0.95)
  love.graphics.arc("fill", 268, World.H - 11, 11, 0.25, math.pi * 1.85)
  love.graphics.arc("fill", 374, World.H - 13, 9, 0.45, math.pi * 2.05)
  love.graphics.setColor(1.00, 0.74, 0.88, 1)
  love.graphics.circle("fill", 268, World.H - 13, 4.5)
  love.graphics.setColor(1.00, 0.92, 0.44, 1)
  love.graphics.circle("fill", 268, World.H - 13, 2.0)

  -- Ferns framing the mossy banks
  drawFern(148, World.H - 10, 1.1, 1)
  drawFern(492, World.H - 10, 1.1, -1)
  drawFern(20, World.H - 6, 0.95, 1)
  drawFern(620, World.H - 6, 0.95, -1)

  -- Soft grass tufts & tiny pastel wildflowers along the meadow
  love.graphics.setColor(0.22, 0.44, 0.30, 0.85)
  for _, g in ipairs(grassTufts) do
    love.graphics.polygon("fill", g.x - 3, g.y + 8, g.x, g.y - 5, g.x + 2, g.y + 8)
    love.graphics.polygon("fill", g.x + 2, g.y + 8, g.x + 6, g.y - 3, g.x + 6, g.y + 8)
  end
  for _, fl in ipairs(wildflowers) do
    local fc = fl.color
    love.graphics.setColor(fc[1], fc[2], fc[3], 0.92)
    love.graphics.circle("fill", fl.x, fl.y, 3.2)
    love.graphics.setColor(1, 0.98, 0.75, 0.95)
    love.graphics.circle("fill", fl.x, fl.y, 1.4)
  end

  -- Glowing enchanted mushrooms along the mossy banks
  drawGlowingMushroom(82, World.H - 22, 1.05, { 1.00, 0.58, 0.78 })
  drawGlowingMushroom(116, World.H - 15, 0.72, { 0.76, 0.72, 1.00 })
  drawGlowingMushroom(530, World.H - 20, 1.10, { 1.00, 0.76, 0.52 })
  drawGlowingMushroom(568, World.H - 14, 0.76, { 0.62, 0.94, 0.86 })

  -- Lush overhanging forest canopy corners at top-left & top-right
  love.graphics.setColor(0.12, 0.28, 0.26, 0.85)
  love.graphics.circle("fill", 12, 4, 52)
  love.graphics.circle("fill", 72, -10, 44)
  love.graphics.circle("fill", World.W - 12, 4, 52)
  love.graphics.circle("fill", World.W - 72, -10, 44)
  love.graphics.setColor(0.18, 0.38, 0.32, 0.70)
  love.graphics.circle("fill", 26, 12, 34)
  love.graphics.circle("fill", World.W - 26, 12, 34)

end

function Draw.load()
  skyGradImage = buildSkyGradient()

  grassTufts = {}
  wildflowers = {}
  math.randomseed(42)
  for i = 1, 40 do
    local gx = (i - 1) * 16 + math.random(-4, 4)
    if gx < 210 or gx > 430 then
      local gy = World.H - 18 - math.random(0, 24)
      table.insert(grassTufts, { x = gx, y = gy })
    end
  end
  local wildflowerColors = {
    { 1.00, 0.72, 0.86 },
    { 1.00, 0.92, 0.54 },
    { 0.82, 0.76, 1.00 },
  }
  for i = 1, 18 do
    local fx = 30 + (i - 1) * 34 + math.random(-10, 10)
    if fx < 205 or fx > 435 then
      local fy = World.H - 14 - math.random(4, 22)
      table.insert(wildflowers, {
        x = fx,
        y = fy,
        color = wildflowerColors[(i % #wildflowerColors) + 1],
      })
    end
  end
  math.randomseed(os.time())
end

local function drawHeart(x, y, s)
  love.graphics.circle("fill", x - s * 0.42, y - s * 0.2, s * 0.48)
  love.graphics.circle("fill", x + s * 0.42, y - s * 0.2, s * 0.48)
  love.graphics.polygon("fill",
    x - s * 0.86, y - s * 0.05,
    x + s * 0.86, y - s * 0.05,
    x, y + s * 0.92
  )
end

local function drawMiniCrown(x, y, s)
  love.graphics.setColor(1.00, 0.86, 0.30, 1)
  love.graphics.polygon("fill",
    x - s, y + s * 0.55,
    x - s * 1.05, y - s * 0.45,
    x - s * 0.45, y + s * 0.05,
    x, y - s * 0.72,
    x + s * 0.45, y + s * 0.05,
    x + s * 1.05, y - s * 0.45,
    x + s, y + s * 0.55
  )
  love.graphics.setColor(0.32, 0.16, 0.32, 0.9)
  love.graphics.setLineWidth(1.5)
  love.graphics.polygon("line",
    x - s, y + s * 0.55,
    x - s * 1.05, y - s * 0.45,
    x - s * 0.45, y + s * 0.05,
    x, y - s * 0.72,
    x + s * 0.45, y + s * 0.05,
    x + s * 1.05, y - s * 0.45,
    x + s, y + s * 0.55
  )
  love.graphics.setLineWidth(1)
  love.graphics.setColor(1.00, 0.42, 0.74, 1)
  love.graphics.circle("fill", x, y + s * 0.18, s * 0.22)
end

local function drawMiniUnicorn(x, y, s)
  love.graphics.setColor(1.00, 0.96, 0.99, 1)
  love.graphics.circle("fill", x, y + s * 0.12, s * 0.74)
  love.graphics.polygon("fill", x - s * 0.58, y - s * 0.25, x - s * 0.42, y - s * 0.84, x - s * 0.14, y - s * 0.42)
  love.graphics.polygon("fill", x + s * 0.58, y - s * 0.25, x + s * 0.42, y - s * 0.84, x + s * 0.14, y - s * 0.42)
  love.graphics.setColor(1.00, 0.58, 0.82, 1)
  love.graphics.circle("fill", x - s * 0.32, y - s * 0.44, s * 0.28)
  love.graphics.setColor(0.76, 0.72, 1.00, 1)
  love.graphics.circle("fill", x + s * 0.30, y - s * 0.44, s * 0.26)
  love.graphics.setColor(1.00, 0.88, 0.34, 1)
  love.graphics.polygon("fill", x - s * 0.16, y - s * 0.48, x, y - s * 1.18, x + s * 0.16, y - s * 0.48)
  love.graphics.setColor(1.00, 0.66, 0.78, 0.85)
  love.graphics.circle("fill", x - s * 0.40, y + s * 0.24, s * 0.16)
  love.graphics.circle("fill", x + s * 0.40, y + s * 0.24, s * 0.16)
  love.graphics.setColor(0.28, 0.14, 0.28, 1)
  love.graphics.circle("fill", x - s * 0.24, y + s * 0.08, s * 0.12)
  love.graphics.circle("fill", x + s * 0.24, y + s * 0.08, s * 0.12)
  love.graphics.setColor(1, 1, 1, 1)
  love.graphics.circle("fill", x - s * 0.27, y + s * 0.04, s * 0.05)
  love.graphics.circle("fill", x + s * 0.21, y + s * 0.04, s * 0.05)
end

local function drawMiniButterfly(x, y, s)
  local flap = 0.76 + 0.24 * math.sin(World.time * 18)
  love.graphics.setColor(1.00, 0.64, 0.86, 1)
  love.graphics.ellipse("fill", x - s * 0.52 * flap, y - s * 0.22, s * 0.56 * flap, s * 0.40)
  love.graphics.ellipse("fill", x + s * 0.52 * flap, y - s * 0.22, s * 0.56 * flap, s * 0.40)
  love.graphics.setColor(0.78, 0.74, 1.00, 1)
  love.graphics.ellipse("fill", x - s * 0.40 * flap, y + s * 0.34, s * 0.40 * flap, s * 0.32)
  love.graphics.ellipse("fill", x + s * 0.40 * flap, y + s * 0.34, s * 0.40 * flap, s * 0.32)
  love.graphics.setColor(0.32, 0.18, 0.34, 1)
  love.graphics.ellipse("fill", x, y + s * 0.06, s * 0.14, s * 0.48)
end

local function drawMiniCupcake(x, y, s)
  love.graphics.setColor(0.74, 0.88, 1.00, 1)
  love.graphics.polygon("fill", x - s * 0.62, y + s * 0.08, x + s * 0.62, y + s * 0.08, x + s * 0.44, y + s * 0.78, x - s * 0.44, y + s * 0.78)
  love.graphics.setColor(1.00, 0.62, 0.82, 1)
  love.graphics.circle("fill", x - s * 0.34, y, s * 0.38)
  love.graphics.circle("fill", x + s * 0.34, y, s * 0.38)
  love.graphics.circle("fill", x, y - s * 0.26, s * 0.44)
  love.graphics.setColor(1.00, 0.34, 0.48, 1)
  love.graphics.circle("fill", x, y - s * 0.72, s * 0.20)
  love.graphics.setColor(1, 1, 1, 0.85)
  love.graphics.circle("fill", x - s * 0.06, y - s * 0.78, s * 0.06)
end

local function drawMiniFlower(x, y, s)
  love.graphics.setColor(1.00, 0.74, 0.88, 1)
  for i = 0, 4 do
    local a = i * (math.pi * 2 / 5)
    love.graphics.circle("fill", x + math.cos(a) * s * 0.48, y + math.sin(a) * s * 0.48, s * 0.38)
  end
  love.graphics.setColor(1.00, 0.88, 0.36, 1)
  love.graphics.circle("fill", x, y, s * 0.34)
end

local function drawMiniCandy(x, y, s)
  -- Cute ruffled wrapper twists on both ends
  love.graphics.setColor(1.00, 0.84, 0.42, 1)
  love.graphics.polygon("fill", x - s * 0.48, y, x - s * 1.02, y - s * 0.44, x - s * 0.90, y, x - s * 1.02, y + s * 0.44)
  love.graphics.polygon("fill", x + s * 0.48, y, x + s * 1.02, y - s * 0.44, x + s * 0.90, y, x + s * 1.02, y + s * 0.44)
  -- Plump round pastel-pink candy center
  love.graphics.setColor(1.00, 0.44, 0.74, 1)
  love.graphics.circle("fill", x, y, s * 0.56)
  -- Diagonal white peppermint stripes
  love.graphics.setColor(1, 0.96, 0.99, 0.92)
  love.graphics.setLineWidth(math.max(2, s * 0.16))
  love.graphics.line(x - s * 0.30, y - s * 0.42, x + s * 0.08, y + s * 0.48)
  love.graphics.line(x + s * 0.02, y - s * 0.48, x + s * 0.36, y + s * 0.36)
  love.graphics.setLineWidth(1)
  -- Glossy shine & soft outline
  love.graphics.setColor(0.36, 0.16, 0.32, 0.55)
  love.graphics.setLineWidth(1.4)
  love.graphics.circle("line", x, y, s * 0.56)
  love.graphics.setLineWidth(1)
  love.graphics.setColor(1, 1, 1, 0.85)
  love.graphics.ellipse("fill", x - s * 0.20, y - s * 0.22, s * 0.18, s * 0.09)
end

local function drawMiniDonut(x, y, s)
  -- Golden baked donut ring
  love.graphics.setColor(0.92, 0.72, 0.44, 1)
  love.graphics.circle("fill", x, y, s * 0.76)
  -- Pink strawberry frosting
  love.graphics.setColor(1.00, 0.56, 0.80, 1)
  love.graphics.circle("fill", x, y - s * 0.04, s * 0.66)
  -- Donut hole
  love.graphics.setColor(0.24, 0.44, 0.40, 1)
  love.graphics.circle("fill", x, y, s * 0.26)
  -- Colorful sprinkles
  love.graphics.setColor(1.00, 0.92, 0.36, 1)
  love.graphics.rectangle("fill", x - s * 0.42, y - s * 0.34, s * 0.22, s * 0.10, 1, 1)
  love.graphics.setColor(0.58, 0.92, 1.00, 1)
  love.graphics.rectangle("fill", x + s * 0.18, y - s * 0.40, s * 0.22, s * 0.10, 1, 1)
  love.graphics.setColor(0.64, 0.96, 0.74, 1)
  love.graphics.rectangle("fill", x - s * 0.36, y + s * 0.26, s * 0.22, s * 0.10, 1, 1)
  love.graphics.setColor(1, 1, 1, 0.9)
  love.graphics.rectangle("fill", x + s * 0.22, y + s * 0.24, s * 0.22, s * 0.10, 1, 1)
end

local function drawMiniTaco(x, y, s)
  -- Crisp green lettuce & red tomato peeking out the top
  love.graphics.setColor(0.46, 0.86, 0.48, 1)
  love.graphics.circle("fill", x - s * 0.44, y - s * 0.14, s * 0.30)
  love.graphics.circle("fill", x, y - s * 0.28, s * 0.32)
  love.graphics.circle("fill", x + s * 0.44, y - s * 0.14, s * 0.30)
  love.graphics.setColor(0.98, 0.36, 0.36, 1)
  love.graphics.circle("fill", x - s * 0.24, y - s * 0.24, s * 0.16)
  love.graphics.circle("fill", x + s * 0.26, y - s * 0.20, s * 0.16)
  -- Golden folded taco shell (semi-circle)
  love.graphics.setColor(0.98, 0.80, 0.38, 1)
  love.graphics.arc("fill", x, y + s * 0.36, s * 0.84, math.pi, math.pi * 2)
  -- Little toasted tortilla spots
  love.graphics.setColor(0.84, 0.60, 0.22, 0.75)
  love.graphics.circle("fill", x - s * 0.36, y + s * 0.12, s * 0.08)
  love.graphics.circle("fill", x + s * 0.18, y + s * 0.04, s * 0.09)
  love.graphics.circle("fill", x + s * 0.46, y + s * 0.22, s * 0.07)
  love.graphics.circle("fill", x - s * 0.08, y + s * 0.22, s * 0.07)
end

local function drawMiniDoggy(x, y, s)
  -- Floppy warm-brown puppy ears
  love.graphics.setColor(0.66, 0.44, 0.28, 1)
  love.graphics.ellipse("fill", x - s * 0.64, y + s * 0.04, s * 0.28, s * 0.52)
  love.graphics.ellipse("fill", x + s * 0.64, y + s * 0.04, s * 0.28, s * 0.52)
  -- Soft golden-tan puppy head
  love.graphics.setColor(0.96, 0.82, 0.60, 1)
  love.graphics.circle("fill", x, y + s * 0.06, s * 0.66)
  -- Cream muzzle
  love.graphics.setColor(1.00, 0.95, 0.86, 1)
  love.graphics.ellipse("fill", x, y + s * 0.26, s * 0.36, s * 0.26)
  -- Cute dark nose & tongue
  love.graphics.setColor(0.28, 0.16, 0.14, 1)
  love.graphics.ellipse("fill", x, y + s * 0.18, s * 0.14, s * 0.10)
  love.graphics.setColor(1.00, 0.52, 0.66, 1)
  love.graphics.circle("fill", x, y + s * 0.38, s * 0.11)
  -- Rosy cheeks & glossy eyes
  love.graphics.setColor(1.00, 0.64, 0.74, 0.75)
  love.graphics.circle("fill", x - s * 0.40, y + s * 0.20, s * 0.14)
  love.graphics.circle("fill", x + s * 0.40, y + s * 0.20, s * 0.14)
  love.graphics.setColor(0.24, 0.14, 0.14, 1)
  love.graphics.circle("fill", x - s * 0.24, y - s * 0.04, s * 0.12)
  love.graphics.circle("fill", x + s * 0.24, y - s * 0.04, s * 0.12)
  love.graphics.setColor(1, 1, 1, 1)
  love.graphics.circle("fill", x - s * 0.27, y - s * 0.08, s * 0.05)
  love.graphics.circle("fill", x + s * 0.21, y - s * 0.08, s * 0.05)
end

local function drawMiniRainbow(x, y, s)
  local cols = {
    { 1.00, 0.52, 0.68 },
    { 1.00, 0.84, 0.44 },
    { 0.58, 0.92, 0.72 },
    { 0.60, 0.84, 1.00 },
  }
  love.graphics.setLineWidth(math.max(2.5, s * 0.20))
  for i, col in ipairs(cols) do
    love.graphics.setColor(col[1], col[2], col[3], 1)
    love.graphics.arc("line", "open", x, y + s * 0.35, s * (0.95 - (i - 1) * 0.18), math.pi, math.pi * 2)
  end
  love.graphics.setLineWidth(1)
  -- Cute little clouds at ends
  love.graphics.setColor(1, 0.98, 1, 0.95)
  love.graphics.circle("fill", x - s * 0.72, y + s * 0.38, s * 0.28)
  love.graphics.circle("fill", x + s * 0.72, y + s * 0.38, s * 0.28)
end

local function drawMiniKitty(x, y, s)
  love.graphics.setColor(1.00, 0.95, 0.97, 1)
  love.graphics.circle("fill", x, y + s * 0.10, s * 0.68)
  -- Cat ears
  love.graphics.polygon("fill", x - s * 0.62, y - s * 0.18, x - s * 0.50, y - s * 0.82, x - s * 0.12, y - s * 0.48)
  love.graphics.polygon("fill", x + s * 0.62, y - s * 0.18, x + s * 0.50, y - s * 0.82, x + s * 0.12, y - s * 0.48)
  love.graphics.setColor(1.00, 0.68, 0.82, 1)
  love.graphics.polygon("fill", x - s * 0.50, y - s * 0.26, x - s * 0.44, y - s * 0.64, x - s * 0.22, y - s * 0.44)
  love.graphics.polygon("fill", x + s * 0.50, y - s * 0.26, x + s * 0.44, y - s * 0.64, x + s * 0.22, y - s * 0.44)
  -- Eyes & nose
  love.graphics.setColor(0.28, 0.14, 0.28, 1)
  love.graphics.circle("fill", x - s * 0.24, y + s * 0.08, s * 0.11)
  love.graphics.circle("fill", x + s * 0.24, y + s * 0.08, s * 0.11)
  love.graphics.setColor(1.00, 0.52, 0.72, 1)
  love.graphics.circle("fill", x, y + s * 0.22, s * 0.09)
end

local function drawSurpriseIcon(kind, x, y, s, rot)
  love.graphics.push()
  love.graphics.translate(x, y)
  love.graphics.rotate(rot or 0)
  if kind == "star" then
    love.graphics.setColor(1.00, 0.90, 0.34, 1)
    drawStar(0, 0, s, s * 0.45, -math.pi / 2)
    love.graphics.setColor(1, 1, 1, 0.75)
    drawStar(-s * 0.12, -s * 0.12, s * 0.38, s * 0.17, -math.pi / 2)
  elseif kind == "heart" then
    love.graphics.setColor(1.00, 0.48, 0.74, 1)
    drawHeart(0, 0, s * 0.88)
    love.graphics.setColor(1, 1, 1, 0.68)
    love.graphics.circle("fill", -s * 0.30, -s * 0.24, s * 0.18)
  elseif kind == "crown" then
    drawMiniCrown(0, 0, s * 0.88)
  elseif kind == "unicorn" then
    drawMiniUnicorn(0, 0, s * 0.98)
  elseif kind == "butterfly" then
    drawMiniButterfly(0, 0, s * 0.98)
  elseif kind == "cupcake" then
    drawMiniCupcake(0, 0, s * 0.95)
  elseif kind == "flower" then
    drawMiniFlower(0, 0, s * 0.95)
  elseif kind == "candy" then
    drawMiniCandy(0, 0, s * 0.98)
  elseif kind == "donut" then
    drawMiniDonut(0, 0, s * 0.95)
  elseif kind == "taco" then
    drawMiniTaco(0, 0, s * 0.98)
  elseif kind == "doggy" then
    drawMiniDoggy(0, 0, s * 0.98)
  elseif kind == "rainbow" then
    drawMiniRainbow(0, 0, s * 0.98)
  elseif kind == "kitty" then
    drawMiniKitty(0, 0, s * 0.98)
  end
  love.graphics.pop()
end

-- Opaque, glossy, pearlescent pastel mystery bubbles (contents hidden until popped!)
local function drawBubble(b)
  local wobble = 1 + math.sin(World.time * 3.2 + b.wobblePhase) * 0.035
  local rx = b.r * wobble
  local ry = b.r / wobble

  -- Soft rainbow aura for mega-bubbles
  if b.isMega then
    local hue = World.time * 2.4 + b.hueShift
    love.graphics.setColor(
      0.78 + 0.22 * math.sin(hue),
      0.78 + 0.22 * math.sin(hue + 2.1),
      0.78 + 0.22 * math.sin(hue + 4.2),
      0.34
    )
    love.graphics.ellipse("fill", b.x, b.y, rx + 8, ry + 8)
  end

  -- Opaque pearlescent base fill
  local c = b.color
  love.graphics.setColor(c[1], c[2], c[3], 0.95)
  love.graphics.ellipse("fill", b.x, b.y, rx, ry)

  -- Soft inner creamy highlight gradient (gives plump 3D sphere look)
  love.graphics.setColor(
    math.min(1, c[1] + 0.14),
    math.min(1, c[2] + 0.14),
    math.min(1, c[3] + 0.14),
    0.85
  )
  love.graphics.ellipse("fill", b.x - rx * 0.14, b.y - ry * 0.14, rx * 0.72, ry * 0.72)

  -- Subtle iridescent rainbow sheen on lower-right
  local hue = World.time * 1.8 + b.hueShift
  love.graphics.setColor(
    0.82 + 0.18 * math.sin(hue),
    0.82 + 0.18 * math.sin(hue + 2.09),
    0.88 + 0.12 * math.sin(hue + 4.18),
    0.45
  )
  love.graphics.ellipse("fill", b.x + rx * 0.24, b.y + ry * 0.28, rx * 0.44, ry * 0.26)

  -- Crisp pastel-white rim & soft dark-plum storybook outline
  love.graphics.setColor(0.34, 0.20, 0.36, 0.42)
  love.graphics.setLineWidth(2.6)
  love.graphics.ellipse("line", b.x, b.y, rx + 0.8, ry + 0.8)

  if b.isMega then
    love.graphics.setColor(
      0.84 + 0.16 * math.sin(hue * 1.4),
      0.84 + 0.16 * math.sin(hue * 1.4 + 2.09),
      0.84 + 0.16 * math.sin(hue * 1.4 + 4.18),
      0.98
    )
    love.graphics.setLineWidth(2.8)
  else
    love.graphics.setColor(1.0, 0.98, 1.0, 0.92)
    love.graphics.setLineWidth(2.0)
  end
  love.graphics.ellipse("line", b.x, b.y, rx - 0.8, ry - 0.8)
  love.graphics.setLineWidth(1)

  -- Crisp glossy white specular highlights
  love.graphics.setColor(1, 1, 1, 0.92)
  love.graphics.ellipse("fill", b.x - rx * 0.34, b.y - ry * 0.36, rx * 0.24, ry * 0.13)
  love.graphics.circle("fill", b.x - rx * 0.12, b.y - ry * 0.56, rx * 0.08)
end

-- Refined kawaii storybook Fairy Princess model with flight tilt, curved wings & wand flourish
local function drawFairyPrincess()
  local f = World.fairy
  local bob = math.sin(f.bobPhase) * 4.0
  local x, y = f.x, f.y + bob
  local dir = f.facing
  local wingFlap = math.sin(World.time * 17) * 0.25
  local tilt = f.tilt or 0
  local speedFrac = math.min(1, math.abs(f.vx) / 240)
  local outlineR, outlineG, outlineB = 0.30, 0.16, 0.34

  -- Expressive 3-phase wand swing flourish: wind-up -> snappy sweep -> settle
  local wandAngle = -0.30
  local swingProgress = 0
  if f.wandTimer > 0 then
    swingProgress = 1 - (f.wandTimer / 0.34)
    if swingProgress < 0.22 then
      -- Quick wind-up back
      wandAngle = -0.30 - (swingProgress / 0.22) * 0.55
    elseif swingProgress < 0.68 then
      -- Snappy forward-downward flourish sweep
      local t = (swingProgress - 0.22) / 0.46
      wandAngle = -0.85 + t * 1.95
    else
      -- Smooth settle back
      local t = (swingProgress - 0.68) / 0.32
      wandAngle = 1.10 - t * 1.40
    end
  end

  love.graphics.push()
  love.graphics.translate(x, y)
  love.graphics.scale(dir * 1.12, 1.12)
  -- Lean forward naturally in direction of flight!
  love.graphics.rotate(tilt)

  -- Smooth, curved butterfly-fairy wings (layered organic ellipses, no angular polygons)
  love.graphics.push()
  love.graphics.translate(-6, -1)
  love.graphics.rotate(-0.18 + wingFlap)
  -- Upper wing: smooth tilted rounded teardrop
  love.graphics.push()
  love.graphics.translate(-15, -10)
  love.graphics.rotate(0.42)
  love.graphics.setColor(0.76, 0.94, 1.00, 0.72)
  love.graphics.ellipse("fill", 0, 0, 17, 9.5)
  love.graphics.setColor(1.00, 0.90, 0.98, 0.55)
  love.graphics.ellipse("fill", 2, 0.5, 11, 5.5)
  love.graphics.setColor(1, 1, 1, 0.88)
  love.graphics.setLineWidth(1.3)
  love.graphics.ellipse("line", 0, 0, 17, 9.5)
  -- Delicate wing vein
  love.graphics.setColor(1, 1, 1, 0.50)
  love.graphics.setLineWidth(1.0)
  love.graphics.line(10, 0, -10, -2)
  love.graphics.pop()
  -- Lower wing: dainty curved oval
  love.graphics.push()
  love.graphics.translate(-12, 6)
  love.graphics.rotate(-0.48)
  love.graphics.setColor(0.92, 0.82, 1.00, 0.68)
  love.graphics.ellipse("fill", 0, 0, 12.5, 7.2)
  love.graphics.setColor(1.00, 0.94, 1.00, 0.50)
  love.graphics.ellipse("fill", 1.5, 0, 7.5, 4.0)
  love.graphics.setColor(1, 1, 1, 0.85)
  love.graphics.setLineWidth(1.2)
  love.graphics.ellipse("line", 0, 0, 12.5, 7.2)
  love.graphics.pop()
  love.graphics.setLineWidth(1)
  love.graphics.pop()

  -- Flowing wavy dark hair behind shoulders
  love.graphics.setColor(0.16, 0.12, 0.14, 1)
  love.graphics.ellipse("fill", -9, -4, 11, 15)
  love.graphics.ellipse("fill", -12, 8, 7.5, 9)
  love.graphics.circle("fill", 0, -13, 14.5)
  love.graphics.setColor(outlineR, outlineG, outlineB, 0.45)
  love.graphics.setLineWidth(1.3)
  love.graphics.arc("line", "open", -9, -4, 13, math.pi * 0.55, math.pi * 1.45)
  love.graphics.setLineWidth(1)

  -- Dainty back arm (warm tan skin)
  love.graphics.setColor(0.84, 0.62, 0.46, 1)
  love.graphics.setLineWidth(3.4)
  love.graphics.line(-6, 5, -13, 12)
  love.graphics.setLineWidth(1)
  love.graphics.circle("fill", -13, 12, 2.2)

  -- Cute legs & pointed fairy slippers (sweep backwards gracefully when flying!)
  local legBack = speedFrac * 10
  local legLift = speedFrac * 3.5
  love.graphics.setColor(0.84, 0.62, 0.46, 1)
  love.graphics.setLineWidth(3.4)
  love.graphics.line(-4, 21, -5 - legBack, 29 - legLift)
  love.graphics.line(4, 21, 5 - legBack * 0.75, 29 - legLift * 0.4)
  love.graphics.setLineWidth(1)
  love.graphics.setColor(1.00, 0.46, 0.74, 1)
  love.graphics.ellipse("fill", -4.5 - legBack, 30 - legLift, 3.8, 2.2)
  love.graphics.ellipse("fill", 5.5 - legBack * 0.75, 30 - legLift * 0.4, 3.8, 2.2)

  -- Layered pastel fairy petal dress
  love.graphics.setColor(0.96, 0.72, 0.92, 1)
  love.graphics.polygon("fill", -7, 8, 7, 8, 16, 23, 0, 25, -16, 23)
  love.graphics.setColor(1.00, 0.52, 0.78, 1)
  love.graphics.polygon("fill", -6, 1, 6, 1, 7.5, 9, -7.5, 9)
  love.graphics.setColor(1.00, 0.58, 0.82, 1)
  love.graphics.polygon("fill", -7.5, 9, -2, 9, -6, 22, -14, 19)
  love.graphics.polygon("fill", -3, 9, 3, 9, 0, 24)
  love.graphics.polygon("fill", 2, 9, 7.5, 9, 14, 19, 6, 22)
  love.graphics.setColor(1.00, 0.88, 0.36, 1)
  love.graphics.rectangle("fill", -7.5, 7.5, 15, 2.8, 1.4, 1.4)
  love.graphics.setColor(1.00, 0.94, 0.72, 1)
  love.graphics.circle("fill", 0, 4.5, 2.0)

  -- Neck & Head (warm tan skin)
  love.graphics.setColor(0.84, 0.62, 0.46, 1)
  love.graphics.rectangle("fill", -2.5, -2, 5, 4, 2, 2)
  love.graphics.circle("fill", 0, -12, 12.2)
  love.graphics.setColor(outlineR, outlineG, outlineB, 0.45)
  love.graphics.setLineWidth(1.2)
  love.graphics.circle("line", 0, -12, 12.2)
  love.graphics.setLineWidth(1)

  -- Sweeping parted dark bangs
  love.graphics.setColor(0.18, 0.13, 0.15, 1)
  love.graphics.ellipse("fill", -5.5, -19.5, 8.2, 5.2)
  love.graphics.ellipse("fill", 5.5, -19.5, 7.2, 4.8)
  love.graphics.ellipse("fill", -10.5, -12, 3.8, 7.2)
  love.graphics.setColor(0.36, 0.28, 0.30, 0.65)
  love.graphics.ellipse("fill", -4, -21, 4.5, 1.8)
  love.graphics.ellipse("fill", 4.5, -21, 3.5, 1.6)

  -- Tiny jeweled golden crown
  drawMiniCrown(0, -27, 6.8)

  -- Soft rosy cheeks
  love.graphics.setColor(1.00, 0.58, 0.72, 0.65)
  love.graphics.ellipse("fill", -6.2, -8.5, 3.2, 2.0)
  love.graphics.ellipse("fill", 7.2, -8.5, 3.2, 2.0)

  -- Expressive glossy eyes with dainty eyelashes
  if f.happyTimer > 0 or World.state == "win" then
    love.graphics.setColor(outlineR, outlineG, outlineB, 1)
    love.graphics.setLineWidth(1.8)
    love.graphics.arc("line", "open", -3.2, -11, 3.0, math.pi * 1.1, math.pi * 1.9)
    love.graphics.arc("line", "open", 5.2, -11, 3.0, math.pi * 1.1, math.pi * 1.9)
    love.graphics.setLineWidth(1)
  else
    love.graphics.setColor(outlineR, outlineG, outlineB, 1)
    love.graphics.ellipse("fill", -3.2, -11.2, 2.3, 2.8)
    love.graphics.ellipse("fill", 5.2, -11.2, 2.3, 2.8)
    love.graphics.setLineWidth(1.2)
    love.graphics.line(-5.4, -12.6, -6.8, -13.6)
    love.graphics.line(7.4, -12.6, 8.8, -13.6)
    love.graphics.setLineWidth(1)
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.circle("fill", -3.9, -12.2, 1.0)
    love.graphics.circle("fill", 4.5, -12.2, 1.0)
    love.graphics.circle("fill", -2.5, -10.2, 0.55)
    love.graphics.circle("fill", 5.9, -10.2, 0.55)
  end

  -- Sweet delicate smile
  love.graphics.setColor(0.60, 0.22, 0.38, 1)
  love.graphics.setLineWidth(1.4)
  love.graphics.arc("line", "open", 1.2, -8.2, 2.6, 0.15, math.pi - 0.15)
  love.graphics.setLineWidth(1)

  -- Glowing golden magic swing arc during the flourish
  if f.wandTimer > 0 and swingProgress >= 0.18 and swingProgress <= 0.78 then
    local arcAlpha = math.sin(((swingProgress - 0.18) / 0.60) * math.pi) * 0.85
    love.graphics.setColor(1.00, 0.94, 0.52, arcAlpha)
    love.graphics.setLineWidth(4.0)
    love.graphics.arc("line", "open", 6, 4, 29, -1.35, 0.55)
    love.graphics.setColor(1.00, 0.76, 0.92, arcAlpha * 0.7)
    love.graphics.setLineWidth(2.2)
    love.graphics.arc("line", "open", 6, 4, 24, -1.25, 0.45)
    love.graphics.setLineWidth(1)
  end

  -- Front arm + hand holding Magic Star Wand
  love.graphics.push()
  love.graphics.translate(6, 4)
  love.graphics.rotate(wandAngle)
  love.graphics.setColor(1.00, 0.68, 0.86, 1)
  love.graphics.circle("fill", 0, 0, 3.8)
  love.graphics.setColor(0.84, 0.62, 0.46, 1)
  love.graphics.setLineWidth(3.4)
  love.graphics.line(1, 0, 9, -4)
  love.graphics.setLineWidth(1)
  love.graphics.circle("fill", 9.5, -4.2, 2.3)
  love.graphics.setColor(1.00, 0.82, 0.92, 1)
  love.graphics.setLineWidth(2.6)
  love.graphics.line(9.5, -4.2, 21, -14)
  love.graphics.setLineWidth(1)
  local pulse = 1 + math.sin(World.time * 7) * 0.12
  love.graphics.setColor(1.00, 0.94, 0.56, 0.36)
  love.graphics.circle("fill", 22, -15, 9.5 * pulse)
  love.graphics.setColor(1.00, 0.88, 0.30, 1)
  drawStar(22, -15, 7.8 * pulse, 3.5 * pulse, World.time * 1.8)
  love.graphics.setColor(1, 1, 1, 0.88)
  drawStar(22, -15, 3.6 * pulse, 1.6 * pulse, World.time * 1.8)
  love.graphics.pop()

  love.graphics.pop()
end

local function drawProgressBar()
  local count = World.GOAL
  local spacing = 28
  local startX = World.W * 0.5 - ((count - 1) * spacing) * 0.5
  local y = 26

  love.graphics.setColor(0.10, 0.22, 0.22, 0.52)
  love.graphics.rectangle("fill", startX - 20, y - 14, (count - 1) * spacing + 40, 28, 14, 14)

  for i = 1, count do
    local px = startX + (i - 1) * spacing
    if i <= World.popped then
      love.graphics.setColor(1.00, 0.90, 0.42, 0.42)
      love.graphics.circle("fill", px, y, 11)
      love.graphics.setColor(1.00, 0.88, 0.32, 1)
      drawStar(px, y, 9.5, 4.3, -math.pi / 2)
      love.graphics.setColor(1, 1, 1, 0.85)
      love.graphics.circle("fill", px - 2, y - 2, 2.0)
    else
      love.graphics.setColor(1.0, 0.92, 0.98, 0.32)
      love.graphics.circle("fill", px, y, 8)
      love.graphics.setColor(1.0, 0.95, 1.0, 0.78)
      love.graphics.setLineWidth(1.5)
      love.graphics.circle("line", px, y, 8)
      love.graphics.setLineWidth(1)
      love.graphics.setColor(1, 1, 1, 0.80)
      love.graphics.circle("fill", px - 2.5, y - 2.5, 2)
    end
  end
end

function Draw.render()
  drawForestBackground()

  -- Warm glowing forest fireflies
  for _, ff in ipairs(World.fireflies) do
    local a = 0.25 + 0.55 * (0.5 + 0.5 * math.sin(World.time * ff.speed + ff.phase))
    love.graphics.setColor(1.00, 0.94, 0.56, a * 0.35)
    love.graphics.circle("fill", ff.x, ff.y, ff.size * 2.8)
    love.graphics.setColor(1.00, 0.98, 0.74, a)
    love.graphics.circle("fill", ff.x, ff.y, ff.size)
  end

  -- Wand sparkle waves
  for _, w in ipairs(World.wandWaves) do
    local t = w.life / w.maxLife
    local r = w.r + (w.maxR - w.r) * (1 - (1 - t) * (1 - t))
    local alpha = (1 - t) * 0.80
    love.graphics.setColor(1.0, 0.92, 0.52, alpha)
    love.graphics.setLineWidth(4.5 * (1 - t) + 1)
    love.graphics.circle("line", w.x, w.y, r)
    love.graphics.setColor(1.0, 0.74, 0.92, alpha * 0.7)
    love.graphics.circle("line", w.x, w.y, r * 0.78)
    love.graphics.setLineWidth(1)
  end

  -- Opaque mystery bubbles
  for _, b in ipairs(World.bubbles) do
    drawBubble(b)
  end

  -- Pop rings
  for _, r in ipairs(World.popRings) do
    local t = r.life / r.maxLife
    local rad = r.r + (r.maxR - r.r) * (1 - (1 - t) * (1 - t))
    local alpha = (1 - t) * 0.88
    if r.rainbow then
      love.graphics.setColor(1.0, 0.86, 0.52, alpha)
    else
      love.graphics.setColor(r.color[1], r.color[2], r.color[3], alpha)
    end
    love.graphics.setLineWidth(3.5 * (1 - t) + 1)
    love.graphics.circle("line", r.x, r.y, rad)
    love.graphics.setLineWidth(1)
  end

  -- Released real items (or intro showcase items) — full brightness until they float off-screen!
  for _, s in ipairs(World.surprises) do
    local popIn = math.min(1, s.life / 0.25)
    local sc = (s.tier == "special" and 1.32 or 1.12) * (0.4 + 0.6 * popIn)
    love.graphics.setColor(1, 1, 1, 1)
    drawSurpriseIcon(s.kind, s.x, s.y, 17 * sc, math.sin(World.time * 2.2 + s.phase) * 0.14)
  end

  -- Fairy Princess
  drawFairyPrincess()

  -- Sparkle particles
  for _, p in ipairs(World.particles) do
    local t = p.life / p.maxLife
    local alpha = 1 - t
    love.graphics.setColor(p.color[1], p.color[2], p.color[3], alpha)
    if p.isStar then
      drawStar(p.x, p.y, p.size * (1 - t * 0.3), p.size * 0.45 * (1 - t * 0.3), p.life * 4)
    else
      love.graphics.circle("fill", p.x, p.y, p.size * (1 - t * 0.4))
    end
  end

  -- Win petals
  if World.state == "win" then
    for _, c in ipairs(World.petals) do
      love.graphics.push()
      love.graphics.translate(c.x, c.y)
      love.graphics.rotate(c.rot)
      love.graphics.setColor(c.color[1], c.color[2], c.color[3], 0.95)
      love.graphics.ellipse("fill", 0, 0, c.w * 0.6, c.h * 0.5)
      love.graphics.pop()
    end
  end

  if World.state ~= "intro" then
    drawProgressBar()
  end
end

return Draw
