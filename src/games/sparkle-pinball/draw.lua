-- draw.lua: Cozy castle pinball table, princess topper, flippers, bumpers, and celebrations

local World = require("world")

local Draw = {}

local princessSheet = nil
local princessQuads = nil
local princessLoadTried = false

local function ensurePrincessSprite()
  if princessLoadTried then return princessSheet ~= nil end
  princessLoadTried = true
  local ok, img = pcall(love.graphics.newImage, "assets/princess_topper.png")
  if ok and img then
    img:setFilter("linear", "linear")
    local w, h = img:getDimensions()
    local fw = w / 4
    princessSheet = img
    princessQuads = {
      love.graphics.newQuad(0,      0, fw, h, w, h),
      love.graphics.newQuad(fw,     0, fw, h, w, h),
      love.graphics.newQuad(fw * 2, 0, fw, h, w, h),
      love.graphics.newQuad(fw * 3, 0, fw, h, w, h),
    }
    return true
  end
  return false
end

local function drawPrincessSprite(cx, cy, targetSize, state, isWin)
  if not ensurePrincessSprite() then return false end
  local frame = 1
  local cheering = isWin or state.princessCheer > 0 or state.mode == "intro"
  if isWin then
    frame = (math.floor(state.winTimer / 0.28) % 2 == 0) and 4 or 3
  elseif state.princessCheer > 0 then
    frame = (state.combo >= 3) and 4 or 3
  elseif state.mode == "intro" then
    frame = (math.floor(state.introTimer / 0.55) % 2 == 0) and 3 or 4
  else
    -- Periodic sweet giggle/blink every ~3.6 seconds
    local cycle = state.time % 3.6
    if cycle > 3.15 then
      frame = 2
    end
  end

  -- Keep balcony princess anchored on the sill (no vertical jump/bob); only gentle bounce in center win dance
  local bounce = isWin and (math.abs(math.sin(state.time * 8.5)) * -6) or 0
  local fw = princessSheet:getWidth() / 4
  local fh = princessSheet:getHeight()
  local scale = targetSize / fw
  love.graphics.setColor(1, 1, 1, 1)
  love.graphics.draw(princessSheet, princessQuads[frame], cx, cy + bounce, 0, scale, scale, fw * 0.5, fh * 0.5)
  return true
end

local RAINBOW = {
  { 1.00, 0.56, 0.74 },
  { 1.00, 0.76, 0.44 },
  { 1.00, 0.92, 0.48 },
  { 0.58, 0.94, 0.72 },
  { 0.56, 0.84, 1.00 },
  { 0.80, 0.64, 1.00 },
}

local function getStarPoints(cx, cy, outerR, innerR, rot)
  local pts = {}
  for i = 0, 9 do
    local a = (rot or -math.pi / 2) + i * math.pi / 5
    local r = (i % 2 == 0) and outerR or innerR
    table.insert(pts, cx + math.cos(a) * r)
    table.insert(pts, cy + math.sin(a) * r)
  end
  return pts
end

-- Concave-safe 5-pointed star fill (LÖVE2D polygon("fill") requires convex shapes)
local function drawStar(cx, cy, outerR, innerR, rot)
  local pts = getStarPoints(cx, cy, outerR, innerR, rot)
  for i = 1, 10 do
    local j = (i % 10) + 1
    love.graphics.polygon("fill",
      cx, cy,
      pts[i * 2 - 1], pts[i * 2],
      pts[j * 2 - 1], pts[j * 2]
    )
  end
end

local function drawStarOutline(cx, cy, outerR, innerR, rot, lineWidth)
  local pts = getStarPoints(cx, cy, outerR, innerR, rot)
  love.graphics.setLineWidth(lineWidth or 1.6)
  love.graphics.polygon("line", pts)
end

-- Crisp 4-point twinkling sparkle star for the twilight sky
local function drawSparkleStar(cx, cy, size, alpha, color)
  local c = color or { 1.0, 0.95, 0.78 }
  -- Soft outer glow
  love.graphics.setColor(c[1], c[2], c[3], alpha * 0.28)
  love.graphics.circle("fill", cx, cy, size * 1.15)
  -- 4-point diamond rays
  local w = size * 0.28
  love.graphics.setColor(c[1], c[2], c[3], alpha)
  love.graphics.polygon("fill", cx, cy - size, cx + w, cy, cx, cy + size, cx - w, cy)
  love.graphics.polygon("fill", cx - size, cy, cx, cy - w, cx + size, cy, cx, cy + w)
  -- Bright white core
  love.graphics.setColor(1, 1, 1, alpha)
  love.graphics.circle("fill", cx, cy, math.max(1.0, size * 0.22))
