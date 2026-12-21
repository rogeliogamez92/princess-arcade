-- draw.lua: Cozy golden-hour storybook meadow, 3 trails, detailed princess-on-pony,
-- high-contrast glowing carrots, cover-art flower fences & hedges, HUD, intro & win dance

local World = require("world")

local Draw = {}

local function drawStar(x, y, r, rot)
  -- Draw 5 clean triangles from center (LÖVE2D polygon("fill") requires convex polygons)
  local innerR = r * 0.44
  for i = 0, 4 do
    local a0 = (rot or 0) + (i * 2) * math.pi / 5 - math.pi / 2
    local a1 = (rot or 0) + (i * 2 + 1) * math.pi / 5 - math.pi / 2
    local aPrev = (rot or 0) + (i * 2 - 1) * math.pi / 5 - math.pi / 2
    love.graphics.polygon("fill",
      x, y,
      x + math.cos(aPrev) * innerR, y + math.sin(aPrev) * innerR,
      x + math.cos(a0) * r, y + math.sin(a0) * r,
      x + math.cos(a1) * innerR, y + math.sin(a1) * innerR
    )
  end
end

local function drawAButtonPrompt(x, y, pulse)
  local r = 13 * pulse
  -- Soft outer glow
  love.graphics.setColor(1.00, 0.92, 0.56, 0.45)
  love.graphics.circle("fill", x, y, r + 4)
  -- Black circular button body
  love.graphics.setColor(0.10, 0.10, 0.13, 0.96)
  love.graphics.circle("fill", x, y, r)
  -- Crisp light rim
  love.graphics.setColor(0.88, 0.88, 0.92, 0.90)
  love.graphics.setLineWidth(1.8)
  love.graphics.circle("line", x, y, r)
  -- Bold red "A" drawn with clean vector strokes (always centered & crisp)
  love.graphics.setColor(0.96, 0.22, 0.26, 1.0)
  love.graphics.setLineWidth(2.6 * pulse)
  local h = 6.5 * pulse
  local w = 5.0 * pulse
  love.graphics.line(x - w, y + h, x, y - h, x + w, y + h)
  love.graphics.line(x - w * 0.62, y + h * 0.25, x + w * 0.62, y + h * 0.25)
end

local function drawLaneArrowPrompt(x, y, lane, pulse)
  local function drawArrow(ax, ay, dir)
    love.graphics.setColor(1.00, 0.92, 0.56, 0.45)
    love.graphics.circle("fill", ax, ay, 15 * pulse)
    love.graphics.setColor(0.22, 0.14, 0.28, 0.92)
    love.graphics.circle("fill", ax, ay, 12 * pulse)
    love.graphics.setColor(1.00, 0.88, 0.36, 1.0)
    local s = 6.5 * pulse
    if dir < 0 then
      love.graphics.polygon("fill", ax, ay - s, ax - s, ay + s * 0.6, ax + s, ay + s * 0.6)
    else
      love.graphics.polygon("fill", ax, ay + s, ax - s, ay - s * 0.6, ax + s, ay - s * 0.6)
    end
  end

  if lane == 1 then
    drawArrow(x, y + 6, 1)
  elseif lane == 3 then
    drawArrow(x, y - 6, -1)
  else
    drawArrow(x, y - 16, -1)
    drawArrow(x, y + 14, 1)
  end
end

local function drawFlower(x, y, r, petalColor)
  love.graphics.setColor(petalColor[1], petalColor[2], petalColor[3], petalColor[4] or 1)
  for i = 0, 4 do
    local a = i * (math.pi * 2 / 5)
    love.graphics.circle("fill", x + math.cos(a) * r * 0.65, y + math.sin(a) * r * 0.65, r * 0.52)
  end
  love.graphics.setColor(1.00, 0.90, 0.36, petalColor[4] or 1)
  love.graphics.circle("fill", x, y, r * 0.42)
end

