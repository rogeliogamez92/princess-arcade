-- Cozy pastel storybook renderer for Star Pop (R36H)
-- Smooth peach-lavender sky gradient, detailed castle, lush clouds,
-- proper triangulated 5-point stars, rainbow comet starbeams, and kawaii princess
local World = require("world")

local Draw = {}

local W = World.SCREEN_W
local H = World.SCREEN_H

local OUTLINE = { 0.28, 0.16, 0.32 }
local skyImage = nil

-- Sprite sheets (loaded in Draw.load)
local princessSheet = nil
local princessQuads = {}
local unicornSheet = nil
local unicornQuads = {}
local targetSheet = nil
local targetQuads = {}

local TARGET_GRID_ORDER = {
  "star", "cloud", "heart", "bunny",
  "butterfly", "moon", "cupcake", "kitty",
  "donut", "rainbow", "crown", "strawberry",
  "lollipop", "daisy", "sun", "icecream",
}

local function lerp(a, b, t)
  return a + (b - a) * t
end

local function buildSkyGradient()
  local stops = {
    { t = 0.00, c = { 0.24, 0.22, 0.48 } }, -- deep cozy twilight indigo
    { t = 0.30, c = { 0.34, 0.28, 0.58 } }, -- dreamy violet
    { t = 0.62, c = { 0.46, 0.36, 0.66 } }, -- soft twilight lavender
    { t = 0.86, c = { 0.54, 0.44, 0.72 } }, -- cool periwinkle-lavender
    { t = 1.00, c = { 0.62, 0.50, 0.76 } }, -- misty lilac horizon
  }
  local data = love.image.newImageData(1, H)
  for y = 0, H - 1 do
    local t = y / (H - 1)
    local s1, s2 = stops[1], stops[#stops]
    for i = 1, #stops - 1 do
      if t >= stops[i].t and t <= stops[i + 1].t then
        s1, s2 = stops[i], stops[i + 1]
        break
      end
    end
    local lt = (s2.t > s1.t) and ((t - s1.t) / (s2.t - s1.t)) or 0
    local r = lerp(s1.c[1], s2.c[1], lt)
    local g = lerp(s1.c[2], s2.c[2], lt)
    local b = lerp(s1.c[3], s2.c[3], lt)
    data:setPixel(0, y, r, g, b, 1)
  end
  skyImage = love.graphics.newImage(data)
  skyImage:setFilter("linear", "linear")
end

local function loadSprites()
  if love.filesystem.getInfo("assets/princess.png") then
    princessSheet = love.graphics.newImage("assets/princess.png")
    princessSheet:setFilter("linear", "linear")
    local sw, sh = princessSheet:getDimensions()
    local cw = sw / 4
    for i = 1, 4 do
      princessQuads[i] = love.graphics.newQuad((i - 1) * cw, 0, cw, sh, sw, sh)
    end
  end

  if love.filesystem.getInfo("assets/unicorn.png") then
    unicornSheet = love.graphics.newImage("assets/unicorn.png")
    unicornSheet:setFilter("linear", "linear")
    local sw, sh = unicornSheet:getDimensions()
    local cw = sw / 4
    for i = 1, 4 do
      unicornQuads[i] = love.graphics.newQuad((i - 1) * cw, 0, cw, sh, sw, sh)
    end
  end

  if love.filesystem.getInfo("assets/targets.png") then
    targetSheet = love.graphics.newImage("assets/targets.png")
    targetSheet:setFilter("linear", "linear")
    local sw, sh = targetSheet:getDimensions()
    local cw, ch = sw / 4, sh / 4
    for idx, kind in ipairs(TARGET_GRID_ORDER) do
      local col = (idx - 1) % 4
      local row = math.floor((idx - 1) / 4)
      targetQuads[kind] = love.graphics.newQuad(col * cw, row * ch, cw, ch, sw, sh)
    end
  end
end

function Draw.load()
  buildSkyGradient()
  loadSprites()
end

-- Proper concave-safe star fill using a triangle fan from (x, y)
local function drawStarFill(x, y, outerR, innerR, points, rot)
  points = points or 5
  rot = rot or -math.pi * 0.5
  local total = points * 2
  local verts = {}
  for i = 0, total - 1 do
    local r = (i % 2 == 0) and outerR or innerR
    local a = rot + (i * math.pi / points)
    verts[i * 2 + 1] = x + math.cos(a) * r
    verts[i * 2 + 2] = y + math.sin(a) * r
  end
  for i = 0, total - 1 do
    local j = (i + 1) % total
    love.graphics.polygon("fill",
      x, y,
      verts[i * 2 + 1], verts[i * 2 + 2],
      verts[j * 2 + 1], verts[j * 2 + 2]
    )
  end
  return verts
end

local function drawSparkle4(x, y, r, alpha)
  love.graphics.setColor(1.0, 0.98, 0.86, alpha or 0.9)
  drawStarFill(x, y, r, r * 0.28, 4, 0)
end

local function drawCuteFace(x, y, scale, openSmile)
  scale = scale or 1
  -- Big glossy dark-plum eyes
  love.graphics.setColor(0.22, 0.12, 0.26)
  love.graphics.ellipse("fill", x - 5.8 * scale, y - 0.8 * scale, 2.7 * scale, 3.1 * scale)
  love.graphics.ellipse("fill", x + 5.8 * scale, y - 0.8 * scale, 2.7 * scale, 3.1 * scale)
  -- Double white eye catchlights
  love.graphics.setColor(1, 1, 1)
  love.graphics.circle("fill", x - 6.6 * scale, y - 2.0 * scale, 1.15 * scale)
  love.graphics.circle("fill", x + 5.0 * scale, y - 2.0 * scale, 1.15 * scale)
  love.graphics.circle("fill", x - 4.8 * scale, y + 0.5 * scale, 0.55 * scale)
  love.graphics.circle("fill", x + 6.8 * scale, y + 0.5 * scale, 0.55 * scale)
  -- Rosy blush cheeks
  love.graphics.setColor(1.0, 0.52, 0.66, 0.62)
  love.graphics.ellipse("fill", x - 9.8 * scale, y + 2.8 * scale, 3.3 * scale, 2.0 * scale)
  love.graphics.ellipse("fill", x + 9.8 * scale, y + 2.8 * scale, 3.3 * scale, 2.0 * scale)
  -- Cheerful mouth
  if openSmile then
    love.graphics.setColor(0.76, 0.28, 0.42)
    love.graphics.arc("fill", x, y + 2.2 * scale, 3.8 * scale, 0.05 * math.pi, 0.95 * math.pi)
    love.graphics.setColor(1.0, 0.62, 0.72)
    love.graphics.ellipse("fill", x, y + 4.4 * scale, 2.0 * scale, 1.1 * scale)
    love.graphics.setColor(0.26, 0.14, 0.28)
    love.graphics.setLineWidth(1.4 * scale)
    love.graphics.arc("line", "open", x, y + 2.2 * scale, 3.8 * scale, 0.05 * math.pi, 0.95 * math.pi)
  else
    love.graphics.setColor(0.26, 0.14, 0.28)
    love.graphics.setLineWidth(1.6 * scale)
    love.graphics.arc("line", "open", x, y + 1.8 * scale, 3.6 * scale, 0.15 * math.pi, 0.85 * math.pi)
  end
end

local function drawSoftCloud(x, y, s, topColor, shadeColor)
  -- Shade underside
  love.graphics.setColor(shadeColor)
  love.graphics.ellipse("fill", x, y + 7 * s, 28 * s, 11 * s)
  -- Main creamy cloud puffs (opaque so no ugly overlap rings)
  love.graphics.setColor(topColor)
  love.graphics.circle("fill", x - 17 * s, y + 3 * s, 13 * s)
  love.graphics.circle("fill", x + 17 * s, y + 3 * s, 13 * s)
  love.graphics.circle("fill", x - 6 * s, y - 4 * s, 16 * s)
  love.graphics.circle("fill", x + 8 * s, y - 2 * s, 14 * s)
  love.graphics.ellipse("fill", x, y + 5 * s, 24 * s, 9 * s)
end

local function drawCastle(cx, baseY)
  local wall = { 0.95, 0.90, 0.98 }
  local wallShade = { 0.80, 0.72, 0.88 }
  local roof = { 0.92, 0.54, 0.78 }
  local roofLight = { 0.98, 0.70, 0.86 }

  -- Main keep & side towers
  love.graphics.setColor(wallShade)
  love.graphics.rectangle("fill", cx - 50, baseY - 58, 100, 58, 3, 3)
  love.graphics.setColor(wall)
  love.graphics.rectangle("fill", cx - 46, baseY - 56, 92, 56, 2, 2)

  -- Left & right towers
  local towers = {
    { x = cx - 56, w = 22, h = 78, roofH = 28 },
    { x = cx + 34, w = 22, h = 78, roofH = 28 },
    { x = cx - 14, w = 28, h = 102, roofH = 34 },
  }
  for _, t in ipairs(towers) do
    love.graphics.setColor(wallShade)
    love.graphics.rectangle("fill", t.x, baseY - t.h, t.w, t.h)
    love.graphics.setColor(wall)
    love.graphics.rectangle("fill", t.x + 2, baseY - t.h, t.w - 6, t.h)
    -- Conical spire roof
    local mid = t.x + t.w * 0.5
    love.graphics.setColor(roof)
    love.graphics.polygon("fill", t.x - 4, baseY - t.h, mid, baseY - t.h - t.roofH, t.x + t.w + 4, baseY - t.h)
    love.graphics.setColor(roofLight)
    love.graphics.polygon("fill", t.x - 2, baseY - t.h, mid, baseY - t.h - t.roofH, mid + 2, baseY - t.h)
    -- Little fluttering pennant flag
    local wave = math.sin(World.time * 4 + mid) * 2
    love.graphics.setColor(1.0, 0.86, 0.42)
    love.graphics.setLineWidth(1.5)
    love.graphics.line(mid, baseY - t.h - t.roofH, mid, baseY - t.h - t.roofH - 10)
    love.graphics.setColor(1.0, 0.58, 0.78)
    love.graphics.polygon("fill",
      mid, baseY - t.h - t.roofH - 10,
      mid + 12, baseY - t.h - t.roofH - 7 + wave,
      mid, baseY - t.h - t.roofH - 4
    )
    -- Glowing arched window
    love.graphics.setColor(1.0, 0.92, 0.62, 0.85)
    love.graphics.circle("fill", mid, baseY - t.h + 22, 4)
    love.graphics.rectangle("fill", mid - 4, baseY - t.h + 22, 8, 8)
  end

  -- Castle arched wooden/golden gate
  love.graphics.setColor(0.56, 0.40, 0.62)
  love.graphics.circle("fill", cx, baseY - 18, 12)
  love.graphics.rectangle("fill", cx - 12, baseY - 18, 24, 18)
  love.graphics.setColor(1.0, 0.88, 0.56, 0.75)
  love.graphics.circle("fill", cx, baseY - 18, 8)
  love.graphics.rectangle("fill", cx - 8, baseY - 18, 16, 18)
end

local function drawBackground()
  -- Smooth sky gradient
  if skyImage then
    love.graphics.setColor(1, 1, 1)
    love.graphics.draw(skyImage, 0, 0, 0, W, 1)
  end

  -- Twinkling 4-point storybook stars
  for _, st in ipairs(World.bgStars) do
    local a = 0.25 + 0.55 * (0.5 + 0.5 * math.sin(World.time * 2.4 + st.phase))
    drawSparkle4(st.x, st.y, st.size * 1.9, a)
  end

  -- Soft drifting background clouds (opaque sky-blended pastel, zero overlap seams!)
  for _, cl in ipairs(World.bgClouds) do
    drawSoftCloud(
      cl.x, cl.y, cl.scale,
      { 0.90, 0.78, 0.90, 1.0 },
      { 0.76, 0.62, 0.82, 1.0 }
    )
  end

  -- Distant fairy-tale castle positioned on the right side (like the cover art)
  drawCastle(W * 0.78, 428)

  -- Cozy deeper plum-lavender storybook terrace so the princess pops cleanly!
  love.graphics.setColor(0.46, 0.34, 0.58)
  love.graphics.ellipse("fill", W * 0.5, 456, W * 0.68, 44)
  love.graphics.setColor(0.38, 0.27, 0.50)
  love.graphics.rectangle("fill", 0, 442, W, 38)
  -- Gentle glowing rim along the terrace edge
  love.graphics.setColor(0.70, 0.54, 0.80, 0.55)
  love.graphics.setLineWidth(2.5)
  love.graphics.arc("line", "open", W * 0.5, 456, W * 0.68, math.pi * 1.15, math.pi * 1.85)
  -- Tiny pastel meadow flowers along the terrace
  local flowerCols = {
    { 1.00, 0.66, 0.84 },
    { 1.00, 0.90, 0.48 },
    { 0.62, 0.92, 0.96 },
  }
  for i = 1, 11 do
    local fx = 34 + (i - 1) * 57
    local fy = 452 + (i % 3) * 6
    local fc = flowerCols[(i % #flowerCols) + 1]
    love.graphics.setColor(fc[1], fc[2], fc[3], 0.85)
    love.graphics.circle("fill", fx, fy, 3.2)
    love.graphics.setColor(1.0, 0.96, 0.72)
    love.graphics.circle("fill", fx, fy, 1.3)
  end
end

local function drawHeartFill(x, y, scale)
  local verts = {}
  local steps = 28
  for i = 0, steps - 1 do
    local t = (i / steps) * math.pi * 2
    local hx = 16 * (math.sin(t) ^ 3)
    local hy = -(13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t))
    table.insert(verts, x + hx * scale)
    table.insert(verts, y + hy * scale)
  end
  for i = 1, #verts, 2 do
    local ni = (i + 2 <= #verts) and (i + 2) or 1
    love.graphics.polygon("fill", x, y, verts[i], verts[i + 1], verts[ni], verts[ni + 1])
  end
  return verts
end

local function drawRotatedEllipse(mode, x, y, rx, ry, angle)
  love.graphics.push()
  love.graphics.translate(x, y)
  love.graphics.rotate(angle or 0)
  love.graphics.ellipse(mode, 0, 0, rx, ry)
  love.graphics.pop()
end

local function drawTarget(tg)
  local x, y = tg.x, tg.y
  local r = tg.radius
  local c = tg.color
  local t = World.time
  local wobble = math.sin(t * 2.4 + tg.phase) * 0.08

  if targetSheet and targetQuads[tg.kind] then
    local pulse = 1 + math.sin(t * 3.2 + tg.phase) * 0.045
    local glowAlpha = 0.12 + 0.05 * math.sin(t * 3.6 + tg.phase)

    -- Soft pastel glow behind target
    love.graphics.setColor(c[1], c[2], c[3], glowAlpha)
    love.graphics.circle("fill", x, y, r * 1.24 * pulse)

    -- Target sprite
    local quad = targetQuads[tg.kind]
    local _, _, qw, qh = quad:getViewport()
    local drawScale = (r * 3.15 / qw) * pulse
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.draw(targetSheet, quad, x, y, wobble, drawScale, drawScale, qw * 0.5, qh * 0.5)

    -- Gentle twinkling sparkle accents around target
    local sp1 = 0.35 + 0.65 * math.max(0, math.sin(t * 4.2 + tg.phase * 1.7))
    local sp2 = 0.35 + 0.65 * math.max(0, math.sin(t * 3.5 + tg.phase * 2.3 + 2.1))
    drawSparkle4(x - r * 0.85, y - r * 0.72, 4.2 * sp1, sp1 * 0.85)
    drawSparkle4(x + r * 0.88, y + r * 0.55, 3.4 * sp2, sp2 * 0.75)
    return
  end

  if tg.kind == "star" then
    local rot = -math.pi * 0.5 + wobble
    -- Floating golden angel halo (matching cover art!)
    love.graphics.setColor(1.0, 0.96, 0.72, 0.90)
    love.graphics.setLineWidth(2.2)
    love.graphics.ellipse("line", x, y - r - 3, 12, 3.8)
    -- Plump 5-point star body
    love.graphics.setColor(c)
    local verts = drawStarFill(x, y, r + 3, r * 0.56, 5, rot)
    love.graphics.setColor(1, 1, 1, 0.30)
    drawStarFill(x - 1, y - 2, (r + 3) * 0.62, r * 0.35, 5, rot)
    love.graphics.setColor(OUTLINE)
    love.graphics.setLineWidth(2.2)
    love.graphics.polygon("line", verts)
    drawCuteFace(x, y + 1, 0.82, true)

  elseif tg.kind == "cloud" then
    -- Mini pastel rainbow peeking out behind the cloud
    local rbColors = {
      { 1.00, 0.56, 0.76 },
      { 1.00, 0.84, 0.42 },
      { 0.56, 0.92, 0.84 },
    }
    for i, rc in ipairs(rbColors) do
      love.graphics.setColor(rc[1], rc[2], rc[3], 0.92)
      love.graphics.setLineWidth(3.2)
      love.graphics.arc("line", "open", x, y + 2, 23 - (i - 1) * 3.2, math.pi * 1.08, math.pi * 1.92)
    end
    -- Plum outline silhouette behind puffs
    love.graphics.setColor(OUTLINE)
    love.graphics.circle("fill", x, y - 4, 16.5)
    love.graphics.circle("fill", x - 14, y + 4, 14.5)
    love.graphics.circle("fill", x + 14, y + 4, 14.5)
    love.graphics.rectangle("fill", x - 14, y + 2, 28, 16.5, 4, 4)
    -- Fluffy creamy-white pastel cloud body (never yellow!)
    love.graphics.setColor(0.98, 0.95, 1.00)
    love.graphics.circle("fill", x, y - 4, 14.5)
    love.graphics.circle("fill", x - 14, y + 4, 12.5)
    love.graphics.circle("fill", x + 14, y + 4, 12.5)
    love.graphics.rectangle("fill", x - 14, y + 2, 28, 14.5, 4, 4)
    love.graphics.setColor(1, 1, 1, 0.55)
    love.graphics.ellipse("fill", x - 4, y - 10, 7, 3.5)
    drawCuteFace(x, y + 3, 0.82, false)

  elseif tg.kind == "heart" then
    -- Clean, glossy plump pastel heart
    love.graphics.setColor(c)
    local verts = drawHeartFill(x, y, 1.34)
    love.graphics.setColor(1, 1, 1, 0.45)
    drawRotatedEllipse("fill", x - 9, y - 7, 5.2, 2.8, -0.5)
    love.graphics.setColor(OUTLINE)
    love.graphics.setLineWidth(2.2)
    love.graphics.polygon("line", verts)
    drawCuteFace(x, y - 1, 0.80, true)

  elseif tg.kind == "bunny" then
    -- Orbiting sparkle ring (matching cover art!)
    local orbA = World.time * 2.5 + tg.phase
    local ox = x + math.cos(orbA) * 24
    local oy = y - 2 + math.sin(orbA) * 9
    love.graphics.setColor(1.0, 0.94, 0.68, 0.55)
    love.graphics.setLineWidth(1.5)
    love.graphics.ellipse("line", x, y - 2, 24, 9)
    -- Ears with plum outline
    love.graphics.setColor(OUTLINE)
    love.graphics.ellipse("fill", x - 8, y - 19, 6.8, 12.2)
    love.graphics.ellipse("fill", x + 8, y - 19, 6.8, 12.2)
    love.graphics.setColor(c)
    love.graphics.ellipse("fill", x - 8, y - 19, 5.0, 10.5)
    love.graphics.ellipse("fill", x + 8, y - 19, 5.0, 10.5)
    love.graphics.setColor(1.0, 0.74, 0.86)
    love.graphics.ellipse("fill", x - 8, y - 19, 2.6, 6.5)
    love.graphics.ellipse("fill", x + 8, y - 19, 2.6, 6.5)
    -- Head
    love.graphics.setColor(OUTLINE)
    love.graphics.circle("fill", x, y, 19.2)
    love.graphics.setColor(c)
    love.graphics.circle("fill", x, y, 17.2)
    -- Little paws
    love.graphics.setColor(OUTLINE)
    love.graphics.circle("fill", x - 12, y + 13, 5.5)
    love.graphics.circle("fill", x + 12, y + 13, 5.5)
    love.graphics.setColor(c)
    love.graphics.circle("fill", x - 12, y + 13, 4.0)
    love.graphics.circle("fill", x + 12, y + 13, 4.0)
    -- Glossy highlight & face
    love.graphics.setColor(1, 1, 1, 0.30)
    drawRotatedEllipse("fill", x - 5, y - 10, 5.5, 3.0, -0.3)
    drawCuteFace(x, y + 1, 0.82, true)
    -- Tiny orbiting golden star
    love.graphics.setColor(1.0, 0.92, 0.42)
    drawStarFill(ox, oy, 5.5, 2.5, 5, orbA)

  elseif tg.kind == "butterfly" then
    local flap = 0.78 + 0.22 * math.sin(World.time * 10 + tg.phase)
    -- Upper & lower flapping pastel wings (properly rotated!)
    love.graphics.setColor(OUTLINE)
    drawRotatedEllipse("fill", x - 15 * flap, y - 6, 14.5 * flap, 11.5, -0.35)
    drawRotatedEllipse("fill", x + 15 * flap, y - 6, 14.5 * flap, 11.5, 0.35)
    drawRotatedEllipse("fill", x - 12 * flap, y + 9, 10.5 * flap, 8.5, 0.35)
    drawRotatedEllipse("fill", x + 12 * flap, y + 9, 10.5 * flap, 8.5, -0.35)

    love.graphics.setColor(c)
    drawRotatedEllipse("fill", x - 15 * flap, y - 6, 12.5 * flap, 9.6, -0.35)
    drawRotatedEllipse("fill", x + 15 * flap, y - 6, 12.5 * flap, 9.6, 0.35)
    drawRotatedEllipse("fill", x - 12 * flap, y + 9, 8.6 * flap, 6.8, 0.35)
    drawRotatedEllipse("fill", x + 12 * flap, y + 9, 8.6 * flap, 6.8, -0.35)
    -- Wing inner spots
    love.graphics.setColor(1.0, 0.96, 0.78, 0.82)
    love.graphics.circle("fill", x - 16 * flap, y - 7, 4.2 * flap)
    love.graphics.circle("fill", x + 16 * flap, y - 7, 4.2 * flap)
    -- Cute plump body & antennae
    love.graphics.setColor(OUTLINE)
    love.graphics.setLineWidth(1.8)
    love.graphics.line(x - 3, y - 13, x - 8, y - 22)
    love.graphics.line(x + 3, y - 13, x + 8, y - 22)
    love.graphics.circle("fill", x - 8, y - 22, 2.2)
    love.graphics.circle("fill", x + 8, y - 22, 2.2)
    love.graphics.ellipse("fill", x, y + 1, 9.5, 14.5)
    love.graphics.setColor(1.0, 0.94, 0.84)
    love.graphics.ellipse("fill", x, y + 1, 7.8, 12.8)
    drawCuteFace(x, y - 2, 0.68, true)

  elseif tg.kind == "moon" then
    -- Real geometric crescent moon (no fake background circle!)
    local outerPts = {}
    local innerPts = {}
    local steps = 18
    for i = 0, steps do
      local t = i / steps
      local a = lerp(math.pi * 0.32, math.pi * 1.68, t)
      outerPts[i + 1] = { x + math.cos(a) * 20, y + math.sin(a) * 20 }
      -- Inner curve pulls inward to form a plump crescent
      local innerR = 14.5
      local ia = lerp(math.pi * 0.42, math.pi * 1.58, t)
      innerPts[i + 1] = { x + 8 + math.cos(ia) * innerR, y + math.sin(ia) * innerR }
    end
    -- Fill crescent as quad strip
    love.graphics.setColor(1.0, 0.90, 0.44)
    for i = 1, steps do
      local o1, o2 = outerPts[i], outerPts[i + 1]
      local n1, n2 = innerPts[i], innerPts[i + 1]
      love.graphics.polygon("fill", o1[1], o1[2], o2[1], o2[2], n2[1], n2[2], n1[1], n1[2])
    end
    -- Crisp plum outline around crescent
    local outlineVerts = {}
    for i = 1, steps + 1 do
      table.insert(outlineVerts, outerPts[i][1])
      table.insert(outlineVerts, outerPts[i][2])
    end
    for i = steps + 1, 1, -1 do
      table.insert(outlineVerts, innerPts[i][1])
      table.insert(outlineVerts, innerPts[i][2])
    end
    love.graphics.setColor(OUTLINE)
    love.graphics.setLineWidth(2.0)
    love.graphics.polygon("line", outlineVerts)
    -- Dangling little golden star from top tip
    local swing = math.sin(World.time * 3 + tg.phase) * 3
    local tipX, tipY = outerPts[steps + 1][1], outerPts[steps + 1][2]
    love.graphics.setColor(1.0, 0.94, 0.72, 0.85)
    love.graphics.setLineWidth(1.4)
    love.graphics.line(tipX, tipY, tipX + swing, tipY + 14)
    love.graphics.setColor(1.0, 0.96, 0.62)
    drawStarFill(tipX + swing, tipY + 16, 6.2, 2.8, 5)
    -- Cute face on the moon cheek
    drawCuteFace(x - 10, y + 1, 0.66, false)

  elseif tg.kind == "cupcake" then
    -- Cupcake wrapper
    love.graphics.setColor(OUTLINE)
    love.graphics.polygon("fill", x - 16, y + 2, x + 16, y + 2, x + 12, y + 20, x - 12, y + 20)
    love.graphics.setColor(1.0, 0.80, 0.58)
    love.graphics.polygon("fill", x - 14, y + 3, x + 14, y + 3, x + 10.5, y + 18.5, x - 10.5, y + 18.5)
    -- Frosting swirl puffs
    love.graphics.setColor(OUTLINE)
    love.graphics.circle("fill", x - 11, y + 1, 9.5)
    love.graphics.circle("fill", x + 11, y + 1, 9.5)
    love.graphics.circle("fill", x, y - 6, 12.5)
    love.graphics.setColor(c)
    love.graphics.circle("fill", x - 11, y + 1, 7.8)
    love.graphics.circle("fill", x + 11, y + 1, 7.8)
    love.graphics.circle("fill", x, y - 6, 10.8)
    -- Colorful sprinkles
    love.graphics.setColor(1.0, 0.92, 0.42)
    love.graphics.circle("fill", x - 7, y - 7, 1.8)
    love.graphics.setColor(0.56, 0.92, 0.96)
    love.graphics.circle("fill", x + 6, y - 8, 1.8)
    love.graphics.setColor(1.0, 0.56, 0.78)
    love.graphics.circle("fill", x + 1, y - 12, 1.8)
    -- Cherry on top
    love.graphics.setColor(OUTLINE)
    love.graphics.circle("fill", x, y - 18, 5.5)
    love.graphics.setColor(1.0, 0.36, 0.54)
    love.graphics.circle("fill", x, y - 18, 4.2)
    love.graphics.setColor(1, 1, 1, 0.7)
    love.graphics.circle("fill", x - 1.4, y - 19.4, 1.4)
    drawCuteFace(x, y + 10, 0.68, true)

  elseif tg.kind == "kitty" then
    -- Pointy cat ears
    love.graphics.setColor(OUTLINE)
    love.graphics.polygon("fill", x - 17, y - 5, x - 14, y - 22, x - 3, y - 13)
    love.graphics.polygon("fill", x + 17, y - 5, x + 14, y - 22, x + 3, y - 13)
    love.graphics.setColor(c)
    love.graphics.polygon("fill", x - 15, y - 6, x - 13, y - 19, x - 5, y - 12)
    love.graphics.polygon("fill", x + 15, y - 6, x + 13, y - 19, x + 5, y - 12)
    love.graphics.setColor(1.0, 0.74, 0.86)
    love.graphics.polygon("fill", x - 13.5, y - 8, x - 12.5, y - 16, x - 7.5, y - 11.5)
    love.graphics.polygon("fill", x + 13.5, y - 8, x + 12.5, y - 16, x + 7.5, y - 11.5)
    love.graphics.setColor(OUTLINE)
    love.graphics.ellipse("fill", x, y, 20.5, 17.5)
    love.graphics.setColor(c)
    love.graphics.ellipse("fill", x, y, 18.5, 15.5)
    love.graphics.setColor(1.0, 0.88, 0.36)
    drawStarFill(x, y - 9, 4.8, 2.2, 5)
    love.graphics.setColor(OUTLINE)
    love.graphics.setLineWidth(1.5)
    love.graphics.line(x - 15, y + 1, x - 23, y - 1)
    love.graphics.line(x - 15, y + 5, x - 23, y + 6)
    love.graphics.line(x + 15, y + 1, x + 23, y - 1)
    love.graphics.line(x + 15, y + 5, x + 23, y + 6)
    drawCuteFace(x, y + 2, 0.82, false)

  elseif tg.kind == "donut" then
    love.graphics.setColor(OUTLINE)
    love.graphics.circle("fill", x, y, 20.5)
    love.graphics.setColor(0.96, 0.78, 0.52)
    love.graphics.circle("fill", x, y, 18.5)
    love.graphics.setColor(c)
    love.graphics.circle("fill", x, y - 1, 15.5)
    love.graphics.setColor(0.42, 0.34, 0.62)
    love.graphics.circle("fill", x, y + 2, 5.2)
    love.graphics.setColor(OUTLINE)
    love.graphics.setLineWidth(1.8)
    love.graphics.circle("line", x, y + 2, 5.2)
    -- Sprinkles
    local sp = { { -11, -2, 1, 0.9, 0.4 }, { 11, -3, 0.5, 0.95, 0.95 }, { 10, 8, 1, 0.6, 0.8 }, { -9, 9, 0.7, 0.95, 0.6 } }
    for _, s in ipairs(sp) do
      love.graphics.setColor(s[3], s[4], s[5])
      love.graphics.circle("fill", x + s[1], y + s[2], 2.0)
    end
    -- Cute eyes & cheeks on the top frosting above the hole!
    love.graphics.setColor(0.22, 0.12, 0.26)
    love.graphics.circle("fill", x - 5.5, y - 8.5, 2.2)
    love.graphics.circle("fill", x + 5.5, y - 8.5, 2.2)
    love.graphics.setColor(1, 1, 1)
    love.graphics.circle("fill", x - 6.2, y - 9.2, 0.9)
    love.graphics.circle("fill", x + 4.8, y - 9.2, 0.9)
    love.graphics.setColor(1.0, 0.52, 0.68, 0.65)
    love.graphics.ellipse("fill", x - 9.2, y - 6.2, 2.2, 1.4)
    love.graphics.ellipse("fill", x + 9.2, y - 6.2, 2.2, 1.4)

  elseif tg.kind == "icecream" then
    love.graphics.setColor(OUTLINE)
    love.graphics.polygon("fill", x - 12, y + 2, x + 12, y + 2, x, y + 24)
    love.graphics.setColor(0.95, 0.76, 0.48)
    love.graphics.polygon("fill", x - 10, y + 3, x + 10, y + 3, x, y + 21)
    love.graphics.setColor(OUTLINE)
    love.graphics.circle("fill", x, y - 6, 15)
    love.graphics.circle("fill", x - 10, y + 1, 6.5)
    love.graphics.circle("fill", x + 10, y + 1, 6.5)
    love.graphics.setColor(c)
    love.graphics.circle("fill", x, y - 6, 13)
    love.graphics.circle("fill", x - 10, y + 1, 5)
    love.graphics.circle("fill", x + 10, y + 1, 5)
    love.graphics.setColor(1.0, 0.38, 0.56)
    love.graphics.circle("fill", x, y - 19, 4.2)
    drawCuteFace(x, y - 5, 0.76, true)

  elseif tg.kind == "lollipop" then
    love.graphics.setColor(1, 0.96, 0.98)
    love.graphics.setLineWidth(4)
    love.graphics.line(x, y + 8, x, y + 24)
    love.graphics.setColor(OUTLINE)
    love.graphics.circle("fill", x, y - 4, 17.5)
    love.graphics.setColor(c)
    love.graphics.circle("fill", x, y - 4, 15.5)
    love.graphics.setColor(1, 1, 1, 0.65)
    love.graphics.setLineWidth(2.6)
    love.graphics.arc("line", "open", x, y - 4, 10.5, 0, math.pi * 1.45)
    love.graphics.arc("line", "open", x, y - 4, 5.5, math.pi * 0.4, math.pi * 1.8)
    drawCuteFace(x, y - 4, 0.76, true)

  elseif tg.kind == "candy" then
    love.graphics.setColor(OUTLINE)
    love.graphics.polygon("fill", x - 14, y, x - 24, y - 10, x - 24, y + 10)
    love.graphics.polygon("fill", x + 14, y, x + 24, y - 10, x + 24, y + 10)
    love.graphics.ellipse("fill", x, y, 16, 13)
    love.graphics.setColor(c)
    love.graphics.polygon("fill", x - 14, y, x - 22, y - 8, x - 22, y + 8)
    love.graphics.polygon("fill", x + 14, y, x + 22, y - 8, x + 22, y + 8)
    love.graphics.ellipse("fill", x, y, 14, 11)
    love.graphics.setColor(1, 1, 1, 0.45)
    love.graphics.rectangle("fill", x - 6, y - 10, 4, 20)
    love.graphics.rectangle("fill", x + 3, y - 10, 4, 20)
    drawCuteFace(x, y, 0.74, true)

  elseif tg.kind == "sun" then
    local rot = World.time * 0.8 + tg.phase
    love.graphics.setColor(1.0, 0.86, 0.32)
    local verts = drawStarFill(x, y, 23, 15, 10, rot)
    love.graphics.setColor(OUTLINE)
    love.graphics.setLineWidth(1.8)
    love.graphics.polygon("line", verts)
    love.graphics.setColor(1.0, 0.92, 0.42)
    love.graphics.circle("fill", x, y, 14)
    drawCuteFace(x, y + 1, 0.80, true)

  elseif tg.kind == "rainbow" then
    local cols = { { 1, 0.52, 0.72 }, { 1, 0.84, 0.38 }, { 0.54, 0.92, 0.76 }, { 0.58, 0.80, 1 } }
    for i, rc in ipairs(cols) do
      love.graphics.setColor(rc)
      love.graphics.setLineWidth(4.2)
      love.graphics.arc("line", "open", x, y + 10, 21 - (i - 1) * 3.8, math.pi, math.pi * 2)
    end
    love.graphics.setColor(1, 0.97, 1)
    love.graphics.circle("fill", x - 17, y + 11, 7)
    love.graphics.circle("fill", x + 17, y + 11, 7)
    drawCuteFace(x, y + 4, 0.72, true)

  elseif tg.kind == "crown" then
    love.graphics.setColor(1.0, 0.86, 0.32)
    local cv = { x - 18, y + 12, x - 20, y - 10, x - 8, y + 1, x, y - 16, x + 8, y + 1, x + 20, y - 10, x + 18, y + 12 }
    love.graphics.polygon("fill", cv)
    love.graphics.setColor(OUTLINE)
    love.graphics.setLineWidth(2.2)
    love.graphics.polygon("line", cv)
    love.graphics.setColor(1.0, 0.45, 0.76)
    love.graphics.circle("fill", x, y - 3, 3.6)
    love.graphics.setColor(0.48, 0.90, 0.98)
    love.graphics.circle("fill", x - 11, y + 4, 2.5)
    love.graphics.circle("fill", x + 11, y + 4, 2.5)
    drawCuteFace(x, y + 6, 0.68, true)

  elseif tg.kind == "bear" then
    love.graphics.setColor(OUTLINE)
    love.graphics.circle("fill", x - 14, y - 13, 8.5)
    love.graphics.circle("fill", x + 14, y - 13, 8.5)
    love.graphics.circle("fill", x, y, 19.5)
    love.graphics.setColor(0.78, 0.56, 0.40)
    love.graphics.circle("fill", x - 14, y - 13, 6.8)
    love.graphics.circle("fill", x + 14, y - 13, 6.8)
    love.graphics.circle("fill", x, y, 17.5)
    love.graphics.setColor(0.96, 0.84, 0.72)
    love.graphics.circle("fill", x - 14, y - 13, 3.5)
    love.graphics.circle("fill", x + 14, y - 13, 3.5)
    love.graphics.ellipse("fill", x, y + 5, 8.5, 6.5)
    drawCuteFace(x, y + 1, 0.82, false)

  elseif tg.kind == "puppy" then
    love.graphics.setColor(OUTLINE)
    drawRotatedEllipse("fill", x - 18, y + 2, 6.5, 13, 0.25)
    drawRotatedEllipse("fill", x + 18, y + 2, 6.5, 13, -0.25)
    love.graphics.circle("fill", x, y, 18.5)
    love.graphics.setColor(0.86, 0.66, 0.48)
    drawRotatedEllipse("fill", x - 18, y + 2, 4.8, 11, 0.25)
    drawRotatedEllipse("fill", x + 18, y + 2, 4.8, 11, -0.25)
    love.graphics.setColor(0.98, 0.90, 0.78)
    love.graphics.circle("fill", x, y, 16.5)
    love.graphics.setColor(0.86, 0.66, 0.48)
    love.graphics.circle("fill", x - 7, y - 4, 6.2)
    drawCuteFace(x, y + 1, 0.82, true)

  elseif tg.kind == "chick" then
    local flap = math.sin(World.time * 12 + tg.phase) * 0.25
    -- Little orange feet
    love.graphics.setColor(1.0, 0.60, 0.24)
    love.graphics.ellipse("fill", x - 6, y + 19, 4.5, 2.4)
    love.graphics.ellipse("fill", x + 6, y + 19, 4.5, 2.4)
    -- Flapping little wings
    love.graphics.setColor(OUTLINE)
    drawRotatedEllipse("fill", x - 18, y + 2, 6.5, 9.5, 0.35 + flap)
    drawRotatedEllipse("fill", x + 18, y + 2, 6.5, 9.5, -0.35 - flap)
    love.graphics.setColor(1.0, 0.90, 0.36)
    drawRotatedEllipse("fill", x - 18, y + 2, 4.8, 7.8, 0.35 + flap)
    drawRotatedEllipse("fill", x + 18, y + 2, 4.8, 7.8, -0.35 - flap)
    -- Round fluffy body + head tuft
    love.graphics.setColor(OUTLINE)
    love.graphics.circle("fill", x, y, 18.5)
    love.graphics.setColor(1.0, 0.92, 0.42)
    love.graphics.circle("fill", x, y, 16.5)
    love.graphics.circle("fill", x - 2, y - 17, 3.8)
    love.graphics.circle("fill", x + 2.5, y - 16.5, 3.2)
    -- Cute eyes, rosy cheeks & clean orange diamond beak
    love.graphics.setColor(0.22, 0.12, 0.26)
    love.graphics.circle("fill", x - 6, y - 3, 2.5)
    love.graphics.circle("fill", x + 6, y - 3, 2.5)
    love.graphics.setColor(1, 1, 1)
    love.graphics.circle("fill", x - 6.8, y - 3.8, 1.0)
    love.graphics.circle("fill", x + 5.2, y - 3.8, 1.0)
    love.graphics.setColor(1.0, 0.56, 0.68, 0.65)
    love.graphics.ellipse("fill", x - 10, y + 1, 2.8, 1.8)
    love.graphics.ellipse("fill", x + 10, y + 1, 2.8, 1.8)
    love.graphics.setColor(1.0, 0.58, 0.22)
    love.graphics.polygon("fill", x - 4.5, y + 1, x, y - 2, x + 4.5, y + 1, x, y + 6.5)

  elseif tg.kind == "frog" then
    love.graphics.setColor(OUTLINE)
    love.graphics.circle("fill", x - 11, y - 14, 8.5)
    love.graphics.circle("fill", x + 11, y - 14, 8.5)
    love.graphics.ellipse("fill", x, y + 2, 20, 15.5)
    love.graphics.setColor(0.56, 0.90, 0.62)
    love.graphics.circle("fill", x - 11, y - 14, 6.8)
    love.graphics.circle("fill", x + 11, y - 14, 6.8)
    love.graphics.ellipse("fill", x, y + 2, 18, 13.5)
    drawCuteFace(x, y + 1, 0.82, true)

  elseif tg.kind == "bee" then
    local flap = math.sin(World.time * 16 + tg.phase) * 0.2
    love.graphics.setColor(0.92, 0.96, 1.0, 0.85)
    drawRotatedEllipse("fill", x - 8, y - 15, 7, 10, -0.4 + flap)
    drawRotatedEllipse("fill", x + 8, y - 15, 7, 10, 0.4 - flap)
    love.graphics.setColor(OUTLINE)
    love.graphics.ellipse("fill", x, y + 2, 19.5, 15)
    love.graphics.setColor(1.0, 0.88, 0.34)
    love.graphics.ellipse("fill", x, y + 2, 17.5, 13)
    love.graphics.setColor(0.28, 0.18, 0.30)
    love.graphics.rectangle("fill", x - 12, y - 8, 4, 20)
    love.graphics.rectangle("fill", x + 8, y - 8, 4, 20)
    drawCuteFace(x, y + 2, 0.76, true)

  elseif tg.kind == "ladybug" then
    love.graphics.setColor(OUTLINE)
    love.graphics.circle("fill", x, y, 19.5)
    love.graphics.setColor(1.0, 0.42, 0.54)
    love.graphics.circle("fill", x, y, 17.5)
    love.graphics.setColor(0.26, 0.16, 0.30)
    love.graphics.arc("fill", x, y, 17.5, math.pi * 1.15, math.pi * 1.85)
    love.graphics.circle("fill", x - 9, y + 4, 3.2)
    love.graphics.circle("fill", x + 9, y + 4, 3.2)
    love.graphics.circle("fill", x, y + 11, 2.8)
    drawCuteFace(x, y + 1, 0.78, true)

  elseif tg.kind == "strawberry" then
    -- Plump, rounded storybook strawberry with golden seeds & scalloped leaf cap
    love.graphics.setColor(0.86, 0.24, 0.42)
    love.graphics.circle("fill", x - 5, y - 3, 12.5)
    love.graphics.circle("fill", x + 5, y - 3, 12.5)
    love.graphics.ellipse("fill", x, y + 6, 13.5, 12.5)
    love.graphics.setColor(1.0, 0.40, 0.56)
    love.graphics.circle("fill", x - 5, y - 3, 11.2)
    love.graphics.circle("fill", x + 5, y - 3, 11.2)
    love.graphics.ellipse("fill", x, y + 5.5, 12.2, 11.2)
    -- Little golden strawberry seeds
    love.graphics.setColor(1.0, 0.90, 0.52, 0.85)
    love.graphics.circle("fill", x - 9, y + 4, 1.4)
    love.graphics.circle("fill", x + 9, y + 4, 1.4)
    love.graphics.circle("fill", x - 5, y + 11, 1.4)
    love.graphics.circle("fill", x + 5, y + 11, 1.4)
    love.graphics.circle("fill", x, y + 13, 1.4)
    -- Cute scalloped green leaf cap & tiny stem
    love.graphics.setColor(0.36, 0.78, 0.46)
    love.graphics.setLineWidth(2.6)
    love.graphics.line(x, y - 14, x, y - 20)
    love.graphics.ellipse("fill", x - 8, y - 13, 6.2, 3.4)
    love.graphics.ellipse("fill", x + 8, y - 13, 6.2, 3.4)
    love.graphics.ellipse("fill", x, y - 12, 6.5, 3.8)
    drawCuteFace(x, y + 1, 0.78, true)

  elseif tg.kind == "peach" then
    -- Bright, glossy red apple with brown stem & green leaf
    love.graphics.setColor(0.52, 0.34, 0.22)
    love.graphics.setLineWidth(3.2)
    love.graphics.line(x, y - 11, x + 2, y - 21)
    love.graphics.setColor(0.86, 0.20, 0.30)
    love.graphics.circle("fill", x - 6, y + 1, 13.5)
    love.graphics.circle("fill", x + 6, y + 1, 13.5)
    love.graphics.ellipse("fill", x, y + 6, 15, 11.5)
    love.graphics.setColor(0.98, 0.30, 0.38)
    love.graphics.circle("fill", x - 6, y + 1, 12)
    love.graphics.circle("fill", x + 6, y + 1, 12)
    love.graphics.ellipse("fill", x, y + 5.5, 13.5, 10)
    -- Glossy shine & crisp green leaf
    love.graphics.setColor(1, 1, 1, 0.42)
    drawRotatedEllipse("fill", x - 9, y - 5, 4.5, 2.5, -0.5)
    love.graphics.setColor(0.42, 0.84, 0.48)
    drawRotatedEllipse("fill", x + 7, y - 16, 6.8, 3.6, -0.45)
    drawCuteFace(x, y + 3, 0.78, true)

  elseif tg.kind == "mushroom" then
    love.graphics.setColor(OUTLINE)
    love.graphics.rectangle("fill", x - 10, y + 2, 20, 17, 6, 6)
    love.graphics.setColor(0.98, 0.92, 0.84)
    love.graphics.rectangle("fill", x - 8, y + 3, 16, 15, 5, 5)
    love.graphics.setColor(OUTLINE)
    love.graphics.arc("fill", x, y + 4, 21, math.pi, math.pi * 2)
    love.graphics.setColor(c)
    love.graphics.arc("fill", x, y + 4, 19, math.pi, math.pi * 2)
    love.graphics.setColor(1, 1, 1, 0.85)
    love.graphics.circle("fill", x - 8, y - 6, 3.8)
    love.graphics.circle("fill", x + 7, y - 8, 3.2)
    love.graphics.circle("fill", x + 1, y - 2, 2.5)
    drawCuteFace(x, y + 10, 0.66, true)

  elseif tg.kind == "daisy" then
    for i = 0, 7 do
      local a = (i / 8) * math.pi * 2 + wobble
      local px, py = x + math.cos(a) * 13, y + math.sin(a) * 13
      love.graphics.setColor(OUTLINE)
      love.graphics.circle("fill", px, py, 8.2)
    end
    for i = 0, 7 do
      local a = (i / 8) * math.pi * 2 + wobble
      local px, py = x + math.cos(a) * 13, y + math.sin(a) * 13
      love.graphics.setColor(1.0, 0.97, 1.0)
      love.graphics.circle("fill", px, py, 6.6)
    end
    love.graphics.setColor(1.0, 0.86, 0.36)
    love.graphics.circle("fill", x, y, 11.5)
    drawCuteFace(x, y + 1, 0.72, true)

  elseif tg.kind == "tulip" then
    -- Juicy smiling watermelon slice!
    love.graphics.setColor(0.34, 0.78, 0.46)
    love.graphics.arc("fill", x, y - 6, 21, 0.1 * math.pi, 0.9 * math.pi)
    love.graphics.setColor(0.94, 0.98, 0.92)
    love.graphics.arc("fill", x, y - 6, 17.5, 0.1 * math.pi, 0.9 * math.pi)
    love.graphics.setColor(1.00, 0.42, 0.56)
    love.graphics.arc("fill", x, y - 6, 15.5, 0.1 * math.pi, 0.9 * math.pi)
    -- Little dark watermelon seeds
    love.graphics.setColor(0.24, 0.14, 0.22)
    love.graphics.circle("fill", x - 9, y + 1, 1.4)
    love.graphics.circle("fill", x + 9, y + 1, 1.4)
    love.graphics.circle("fill", x, y + 6.5, 1.4)
    drawCuteFace(x, y + 0.5, 0.72, true)

  elseif tg.kind == "owl" then
    love.graphics.setColor(OUTLINE)
    love.graphics.ellipse("fill", x, y + 1, 19, 19)
    love.graphics.polygon("fill", x - 15, y - 10, x - 14, y - 21, x - 5, y - 14)
    love.graphics.polygon("fill", x + 15, y - 10, x + 14, y - 21, x + 5, y - 14)
    love.graphics.setColor(c)
    love.graphics.ellipse("fill", x, y + 1, 17, 17)
    love.graphics.setColor(1, 0.96, 0.92)
    love.graphics.circle("fill", x - 6.5, y - 3, 6.5)
    love.graphics.circle("fill", x + 6.5, y - 3, 6.5)
    love.graphics.setColor(1.0, 0.76, 0.34)
    love.graphics.polygon("fill", x - 3.5, y + 1, x + 3.5, y + 1, x, y + 6)
    drawCuteFace(x, y - 2, 0.76, false)

  elseif tg.kind == "panda" then
    love.graphics.setColor(0.22, 0.16, 0.24)
    love.graphics.circle("fill", x - 14, y - 13, 7.5)
    love.graphics.circle("fill", x + 14, y - 13, 7.5)
    love.graphics.setColor(OUTLINE)
    love.graphics.circle("fill", x, y, 19.5)
    love.graphics.setColor(0.98, 0.98, 1.0)
    love.graphics.circle("fill", x, y, 17.5)
    love.graphics.setColor(0.24, 0.18, 0.26)
    drawRotatedEllipse("fill", x - 7, y - 1, 5.5, 4.5, -0.3)
    drawRotatedEllipse("fill", x + 7, y - 1, 5.5, 4.5, 0.3)
    drawCuteFace(x, y + 1, 0.80, false)

  elseif tg.kind == "piggy" then
    love.graphics.setColor(OUTLINE)
    love.graphics.circle("fill", x - 13, y - 13, 7)
    love.graphics.circle("fill", x + 13, y - 13, 7)
    love.graphics.circle("fill", x, y, 19.5)
    love.graphics.setColor(1.0, 0.72, 0.84)
    love.graphics.circle("fill", x - 13, y - 13, 5.5)
    love.graphics.circle("fill", x + 13, y - 13, 5.5)
    love.graphics.circle("fill", x, y, 17.5)
    love.graphics.setColor(1.0, 0.56, 0.74)
    love.graphics.ellipse("fill", x, y + 4, 7.5, 5.2)
    love.graphics.setColor(OUTLINE)
    love.graphics.circle("fill", x - 2.5, y + 4, 1.4)
    love.graphics.circle("fill", x + 2.5, y + 4, 1.4)
    drawCuteFace(x, y - 2, 0.78, false)

  elseif tg.kind == "fox" then
    love.graphics.setColor(OUTLINE)
    love.graphics.polygon("fill", x - 18, y - 4, x - 14, y - 23, x - 3, y - 13)
    love.graphics.polygon("fill", x + 18, y - 4, x + 14, y - 23, x + 3, y - 13)
    love.graphics.ellipse("fill", x, y + 1, 20, 16)
    love.graphics.setColor(1.0, 0.62, 0.38)
    love.graphics.polygon("fill", x - 16, y - 5, x - 13, y - 20, x - 4, y - 12)
    love.graphics.polygon("fill", x + 16, y - 5, x + 13, y - 20, x + 4, y - 12)
    love.graphics.ellipse("fill", x, y + 1, 18, 14)
    love.graphics.setColor(1.0, 0.96, 0.92)
    love.graphics.ellipse("fill", x - 9, y + 6, 8, 6)
    love.graphics.ellipse("fill", x + 9, y + 6, 8, 6)
    drawCuteFace(x, y + 1, 0.80, false)

  elseif tg.kind == "balloon" then
    love.graphics.setColor(1, 1, 1, 0.75)
    love.graphics.setLineWidth(1.8)
    love.graphics.line(x, y + 16, x + math.sin(World.time * 3 + tg.phase) * 4, y + 28)
    love.graphics.setColor(OUTLINE)
    love.graphics.ellipse("fill", x, y - 2, 16.5, 19.5)
    love.graphics.setColor(c)
    love.graphics.ellipse("fill", x, y - 2, 14.5, 17.5)
    love.graphics.setColor(1, 1, 1, 0.45)
    drawRotatedEllipse("fill", x - 6, y - 10, 4.5, 7, -0.3)
    drawCuteFace(x, y - 1, 0.78, true)

  elseif tg.kind == "gift" then
    love.graphics.setColor(OUTLINE)
    love.graphics.rectangle("fill", x - 17, y - 13, 34, 30, 5, 5)
    love.graphics.setColor(c)
    love.graphics.rectangle("fill", x - 15, y - 11, 30, 26, 4, 4)
    love.graphics.setColor(1.0, 0.88, 0.36)
    love.graphics.rectangle("fill", x - 3.5, y - 11, 7, 26)
    love.graphics.rectangle("fill", x - 15, y - 2, 30, 6)
    love.graphics.circle("fill", x - 6, y - 15, 5)
    love.graphics.circle("fill", x + 6, y - 15, 5)
    drawCuteFace(x, y + 5, 0.72, true)

  elseif tg.kind == "potion" then
    -- Sparkly faceted princess diamond gem!
    love.graphics.setColor(OUTLINE)
    love.graphics.polygon("fill", x - 12, y - 16, x + 12, y - 16, x + 21, y - 4, x, y + 19, x - 21, y - 4)
    love.graphics.setColor(0.52, 0.90, 1.00)
    love.graphics.polygon("fill", x - 10.5, y - 14, x + 10.5, y - 14, x + 18.5, y - 4, x, y + 16.5, x - 18.5, y - 4)
    -- Top bright facet & side highlight
    love.graphics.setColor(0.84, 0.98, 1.00)
    love.graphics.polygon("fill", x - 10.5, y - 14, x + 10.5, y - 14, x + 7, y - 4, x - 7, y - 4)
    love.graphics.setColor(1, 1, 1, 0.60)
    love.graphics.polygon("fill", x - 7, y - 4, x + 7, y - 4, x, y + 15)
    drawCuteFace(x, y - 2, 0.74, true)

  elseif tg.kind == "plane" then
    love.graphics.setColor(OUTLINE)
    love.graphics.polygon("fill", x - 20, y + 6, x + 21, y - 10, x + 6, y + 18, x - 3, y + 9)
    love.graphics.setColor(0.98, 0.96, 1.0)
    love.graphics.polygon("fill", x - 17, y + 5, x + 18, y - 8, x + 5, y + 15, x - 2, y + 8)
    love.graphics.setColor(c)
    love.graphics.polygon("fill", x - 2, y + 8, x + 18, y - 8, x + 5, y + 15)
    drawCuteFace(x, y + 2, 0.66, true)

  elseif tg.kind == "rocket" then
    love.graphics.setColor(1.0, 0.72, 0.34)
    love.graphics.polygon("fill", x - 6, y + 14, x + 6, y + 14, x, y + 24 + math.sin(World.time * 18) * 3)
    love.graphics.setColor(OUTLINE)
    love.graphics.polygon("fill", x - 16, y + 14, x - 10, y + 2, x + 10, y + 2, x + 16, y + 14)
    love.graphics.ellipse("fill", x, y - 2, 13, 19)
    love.graphics.setColor(c)
    love.graphics.polygon("fill", x - 14, y + 13, x - 8, y + 3, x + 8, y + 3, x + 14, y + 13)
    love.graphics.setColor(0.98, 0.96, 1.0)
    love.graphics.ellipse("fill", x, y - 2, 11, 17)
    love.graphics.setColor(0.56, 0.88, 0.98)
    love.graphics.circle("fill", x, y - 4, 7.5)
    drawCuteFace(x, y - 4, 0.64, true)

  elseif tg.kind == "planet" then
    love.graphics.setColor(OUTLINE)
    love.graphics.circle("fill", x, y, 16.5)
    love.graphics.setColor(c)
    love.graphics.circle("fill", x, y, 14.5)
    love.graphics.setColor(1.0, 0.92, 0.56)
    love.graphics.setLineWidth(4.2)
    drawRotatedEllipse("line", x, y + 2, 23, 6.5, -0.25)
    drawCuteFace(x, y - 1, 0.76, true)

  elseif tg.kind == "musicnote" then
    love.graphics.setColor(OUTLINE)
    love.graphics.circle("fill", x - 5, y + 8, 13)
    love.graphics.rectangle("fill", x + 3, y - 18, 6.5, 26)
    love.graphics.polygon("fill", x + 4, y - 18, x + 19, y - 12, x + 19, y - 4, x + 4, y - 10)
    love.graphics.setColor(c)
    love.graphics.circle("fill", x - 5, y + 8, 11)
    love.graphics.rectangle("fill", x + 4.5, y - 16, 3.5, 24)
    love.graphics.polygon("fill", x + 5, y - 16, x + 17, y - 11, x + 17, y - 6, x + 5, y - 11)
    drawCuteFace(x - 5, y + 8, 0.68, true)

  elseif tg.kind == "bow" then
    love.graphics.setColor(OUTLINE)
    drawRotatedEllipse("fill", x - 13, y, 12, 10, -0.25)
    drawRotatedEllipse("fill", x + 13, y, 12, 10, 0.25)
    love.graphics.circle("fill", x, y, 9.5)
    love.graphics.setColor(c)
    drawRotatedEllipse("fill", x - 13, y, 10, 8, -0.25)
    drawRotatedEllipse("fill", x + 13, y, 10, 8, 0.25)
    love.graphics.circle("fill", x, y, 7.8)
    drawCuteFace(x, y + 1, 0.62, true)

  elseif tg.kind == "shell" then
    love.graphics.setColor(OUTLINE)
    love.graphics.arc("fill", x, y + 12, 21, math.pi * 1.05, math.pi * 1.95)
    love.graphics.setColor(c)
    love.graphics.arc("fill", x, y + 12, 19, math.pi * 1.05, math.pi * 1.95)
    love.graphics.setColor(1, 0.96, 0.98)
    love.graphics.circle("fill", x, y + 6, 7.5)
    drawCuteFace(x, y + 1, 0.72, true)

  elseif tg.kind == "octopus" then
    for i = -2, 2 do
      love.graphics.setColor(OUTLINE)
      love.graphics.circle("fill", x + i * 7.5, y + 14, 5.5)
      love.graphics.setColor(c)
      love.graphics.circle("fill", x + i * 7.5, y + 14, 4.0)
    end
    love.graphics.setColor(OUTLINE)
    love.graphics.circle("fill", x, y - 1, 18)
    love.graphics.setColor(c)
    love.graphics.circle("fill", x, y - 1, 16)
    drawCuteFace(x, y, 0.80, true)

  elseif tg.kind == "whale" then
    -- Little water spout
    love.graphics.setColor(0.64, 0.92, 1.0)
    love.graphics.circle("fill", x - 4, y - 20, 3.2)
    love.graphics.circle("fill", x + 4, y - 20, 3.2)
    love.graphics.setColor(OUTLINE)
    love.graphics.polygon("fill", x + 12, y + 2, x + 24, y - 8, x + 22, y + 10)
    love.graphics.ellipse("fill", x - 2, y + 2, 19, 15)
    love.graphics.setColor(0.56, 0.84, 1.0)
    love.graphics.polygon("fill", x + 12, y + 2, x + 22, y - 6, x + 20, y + 8)
    love.graphics.ellipse("fill", x - 2, y + 2, 17, 13)
    love.graphics.setColor(0.94, 0.98, 1.0)
    love.graphics.arc("fill", x - 2, y + 4, 14, 0, math.pi)
    drawCuteFace(x - 4, y + 1, 0.76, true)

  else -- "comet"
    love.graphics.setColor(1.0, 0.72, 0.90, 0.75)
    love.graphics.polygon("fill", x - 4, y - 8, x - 28, y - 14, x - 20, y, x - 28, y + 12, x - 4, y + 8)
    love.graphics.setColor(1.0, 0.92, 0.42)
    local verts = drawStarFill(x + 4, y, 17, 8.5, 5, -math.pi * 0.5 + wobble)
    love.graphics.setColor(OUTLINE)
    love.graphics.setLineWidth(2.0)
    love.graphics.polygon("line", verts)
    drawCuteFace(x + 4, y + 1, 0.72, true)
  end
end

local function drawSmoothLimb(x1, y1, x2, y2, w)
  love.graphics.setLineWidth(w)
  love.graphics.line(x1, y1, x2, y2)
  love.graphics.circle("fill", x1, y1, w * 0.5)
  love.graphics.circle("fill", x2, y2, w * 0.5)
end

local function drawBonusUnicorn(b)
  local x, y = b.x, b.y
  local dir = (b.vx >= 0) and 1 or -1
  local t = World.time

  if unicornSheet and #unicornQuads == 4 then
    love.graphics.push()
    love.graphics.translate(x, y)

    -- Flowing pastel rainbow ribbon trail streaming behind the unicorn
    local trailColors = {
      { 1.00, 0.50, 0.76 },
      { 1.00, 0.84, 0.38 },
      { 0.54, 0.94, 0.78 },
      { 0.72, 0.60, 1.00 },
    }
    local segs = 12
    for band, col in ipairs(trailColors) do
      local yOff = -8 + (band - 1) * 5.2
      for s = 1, segs do
        local frac = s / segs
        local alpha = (1 - frac) * 0.78
        local rx = -dir * (18 + s * 6.5)
        local wave = math.sin(t * 9 - s * 0.55 + band * 0.35) * (2.5 + frac * 3.5)
        love.graphics.setColor(col[1], col[2], col[3], alpha)
        love.graphics.circle("fill", rx, yOff + wave, 4.2 - frac * 1.6)
      end
    end

    -- Smooth ping-pong flying cycle (up -> mid -> down -> mid -> wink-up -> mid -> down -> mid)
    local unicornCycle = { 1, 2, 3, 2, 4, 2, 3, 2 }
    local frame = unicornCycle[(math.floor(t * 5.2) % #unicornCycle) + 1]
    local quad = unicornQuads[frame]
    local _, _, qw, qh = quad:getViewport()
    local scale = 86 / qw
    local hover = math.sin(t * 4.5) * 3.0
    local tilt = math.sin(t * 4.5) * 0.04 * dir
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.draw(unicornSheet, quad, 0, hover, tilt, dir * scale, scale, qw * 0.5, qh * 0.5)

    -- Twinkling golden & pastel sparkles trailing off the rainbow & horn
    for i = 1, 5 do
      local phase = (t * 2.6 + i * 0.62) % 1
      local sx = -dir * (14 + phase * 68)
      local sy = math.sin(t * 7 + i * 1.7) * 14
      local alpha = math.sin(phase * math.pi) * 0.95
      drawSparkle4(sx, sy, 3.5 + (i % 2) * 2.2, alpha)
    end
    -- Horn tip shimmer
    drawSparkle4(dir * 20, -22 + hover, 5.2, 0.65 + 0.35 * math.sin(t * 10))

    love.graphics.pop()
    return
  end

  love.graphics.push()
  love.graphics.translate(x, y)
  love.graphics.scale(dir * 1.15, 1.15)

  -- Shimmering rainbow ribbon trail behind unicorn
  local trailColors = {
    { 1.00, 0.48, 0.74, 0.72 },
    { 1.00, 0.84, 0.36, 0.72 },
    { 0.56, 0.92, 0.78, 0.72 },
    { 0.74, 0.58, 1.00, 0.72 },
  }
  for i, col in ipairs(trailColors) do
    local wave = math.sin(t * 8 + i * 0.6) * 2.2
    love.graphics.setColor(col)
    love.graphics.rectangle("fill", -56, -2 + (i - 1) * 3.0 + wave, 34, 3.0, 1.5, 1.5)
  end

  -- Flowing layered rainbow tail (matching Unicorn Jump)
  local tailWag = math.sin(t * 7) * 2.2
  for i, col in ipairs(trailColors) do
    love.graphics.setColor(col[1], col[2], col[3])
    love.graphics.ellipse("fill", -15 - i * 2.6, 3 + i * 1.9 + tailWag * 0.35, 5.6 - i * 0.4, 3.2)
  end

  -- Back legs with pink hooves
  local legSpread = math.sin(t * 9) * 3.5
  love.graphics.setColor(0.90, 0.86, 0.96)
  love.graphics.setLineWidth(3.6)
  love.graphics.line(-9, 8, -12 - legSpread * 0.5, 20)
  love.graphics.line(7, 8, 9 + legSpread * 0.4, 20)
  love.graphics.setColor(0.95, 0.56, 0.78)
  love.graphics.circle("fill", -12 - legSpread * 0.5, 20.4, 2.3)
  love.graphics.circle("fill", 9 + legSpread * 0.4, 20.4, 2.3)

  -- Slim, graceful unicorn body (soft lavender rim + pure white)
  love.graphics.setColor(0.86, 0.78, 0.96)
  love.graphics.ellipse("fill", 0, 5, 16.5, 9.5)
  love.graphics.setColor(1.00, 0.99, 1.00)
  love.graphics.ellipse("fill", 0, 5, 15.2, 8.2)

  -- Front legs with pink hooves
  love.graphics.setColor(1.00, 0.99, 1.00)
  love.graphics.setLineWidth(3.8)
  love.graphics.line(-4, 9, -5 - legSpread * 0.3, 20.8)
  love.graphics.line(11, 8, 13 + legSpread * 0.5, 20)
  love.graphics.setColor(1.00, 0.62, 0.84)
  love.graphics.circle("fill", -5 - legSpread * 0.3, 21.0, 2.4)
  love.graphics.circle("fill", 13 + legSpread * 0.5, 20.4, 2.4)

  -- Cute feathered flapping wing
  local wingFlap = math.sin(t * 11) * 0.24
  love.graphics.setColor(0.90, 0.82, 0.98)
  drawRotatedEllipse("fill", -2, -1, 10.2, 5.4, -0.35 + wingFlap)
  love.graphics.setColor(1.00, 0.95, 0.99)
  drawRotatedEllipse("fill", -2, -1.5, 8.2, 3.8, -0.35 + wingFlap)

  -- Graceful slender neck
  love.graphics.setColor(1.00, 0.99, 1.00)
  love.graphics.polygon("fill", 6, 3, 14, 3, 16, -11, 7, -11)

  -- Head & snout
  love.graphics.setColor(0.86, 0.78, 0.96)
  love.graphics.circle("fill", 12, -11, 10.2)
  love.graphics.ellipse("fill", 20, -8.5, 6.8, 4.8)
  love.graphics.setColor(1.00, 0.99, 1.00)
  love.graphics.circle("fill", 12, -11, 9.1)
  love.graphics.ellipse("fill", 20, -8.5, 5.9, 4.0)

  -- Cute ear with pink inner
  love.graphics.setColor(0.86, 0.78, 0.96)
  love.graphics.polygon("fill", 6, -18, 9.5, -26.5, 13.5, -18)
  love.graphics.setColor(1.00, 0.99, 1.00)
  love.graphics.polygon("fill", 6.8, -18.5, 9.5, -25, 12.6, -18.5)
  love.graphics.setColor(1.00, 0.72, 0.86)
  love.graphics.polygon("fill", 8.0, -19, 9.6, -22.8, 11.4, -19)

  -- Golden spiral horn with spiral stripes
  love.graphics.setColor(1.00, 0.78, 0.22)
  love.graphics.polygon("fill", 13.5, -18.5, 24.5, -32.5, 19.2, -15.5)
  love.graphics.setColor(1.00, 0.94, 0.56)
  love.graphics.polygon("fill", 14.8, -18.5, 23.5, -31, 18.4, -16.5)
  love.graphics.setColor(1.00, 0.68, 0.14)
  love.graphics.setLineWidth(1.2)
  love.graphics.line(15.8, -21, 19.8, -19.5)
  love.graphics.line(18.2, -25, 21.4, -23.5)

  -- Flowing pastel rainbow mane curls
  love.graphics.setColor(1.00, 0.48, 0.74)
  love.graphics.circle("fill", 6.0, -16.5, 4.8)
  love.graphics.setColor(1.00, 0.84, 0.42)
  love.graphics.circle("fill", 3.5, -11.5, 4.5)
  love.graphics.setColor(0.56, 0.90, 0.84)
  love.graphics.circle("fill", 2.2, -6.2, 4.2)
  love.graphics.setColor(0.76, 0.58, 1.00)
  love.graphics.circle("fill", 1.8, -1.2, 3.8)

  -- Rosy cheek, gentle smile & sparkly eye
  love.graphics.setColor(1.00, 0.62, 0.80, 0.72)
  love.graphics.ellipse("fill", 16.8, -6.8, 3.0, 2.0)
  love.graphics.setColor(0.52, 0.34, 0.56)
  love.graphics.setLineWidth(1.3)
  love.graphics.arc("line", "open", 21.5, -7.5, 2.3, 0.2, math.pi - 0.3)
  love.graphics.setColor(0.20, 0.12, 0.32)
  love.graphics.setLineWidth(1.8)
  love.graphics.arc("line", "open", 14.2, -11.5, 2.8, math.pi * 1.15, math.pi * 1.85)

  love.graphics.pop()
end

local function drawPrincess()
  local p = World.player
  local t = World.time
  local hop = math.sin(p.walkPhase) * 3.5
  if p.happyHop > 0 then
    hop = hop - math.sin((p.happyHop / 0.16) * math.pi) * 10
  end
  if World.state == "win" then
    hop = -math.abs(math.sin(t * 7.5)) * 18
  end

  if princessSheet and #princessQuads == 4 then
    local x = p.x
    local baseY = p.y + 30
    local walkBounce = p.isMoving and (-math.abs(math.sin(p.walkPhase * 0.5)) * 6.5) or 0
    local drawY = baseY + walkBounce
    if p.happyHop > 0 then
      drawY = drawY - math.sin((p.happyHop / 0.16) * math.pi) * 10
    end
    if World.state == "win" then
      drawY = baseY - math.abs(math.sin(t * 7.5)) * 18
    end
    local facing = p.facing or 1

    -- Soft shadow on terrace
    love.graphics.setColor(0.22, 0.14, 0.30, 0.30)
    love.graphics.ellipse("fill", x, baseY + 2, 26, 6)

    -- Pick sprite frame: 1=idle, 2=skip/glide, 3=cast wand, 4=celebrate
    local frame = 1
    local flipX = facing
    local tilt = 0
    if World.state == "win" then
      frame = 4
      flipX = 1
      tilt = math.sin(t * 7.5) * 0.06
    elseif p.wandGlow > 0.10 or p.happyHop > 0 then
      frame = 3
    elseif p.isMoving then
      frame = 2
      tilt = math.sin(p.walkPhase * 0.5) * 0.055 * facing
    end

    -- Draw princess sprite (bottom-aligned to her shoes)
    local glowBoost = math.max(0, p.wandGlow or 0)
    local quad = princessQuads[frame]
    local _, _, qw, qh = quad:getViewport()
    local scale = 122 / qh
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.draw(princessSheet, quad, x, drawY, tilt, flipX * scale, scale, qw * 0.5, qh - 6)

    -- Wand tip position per frame (in screen space relative to princess)
    local wx, wy
    if frame == 4 then
      wx, wy = x - 30, drawY - 91
    elseif frame == 3 then
      wx, wy = x + flipX * 30, drawY - 87
    elseif frame == 2 then
      wx, wy = x + flipX * 34, drawY - 68
    else
      wx, wy = x + flipX * 33, drawY - 61
    end

    -- Twinkling sparkles around the wand tip
    drawSparkle4(wx, wy, 5.5 + glowBoost * 5.0, 0.80 + glowBoost * 0.20)
    for i = 1, 3 do
      local ang = t * 3.2 + i * 2.1
      local dist = 10 + glowBoost * 10 + math.sin(t * 5 + i) * 3
      local sx = wx + math.cos(ang) * dist
      local sy = wy + math.sin(ang) * dist
      local sa = 0.45 + 0.55 * math.max(0, math.sin(t * 6 + i * 1.9))
      drawSparkle4(sx, sy, 3.2 + glowBoost * 2.4, sa)
    end

    -- Subtle fairy-wing shimmer sparkles
    local wingA = 0.35 + 0.45 * math.max(0, math.sin(t * 4.5))
    drawSparkle4(x - flipX * 30, drawY - 61, 3.6, wingA)
    drawSparkle4(x - flipX * 23, drawY - 45, 2.8, 0.35 + 0.45 * math.max(0, math.sin(t * 4.5 + 1.8)))
    return
  end

  local x = p.x
  local y = p.y - 12 + hop
  local wave1 = math.sin(t * 3.2) * 2.5
  local wave2 = math.sin(t * 3.2 + 1.1) * 3.2

  love.graphics.push()
  love.graphics.translate(x, y)
  love.graphics.scale(1.28, 1.28)

  -- Soft shadow on terrace
  love.graphics.setColor(0.22, 0.14, 0.30, 0.32)
  love.graphics.ellipse("fill", 0, 34 - hop * 0.75, 24, 5.5)

  -- 1. Sleek, straight shoulder-length dark hair behind (matching cover art!)
  local sway = math.sin(t * 2.6) * 1.4
  love.graphics.setColor(0.14, 0.10, 0.13)
  love.graphics.polygon("fill",
    -13, -23,
     13, -23,
     16 + sway * 0.5, 6,
     11 + sway, 10,
    -11 + sway, 10,
    -16 + sway * 0.5, 6
  )
  -- Soft glossy straight-hair sheen streaks
  love.graphics.setColor(0.24, 0.18, 0.20, 0.75)
  love.graphics.polygon("fill", -11, -18, -7, -18, -9 + sway * 0.5, 7, -13 + sway * 0.5, 5)
  love.graphics.polygon("fill", 7, -18, 11, -18, 13 + sway * 0.5, 5, 9 + sway * 0.5, 7)

  -- Tiny rose-pink shoes peeking under gown
  local step = math.sin(p.walkPhase) * 2.2
  love.graphics.setColor(0.92, 0.38, 0.66)
  love.graphics.ellipse("fill", -8, 32 + step, 5.0, 2.8)
  love.graphics.ellipse("fill", 8, 32 - step, 5.0, 2.8)

  -- 2. Clean, graceful pastel-pink ballgown (no weird flaps!)
  love.graphics.setColor(0.96, 0.48, 0.76)
  love.graphics.polygon("fill", -9, 4, 9, 4, 24, 31, -24, 31)
  -- Soft lighter satin center panel
  love.graphics.setColor(1.00, 0.74, 0.90)
  love.graphics.polygon("fill", -5, 5, 5, 5, 12, 31, -12, 31)
  -- Delicate vertical satin sheen lines
  love.graphics.setColor(1.00, 0.88, 0.96, 0.55)
  love.graphics.setLineWidth(1.2)
  love.graphics.line(-10, 12, -16, 29)
  love.graphics.line(10, 12, 16, 29)
  -- Scalloped lace hem
  love.graphics.setColor(1.00, 0.94, 0.98)
  for i = -3, 3 do
    love.graphics.circle("fill", i * 6.8, 31, 4.0)
  end

  -- 3. Slender neck, bodice, and smooth rounded arms (warm tan skin)
  love.graphics.setColor(0.84, 0.62, 0.46)
  love.graphics.rectangle("fill", -3.2, -9, 6.4, 7, 3, 3) -- neck

  -- Pastel pink bodice + puffed sleeves + golden waist sash (cleanly on top!)
  love.graphics.setColor(1.00, 0.58, 0.82)
  love.graphics.polygon("fill", -8, -4, 8, -4, 9.5, 6, -9.5, 6)
  love.graphics.setColor(1.00, 0.76, 0.90)
  love.graphics.circle("fill", -9, -2, 4.8) -- puffed sleeves
  love.graphics.circle("fill", 9, -2, 4.8)
  love.graphics.setColor(1.00, 0.86, 0.36)
  love.graphics.rectangle("fill", -9.5, 3.5, 19, 3.2, 1.5, 1.5) -- golden waist sash
  love.graphics.setColor(0.76, 0.50, 1.00)
  love.graphics.circle("fill", 0, -0.5, 2.6) -- bodice gem
  love.graphics.setColor(1.00, 0.96, 1.00)
  for i = -2, 2 do
    love.graphics.circle("fill", i * 2.5, -4.5 + math.abs(i) * 0.35, 1.1) -- pearl necklace
  end

  -- Non-wand smooth articulated arm (graceful balance wave)
  local aWave = math.sin(t * 3.4) * 2.2
  love.graphics.setColor(0.84, 0.62, 0.46)
  drawSmoothLimb(-p.facing * 8, -1, -p.facing * 16, 4 + aWave, 3.8)
  drawSmoothLimb(-p.facing * 16, 4 + aWave, -p.facing * 21, 1 + aWave, 3.2)

  -- 4. Head & expressive face (matching Mermaid Rings proportions!)
  love.graphics.setColor(0.84, 0.62, 0.46)
  love.graphics.circle("fill", 0, -18, 12.5)

  -- Soft side bangs & glossy highlight arc
  love.graphics.setColor(0.18, 0.13, 0.15)
  love.graphics.arc("fill", 0, -20, 13.0, math.pi * 1.02, math.pi * 1.98)
  love.graphics.ellipse("fill", -10, -20, 4.5, 7)
  love.graphics.ellipse("fill", 10, -20, 4.5, 7)
  love.graphics.setColor(0.38, 0.29, 0.31, 0.68)
  love.graphics.setLineWidth(2.0)
  love.graphics.arc("line", "open", 0, -20, 9.5, math.pi * 1.18, math.pi * 1.65)

  -- Big sparkling eyes with double catchlights
  love.graphics.setColor(0.16, 0.12, 0.28)
  love.graphics.ellipse("fill", -4.5, -16.5, 2.3, 2.7)
  love.graphics.ellipse("fill", 4.5, -16.5, 2.3, 2.7)
  love.graphics.setColor(1, 1, 1, 0.95)
  love.graphics.circle("fill", -5.2, -17.4, 0.95)
  love.graphics.circle("fill", 3.8, -17.4, 0.95)
  love.graphics.circle("fill", -3.9, -15.7, 0.45)
  love.graphics.circle("fill", 5.1, -15.7, 0.45)

  -- Rosy cheeks & sweet smile
  love.graphics.setColor(1.00, 0.58, 0.72, 0.58)
  love.graphics.ellipse("fill", -7.8, -13.2, 2.6, 1.6)
  love.graphics.ellipse("fill", 7.8, -13.2, 2.6, 1.6)
  love.graphics.setColor(0.56, 0.20, 0.36)
  love.graphics.setLineWidth(1.6)
  love.graphics.arc("line", "open", 0, -14.2, 3.6, 0.25, math.pi - 0.25)

  -- Golden princess tiara with jewels (matching Mermaid Rings!)
  love.graphics.setColor(1.00, 0.86, 0.28)
  love.graphics.polygon("fill", -8, -28, -6, -35, -2, -30, 0, -37.5, 2, -30, 6, -35, 8, -28)
  love.graphics.setColor(1.00, 0.42, 0.78)
  love.graphics.circle("fill", 0, -31.5, 2.0)
  love.graphics.setColor(0.45, 0.94, 0.96)
  love.graphics.circle("fill", -4.5, -30.2, 1.3)
  love.graphics.circle("fill", 4.5, -30.2, 1.3)

  -- 5. BIG, WIDE, JOYFUL SWINGING MAGIC WAND ANIMATION!
  local swingT = (p.wandSwing or 0) / 0.38
  local wandAngle
  if swingT > 0 then
    local prog = 1 - swingT
    local ease = 1 - (1 - prog) * (1 - prog)
    wandAngle = lerp(1.15, -1.35, ease) * p.facing
  else
    wandAngle = (0.35 + math.sin(t * 3.0) * 0.14) * p.facing
  end

  if swingT > 0 then
    love.graphics.setColor(1.0, 0.92, 0.45, swingT * 0.85)
    love.graphics.setLineWidth(4.5 * swingT)
    love.graphics.arc("line", "open", p.facing * 9, -2, 34, -math.pi * 0.92, -math.pi * 0.08)
    love.graphics.setColor(1.0, 0.62, 0.86, swingT * 0.75)
    love.graphics.setLineWidth(2.6 * swingT)
    love.graphics.arc("line", "open", p.facing * 9, -2, 40, -math.pi * 0.88, -math.pi * 0.12)
  end

  love.graphics.push()
  love.graphics.translate(p.facing * 9, -1)
  love.graphics.rotate(wandAngle)

  -- Smooth rounded wand arm
  love.graphics.setColor(0.84, 0.62, 0.46)
  drawSmoothLimb(0, 0, 0, -13, 3.8)
  -- Slender golden-pink wand stick
  love.graphics.setColor(1.00, 0.84, 0.48)
  love.graphics.setLineWidth(2.6)
  love.graphics.line(0, -12, 0, -32)
  -- Soft golden star wand tip
  love.graphics.setColor(1.00, 0.94, 0.56, 0.40)
  love.graphics.circle("fill", 0, -34, 11)
  love.graphics.setColor(1.00, 0.88, 0.30)
  drawStarFill(0, -34, 9.5, 4.6, 5, -math.pi * 0.5 + t * 3.0)
  love.graphics.setColor(1, 1, 1, 0.65)
  drawStarFill(0, -34, 4.8, 2.2, 5, -math.pi * 0.5 + t * 3.0)

  love.graphics.pop()

  love.graphics.pop()
end

local function drawShots()
  local rainbow = {
    { 1.00, 0.52, 0.76 },
    { 1.00, 0.86, 0.38 },
    { 0.52, 0.92, 0.96 },
  }
  for _, s in ipairs(World.shots) do
    -- Shimmering rainbow comet tail
    for i = 1, 3 do
      local rc = rainbow[i]
      love.graphics.setColor(rc[1], rc[2], rc[3], 0.45 - i * 0.10)
      love.graphics.ellipse("fill", s.x + (i - 2) * 3.5, s.y + 10 + i * 7, 4.5 - i * 0.6, 12 + i * 2)
    end
    -- Soft golden halo
    love.graphics.setColor(1.0, 0.95, 0.60, 0.35)
    love.graphics.circle("fill", s.x, s.y, 15)
    -- Crisp spinning 5-point shooting star!
    local rot = -math.pi * 0.5 + s.age * 7
    love.graphics.setColor(1.0, 0.90, 0.34)
    local verts = drawStarFill(s.x, s.y, 13, 6.0, 5, rot)
    love.graphics.setColor(1, 1, 1, 0.85)
    drawStarFill(s.x, s.y, 6.5, 3.0, 5, rot)
    love.graphics.setColor(OUTLINE)
    love.graphics.setLineWidth(1.6)
    love.graphics.polygon("line", verts)
  end
end

local function drawHUD()
  local total = math.max(1, World.waveTotal)
  local maxIcons = math.min(total, 15)
  local spacing = 20
  local startX = 22
  local y = 20

  for i = 1, maxIcons do
    local filled = i <= World.poppedCount
    local sx = startX + (i - 1) * spacing
    if filled then
      love.graphics.setColor(1.0, 0.90, 0.34)
      local verts = drawStarFill(sx, y, 8.2, 4.0, 5)
      love.graphics.setColor(OUTLINE)
      love.graphics.setLineWidth(1.2)
      love.graphics.polygon("line", verts)
    else
      love.graphics.setColor(1.0, 1.0, 1.0, 0.28)
      drawStarFill(sx, y, 6.8, 3.3, 5)
    end
  end

  local crowns = math.min(World.level - 1, 6)
  for i = 1, crowns do
    local cx = W - 24 - (i - 1) * 24
    local cy = 22
    love.graphics.setColor(1.0, 0.86, 0.30)
    love.graphics.polygon("fill", cx - 7, cy + 4, cx - 8, cy - 4, cx - 3, cy, cx, cy - 6, cx + 3, cy, cx + 8, cy - 4, cx + 7, cy + 4)
    love.graphics.setColor(OUTLINE)
    love.graphics.setLineWidth(1.2)
    love.graphics.polygon("line", cx - 7, cy + 4, cx - 8, cy - 4, cx - 3, cy, cx, cy - 6, cx + 3, cy, cx + 8, cy - 4, cx + 7, cy + 4)
  end
end

local INTRO_SHOWCASE = {
  { kind = "star",      color = { 1.00, 0.86, 0.36 } },
  { kind = "bunny",     color = { 0.82, 0.72, 1.00 } },
  { kind = "butterfly", color = { 1.00, 0.64, 0.84 } },
  { kind = "cupcake",   color = { 0.58, 0.90, 0.98 } },
  { kind = "heart",     color = { 1.00, 0.58, 0.78 } },
  { kind = "kitty",     color = { 0.64, 0.94, 0.76 } },
  { kind = "rainbow",   color = { 1.00, 0.80, 0.54 } },
}

local function drawIntroShowcase()
  local t = World.introTimer
  -- Rainbow arc of cute sky-buddies popping in & dancing overhead
  for i, item in ipairs(INTRO_SHOWCASE) do
    local delay = (i - 1) * 0.14
    local pop = math.max(0, math.min(1, (t - delay) / 0.35))
    if pop > 0 then
      local ease = 1 - (1 - pop) * (1 - pop)
      local frac = (i - 1) / (#INTRO_SHOWCASE - 1)
      local ax = lerp(74, W - 74, frac)
      local arcY = 175 - math.sin(frac * math.pi) * 82
      local bob = math.sin(World.time * 3.5 + i * 0.9) * 8
      love.graphics.push()
      love.graphics.translate(ax, arcY + bob)
      love.graphics.scale(ease, ease)
      drawTarget({
        x = 0,
        y = 0,
        radius = 23,
        kind = item.kind,
        color = item.color,
        phase = i * 0.8,
      })
      love.graphics.pop()
    end
  end

  -- Flying bonus unicorn gliding playfully across the upper sky during intro
  local ux = lerp(-60, W + 60, math.min(1, t / 3.6))
  drawBonusUnicorn({
    x = ux,
    y = 76 + math.sin(World.time * 4.5) * 8,
    vx = 92,
  })
end

function Draw.render()
  drawBackground()

  if World.state == "intro" then
    drawIntroShowcase()
    drawPrincess()
    return
  end

  -- Pop rings
  for _, r in ipairs(World.popRings) do
    local alpha = 1 - (r.life / r.maxLife)
    love.graphics.setColor(r.color[1], r.color[2], r.color[3], alpha * 0.75)
    love.graphics.setLineWidth(3.5)
    love.graphics.circle("line", r.x, r.y, r.radius)
  end

  -- Targets
  for _, tg in ipairs(World.targets) do
    if tg.alive then
      drawTarget(tg)
    end
  end

  -- Bonus flying unicorn
  if World.bonus and World.bonus.alive then
    drawBonusUnicorn(World.bonus)
  end

  -- Magic wand shooting stars
  drawShots()

  -- Princess
  drawPrincess()

  -- Sparkle particles
  for _, pt in ipairs(World.particles) do
    local alpha = 1 - (pt.life / pt.maxLife)
    love.graphics.setColor(pt.color[1], pt.color[2], pt.color[3], alpha)
    if pt.kind == "star" then
      drawStarFill(pt.x, pt.y, pt.size, pt.size * 0.42, 4, pt.rot)
    else
      love.graphics.circle("fill", pt.x, pt.y, pt.size * 0.6)
    end
  end

  -- Win celebration balloons & confetti
  if World.state == "win" then
    for _, bl in ipairs(World.balloons) do
      love.graphics.setColor(1, 1, 1, 0.55)
      love.graphics.setLineWidth(1.5)
      love.graphics.line(bl.x, bl.y + 18, bl.x, bl.y + 42)
      love.graphics.setColor(bl.color)
      love.graphics.ellipse("fill", bl.x, bl.y, 16, 20)
      love.graphics.setColor(1, 1, 1, 0.45)
      love.graphics.ellipse("fill", bl.x - 5, bl.y - 6, 4, 6)
    end
    for _, cf in ipairs(World.confetti) do
      love.graphics.push()
      love.graphics.translate(cf.x, cf.y)
      love.graphics.rotate(cf.rot)
      love.graphics.setColor(cf.color)
      if cf.shape == "star" then
        drawStarFill(0, 0, cf.size, cf.size * 0.45, 5)
      else
        love.graphics.rectangle("fill", -cf.size * 0.6, -cf.size * 0.35, cf.size * 1.2, cf.size * 0.7, 2, 2)
      end
      love.graphics.pop()
    end
  end

  -- Wordless HUD during play
  if World.state == "playing" then
    drawHUD()
  end
end

return Draw