end

local function drawHeart(cx, cy, size)
  love.graphics.circle("fill", cx - size * 0.36, cy - size * 0.18, size * 0.44)
  love.graphics.circle("fill", cx + size * 0.36, cy - size * 0.18, size * 0.44)
  love.graphics.polygon("fill",
    cx - size * 0.78, cy - size * 0.04,
    cx + size * 0.78, cy - size * 0.04,
    cx, cy + size * 0.84
  )
end

local function drawCrown(cx, cy, scale)
  scale = scale or 1.0
  love.graphics.push()
  love.graphics.translate(cx, cy)
  love.graphics.scale(scale, scale)

  love.graphics.setColor(1.00, 0.84, 0.32)
  love.graphics.polygon("fill",
    -11, 5,
    -13, -7,
    -5, -1,
    0, -11,
    5, -1,
    13, -7,
    11, 5
  )
  love.graphics.setColor(0.32, 0.20, 0.34)
  love.graphics.setLineWidth(1.6)
  love.graphics.polygon("line",
    -11, 5,
    -13, -7,
    -5, -1,
    0, -11,
    5, -1,
    13, -7,
    11, 5
  )
  -- Tiny pink gem
  love.graphics.setColor(1.00, 0.48, 0.72)
  love.graphics.circle("fill", 0, 0, 2.3)

  love.graphics.pop()
end

-- Consistent princess character per AGENTS.md:
-- warm tan skin {0.84, 0.62, 0.46}, dark espresso hair {0.16, 0.12, 0.14} / bangs {0.18, 0.13, 0.15},
-- glossy dark eyes, rosy cheeks, pastel pink ballgown, tiny golden crown.
local function drawPrincess(cx, cy, scale, time, cheering, fullBody)
  scale = scale or 1.0
  love.graphics.push()
  love.graphics.translate(cx, cy)
  love.graphics.scale(scale, scale)

  local bounce = cheering and math.abs(math.sin(time * 9.0)) * -7 or math.sin(time * 2.5) * 1.5
  love.graphics.translate(0, bounce)

  -- Back wavy dark hair
  love.graphics.setColor(0.16, 0.12, 0.14)
  love.graphics.circle("fill", 0, -4, 21)
  love.graphics.circle("fill", -14, 7, 11)
  love.graphics.circle("fill", 14, 7, 11)
  love.graphics.ellipse("fill", 0, 10, 20, 12)

  if fullBody then
    -- Pastel pink ballgown skirt
    love.graphics.setColor(0.98, 0.60, 0.80)
    love.graphics.polygon("fill", -10, 14, 10, 14, 26, 48, -26, 48)
    love.graphics.setColor(1.00, 0.76, 0.88)
    love.graphics.polygon("fill", -6, 16, 6, 16, 13, 48, -13, 48)
    love.graphics.setColor(0.32, 0.18, 0.30)
    love.graphics.setLineWidth(1.8)
    love.graphics.polygon("line", -10, 14, 10, 14, 26, 48, -26, 48)
  else
    -- Shoulders / top of pink gown
    love.graphics.setColor(0.98, 0.60, 0.80)
    love.graphics.ellipse("fill", 0, 18, 16, 10)
    love.graphics.setColor(1.00, 0.78, 0.90)
    love.graphics.circle("fill", -12, 16, 6)
    love.graphics.circle("fill", 12, 16, 6)
  end

  -- Arms waving joyfully when cheering
  local armWave = cheering and math.sin(time * 12) * 0.45 or 0
  love.graphics.setColor(0.84, 0.62, 0.46)
  love.graphics.setLineWidth(5)
  love.graphics.line(-12, 16, -22, 6 - (cheering and 10 or 0) + armWave * 8)
  love.graphics.line(12, 16, 22, 6 - (cheering and 10 or 0) - armWave * 8)

  -- Head (warm tan skin)
  love.graphics.setColor(0.84, 0.62, 0.46)
  love.graphics.circle("fill", 0, 0, 15.5)

  -- Bangs (dark espresso)
  love.graphics.setColor(0.18, 0.13, 0.15)
  love.graphics.arc("fill", 0, -2, 16.2, math.pi * 1.05, math.pi * 1.95)
  love.graphics.circle("fill", -9, -10, 6.5)
  love.graphics.circle("fill", 9, -10, 6.5)
  -- Glossy hair highlight
  love.graphics.setColor(0.36, 0.28, 0.30)
  love.graphics.arc("line", "open", 0, -4, 12.5, math.pi * 1.25, math.pi * 1.75)

  -- Big expressive glossy dark eyes
  love.graphics.setColor(0.14, 0.10, 0.16)
  love.graphics.circle("fill", -5.5, 1.5, 3.2)
  love.graphics.circle("fill", 5.5, 1.5, 3.2)
  love.graphics.setColor(1, 1, 1)
  love.graphics.circle("fill", -6.4, 0.4, 1.2)
  love.graphics.circle("fill", 4.6, 0.4, 1.2)

  -- Rosy cheeks
  love.graphics.setColor(0.98, 0.56, 0.68, 0.55)
  love.graphics.ellipse("fill", -9.5, 5.2, 3.2, 2.0)
  love.graphics.ellipse("fill", 9.5, 5.2, 3.2, 2.0)

  -- Happy smile
  love.graphics.setColor(0.42, 0.18, 0.26)
  love.graphics.setLineWidth(1.8)
  if cheering then
    love.graphics.arc("fill", 0, 5.5, 4.2, 0.1, math.pi - 0.1)
  else
    love.graphics.arc("line", "open", 0, 4.5, 4.2, 0.2, math.pi - 0.2)
  end

  -- Tiny golden crown
  drawCrown(0, -19, 0.78)

  love.graphics.pop()