local function drawCarrot(x, y, scale, rot, golden, alpha, withGlow)
  local a = alpha or 1
  local sc = scale or 1

  -- Soft contrasting aura + ground shadow so carrots pop clearly against the trail
  if withGlow then
    if golden then
      love.graphics.setColor(1.00, 0.92, 0.36, 0.32 * a)
      love.graphics.circle("fill", x, y, 22 * sc)
      love.graphics.setColor(1.00, 0.96, 0.68, 0.24 * a)
      love.graphics.circle("fill", x, y, 15 * sc)
    else
      love.graphics.setColor(1.00, 0.96, 0.80, 0.26 * a)
      love.graphics.circle("fill", x, y, 18 * sc)
    end
  end

  love.graphics.push()
  love.graphics.translate(x, y)
  love.graphics.rotate(rot or 0)
  love.graphics.scale(sc, sc)

  -- Lush multi-leaf emerald green top with dark-green outline
  local leaves = {
    { ang = -0.58, ox = -4, oy = -14, rx = 3.8, ry = 8.5 },
    { ang = 0.00,  ox = 0,  oy = -16, rx = 4.2, ry = 9.5 },
    { ang = 0.58,  ox = 4,  oy = -14, rx = 3.8, ry = 8.5 },
  }
  for _, lf in ipairs(leaves) do
    love.graphics.push()
    love.graphics.translate(lf.ox, lf.oy)
    love.graphics.rotate(lf.ang)
    love.graphics.setColor(0.18, 0.52, 0.26, a)
    love.graphics.ellipse("fill", 0, 0, lf.rx + 1.2, lf.ry + 1.2)
    love.graphics.setColor(0.32, 0.82, 0.38, a)
    love.graphics.ellipse("fill", 0, 0, lf.rx, lf.ry)
    love.graphics.setColor(0.62, 0.95, 0.54, a * 0.7)
    love.graphics.ellipse("fill", -1, -1.5, lf.rx * 0.38, lf.ry * 0.55)
    love.graphics.pop()
  end

  -- Plump rounded storybook carrot silhouette (dark plum outline first)
  love.graphics.setColor(0.32, 0.14, 0.22, a * 0.92)
  love.graphics.polygon("fill", -11.5, -7, 11.5, -7, 2.2, 16.5, -2.2, 16.5)
  love.graphics.ellipse("fill", 0, -7, 11.5, 6.5)
  love.graphics.circle("fill", 0, 15.5, 2.4)

  -- Vibrant tangerine or golden fill
  if golden then
    love.graphics.setColor(1.00, 0.82, 0.18, a)
  else
    love.graphics.setColor(1.00, 0.46, 0.10, a)
  end
  love.graphics.polygon("fill", -9.5, -7, 9.5, -7, 1.5, 14.5, -1.5, 14.5)
  love.graphics.ellipse("fill", 0, -7, 9.5, 5.0)
  love.graphics.circle("fill", 0, 14, 1.8)

  -- Right-side warm shading for 3D roundness
  if golden then
    love.graphics.setColor(0.88, 0.62, 0.08, a * 0.65)
  else
    love.graphics.setColor(0.84, 0.28, 0.06, a * 0.55)
  end
  love.graphics.polygon("fill", 2, -9, 9.2, -7, 1.5, 14, 0, 14)

  -- Glossy left highlight
  love.graphics.setColor(1.00, 0.92, 0.76, a * 0.85)
  love.graphics.ellipse("fill", -4.2, -3.5, 2.1, 5.2)
  love.graphics.circle("fill", -2.5, 5.5, 1.4)

  -- Crisp horizontal carrot creases
  love.graphics.setColor(0.68, 0.22, 0.06, a * 0.65)
  love.graphics.setLineWidth(1.4)
  love.graphics.line(-4, -3, 2, -3)
  love.graphics.line(-2, 2.5, 4, 2.5)
  love.graphics.line(-2.5, 8, 1.5, 8)

  love.graphics.pop()
end

local function drawObstacle(ob, laneY)
  local x = ob.x
  local y = laneY

  -- Soft grounded shadow
  love.graphics.setColor(0.20, 0.12, 0.20, 0.30)
  love.graphics.ellipse("fill", x, y + 11, 29, 8)

  if ob.kind == "fence" then
    -- Cover-art style pastel wooden jump fence with rounded finials, vines & flower clusters
    local outline = { 0.34, 0.18, 0.28, 0.90 }

    -- Fence posts
    local postXs = { x - 20, x + 12 }
    for _, px in ipairs(postXs) do
      love.graphics.setColor(0.95, 0.88, 0.82)
      love.graphics.rectangle("fill", px, y - 28, 8, 38, 3, 3)
      love.graphics.setColor(0.84, 0.74, 0.68)
      love.graphics.rectangle("fill", px + 5, y - 28, 3, 38, 2, 2)
      -- Rounded finial cap
      love.graphics.setColor(1.00, 0.92, 0.86)
      love.graphics.circle("fill", px + 4, y - 29, 5.5)
      love.graphics.setColor(outline)
      love.graphics.setLineWidth(1.7)
      love.graphics.rectangle("line", px, y - 28, 8, 38, 3, 3)
      love.graphics.circle("line", px + 4, y - 29, 5.5)
    end

    -- Top & bottom horizontal rails (soft pastel pink & cream)
    local rails = {
      { ry = y - 22, col = { 1.00, 0.84, 0.90 }, shade = { 0.92, 0.68, 0.78 } },
      { ry = y - 9,  col = { 0.98, 0.93, 0.82 }, shade = { 0.88, 0.78, 0.64 } },
    }
    for _, r in ipairs(rails) do
      love.graphics.setColor(r.col)
      love.graphics.rectangle("fill", x - 25, r.ry, 50, 8, 3.5, 3.5)
      love.graphics.setColor(r.shade)
      love.graphics.rectangle("fill", x - 25, r.ry + 5, 50, 3, 2, 2)
      love.graphics.setColor(outline)
      love.graphics.setLineWidth(1.6)
      love.graphics.rectangle("line", x - 25, r.ry, 50, 8, 3.5, 3.5)
    end

    -- Climbing green vine & leafy sprigs
    love.graphics.setColor(0.28, 0.66, 0.34)
    love.graphics.setLineWidth(2.2)
    love.graphics.line(x - 16, y + 6, x - 8, y - 10, x + 6, y - 18, x + 16, y - 24)
    love.graphics.setColor(0.36, 0.78, 0.42)
    love.graphics.ellipse("fill", x - 11, y - 4, 5, 3)
    love.graphics.ellipse("fill", x + 2, y - 15, 5.5, 3)
    love.graphics.ellipse("fill", x + 13, y - 20, 4.5, 2.8)

    -- Cheerful pastel flower clusters on the fence
    drawFlower(x - 16, y - 25, 5.2, { 1.00, 0.56, 0.78 })
    drawFlower(x + 16, y - 25, 5.2, { 0.78, 0.64, 1.00 })
    drawFlower(x, y - 14, 4.6, { 1.00, 0.74, 0.86 })
    drawFlower(x - 8, y + 4, 4.2, { 1.00, 0.92, 0.52 })

  elseif ob.kind == "hedge" then
    -- Lush storybook garden shrub (flat planted base, layered leafy puffs, blossoms & berries)
    local puffs = {
      { ox = -18, oy = -4,  rx = 12, ry = 11 },
      { ox = 18,  oy = -4,  rx = 12, ry = 11 },
      { ox = -10, oy = -14, rx = 14, ry = 13 },
      { ox = 10,  oy = -14, rx = 14, ry = 13 },
      { ox = 0,   oy = -19, rx = 15, ry = 13 },
      { ox = 0,   oy = -4,  rx = 22, ry = 11 },
    }
    -- Soft dark forest-plum outer silhouette
    love.graphics.setColor(0.18, 0.34, 0.24)
    for _, pf in ipairs(puffs) do
      love.graphics.ellipse("fill", x + pf.ox, y + pf.oy, pf.rx + 2, pf.ry + 2)
    end
    -- Deep forest green base foliage
    love.graphics.setColor(0.22, 0.50, 0.28)
    for _, pf in ipairs(puffs) do
      love.graphics.ellipse("fill", x + pf.ox, y + pf.oy, pf.rx, pf.ry)
    end
    -- Vibrant mid-emerald leafy clusters
    love.graphics.setColor(0.32, 0.68, 0.36)
    love.graphics.ellipse("fill", x - 14, y - 8, 10, 8)
    love.graphics.ellipse("fill", x + 14, y - 8, 10, 8)
    love.graphics.ellipse("fill", x - 7,  y - 16, 11, 9)
    love.graphics.ellipse("fill", x + 8,  y - 16, 11, 9)
    love.graphics.ellipse("fill", x,      y - 21, 12, 9)
    love.graphics.ellipse("fill", x,      y - 7,  16, 7)

    -- Sunlit lime-mint top highlights
    love.graphics.setColor(0.50, 0.84, 0.46, 0.85)
    love.graphics.ellipse("fill", x - 6, y - 24, 8, 4.5)
    love.graphics.ellipse("fill", x + 7, y - 20, 7, 4)
    love.graphics.ellipse("fill", x - 14, y - 12, 6, 3.5)

    -- Cute leafy sprigs poking out the top
    love.graphics.setColor(0.42, 0.78, 0.42)
    love.graphics.ellipse("fill", x - 11, y - 27, 4.5, 2.5)
    love.graphics.ellipse("fill", x + 12, y - 24, 4.5, 2.5)

    -- Cheerful storybook blossoms & tiny pink berries
    drawFlower(x - 14, y - 9,  4.8, { 1.00, 0.58, 0.78 })
    drawFlower(x + 1,  y - 19, 5.2, { 1.00, 0.90, 0.44 })
    drawFlower(x + 15, y - 8,  4.6, { 0.80, 0.66, 1.00 })
    drawFlower(x - 2,  y - 4,  4.2, { 1.00, 0.76, 0.86 })
    love.graphics.setColor(1.00, 0.46, 0.64)
    love.graphics.circle("fill", x - 8, y - 15, 2.0)
    love.graphics.circle("fill", x + 9, y - 14, 2.0)

  else
    -- Storybook mossy blossom log
    love.graphics.setColor(0.56, 0.36, 0.26)
    love.graphics.rectangle("fill", x - 24, y - 15, 48, 24, 11, 11)
    -- Bark highlight & shade
    love.graphics.setColor(0.68, 0.48, 0.36)
    love.graphics.rectangle("fill", x - 20, y - 13, 38, 8, 4, 4)
    love.graphics.setColor(0.42, 0.24, 0.18)
    love.graphics.rectangle("fill", x - 20, y + 3, 38, 5, 3, 3)
    -- Wood cut rings on right end
    love.graphics.setColor(0.86, 0.70, 0.52)
    love.graphics.ellipse("fill", x + 19, y - 3, 6, 10)
    love.graphics.setColor(0.64, 0.44, 0.30)
    love.graphics.setLineWidth(1.2)
    love.graphics.ellipse("line", x + 19, y - 3, 3.5, 6)
    -- Outline
    love.graphics.setColor(0.32, 0.16, 0.24, 0.85)
    love.graphics.setLineWidth(1.7)
    love.graphics.rectangle("line", x - 24, y - 15, 48, 24, 11, 11)
    -- Moss & flowers
    love.graphics.setColor(0.34, 0.72, 0.40)
    love.graphics.ellipse("fill", x - 6, y - 14, 13, 5)
    love.graphics.ellipse("fill", x + 6, y - 12, 8, 4)
    drawFlower(x - 10, y - 17, 4.8, { 1.00, 0.64, 0.82 })
    drawFlower(x + 3, y - 15, 4.4, { 1.00, 0.90, 0.46 })
  end
end