end

local function drawCastleTurrets(time)
  -- Sleek pastel castle turret flanking the left side of the pinball table
  local t = { x = 22, y = 110, w = 34, h = 362 }
  love.graphics.setColor(0.28, 0.20, 0.42)
  love.graphics.rectangle("fill", t.x - t.w / 2, t.y, t.w, t.h, 6, 6)
  love.graphics.setColor(0.46, 0.34, 0.62)
  love.graphics.setLineWidth(2)
  love.graphics.rectangle("line", t.x - t.w / 2, t.y, t.w, t.h, 6, 6)

  -- Pointed pastel rose roof
  love.graphics.setColor(0.86, 0.46, 0.68)
  love.graphics.polygon("fill",
    t.x - t.w * 0.62, t.y + 4,
    t.x + t.w * 0.62, t.y + 4,
    t.x, t.y - 42
  )
  love.graphics.setColor(0.98, 0.84, 0.46)
  love.graphics.setLineWidth(2)
  love.graphics.line(t.x, t.y - 42, t.x, t.y - 56)
  local wave = math.sin(time * 3.5) * 2.5
  love.graphics.setColor(1.00, 0.86, 0.42)
  love.graphics.polygon("fill",
    t.x, t.y - 56,
    t.x + 14, t.y - 51 + wave,
    t.x, t.y - 46
  )

  -- Cozy glowing turret windows
  for wy = 165, 385, 105 do
    love.graphics.setColor(1.00, 0.88, 0.56, 0.72)
    love.graphics.arc("fill", t.x, wy, 8, math.pi, 0)
    love.graphics.rectangle("fill", t.x - 8, wy, 16, 16)
  end
end