local function drawPrincessOnPony(x, y, z, trotPhase, jumping, waiting, happyTimer, scale, waitReason, lane)
  local sc = scale or 1.0
  local groundY = y
  local ponyY = y - z

  -- Ground shadow (shrinks gently when jumping)
  local shadowScale = math.max(0.45, 1 - z / 155)
  love.graphics.setColor(0.20, 0.12, 0.20, 0.30 * shadowScale)
  love.graphics.ellipse("fill", x, groundY + 13, 34 * sc * shadowScale, 9 * sc * shadowScale)

  love.graphics.push()
  love.graphics.translate(x, ponyY)
  love.graphics.scale(sc, sc)

  local bob = jumping and 0 or (waiting and math.sin(trotPhase * 0.7) * 1.5 or math.abs(math.sin(trotPhase)) * -4.2)
  local tilt = jumping and -0.15 or (waiting and 0 or math.sin(trotPhase) * 0.04)
  love.graphics.translate(0, bob)
  love.graphics.rotate(tilt)

  local outline = { 0.34, 0.18, 0.28, 0.92 }

  -- === Flowing Wavy Rainbow Tail ===
  local tailWag = math.sin(trotPhase * 1.25) * 4.5
  local tailLayers = {
    { ox = -29, oy = -11 + tailWag * 0.35, rx = 14, ry = 6.5, rot = -0.35, col = { 1.00, 0.56, 0.78 } },
    { ox = -35, oy = -6  + tailWag * 0.55, rx = 13, ry = 5.5, rot = -0.22, col = { 1.00, 0.86, 0.44 } },
    { ox = -38, oy = -1  + tailWag * 0.75, rx = 11, ry = 5.0, rot = -0.10, col = { 0.62, 0.88, 1.00 } },
    { ox = -36, oy = 3   + tailWag * 0.85, rx = 9,  ry = 4.2, rot =  0.05, col = { 0.78, 0.64, 1.00 } },
  }
  for _, tl in ipairs(tailLayers) do
    love.graphics.push()
    love.graphics.translate(tl.ox, tl.oy)
    love.graphics.rotate(tl.rot)
    love.graphics.setColor(tl.col)
    love.graphics.ellipse("fill", 0, 0, tl.rx, tl.ry)
    love.graphics.setColor(outline[1], outline[2], outline[3], 0.55)
    love.graphics.setLineWidth(1.2)
    love.graphics.ellipse("line", 0, 0, tl.rx, tl.ry)
    love.graphics.pop()
  end

  -- === Pony Legs (tapered, shaded, cute hooves) ===
  local legSwingA = jumping and -0.58 or (waiting and 0 or math.sin(trotPhase) * 0.48)
  local legSwingB = jumping and 0.58 or (waiting and 0 or -math.sin(trotPhase) * 0.48)

  local function drawLeg(lx, ly, angle, back)
    love.graphics.push()
    love.graphics.translate(lx, ly)
    love.graphics.rotate(angle)
    local c = back and { 0.90, 0.80, 0.85 } or { 1.00, 0.94, 0.96 }
    love.graphics.setColor(c)
    love.graphics.polygon("fill", -5, 0, 5, 0, 4, 17, -4, 17)
    -- Hoof
    love.graphics.setColor(back and 0.78 or 0.88, back and 0.48 or 0.56, back and 0.66 or 0.74)
    love.graphics.rectangle("fill", -4.5, 15, 9, 6.5, 3, 3)
    -- Outline
    love.graphics.setColor(outline[1], outline[2], outline[3], 0.8)
    love.graphics.setLineWidth(1.5)
    love.graphics.line(-5, 0, -4, 17)
    love.graphics.line(5, 0, 4, 17)
    love.graphics.rectangle("line", -4.5, 15, 9, 6.5, 3, 3)
    love.graphics.pop()
  end

  drawLeg(-15, -2, legSwingB, true)
  drawLeg(14, -2, legSwingA, true)

  -- === Pony Body (soft cream-pink with subtle inner belly shading) ===
  love.graphics.setColor(1.00, 0.94, 0.96)
  love.graphics.ellipse("fill", 0, -10, 27, 15.5)
  -- Subtle inner belly shadow (stays strictly inside the body ellipse)
  love.graphics.setColor(0.94, 0.84, 0.89)
  love.graphics.ellipse("fill", 0, -4.5, 21, 8)
  -- Cute pastel heart cutie-mark on flank
  love.graphics.setColor(1.00, 0.64, 0.82, 0.85)
  love.graphics.circle("fill", -15, -11, 2.6)
  love.graphics.circle("fill", -11.5, -11, 2.6)
  love.graphics.polygon("fill", -17.4, -10, -9.1, -10, -13.2, -5.8)

  love.graphics.setColor(outline)
  love.graphics.setLineWidth(1.8)
  love.graphics.ellipse("line", 0, -10, 27, 15.5)

  -- Front legs
  drawLeg(-11, -1, legSwingA, false)
  drawLeg(18, -1, legSwingB, false)

  -- === Royal Saddle Blanket ===
  love.graphics.setColor(0.76, 0.52, 0.96)
  love.graphics.polygon("fill", -13, -21, 10, -21, 12, -9, -14, -9)
  love.graphics.setColor(1.00, 0.86, 0.36)
  love.graphics.setLineWidth(1.8)
  love.graphics.line(-13, -10, 11, -10)
  love.graphics.setColor(outline)
  love.graphics.setLineWidth(1.4)
  love.graphics.line(-13, -21, -14, -9, 12, -9, 10, -21)

  -- === Pony Neck & Storybook Head ===
  love.graphics.setColor(1.00, 0.94, 0.96)
  love.graphics.polygon("fill", 12, -16, 26, -15, 31, -34, 17, -33)
  -- Head + rounded muzzle
  love.graphics.ellipse("fill", 29, -34, 13.5, 11.5)
  love.graphics.ellipse("fill", 38, -30, 8, 6.5)
  -- Outline head
  love.graphics.setColor(outline)
  love.graphics.setLineWidth(1.8)
  love.graphics.arc("line", "open", 29, -34, 13.5, math.pi * 0.85, math.pi * 1.92)
  love.graphics.arc("line", "open", 38, -30, 7.5, -0.5, math.pi * 0.72)

  -- Cute ears
  love.graphics.setColor(1.00, 0.94, 0.96)
  love.graphics.polygon("fill", 19, -42, 23, -53, 29, -43)
  love.graphics.setColor(1.00, 0.70, 0.84)
  love.graphics.polygon("fill", 21.5, -43, 23.5, -49.5, 26.5, -43.5)
  love.graphics.setColor(outline)
  love.graphics.setLineWidth(1.5)
  love.graphics.line(19, -42, 23, -53, 29, -43)

  -- Flowing layered rainbow mane (curved locks)
  local maneLocks = {
    { x = 23, y = -41, rx = 7.5, ry = 4.5, rot = -0.5, col = { 1.00, 0.56, 0.78 } },
    { x = 18, y = -34, rx = 7.5, ry = 4.5, rot = -0.3, col = { 1.00, 0.84, 0.42 } },
    { x = 15, y = -27, rx = 7.0, ry = 4.2, rot = -0.2, col = { 0.62, 0.90, 1.00 } },
    { x = 13, y = -20, rx = 6.2, ry = 3.8, rot = -0.1, col = { 0.78, 0.64, 1.00 } },
  }
  for _, ml in ipairs(maneLocks) do
    love.graphics.push()
    love.graphics.translate(ml.x, ml.y)
    love.graphics.rotate(ml.rot)
    love.graphics.setColor(ml.col)
    love.graphics.ellipse("fill", 0, 0, ml.rx, ml.ry)
    love.graphics.setColor(outline[1], outline[2], outline[3], 0.6)
    love.graphics.setLineWidth(1.2)
    love.graphics.ellipse("line", 0, 0, ml.rx, ml.ry)
    love.graphics.pop()
  end

  -- Pony big expressive glossy eye, lashes, rosy cheek & sweet smile
  love.graphics.setColor(0.22, 0.12, 0.24)
  love.graphics.ellipse("fill", 32, -35.5, 3.6, 4.2)
  love.graphics.setColor(1, 1, 1)
  love.graphics.circle("fill", 33.2, -37.2, 1.5)
  love.graphics.circle("fill", 30.8, -34.0, 0.8)
  -- Cute rosy cheek
  love.graphics.setColor(1.00, 0.62, 0.76, 0.72)
  love.graphics.ellipse("fill", 33, -29.5, 4.2, 2.4)
  -- Tiny nostril & smile
  love.graphics.setColor(outline)
  love.graphics.circle("fill", 41.5, -31.5, 1.0)
  love.graphics.setLineWidth(1.5)
  love.graphics.arc("line", "open", 39, -28.5, 4.2, 0.2, math.pi * 0.82)

  -- === Smiling Little Princess on the Saddle ===
  local pBob = math.sin(trotPhase) * 1.3
  love.graphics.push()
  love.graphics.translate(-2, -25 + pBob)

  -- Flowing dark espresso-brown hair back (matching Princess Arcade princess)
  love.graphics.setColor(0.16, 0.12, 0.14)
  love.graphics.ellipse("fill", -6, -15, 8.5, 10)
  love.graphics.ellipse("fill", -10, -8, 6.5, 7)
  love.graphics.setColor(outline[1], outline[2], outline[3], 0.65)
  love.graphics.setLineWidth(1.3)
  love.graphics.ellipse("line", -10, -8, 6.5, 7)

  -- Princess layered pastel-pink gown
  love.graphics.setColor(1.00, 0.54, 0.78)
  love.graphics.polygon("fill", -12, 8, 12, 8, 7, -10, -7, -10)
  -- Ruffled petticoat trim
  love.graphics.setColor(1.00, 0.82, 0.90)
  love.graphics.ellipse("fill", -7, 8, 5, 3.2)
  love.graphics.ellipse("fill", 0, 9, 5.5, 3.2)
  love.graphics.ellipse("fill", 7, 8, 5, 3.2)
  -- Puffy sleeve
  love.graphics.setColor(1.00, 0.68, 0.86)
  love.graphics.circle("fill", 5.5, -7, 4.5)
  love.graphics.setColor(outline)
  love.graphics.setLineWidth(1.4)
  love.graphics.line(-7, -10, -12, 8)
  love.graphics.line(7, -10, 12, 8)

  -- Princess head (warm tan skin matching Princess Arcade princess)
  love.graphics.setColor(0.84, 0.62, 0.46)
  love.graphics.circle("fill", 0.5, -18.5, 10.2)
  love.graphics.setColor(outline)
  love.graphics.setLineWidth(1.5)
  love.graphics.circle("line", 0.5, -18.5, 10.2)

  -- Rich dark-brown bangs with warm glossy highlight
  love.graphics.setColor(0.18, 0.13, 0.15)
  love.graphics.arc("fill", 0.5, -20.5, 10.4, math.pi * 0.95, math.pi * 2.05)
  love.graphics.setColor(0.36, 0.28, 0.30, 0.75)
  love.graphics.ellipse("fill", -1, -25.5, 4.5, 1.8)

  -- Gem-studded golden crown
  love.graphics.setColor(1.00, 0.84, 0.24)
  love.graphics.polygon("fill", -6.5, -27, -7.5, -35.5, -2.5, -30.5, 0.5, -37.5, 3.5, -30.5, 8.5, -35.5, 7.5, -27)
  love.graphics.setColor(outline)
  love.graphics.setLineWidth(1.3)
  love.graphics.polygon("line", -6.5, -27, -7.5, -35.5, -2.5, -30.5, 0.5, -37.5, 3.5, -30.5, 8.5, -35.5, 7.5, -27)
  love.graphics.setColor(1.00, 0.42, 0.72)
  love.graphics.circle("fill", 0.5, -30.2, 2.0)

  -- Big expressive glossy princess eyes, rosy cheeks & sweet smile
  love.graphics.setColor(0.22, 0.12, 0.24)
  love.graphics.ellipse("fill", 4.5, -18.5, 2.1, 2.5)
  love.graphics.ellipse("fill", -1.5, -18.5, 2.1, 2.5)
  love.graphics.setColor(1, 1, 1)
  love.graphics.circle("fill", 5.2, -19.4, 0.9)
  love.graphics.circle("fill", -0.8, -19.4, 0.9)
  love.graphics.setColor(1.00, 0.60, 0.74, 0.75)
  love.graphics.ellipse("fill", 6.8, -15.5, 2.5, 1.5)
  love.graphics.ellipse("fill", -3.8, -15.5, 2.5, 1.5)
  love.graphics.setColor(outline)
  love.graphics.setLineWidth(1.4)
  love.graphics.arc("line", "open", 1.5, -15.6, 2.8, 0.2, math.pi - 0.2)

  -- Little arm holding reins or waving joyfully
  love.graphics.setColor(0.84, 0.62, 0.46)
  love.graphics.setLineWidth(3.2)
  if happyTimer > 0 or jumping then
    love.graphics.line(6, -6, 14, -15)
  else
    love.graphics.line(6, -6, 15, -4)
  end

  love.graphics.pop()

  -- Pulsing prompt when gently waiting at an obstacle or path end
  if waiting then
    local pulse = 0.92 + 0.12 * math.sin(trotPhase * 2.2)
    if waitReason == "lane" then
      drawLaneArrowPrompt(38, -56, lane or 2, pulse)
    else
      drawAButtonPrompt(38, -58 - (pulse - 0.92) * 18, pulse)
    end
  end

  love.graphics.pop()