local function drawPlayfield(state)
  -- Eye-friendly twilight-plum vertical sky gradient
  love.graphics.setColor(0.13, 0.09, 0.23)
  love.graphics.rectangle("fill", 0, 0, World.WIDTH, World.HEIGHT)
  love.graphics.setColor(0.17, 0.12, 0.29, 0.65)
  love.graphics.rectangle("fill", 0, 140, World.WIDTH, 340)
  love.graphics.setColor(0.22, 0.15, 0.34, 0.45)
  love.graphics.rectangle("fill", 0, 310, World.WIDTH, 170)

  -- Twinkling 4-point sparkle stars in the upper twilight sky
  local starColors = {
    { 1.00, 0.95, 0.76 },
    { 1.00, 0.82, 0.92 },
    { 0.80, 0.92, 1.00 },
  }
  for i = 1, 20 do
    local sx = ((i * 97 + 23) % 608) + 16
    local sy = ((i * 41 + 11) % 92) + 10
    local tw = 0.35 + 0.55 * (0.5 + 0.5 * math.sin(state.time * 2.4 + i * 1.7))
    local sz = (i % 3 == 0) and (4.5 + tw * 2.0) or (2.6 + tw * 1.2)
    drawSparkleStar(sx, sy, sz, tw, starColors[(i % #starColors) + 1])
  end

  drawCastleTurrets(state.time)

  -- Playfield interior (muted royal plum-lavender)
  local flash = state.tableFlash * 0.25
  love.graphics.setColor(0.22 + flash, 0.16 + flash * 0.8, 0.35 + flash)
  love.graphics.rectangle("fill", World.TABLE_LEFT, World.ARCH_Y,
    World.TABLE_RIGHT - World.TABLE_LEFT, World.TABLE_BOTTOM - World.ARCH_Y, 18, 18)
  love.graphics.ellipse("fill", World.ARCH_CX, World.ARCH_Y, World.ARCH_RX, World.ARCH_RY)

  -- Soft decorative star watermark in center of playfield
  love.graphics.setColor(0.30, 0.22, 0.46, 0.42)
  drawStar(World.ARCH_CX, 286, 64, 28, -math.pi / 2)

  -- Gold & pastel table border rails
  love.graphics.setColor(0.96, 0.82, 0.46)
  love.graphics.setLineWidth(6)
  for _, w in ipairs(state.walls) do
    love.graphics.line(w.x1, w.y1, w.x2, w.y2)
  end
  love.graphics.setColor(1.00, 0.94, 0.74)
  love.graphics.setLineWidth(2)
  for _, w in ipairs(state.walls) do
    love.graphics.line(w.x1, w.y1, w.x2, w.y2)
  end

  -- Twinkling fairy lights along the top castle arch
  for i, fl in ipairs(state.fairyLights) do
    local pulse = (state.mode == "win")
      and (0.65 + 0.35 * math.sin(state.time * 12 + i))
      or (0.55 + 0.45 * math.sin(state.time * 3.2 + fl.phase))
    love.graphics.setColor(fl.color[1], fl.color[2], fl.color[3], 0.24 * pulse)
    love.graphics.circle("fill", fl.x, fl.y, 8)
    love.graphics.setColor(fl.color[1], fl.color[2], fl.color[3], 0.95)
    love.graphics.circle("fill", fl.x, fl.y, 3.8)
  end
end

local function drawBlockers(state)
  for _, bl in ipairs(state.blockers) do
    if bl.kind == "slingshot" then
      -- Classic bouncy pastel slingshot cushion
      love.graphics.setColor(0.32, 0.18, 0.40)
      love.graphics.setLineWidth(11)
      love.graphics.line(bl.x1, bl.y1, bl.x2, bl.y2)
      love.graphics.setColor(1.00, 0.64, 0.82)
      love.graphics.setLineWidth(7)
      love.graphics.line(bl.x1, bl.y1, bl.x2, bl.y2)
      love.graphics.setColor(1.00, 0.92, 0.56)
      love.graphics.circle("fill", bl.x1, bl.y1, 5.5)
      love.graphics.circle("fill", bl.x2, bl.y2, 5.5)
    elseif bl.kind == "shield" then
      -- Moving castle-shield blocker (Level 3+)
      love.graphics.setColor(0.30, 0.18, 0.42)
      love.graphics.setLineWidth(12)
      love.graphics.line(bl.x1, bl.y1, bl.x2, bl.y2)
      love.graphics.setColor(0.68, 0.84, 1.00)
      love.graphics.setLineWidth(8)
      love.graphics.line(bl.x1, bl.y1, bl.x2, bl.y2)
      love.graphics.setColor(1.00, 0.90, 0.50)
      love.graphics.circle("fill", bl.x1, bl.y1, 5)
      love.graphics.circle("fill", bl.x2, bl.y2, 5)
    else
      -- Angled castle-gate deflector rail (Level 2+)
      love.graphics.setColor(0.34, 0.20, 0.44)
      love.graphics.setLineWidth(10)
      love.graphics.line(bl.x1, bl.y1, bl.x2, bl.y2)
      love.graphics.setColor(0.96, 0.82, 0.48)
      love.graphics.setLineWidth(6)
      love.graphics.line(bl.x1, bl.y1, bl.x2, bl.y2)
      love.graphics.setColor(1.00, 0.96, 0.82)
      love.graphics.circle("fill", bl.x1, bl.y1, 4.5)
      love.graphics.circle("fill", bl.x2, bl.y2, 4.5)
    end
  end
end

local function drawRainbowCloudCushion(state)
  local cy = 456 + state.cloudBounce * 7
  local sx = 1.0 + state.cloudBounce * 0.10
  local sy = 1.0 - state.cloudBounce * 0.14

  love.graphics.push()
  love.graphics.translate(World.ARCH_CX, cy)
  love.graphics.scale(sx, sy)

  -- Soft rainbow glow underneath
  for i = 1, 5 do
    local c = RAINBOW[i]
    love.graphics.setColor(c[1], c[2], c[3], 0.26)
    love.graphics.ellipse("fill", (i - 3) * 18, 2, 24, 14)
  end

  -- Fluffy pastel cloud puffs
  love.graphics.setColor(0.98, 0.94, 1.00)
  love.graphics.circle("fill", -32, 2, 15)
  love.graphics.circle("fill", -14, -4, 18)
  love.graphics.circle("fill", 8, -5, 19)
  love.graphics.circle("fill", 30, 1, 16)
  love.graphics.ellipse("fill", 0, 6, 44, 12)

  -- Cute little smile on the cloud
  love.graphics.setColor(0.38, 0.24, 0.44)
  love.graphics.circle("fill", -9, -1, 2.0)
  love.graphics.circle("fill", 9, -1, 2.0)
  love.graphics.setLineWidth(1.6)
  love.graphics.arc("line", "open", 0, 1, 4.5, 0.2, math.pi - 0.2)

  love.graphics.pop()
end

local function drawFlipper(f)
  local tx = f.px + math.cos(f.angle) * f.len
  local ty = f.py + math.sin(f.angle) * f.len

  -- Soft dark-plum outline
  love.graphics.setColor(0.28, 0.16, 0.36)
  love.graphics.setLineWidth(World.FLIPPER_RADIUS * 2 + 5)
  love.graphics.line(f.px, f.py, tx, ty)
  love.graphics.circle("fill", f.px, f.py, World.FLIPPER_RADIUS + 2.5)
  love.graphics.circle("fill", tx, ty, World.FLIPPER_RADIUS + 1)

  -- Pastel pink/gold flipper body
  if f.side == "left" then
    love.graphics.setColor(1.00, 0.62, 0.82)
  else
    love.graphics.setColor(0.68, 0.84, 1.00)
  end
  love.graphics.setLineWidth(World.FLIPPER_RADIUS * 2)
  love.graphics.line(f.px, f.py, tx, ty)
  love.graphics.circle("fill", f.px, f.py, World.FLIPPER_RADIUS)
  love.graphics.circle("fill", tx, ty, World.FLIPPER_RADIUS - 1)

  -- Golden highlight stripe
  love.graphics.setColor(1.00, 0.90, 0.50)
  love.graphics.setLineWidth(4)
  love.graphics.line(f.px, f.py, tx, ty)

  -- Pivot jewel
  love.graphics.setColor(1.00, 0.84, 0.34)
  love.graphics.circle("fill", f.px, f.py, 7)
  love.graphics.setColor(1, 1, 1, 0.8)
  love.graphics.circle("fill", f.px - 2, f.py - 2, 2.2)
end

local function drawBumpers(state)
  for _, b in ipairs(state.bumpers) do
    if b.popped and (b.popOutTimer or 0) <= 0 then
      -- Soft translucent socket ring showing where popped bumpers will pop back in
      love.graphics.setColor(b.color[1], b.color[2], b.color[3], 0.14)
      love.graphics.setLineWidth(2)
      love.graphics.circle("line", b.x, b.y, b.r * 0.72)
      love.graphics.setColor(b.color[1], b.color[2], b.color[3], 0.10)
      drawStar(b.x, b.y, 7, 3.2, -math.pi / 2)
    else
      local pop = 1.0 + (b.hitTimer / 0.35) * 0.22
      local alpha = 1.0
      if b.popped and (b.popOutTimer or 0) > 0 then
        local t = b.popOutTimer / 0.18
        pop = t * 1.24
        alpha = t
      elseif (b.popInTimer or 0) > 0 then
        local p = 1.0 - (b.popInTimer / 0.32)
        pop = math.sin(p * math.pi * 0.5) * (1.0 + 0.26 * math.sin(p * math.pi))
      end

      love.graphics.push()
      love.graphics.translate(b.x, b.y)
      love.graphics.scale(pop, pop)

      -- Glow halo
      local glowA = (0.22 + (b.hitTimer > 0 and 0.45 or 0) + (b.lit and 0.12 or 0)) * alpha
      love.graphics.setColor(b.color[1], b.color[2], b.color[3], glowA)
      love.graphics.circle("fill", 0, 0, b.r + 9)

      -- Main bumper body
      love.graphics.setColor(b.color[1], b.color[2], b.color[3], alpha)
      if b.kind == "star" then
        love.graphics.circle("fill", 0, 0, b.r)
        love.graphics.setColor(1.0, 0.97, 0.78, alpha)
        drawStar(0, 0, b.r * 0.78, b.r * 0.38, -math.pi / 2)
      elseif b.kind == "heart" then
        love.graphics.circle("fill", 0, 0, b.r)
        love.graphics.setColor(1.0, 0.86, 0.92, alpha)
        drawHeart(0, 1, b.r * 0.65)
      else
        -- Cute spotted mushroom bumper
        love.graphics.circle("fill", 0, 0, b.r)
        love.graphics.setColor(1, 1, 1, 0.78 * alpha)
        love.graphics.circle("fill", -9, -8, 4.5)
        love.graphics.circle("fill", 9, -7, 4.0)
        love.graphics.circle("fill", 0, -13, 3.5)
      end

      -- Soft plum rim
      love.graphics.setColor(0.32, 0.18, 0.38, alpha)
      love.graphics.setLineWidth(2.4)
      love.graphics.circle("line", 0, 0, b.r)

      -- Cute kawaii face
      love.graphics.setColor(0.24, 0.14, 0.28, alpha)
      love.graphics.circle("fill", -5.5, 2, 2.2)
      love.graphics.circle("fill", 5.5, 2, 2.2)
      love.graphics.setLineWidth(1.6)
      love.graphics.arc("line", "open", 0, 4, 4, 0.2, math.pi - 0.2)

      love.graphics.pop()
    end
  end

  -- Level 2+ Rainbow Spinner
  if state.spinner then
    local sp = state.spinner
    local spinScale = math.max(0.18, math.abs(math.cos(sp.angle)))
    love.graphics.push()
    love.graphics.translate(sp.x, sp.y)
    -- Side posts
    love.graphics.setColor(1.0, 0.86, 0.42)
    love.graphics.circle("fill", -sp.w / 2, 0, 5)
    love.graphics.circle("fill", sp.w / 2, 0, 5)
    -- Spinning pastel bar
    love.graphics.setColor(0.60, 0.90, 1.00, 0.92)
    love.graphics.rectangle("fill", -sp.w / 2 + 4, -7 * spinScale, sp.w - 8, 14 * spinScale, 4, 4)
    love.graphics.setColor(1.0, 0.95, 0.65)
    drawStar(0, 0, 7 * spinScale + 2, 3.5, sp.angle)
    love.graphics.pop()
  end

  -- Level 3+ Multi-Ball Rainbow Jewel
  if state.jewel then
    local jw = state.jewel
    local pop = 1.0 + jw.hitTimer * 0.4
    local c = RAINBOW[(math.floor(state.time * 4) % #RAINBOW) + 1]
    love.graphics.push()
    love.graphics.translate(jw.x, jw.y)
    love.graphics.scale(pop, pop)
    love.graphics.setColor(c[1], c[2], c[3], 0.35)
    love.graphics.circle("fill", 0, 0, jw.r + 8)
    love.graphics.setColor(c[1], c[2], c[3])
    love.graphics.polygon("fill", 0, -jw.r, jw.r * 0.85, 0, 0, jw.r, -jw.r * 0.85, 0)
    love.graphics.setColor(1, 1, 1, 0.75)
    love.graphics.polygon("fill", 0, -jw.r * 0.5, jw.r * 0.4, 0, 0, jw.r * 0.4, -jw.r * 0.4, 0)
    love.graphics.pop()
  end
end

local function drawBalls(state)
  for _, ball in ipairs(state.balls) do
    -- Rainbow trail
    for i, pt in ipairs(ball.trail) do
      local a = (1 - i / (#ball.trail + 1)) * 0.55
      local c = RAINBOW[((i + (ball.isBonus and 3 or 0)) % #RAINBOW) + 1]
      love.graphics.setColor(c[1], c[2], c[3], a)
      love.graphics.circle("fill", pt.x, pt.y, ball.r * (1 - i / 16))
    end

    -- Outer golden glow
    love.graphics.setColor(1.0, 0.92, 0.54, 0.32)
    love.graphics.circle("fill", ball.x, ball.y, ball.r + 5)

    -- Star-orb body
    if ball.isBonus then
      love.graphics.setColor(0.86, 0.72, 1.00)
    else
      love.graphics.setColor(1.00, 0.92, 0.46)
    end
    love.graphics.circle("fill", ball.x, ball.y, ball.r)

    -- Inner spinning star
    love.graphics.setColor(1.00, 1.00, 0.92)
    drawStar(ball.x, ball.y, ball.r * 0.76, ball.r * 0.36, ball.rot)

    -- Crisp rim
    love.graphics.setColor(0.34, 0.20, 0.38)
    love.graphics.setLineWidth(1.8)
    love.graphics.circle("line", ball.x, ball.y, ball.r)
  end
end

local function drawParticles(state)
  for _, p in ipairs(state.particles) do
    local a = 1 - (p.life / p.maxLife)
    love.graphics.setColor(p.color[1], p.color[2], p.color[3], a)
    if p.kind == "star" then
      drawStar(p.x, p.y, p.size, p.size * 0.45, p.rot)
    else
      love.graphics.circle("fill", p.x, p.y, p.size * 0.6)
    end
  end
end

local function drawHUD(state)
  -- Grand pastel castle tower on the right side (roof + battlements + stars + princess balcony!)
  local px, pw = 518, 114
  local cx = px + pw * 0.5

  -- Pointed pastel rose castle roof + fluttering golden flag
  love.graphics.setColor(0.86, 0.46, 0.68)
  love.graphics.polygon("fill", px - 8, 66, px + pw + 8, 66, cx, 16)
  love.graphics.setColor(0.96, 0.82, 0.46)
  love.graphics.setLineWidth(2)
  love.graphics.polygon("line", px - 8, 66, px + pw + 8, 66, cx, 16)
  -- Spire & fluttering flag
  love.graphics.line(cx, 16, cx, 4)
  local flagWave = math.sin(state.time * 3.8) * 2.5
  love.graphics.setColor(1.00, 0.86, 0.40)
  love.graphics.polygon("fill", cx, 4, cx + 18, 9 + flagWave, cx, 14)

  -- Main castle tower stone body
  love.graphics.setColor(0.28, 0.20, 0.42)
  love.graphics.rectangle("fill", px, 64, pw, 408, 6, 6)
  love.graphics.setColor(0.50, 0.36, 0.66)
  love.graphics.setLineWidth(2)
  love.graphics.rectangle("line", px, 64, pw, 408, 6, 6)

  -- Subtle decorative stone brick accents
  love.graphics.setColor(0.35, 0.25, 0.50, 0.65)
  love.graphics.setLineWidth(1.5)
  for sy = 104, 290, 46 do
    love.graphics.line(px + 6, sy, px + pw - 6, sy)
  end

  -- Castle battlements (crenellations) along the roof line
  love.graphics.setColor(0.36, 0.26, 0.52)
  for i = 0, 3 do
    local bx = px + 4 + i * 28
    love.graphics.rectangle("fill", bx, 56, 20, 12, 3, 3)
    love.graphics.setColor(0.92, 0.78, 0.44, 0.85)
    love.graphics.rectangle("line", bx, 56, 20, 12, 3, 3)
    love.graphics.setColor(0.36, 0.26, 0.52)
  end

  -- Level crowns centered near the top of the tower
  local crowns = math.min(state.level, 5)
  local crownSpacing = 20
  local startX = cx - ((crowns - 1) * crownSpacing) * 0.5
  for i = 1, crowns do
    drawCrown(startX + (i - 1) * crownSpacing, 84, 0.62)
  end

  -- 10-star goal progress in a neat 2x5 grid on the castle tower wall
  for i = 1, World.GOAL do
    local col = (i <= 5) and 1 or 2
    local row = (i <= 5) and i or (i - 5)
    local sx = px + ((col == 1) and 34 or 80)
    local sy = 116 + (row - 1) * 40
    local earned = (i <= state.stars)

    if earned then
      love.graphics.setColor(1.00, 0.88, 0.36, 0.30)
      love.graphics.circle("fill", sx, sy, 15)
      love.graphics.setColor(1.00, 0.86, 0.30)
      drawStar(sx, sy, 13, 5.6, -math.pi / 2)
      love.graphics.setColor(1.00, 0.98, 0.84)
      drawStar(sx, sy, 6.2, 2.7, -math.pi / 2)
    else
      love.graphics.setColor(0.18, 0.12, 0.28, 0.90)
      drawStar(sx, sy, 12, 5.2, -math.pi / 2)
      love.graphics.setColor(0.62, 0.48, 0.78, 0.85)
      drawStarOutline(sx, sy, 12, 5.2, -math.pi / 2, 1.5)
    end
  end

  -- Proper UPWARD-arched castle balcony window at the bottom of the tower
  local archR = 46
  local archY = 358
  love.graphics.setColor(0.19, 0.13, 0.31)
  love.graphics.arc("fill", cx, archY, archR, math.pi, math.pi * 2)
  love.graphics.rectangle("fill", cx - archR, archY, archR * 2, 92)
  -- Warm interior glow inside the balcony window
  love.graphics.setColor(0.40, 0.26, 0.56, 0.45)
  love.graphics.circle("fill", cx, 386, 38)
  -- Golden castle arch trim
  love.graphics.setColor(0.96, 0.82, 0.46)
  love.graphics.setLineWidth(2.4)
  love.graphics.arc("line", "open", cx, archY, archR, math.pi, math.pi * 2)
  love.graphics.line(cx - archR, archY, cx - archR, 448)
  love.graphics.line(cx + archR, archY, cx + archR, 448)

  -- Big adorable princess cheering from her castle balcony window!
  if not drawPrincessSprite(cx, 396, 114, state, false) then
    drawPrincess(cx, 404, 1.40, state.time, state.princessCheer > 0 or state.mode == "intro", false)
  end

  -- Pastel rose & gold castle balcony sill tucked cleanly over her dress hem
  love.graphics.setColor(0.86, 0.46, 0.68)
  love.graphics.rectangle("fill", px - 3, 446, pw + 6, 22, 6, 6)
  love.graphics.setColor(1.00, 0.86, 0.46)
  love.graphics.setLineWidth(2.2)
  love.graphics.rectangle("line", px - 3, 446, pw + 6, 22, 6, 6)
  -- Little decorative gold balcony posts
  for i = 0, 3 do
    local bx = px + 14 + i * 28
    love.graphics.setColor(1.00, 0.88, 0.54, 0.85)
    love.graphics.circle("fill", bx, 457, 3)
  end
end

local function drawWinCelebration(state)
  -- Soft rainbow glow overlay
  love.graphics.setColor(0.18, 0.10, 0.28, 0.45)
  love.graphics.rectangle("fill", 0, 0, World.WIDTH, World.HEIGHT)

  -- Falling confetti & stars
  for _, c in ipairs(state.confetti) do
    love.graphics.push()
    love.graphics.translate(c.x, c.y)
    love.graphics.rotate(c.rot)
    love.graphics.setColor(c.color[1], c.color[2], c.color[3], 0.95)
    if c.kind == "star" then
      drawStar(0, 0, c.size, c.size * 0.45, 0)
    else
      love.graphics.rectangle("fill", -c.size, -c.size * 0.4, c.size * 2, c.size * 0.8, 2, 2)
    end
    love.graphics.pop()
  end

  -- Joyful dancing princess in the center (wordless celebration!)
  local sway = math.sin(state.winTimer * 6.5) * 14
  if not drawPrincessSprite(320 + sway, 238, 184, state, true) then
    drawPrincess(320 + sway, 240, 2.35, state.time, true, true)
  end

  -- Orbiting sparkles around the dancing princess
  for i = 1, 8 do
    local a = state.time * 2.6 + i * (math.pi / 4)
    local sx = 320 + math.cos(a) * 105
    local sy = 235 + math.sin(a) * 78
    local col = RAINBOW[(i % #RAINBOW) + 1]
    love.graphics.setColor(col[1], col[2], col[3], 0.95)
    drawStar(sx, sy, 11, 5, a)
  end
end

local function drawIntroShowcase(state)
  -- Wordless magical intro showcase: shimmering rainbow arch + orbiting sparkles around the star-orb
  local t = state.introTimer
  local fade = math.min(1, t / 0.35) * math.min(1, (World.INTRO_DURATION - t) / 0.45)

  -- Shimmering pastel rainbow ribbons sweeping behind the bumpers
  for i = 1, #RAINBOW do
    local c = RAINBOW[i]
    local r = 138 - i * 8
    love.graphics.setColor(c[1], c[2], c[3], 0.16 * fade)
    love.graphics.setLineWidth(5)
    love.graphics.arc("line", "open", World.ARCH_CX, 255, r, math.pi * 1.08, math.pi * 1.92)
  end

  -- Orbiting golden sparkles around the star-orb on the cloud
  local orbX = World.ARCH_CX
  local orbY = World.CLOUD_Y - World.BALL_RADIUS
  for i = 1, 6 do
    local a = t * 3.2 + i * (math.pi / 3)
    local sx = orbX + math.cos(a) * 28
    local sy = orbY + math.sin(a) * 20
    local col = RAINBOW[(i % #RAINBOW) + 1]
    love.graphics.setColor(col[1], col[2], col[3], 0.90 * fade)
    drawStar(sx, sy, 6.5, 2.8, a)
  end
end

function Draw.render(state)
  drawPlayfield(state)
  if state.mode == "intro" then
    drawIntroShowcase(state)
  end
  drawBlockers(state)
  drawBumpers(state)
  drawRainbowCloudCushion(state)
  drawFlipper(state.leftFlipper)
  drawFlipper(state.rightFlipper)
  drawBalls(state)
  drawParticles(state)
  drawHUD(state)

  if state.mode == "win" then
    drawWinCelebration(state)
  end
end

return Draw