end

local function drawBackdrop(state)
  -- Cozy, deeper, eye-friendly golden-hour sunset gradient (24 smooth strips)
  local skyH = 216
  local steps = 24
  local stripH = skyH / steps
  for i = 0, steps - 1 do
    local t = i / (steps - 1)
    -- Smoothly blend from soft twilight plum-rose -> warm mauve-coral -> cozy golden honey
    local r, g, b
    if t < 0.5 then
      local k = t * 2
      r = 0.56 + (0.78 - 0.56) * k
      g = 0.36 + (0.49 - 0.36) * k
      b = 0.54 + (0.52 - 0.54) * k
    else
      local k = (t - 0.5) * 2
      r = 0.78 + (0.89 - 0.78) * k
      g = 0.49 + (0.71 - 0.49) * k
      b = 0.52 + (0.50 - 0.52) * k
    end
    love.graphics.setColor(r, g, b)
    love.graphics.rectangle("fill", 0, i * stripH, World.W, stripH + 1)
  end

  -- Soft glowing golden-hour sun (gentle, not blinding)
  love.graphics.setColor(0.98, 0.84, 0.58, 0.18)
  love.graphics.circle("fill", 516, 134, 72)
  love.graphics.setColor(0.99, 0.86, 0.62, 0.34)
  love.graphics.circle("fill", 516, 134, 48)
  love.graphics.setColor(1.00, 0.92, 0.72, 0.86)
  love.graphics.circle("fill", 516, 134, 30)

  -- Shaded puffy storybook clouds
  for _, c in ipairs(state.clouds) do
    local s = c.scale
    -- Dusty-rose underside
    love.graphics.setColor(0.84, 0.64, 0.68, 0.72)
    love.graphics.ellipse("fill", c.x, c.y + 7 * s, 28 * s, 10 * s)
    -- Warm cream puffs
    love.graphics.setColor(0.98, 0.88, 0.84, 0.82)
    love.graphics.circle("fill", c.x, c.y, 17 * s)
    love.graphics.circle("fill", c.x - 16 * s, c.y + 4 * s, 13 * s)
    love.graphics.circle("fill", c.x + 16 * s, c.y + 4 * s, 14 * s)
  end

  -- Distant lavender-plum rolling hills (slow parallax)
  local hillShift = (state.scrollX * 0.10) % 320
  love.graphics.setColor(0.56, 0.44, 0.62)
  for i = -1, 3 do
    local hx = i * 320 - hillShift
    love.graphics.ellipse("fill", hx + 160, 218, 200, 62)
  end

  -- Mid-ground cozy pastel barn, windmill & storybook trees
  local propShift = (state.scrollX * 0.18) % 640
  for i = 0, 1 do
    local bx = 115 + i * 640 - propShift
    -- Cozy storybook barn
    love.graphics.setColor(0.68, 0.38, 0.48)
    love.graphics.rectangle("fill", bx, 172, 46, 32, 2, 2)
    -- Gambrel roof
    love.graphics.setColor(0.50, 0.28, 0.40)
    love.graphics.polygon("fill", bx - 5, 173, bx + 6, 159, bx + 23, 152, bx + 40, 159, bx + 51, 173)
    -- Cream X-brace barn door & warm glowing loft window
    love.graphics.setColor(0.92, 0.82, 0.74, 0.85)
    love.graphics.rectangle("fill", bx + 15, 184, 16, 20, 2, 2)
    love.graphics.setColor(0.68, 0.38, 0.48)
    love.graphics.setLineWidth(1.5)
    love.graphics.line(bx + 15, 184, bx + 31, 204)
    love.graphics.line(bx + 31, 184, bx + 15, 204)
    love.graphics.setColor(1.00, 0.88, 0.56, 0.90)
    love.graphics.rectangle("fill", bx + 19, 166, 8, 8, 2, 2)

    -- Storybook windmill
    local wx = 425 + i * 640 - propShift
    love.graphics.setColor(0.54, 0.40, 0.58)
    love.graphics.polygon("fill", wx - 12, 206, wx - 7, 160, wx + 7, 160, wx + 12, 206)
    love.graphics.setColor(0.42, 0.28, 0.46)
    love.graphics.arc("fill", wx, 161, 8, math.pi, math.pi * 2)
    love.graphics.setColor(1.00, 0.88, 0.58, 0.85)
    love.graphics.circle("fill", wx, 182, 3.2)
    love.graphics.push()
    love.graphics.translate(wx, 164)
    love.graphics.rotate(state.time * 0.65)
    love.graphics.setColor(0.92, 0.80, 0.76, 0.90)
    for b = 0, 3 do
      love.graphics.rotate(math.pi / 2)
      love.graphics.rectangle("fill", -2, 0, 4, 24, 2, 2)
      love.graphics.rectangle("fill", 2, 6, 5, 15, 1, 1)
    end
    love.graphics.pop()

    -- Soft rounded meadow trees
    local tx = 285 + i * 640 - propShift
    love.graphics.setColor(0.46, 0.30, 0.34)
    love.graphics.rectangle("fill", tx - 3, 186, 6, 18)
    love.graphics.setColor(0.36, 0.56, 0.44)
    love.graphics.circle("fill", tx, 178, 15)
    love.graphics.setColor(0.46, 0.68, 0.48)
    love.graphics.circle("fill", tx - 4, 174, 10)
  end

  -- Closer sage-emerald rolling hills
  local nearShift = (state.scrollX * 0.28) % 260
  love.graphics.setColor(0.36, 0.58, 0.40)
  for i = -1, 3 do
    local hx = i * 260 - nearShift
    love.graphics.ellipse("fill", hx + 130, 226, 170, 36)
  end

  -- Cozy deep sage-emerald meadow ground (eye-friendly, rich contrast)
  love.graphics.setColor(0.34, 0.56, 0.36)
  love.graphics.rectangle("fill", 0, 216, World.W, World.H - 216)

  -- Subtle sunlit grass bands between lanes
  love.graphics.setColor(0.40, 0.64, 0.40, 0.55)
  love.graphics.rectangle("fill", 0, 218, World.W, 24)
  love.graphics.rectangle("fill", 0, 294, World.W, 20)
  love.graphics.rectangle("fill", 0, 366, World.W, 20)

  -- 3 clear riding trails (richer warm cocoa-caramel dirt so bright orange carrots POP!)
  for lane, ly in ipairs(World.LANE_Y) do
    -- Soft dark grass rim
    love.graphics.setColor(0.26, 0.44, 0.28)
    love.graphics.rectangle("fill", 0, ly - 20, World.W, 46)
    -- Warm caramel trail
    love.graphics.setColor(0.68, 0.54, 0.40)
    love.graphics.rectangle("fill", 0, ly - 17, World.W, 40)
    -- Subtle inner highlight & bottom shade
    love.graphics.setColor(0.74, 0.60, 0.45, 0.7)
    love.graphics.rectangle("fill", 0, ly - 12, World.W, 18)
    love.graphics.setColor(0.58, 0.44, 0.32, 0.7)
    love.graphics.rectangle("fill", 0, ly + 17, World.W, 6)

    -- Soft scrolling trail pebbles
    local dashShift = state.scrollX % 72
    love.graphics.setColor(0.78, 0.65, 0.50, 0.55)
    for dx = -dashShift, World.W + 72, 72 do
      love.graphics.ellipse("fill", dx, ly + 4, 10, 2.8)
    end

    -- Cozy meadow path-end breaks (where the trail ends and flowers bloom)
    for _, pe in ipairs(state.pathEnds) do
      if pe.lane == lane then
        -- Paint meadow grass over the closed stretch
        love.graphics.setColor(0.34, 0.56, 0.36)
        love.graphics.rectangle("fill", pe.x, ly - 21, pe.width, 48)
        -- Rounded dirt endcaps where the path stops & resumes
        love.graphics.setColor(0.26, 0.44, 0.28)
        love.graphics.ellipse("fill", pe.x, ly + 3, 14, 23)
        love.graphics.ellipse("fill", pe.x + pe.width, ly + 3, 14, 23)
        love.graphics.setColor(0.68, 0.54, 0.40)
        love.graphics.ellipse("fill", pe.x - 2, ly + 3, 12, 20)
        love.graphics.ellipse("fill", pe.x + pe.width + 2, ly + 3, 12, 20)
        -- Lush meadow wildflowers scattered along the closed stretch
        local flowerCols = {
          { 1.00, 0.68, 0.84 },
          { 1.00, 0.90, 0.44 },
          { 0.80, 0.68, 1.00 },
        }
        for fx = 28, pe.width - 24, 34 do
          local col = flowerCols[(math.floor(fx / 34) % #flowerCols) + 1]
          local fy = ly + (((math.floor(fx / 34) % 2) == 0) and -6 or 10)
          drawFlower(pe.x + fx, fy, 4.8, col)
        end
        -- Cute wooden trail-end signpost with bright arrow toward open lane
        local sx = pe.x + 14
        love.graphics.setColor(0.46, 0.28, 0.20)
        love.graphics.rectangle("fill", sx - 3, ly - 26, 6, 32, 2, 2)
        love.graphics.setColor(0.96, 0.88, 0.72)
        love.graphics.rectangle("fill", sx - 13, ly - 36, 26, 16, 4, 4)
        love.graphics.setColor(0.34, 0.18, 0.28, 0.85)
        love.graphics.setLineWidth(1.5)
        love.graphics.rectangle("line", sx - 13, ly - 36, 26, 16, 4, 4)
        -- Bright pink arrow on the sign pointing up (lane 3) or down (lane 1/2)
        love.graphics.setColor(0.96, 0.34, 0.58)
        if lane == 3 then
          love.graphics.polygon("fill", sx, ly - 34, sx - 6, ly - 24, sx + 6, ly - 24)
        elseif lane == 1 then
          love.graphics.polygon("fill", sx, ly - 22, sx - 6, ly - 32, sx + 6, ly - 32)
        else
          love.graphics.polygon("fill", sx - 5, ly - 34, sx - 10, ly - 25, sx, ly - 25)
          love.graphics.polygon("fill", sx + 5, ly - 22, sx, ly - 31, sx + 10, ly - 31)
        end
      end
    end
  end

  -- Wildflowers in the grass strips (skip inside trail centers)
  for _, f in ipairs(state.flowers) do
    local onTrail = false
    for _, ly in ipairs(World.LANE_Y) do
      if math.abs(f.y - ly) < 20 then
        onTrail = true
        break
      end
    end
    if not onTrail then
      local sway = math.sin(state.time * 2.5 + f.phase) * 1.5
      drawFlower(f.x + sway, f.y, f.size, f.color)
    end
  end
end

local function drawHUD(state)
  -- Wordless 10-carrot progress pill at top-center
  local pillW = 344
  local pillH = 40
  local pillX = (World.W - pillW) / 2
  local pillY = 12
  love.graphics.setColor(0.24, 0.14, 0.26, 0.58)
  love.graphics.rectangle("fill", pillX, pillY, pillW, pillH, 20, 20)
  love.graphics.setColor(1.00, 0.90, 0.80, 0.55)
  love.graphics.setLineWidth(2)
  love.graphics.rectangle("line", pillX, pillY, pillW, pillH, 20, 20)

  for i = 1, World.GOAL do
    local cx = pillX + 26 + (i - 1) * 32.5
    local cy = pillY + 21
    if i <= state.carrotsCollected then
      drawCarrot(cx, cy, 0.68, -0.25, false, 1.0, false)
    else
      drawCarrot(cx, cy, 0.58, -0.25, false, 0.28, false)
    end
  end
end

local function drawParticles(state)
  for _, pt in ipairs(state.particles) do
    local alpha = math.max(0, math.min(1, pt.life / 0.5))
    love.graphics.setColor(pt.color[1], pt.color[2], pt.color[3], alpha)
    if pt.kind == "star" then
      drawStar(pt.x, pt.y, pt.size, state.time * 4)
    else
      love.graphics.circle("fill", pt.x, pt.y, pt.size * 0.7)
    end
  end
end

function Draw.render(state)
  drawBackdrop(state)

  if state.mode == "intro" then
    -- Playful wordless intro: princess & pony pose warmly while a troupe of carrots dances!
    local p = state.pony
    drawPrincessOnPony(195, 344, 0, state.time * 2.2, false, true, 1, 1.38)

    -- Cheerful dancing carrot troupe hopping, wiggling & twirling in a playful wave
    local dancers = {
      { x = 325, y = 278, phase = 0.0, golden = false, sc = 1.05 },
      { x = 405, y = 268, phase = 0.9, golden = true,  sc = 1.22 },
      { x = 485, y = 280, phase = 1.8, golden = false, sc = 1.05 },
      { x = 355, y = 368, phase = 0.45, golden = false, sc = 1.15 },
      { x = 445, y = 362, phase = 1.35, golden = false, sc = 1.18 },
      { x = 535, y = 372, phase = 2.25, golden = true,  sc = 1.12 },
    }
    for i, d in ipairs(dancers) do
      local hop = math.abs(math.sin(state.time * 4.8 + d.phase)) * 28
      local wiggle = math.sin(state.time * 6.0 + d.phase) * 0.34
      local shadowSc = math.max(0.45, 1 - hop / 65)
      -- Ground shadow under each dancing carrot
      love.graphics.setColor(0.20, 0.12, 0.20, 0.28 * shadowSc)
      love.graphics.ellipse("fill", d.x, d.y + 14, 13 * shadowSc, 4.5 * shadowSc)
      drawCarrot(d.x, d.y - hop, d.sc, wiggle, d.golden, 1.0, true)

      -- Little twinkling sparkles popping above the highest-hopping carrots
      if hop > 18 then
        love.graphics.setColor(1.00, 0.94, 0.56, 0.92)
        drawStar(d.x + math.sin(state.time * 5 + i) * 14, d.y - hop - 24, 5.5, state.time * 3 + i)
      end
    end

    -- Soft ambient sparkles drifting across the golden-hour sky
    for i = 1, 6 do
      local sx = 90 + i * 82
      local sy = 135 + math.sin(state.time * 2.8 + i) * 20
      love.graphics.setColor(1.00, 0.94, 0.60, 0.80)
      drawStar(sx, sy, 6.5 + math.sin(state.time * 4.5 + i) * 2, state.time + i)
    end
    return
  end

  if state.mode == "win" then
    local p = state.pony
    local pranceZ = math.abs(math.sin(state.winTimer * 6.5)) * 36
    drawPrincessOnPony(World.W * 0.5, 348, pranceZ, p.trotPhase, pranceZ > 12, false, 1, 1.42)

    for _, c in ipairs(state.confetti) do
      if c.shape == "carrot" then
        drawCarrot(c.x, c.y, 0.78, c.rot, false, 1.0, false)
      elseif c.shape == "star" then
        love.graphics.setColor(c.color)
        drawStar(c.x, c.y, c.size, c.rot)
      else
        love.graphics.push()
        love.graphics.translate(c.x, c.y)
        love.graphics.rotate(c.rot)
        love.graphics.setColor(c.color)
        love.graphics.ellipse("fill", 0, 0, c.size, c.size * 0.55)
        love.graphics.pop()
      end
    end
    drawHUD(state)
    return
  end

  -- Playing mode: depth-sort by lane (1 -> 2 -> 3)
  local p = state.pony
  for lane = 1, 3 do
    local ly = World.LANE_Y[lane]
    for _, ob in ipairs(state.obstacles) do
      if ob.lane == lane then
        drawObstacle(ob, ly)
      end
    end
    for _, c in ipairs(state.carrots) do
      if c.lane == lane then
        local bob = math.sin(state.time * 4.5 + c.bobPhase) * 5
        -- Ground shadow under each carrot
        love.graphics.setColor(0.20, 0.12, 0.20, 0.26)
        love.graphics.ellipse("fill", c.x, ly + 8, 12, 4.5)
        drawCarrot(c.x, ly - 15 + bob, c.golden and 1.22 or 1.06, -0.22, c.golden, 1.0, true)
      end
    end
    if p.lane == lane then
      drawPrincessOnPony(p.x, p.y, p.z, p.trotPhase, p.jumping, p.waiting, p.happyTimer, 1.0, p.waitReason, p.lane)
    end
  end

  drawParticles(state)
  drawHUD(state)
end

return Draw
