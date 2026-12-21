-- draw.lua: Storybook Castle Crystal Hall visuals, faceted jewel bricks,
-- arched rainbow-cloud paddle, adorable princess, radiant star-orb, intro & win dance

local World = require("world")

local Draw = {}

local function drawStar(cx, cy, outerR, innerR, points, rot)
  -- Draw star using convex triangles from center so LÖVE2D never mis-triangulates concave polygons
  local pts = points or 5
  local total = pts * 2
  local baseRot = (rot or 0) - math.pi * 0.5
  for i = 0, total - 1 do
    local a1 = baseRot + (i * math.pi / pts)
    local a2 = baseRot + ((i + 1) * math.pi / pts)
    local r1 = (i % 2 == 0) and outerR or innerR
    local r2 = ((i + 1) % 2 == 0) and outerR or innerR
    love.graphics.polygon("fill",
      cx, cy,
      cx + math.cos(a1) * r1, cy + math.sin(a1) * r1,
      cx + math.cos(a2) * r2, cy + math.sin(a2) * r2
    )
  end
end

local function drawSparkle4(cx, cy, r)
  -- Crisp, convex 4-point storybook twinkle (two overlapping convex diamonds)
  local w = r * 0.24
  love.graphics.polygon("fill",
    cx, cy - r,
    cx + w, cy,
    cx, cy + r,
    cx - w, cy
  )
  love.graphics.polygon("fill",
    cx - r, cy,
    cx, cy - w,
    cx + r, cy,
    cx, cy + w
  )
end

local function drawHeart(cx, cy, size)
  love.graphics.push()
  love.graphics.translate(cx, cy)
  love.graphics.circle("fill", -size * 0.34, -size * 0.18, size * 0.42)
  love.graphics.circle("fill", size * 0.34, -size * 0.18, size * 0.42)
  love.graphics.polygon("fill",
    -size * 0.72, -size * 0.05,
    size * 0.72, -size * 0.05,
    0, size * 0.85
  )
  love.graphics.pop()
end

local function drawCrown(cx, cy, scale)
  local s = scale or 1
  love.graphics.push()
  love.graphics.translate(cx, cy)
  love.graphics.scale(s, s)

  -- Soft golden halo behind crown
  love.graphics.setColor(1.0, 0.90, 0.45, 0.25)
  love.graphics.circle("fill", 0, -1, 16)

  -- Gold crown body
  love.graphics.setColor(1.0, 0.84, 0.28)
  love.graphics.polygon("fill",
    -13, 6,
    -15, -6,
    -6, 0,
    0, -11,
    6, 0,
    15, -6,
    13, 6
  )
  -- Bright gold highlight band
  love.graphics.setColor(1.0, 0.95, 0.62, 0.75)
  love.graphics.polygon("fill",
    -11, 4,
    -12, -2,
    -6, 2,
    0, -7,
    6, 2,
    12, -2,
    11, 4
  )
  -- Crown tips (tiny golden pearls)
  love.graphics.setColor(1.0, 0.94, 0.56)
  love.graphics.circle("fill", -15, -7, 2.2)
  love.graphics.circle("fill", 0, -12, 2.6)
  love.graphics.circle("fill", 15, -7, 2.2)

  -- Soft dark-plum outline
  love.graphics.setColor(0.28, 0.14, 0.34)
  love.graphics.setLineWidth(1.8)
  love.graphics.polygon("line",
    -13, 6,
    -15, -6,
    -6, 0,
    0, -11,
    6, 0,
    15, -6,
    13, 6
  )

  -- Jewel gems
  love.graphics.setColor(1.0, 0.42, 0.72)
  love.graphics.polygon("fill", 0, -2, 3, 1.5, 0, 5, -3, 1.5)
  love.graphics.setColor(0.45, 0.88, 1.0)
  love.graphics.circle("fill", -7.5, 2, 2.0)
  love.graphics.setColor(0.56, 0.94, 0.68)
  love.graphics.circle("fill", 7.5, 2, 2.0)
  love.graphics.pop()
end

local function drawPrincessHead(cx, cy, scale, happy, time, showCollar)
  local s = scale or 1
  love.graphics.push()
  love.graphics.translate(cx, cy)
  love.graphics.scale(s, s)

  -- Back dark wavy hair (matches cover & AGENTS.md)
  love.graphics.setColor(0.16, 0.12, 0.14)
  love.graphics.circle("fill", 0, 1, 18.5)
  love.graphics.circle("fill", -14, 9, 9.5)
  love.graphics.circle("fill", 14, 9, 9.5)
  love.graphics.circle("fill", -11, 15, 7.5)
  love.graphics.circle("fill", 11, 15, 7.5)

  -- Optional pastel pink dress collar & pearl necklace when peeking over paddle
  if showCollar then
    love.graphics.setColor(1.0, 0.62, 0.82)
    love.graphics.ellipse("fill", 0, 18, 16, 9)
    love.graphics.setColor(1.0, 0.86, 0.94)
    love.graphics.ellipse("fill", 0, 17, 11, 5)
    -- Tiny pearl necklace
    love.graphics.setColor(1, 0.98, 0.96)
    for i = -3, 3 do
      love.graphics.circle("fill", i * 3.1, 15 + math.abs(i) * 0.45, 1.6)
    end
  end

  -- Face (warm tan skin per AGENTS.md)
  love.graphics.setColor(0.84, 0.62, 0.46)
  love.graphics.circle("fill", 0, 2, 13.8)
  -- Soft warm forehead/cheek glow
  love.graphics.setColor(0.92, 0.72, 0.56, 0.35)
  love.graphics.circle("fill", 0, 0, 10.5)

  -- Dark hair bangs with scalloped fringe
  love.graphics.setColor(0.18, 0.13, 0.15)
  love.graphics.arc("fill", 0, -0.5, 14.8, math.pi * 1.02, math.pi * 1.98)
  love.graphics.circle("fill", -8, -5.5, 5.2)
  love.graphics.circle("fill", 0, -6.8, 5.4)
  love.graphics.circle("fill", 8, -5.5, 5.2)

  -- Glossy hair highlight arc
  love.graphics.setColor(0.36, 0.28, 0.30, 0.65)
  love.graphics.setLineWidth(2.2)
  love.graphics.arc("line", "open", 0, -1, 11.2, math.pi * 1.18, math.pi * 1.48)
  love.graphics.arc("line", "open", 0, -1, 11.2, math.pi * 1.56, math.pi * 1.82)

  -- Rosy cheeks
  love.graphics.setColor(1.0, 0.52, 0.68, 0.55)
  love.graphics.ellipse("fill", -8.2, 5.8, 3.6, 2.2)
  love.graphics.ellipse("fill", 8.2, 5.8, 3.6, 2.2)

  -- Big expressive glossy dark eyes
  if happy then
    love.graphics.setColor(0.20, 0.10, 0.22)
    love.graphics.setLineWidth(2.4)
    love.graphics.arc("line", "open", -5.2, 2.5, 3.4, math.pi * 1.1, math.pi * 1.9)
    love.graphics.arc("line", "open", 5.2, 2.5, 3.4, math.pi * 1.1, math.pi * 1.9)
  else
    love.graphics.setColor(0.16, 0.10, 0.16)
    love.graphics.circle("fill", -5.2, 1.8, 3.3)
    love.graphics.circle("fill", 5.2, 1.8, 3.3)
    -- Warm brown iris glint
    love.graphics.setColor(0.42, 0.26, 0.22, 0.75)
    love.graphics.circle("fill", -5.2, 2.5, 1.9)
    love.graphics.circle("fill", 5.2, 2.5, 1.9)
    -- Double glossy white catchlights
    love.graphics.setColor(1, 1, 1)
    love.graphics.circle("fill", -6.1, 0.7, 1.25)
    love.graphics.circle("fill", 4.3, 0.7, 1.25)
    love.graphics.circle("fill", -4.2, 2.9, 0.65)
    love.graphics.circle("fill", 6.2, 2.9, 0.65)
  end

  -- Sweet cheerful smile (open happy smile when celebrating/bouncing)
  if happy then
    love.graphics.setColor(0.75, 0.28, 0.42)
    love.graphics.arc("fill", 0, 5.8, 4.0, 0.05 * math.pi, 0.95 * math.pi)
    love.graphics.setColor(1.0, 0.56, 0.68)
    love.graphics.ellipse("fill", 0, 8.2, 2.4, 1.2)
  else
    love.graphics.setColor(0.45, 0.18, 0.32)
    love.graphics.setLineWidth(1.9)
    love.graphics.arc("line", "open", 0, 5.6, 3.8, 0.15 * math.pi, 0.85 * math.pi)
  end

  -- Tiny golden crown on top
  drawCrown(0, -14.5 + math.sin((time or 0) * 4) * 0.8, 0.76)

  love.graphics.pop()
end

local function drawBackdrop()
  -- Full-screen dreamy pastel twilight-plum sky gradient (cozy, eye-friendly, edge-to-edge)
  local bands = 24
  for i = 0, bands - 1 do
    local t = i / (bands - 1)
    local r = 0.19 + 0.18 * t
    local g = 0.14 + 0.12 * t
    local b = 0.34 + 0.18 * t
    love.graphics.setColor(r, g, b)
    love.graphics.rectangle("fill", 0, i * (World.H / bands), World.W, World.H / bands + 2)
  end

  -- Soft dreamy pastel nebula/cloud washes in the sky
  love.graphics.setColor(0.56, 0.36, 0.72, 0.14)
  love.graphics.ellipse("fill", 140, 150, 160, 75)
  love.graphics.setColor(0.72, 0.42, 0.68, 0.12)
  love.graphics.ellipse("fill", 500, 175, 170, 80)
  love.graphics.setColor(0.45, 0.50, 0.85, 0.12)
  love.graphics.ellipse("fill", 320, 290, 220, 95)

  -- Subtle rolling twilight hills on the horizon
  love.graphics.setColor(0.24, 0.17, 0.38, 0.65)
  love.graphics.ellipse("fill", 110, World.FLOOR_Y + 12, 185, 58)
  love.graphics.ellipse("fill", 530, World.FLOOR_Y + 12, 185, 58)
  love.graphics.ellipse("fill", 320, World.FLOOR_Y + 18, 220, 48)

  -- Fairytale princess castle in the background, slightly to the right & richly detailed
  local castleX = 468
  local baseY = World.FLOOR_Y

  -- Soft magical aura behind castle
  love.graphics.setColor(0.86, 0.64, 1.0, 0.14)
  love.graphics.ellipse("fill", castleX, baseY - 78, 128, 96)

  -- Back curtain wall with battlements (crenellations)
  love.graphics.setColor(0.36, 0.27, 0.54, 0.94)
  love.graphics.rectangle("fill", castleX - 88, baseY - 66, 176, 66)
  love.graphics.setColor(0.50, 0.40, 0.70, 0.65)
  love.graphics.rectangle("fill", castleX - 88, baseY - 66, 176, 5)
  for cx = castleX - 84, castleX + 76, 14 do
    love.graphics.setColor(0.42, 0.32, 0.62, 0.95)
    love.graphics.rectangle("fill", cx, baseY - 74, 8, 9, 1, 1)
  end

  local towers = {
    { dx = -78, w = 26, h = 92,  roof = { 0.90, 0.52, 0.78 }, winY = 22 },
    { dx = -38, w = 32, h = 118, roof = { 0.76, 0.54, 0.96 }, winY = 26 },
    { dx = 0,   w = 42, h = 148, roof = { 0.98, 0.58, 0.82 }, winY = 30 },
    { dx = 38,  w = 32, h = 118, roof = { 0.76, 0.54, 0.96 }, winY = 26 },
    { dx = 78,  w = 26, h = 92,  roof = { 0.90, 0.52, 0.78 }, winY = 22 },
  }

  for idx, tw in ipairs(towers) do
    local tx = castleX + tw.dx
    local ty = baseY - tw.h
    local hw = tw.w * 0.5

    -- Tower body with soft left highlight and right shadow
    love.graphics.setColor(0.44, 0.34, 0.65, 0.96)
    love.graphics.rectangle("fill", tx - hw, ty, tw.w, tw.h)
    love.graphics.setColor(0.60, 0.48, 0.80, 0.55)
    love.graphics.rectangle("fill", tx - hw + 2, ty, tw.w * 0.30, tw.h)
    love.graphics.setColor(0.28, 0.20, 0.46, 0.45)
    love.graphics.rectangle("fill", tx + hw - tw.w * 0.24, ty, tw.w * 0.24, tw.h)

    -- Decorative stone trim bands & corbel collar under roof
    love.graphics.setColor(0.68, 0.56, 0.88, 0.85)
    love.graphics.rectangle("fill", tx - hw - 3, ty, tw.w + 6, 6, 2, 2)
    love.graphics.setColor(0.56, 0.44, 0.76, 0.55)
    love.graphics.rectangle("fill", tx - hw, ty + tw.h * 0.52, tw.w, 3)

    -- Tower outline
    love.graphics.setColor(0.24, 0.14, 0.36, 0.75)
    love.graphics.setLineWidth(1.5)
    love.graphics.rectangle("line", tx - hw, ty, tw.w, tw.h)

    -- Tall sculpted conical spire roof with glossy left highlight
    local roofH = tw.w * 1.15
    local tipY = ty - roofH
    love.graphics.setColor(tw.roof[1], tw.roof[2], tw.roof[3], 0.96)
    love.graphics.polygon("fill", tx - hw - 5, ty, tx, tipY, tx + hw + 5, ty)
    love.graphics.setColor(1, 1, 1, 0.25)
    love.graphics.polygon("fill", tx - hw - 3, ty, tx, tipY, tx - 2, ty)
    love.graphics.setColor(0.26, 0.14, 0.38, 0.75)
    love.graphics.setLineWidth(1.5)
    love.graphics.polygon("line", tx - hw - 5, ty, tx, tipY, tx + hw + 5, ty)

    -- Golden finial pearl & gently fluttering pennant flag
    local flutter = math.sin(World.time * 4.2 + idx * 1.1) * 2.2
    love.graphics.setColor(1.0, 0.88, 0.42)
    love.graphics.circle("fill", tx, tipY, 2.6)
    love.graphics.setLineWidth(1.6)
    love.graphics.line(tx, tipY, tx, tipY - 12)
    love.graphics.setColor(1.0, 0.84, 0.36)
    love.graphics.polygon("fill",
      tx, tipY - 12,
      tx + 12, tipY - 9 + flutter,
      tx, tipY - 5
    )

    -- Warm glowing arched window with dark-plum frame & crossbars
    local wy = ty + tw.winY
    love.graphics.setColor(1.0, 0.92, 0.58, 0.30)
    love.graphics.circle("fill", tx, wy + 5, 10)
    love.graphics.setColor(1.0, 0.94, 0.64, 0.92)
    love.graphics.rectangle("fill", tx - 4.5, wy, 9, 13, 4.5, 4.5)
    love.graphics.setColor(0.32, 0.20, 0.44, 0.85)
    love.graphics.setLineWidth(1.2)
    love.graphics.rectangle("line", tx - 4.5, wy, 9, 13, 4.5, 4.5)
    love.graphics.line(tx, wy, tx, wy + 13)
    love.graphics.line(tx - 4.5, wy + 6.5, tx + 4.5, wy + 6.5)
  end

  -- Grand arched castle gate with pastel pink heart crest & wooden double doors
  love.graphics.setColor(0.68, 0.56, 0.88, 0.92)
  love.graphics.rectangle("fill", castleX - 15, baseY - 36, 30, 36, 15, 15)
  love.graphics.setColor(0.46, 0.28, 0.42, 0.96)
  love.graphics.rectangle("fill", castleX - 11, baseY - 31, 22, 31, 11, 11)
  -- Double door seam & tiny golden knockers
  love.graphics.setColor(0.28, 0.14, 0.30, 0.85)
  love.graphics.setLineWidth(1.5)
  love.graphics.line(castleX, baseY - 31, castleX, baseY)
  love.graphics.setColor(1.0, 0.86, 0.42)
  love.graphics.circle("fill", castleX - 4, baseY - 14, 1.8)
  love.graphics.circle("fill", castleX + 4, baseY - 14, 1.8)
  -- Cute pink heart crest above the gate
  love.graphics.setColor(1.0, 0.56, 0.80)
  drawHeart(castleX, baseY - 46, 6.5)

  -- Twinkling ambient starlight (crisp convex sparkles + tiny glowing dots)
  for idx, st in ipairs(World.ambientStars) do
    local a = 0.25 + 0.55 * (0.5 + 0.5 * math.sin(World.time * st.speed + st.phase))
    love.graphics.setColor(1.0, 0.96, 0.84, a)
    if idx % 3 == 0 then
      drawSparkle4(st.x, st.y, st.r * 2.2)
    else
      love.graphics.circle("fill", st.x, st.y, st.r * 0.85)
    end
  end

  -- Glowing full-width no-fail rainbow ribbon floor
  local ribbonH = World.H - World.FLOOR_Y
  local segW = World.W / #World.BRICK_COLORS
  for i, col in ipairs(World.BRICK_COLORS) do
    local rx = (i - 1) * segW
    local pulse = 0.78 + 0.22 * math.sin(World.time * 3.0 + i * 0.85)
    love.graphics.setColor(col[1], col[2], col[3], 0.68 * pulse)
    love.graphics.rectangle("fill", rx, World.FLOOR_Y, segW + 1, ribbonH)
    love.graphics.setColor(1, 1, 1, 0.48 * pulse)
    love.graphics.rectangle("fill", rx, World.FLOOR_Y, segW + 1, 4)
  end
end

local function drawBricks()
  for _, b in ipairs(World.bricks) do
    if b.alive then
      local bob = math.sin(World.time * 2.4 + b.bobPhase) * 1.6
      local bx, by = b.x, b.y + bob

      -- Soft drop shadow
      love.graphics.setColor(0.08, 0.04, 0.16, 0.40)
      love.graphics.rectangle("fill", bx + 2, by + 5, b.w, b.h, 10, 10)

      if b.surprise then
        -- Shimmering rainbow surprise jewel brick!
        local stripeW = b.w / #World.BRICK_COLORS
        for i = 1, #World.BRICK_COLORS do
          local idx = ((i + math.floor(World.time * 5)) % #World.BRICK_COLORS) + 1
          local c = World.BRICK_COLORS[idx]
          love.graphics.setColor(c[1], c[2], c[3])
          love.graphics.rectangle("fill", bx + (i - 1) * stripeW, by, stripeW + 1, b.h, 6, 6)
        end
        -- Glossy top shine
        love.graphics.setColor(1, 1, 1, 0.42)
        love.graphics.rectangle("fill", bx + 5, by + 3, b.w - 10, b.h * 0.32, 5, 5)
        -- Center spinning star emblem
        love.graphics.setColor(1.0, 0.99, 0.86, 0.96)
        drawStar(bx + b.w * 0.5, by + b.h * 0.5, 9.5, 4.4, 5, World.time * 2.8)
      else
        -- Faceted pastel jewel brick (outer gem body)
        love.graphics.setColor(b.color[1], b.color[2], b.color[3])
        love.graphics.rectangle("fill", bx, by, b.w, b.h, 9, 9)

        -- Inner jewel bevel facet (brighter center rectangle)
        love.graphics.setColor(
          math.min(1, b.color[1] + 0.16),
          math.min(1, b.color[2] + 0.16),
          math.min(1, b.color[3] + 0.16),
          0.72
        )
        love.graphics.rectangle("fill", bx + 6, by + 5, b.w - 12, b.h - 10, 5, 5)

        -- Bottom jewel shadow bevel
        love.graphics.setColor(b.color[1] * 0.72, b.color[2] * 0.72, b.color[3] * 0.72, 0.55)
        love.graphics.rectangle("fill", bx + 4, by + b.h - 6, b.w - 8, 4, 3, 3)

        -- Glossy top candy highlight
        love.graphics.setColor(1, 1, 1, 0.52)
        love.graphics.rectangle("fill", bx + 7, by + 3, b.w - 14, b.h * 0.26, 4, 4)

        -- Twinkling gem glint
        local glintA = 0.35 + 0.45 * (0.5 + 0.5 * math.sin(World.time * 3.2 + b.shimmer))
        love.graphics.setColor(1, 1, 1, glintA)
        drawSparkle4(bx + b.w - 11, by + 8, 5.2)
      end

      -- Cozy dark-plum outline
      love.graphics.setColor(0.26, 0.12, 0.34, 0.90)
      love.graphics.setLineWidth(2)
      love.graphics.rectangle("line", bx, by, b.w, b.h, 9, 9)
    end
  end
end

local function drawPaddle()
  local p = World.paddle
  local px = p.x
  local py = p.y + p.hopOffset
  local halfW = p.w * 0.5

  -- Soft pastel aura under paddle
  love.graphics.setColor(1.0, 0.84, 0.98, 0.25)
  love.graphics.ellipse("fill", px, py + 5, halfW + 14, 16)

  -- Layered pastel rainbow bands across the paddle
  local bandColors = {
    { 1.00, 0.54, 0.74 },
    { 1.00, 0.84, 0.44 },
    { 0.56, 0.92, 0.72 },
    { 0.58, 0.82, 1.00 },
  }
  local bandH = p.h / #bandColors
  for i, col in ipairs(bandColors) do
    love.graphics.setColor(col[1], col[2], col[3])
    love.graphics.rectangle("fill", px - halfW + 4, py - p.h * 0.5 + (i - 1) * bandH, p.w - 8, bandH + 1, 6, 6)
  end

  -- Glossy top shine on rainbow bar
  love.graphics.setColor(1, 1, 1, 0.52)
  love.graphics.rectangle("fill", px - halfW + 14, py - p.h * 0.5 + 2, p.w - 28, 5, 3, 3)

  -- Soft dark-plum outline for rainbow bar
  love.graphics.setColor(0.30, 0.16, 0.38, 0.85)
  love.graphics.setLineWidth(2)
  love.graphics.rectangle("line", px - halfW + 4, py - p.h * 0.5, p.w - 8, p.h, 10, 10)

  -- Fluffy storybook clouds hugging both ends of the rainbow paddle (matching cover!)
  for _, side in ipairs({ -1, 1 }) do
    local cx = px + side * (halfW - 6)
    love.graphics.setColor(0.94, 0.88, 0.98)
    love.graphics.circle("fill", cx, py + 5, 13.5)
    love.graphics.circle("fill", cx - side * 11, py + 7, 10)
    love.graphics.setColor(1.0, 0.97, 1.0)
    love.graphics.circle("fill", cx, py + 2, 12)
    love.graphics.circle("fill", cx - side * 10, py + 4, 8.5)
    -- Little golden star charm on each cloud
    love.graphics.setColor(1.0, 0.88, 0.38)
    drawStar(cx + side * 2, py + 3, 5.5, 2.5, 5, World.time * 1.5 * side)
  end

  -- Full adorable princess standing below & holding up the rainbow-cloud paddle!
  local happy = p.smileTimer > 0 or p.hopTimer > 0
  local runBob = math.abs(p.facing) > 0.1 and math.sin(World.time * 16) * 2.5 or 0
  local feetY = World.FLOOR_Y - 2 + (p.hopOffset * 0.4)
  local bodyY = feetY - 24 + runBob

  -- Little pink shoes pattering along the rainbow floor
  local step = math.abs(p.facing) > 0.1 and math.sin(World.time * 16) * 4.5 or 0
  love.graphics.setColor(0.92, 0.42, 0.68)
  love.graphics.ellipse("fill", px - 6 - step * 0.5, feetY, 5.5, 3.2)
  love.graphics.ellipse("fill", px + 6 + step * 0.5, feetY, 5.5, 3.2)

  -- Pastel pink princess ballgown
  love.graphics.setColor(1.0, 0.56, 0.80)
  love.graphics.polygon("fill", px - 17, feetY - 2, px + 17, feetY - 2, px + 8, bodyY - 4, px - 8, bodyY - 4)
  love.graphics.setColor(1.0, 0.86, 0.94, 0.72)
  love.graphics.polygon("fill", px - 8, feetY - 2, px + 8, feetY - 2, px + 4, bodyY - 2, px - 4, bodyY - 2)
  love.graphics.setColor(0.28, 0.14, 0.36, 0.85)
  love.graphics.setLineWidth(1.6)
  love.graphics.polygon("line", px - 17, feetY - 2, px + 17, feetY - 2, px + 8, bodyY - 4, px - 8, bodyY - 4)

  -- Raised warm-tan arms holding up the bottom of the rainbow-cloud paddle!
  love.graphics.setColor(0.84, 0.62, 0.46)
  love.graphics.setLineWidth(4.5)
  love.graphics.line(px - 8, bodyY - 1, px - 22, py + p.h * 0.5 - 1)
  love.graphics.line(px + 8, bodyY - 1, px + 22, py + p.h * 0.5 - 1)
  -- Cute little hands gripping the rainbow bar
  love.graphics.circle("fill", px - 22, py + p.h * 0.5 - 1, 3.8)
  love.graphics.circle("fill", px + 22, py + p.h * 0.5 - 1, 3.8)

  -- Smiling princess head right below the paddle (never covered by the star-orb!)
  drawPrincessHead(px, bodyY - 11, 0.84, happy, World.time, false)
end

local function drawOrbs()
  for _, orb in ipairs(World.orbs) do
    -- Glowing pastel rainbow sparkle trail
    for _, tr in ipairs(orb.trail) do
      local ratio = tr.life / tr.maxLife
      local r = orb.r * (0.30 + 0.62 * ratio)
      love.graphics.setColor(tr.color[1], tr.color[2], tr.color[3], ratio * 0.60)
      love.graphics.circle("fill", tr.x, tr.y, r)
      love.graphics.setColor(1, 1, 1, ratio * 0.40)
      drawSparkle4(tr.x, tr.y, r * 0.7)
    end

    -- Soft outer golden aura
    local auraPulse = 1.0 + 0.14 * math.sin(World.time * 7)
    love.graphics.setColor(1.0, 0.92, 0.52, 0.30)
    love.graphics.circle("fill", orb.x, orb.y, orb.r * 1.65 * auraPulse)

    -- Glowing golden star-orb body
    love.graphics.setColor(1.0, 0.86, 0.34)
    love.graphics.circle("fill", orb.x, orb.y, orb.r)

    -- Bright inner golden core
    love.graphics.setColor(1.0, 0.95, 0.62)
    love.graphics.circle("fill", orb.x - 2, orb.y - 2, orb.r * 0.74)

    -- Spinning star emblem inside the orb
    love.graphics.setColor(1.0, 1.0, 0.90)
    drawStar(orb.x, orb.y, orb.r * 0.82, orb.r * 0.40, 5, orb.spin)

    -- Soft dark-plum outline
    love.graphics.setColor(0.36, 0.20, 0.40, 0.80)
    love.graphics.setLineWidth(1.8)
    love.graphics.circle("line", orb.x, orb.y, orb.r)
  end
end

local function drawParticlesAndRings()
  for _, rg in ipairs(World.rings) do
    local a = (rg.life / rg.maxLife) * 0.78
    love.graphics.setColor(rg.color[1], rg.color[2], rg.color[3], a)
    love.graphics.setLineWidth(3)
    love.graphics.circle("line", rg.x, rg.y, rg.r)
  end

  for _, pt in ipairs(World.particles) do
    local a = math.min(1, pt.life / 0.35)
    love.graphics.setColor(pt.color[1], pt.color[2], pt.color[3], a)
    if pt.kind == "heart" then
      drawHeart(pt.x, pt.y, pt.r * 1.15)
    else
      drawStar(pt.x, pt.y, pt.r * 1.35, pt.r * 0.55, 5, pt.rot)
    end
  end
end

local function drawHUD()
  -- Wordless crystal progress bar at top-center + level crowns
  local barW = 246
  local barH = 15
  local bx = (World.W - barW) * 0.5
  local by = 20

  -- Level crown badge on left
  drawCrown(48, 28, 0.95)
  for i = 1, math.min(5, World.level) do
    love.graphics.setColor(1.0, 0.90, 0.45)
    drawStar(74 + (i - 1) * 14, 28, 5.8, 2.6, 5, 0)
  end

  -- Progress bar background
  love.graphics.setColor(0.16, 0.09, 0.28, 0.90)
  love.graphics.rectangle("fill", bx, by, barW, barH, 8, 8)

  -- Filled pastel rainbow progress
  local ratio = World.totalBricks > 0 and (World.poppedBricks / World.totalBricks) or 0
  if ratio > 0 then
    local fillW = math.max(12, barW * ratio)
    love.graphics.setColor(1.0, 0.58, 0.82)
    love.graphics.rectangle("fill", bx, by, fillW, barH, 8, 8)
    love.graphics.setColor(1.0, 0.90, 0.52, 0.85)
    love.graphics.rectangle("fill", bx + 3, by + 2, math.max(4, fillW - 6), 5, 3, 3)
  end

  love.graphics.setColor(0.88, 0.78, 1.0, 0.85)
  love.graphics.setLineWidth(2)
  love.graphics.rectangle("line", bx, by, barW, barH, 8, 8)

  -- Sparkle star at the tip of the progress bar
  local tipX = bx + barW * ratio
  love.graphics.setColor(1.0, 0.96, 0.72)
  drawStar(tipX, by + barH * 0.5, 9.5, 4.2, 5, World.time * 2.5)
end

function Draw.playing()
  drawBackdrop()
  drawBricks()
  drawPaddle()
  drawOrbs()
  drawParticlesAndRings()
  drawHUD()
end

function Draw.intro(timer)
  drawBackdrop()
  drawBricks()

  -- Playful wordless showcase: princess on her rainbow-cloud paddle with orbiting star-orb
  local cx = World.W * 0.5 + math.sin(timer * 2.2) * 58
  local cy = 342 + math.sin(timer * 4.0) * 8

  local prevX, prevY = World.paddle.x, World.paddle.y
  World.paddle.x = cx
  World.paddle.y = cy
  World.paddle.smileTimer = 1.0
  drawPaddle()
  World.paddle.x, World.paddle.y = prevX, prevY

  -- Bouncing golden star-orb above the paddle with sparkle arc
  local orbX = cx + math.sin(timer * 3.5) * 44
  local orbY = cy - 72 - math.abs(math.sin(timer * 4.5)) * 34
  love.graphics.setColor(1.0, 0.92, 0.55, 0.34)
  love.graphics.circle("fill", orbX, orbY, 24)
  love.graphics.setColor(1.0, 0.88, 0.38)
  love.graphics.circle("fill", orbX, orbY, 15)
  love.graphics.setColor(1, 1, 0.88)
  drawStar(orbX, orbY, 12.5, 5.8, 5, timer * 4.5)

  -- Twinkling hearts & sparkles around the princess
  for i = 1, 4 do
    local a = timer * 1.8 + i * (math.pi * 0.5)
    local hx = cx + math.cos(a) * 102
    local hy = cy - 28 + math.sin(a) * 28
    local col = World.BRICK_COLORS[i]
    love.graphics.setColor(col[1], col[2], col[3], 0.88)
    drawHeart(hx, hy, 8.5)
  end
end

function Draw.win(timer)
  drawBackdrop()
  drawParticlesAndRings()

  -- Falling pastel confetti & hearts
  for _, c in ipairs(World.confetti) do
    love.graphics.push()
    love.graphics.translate(c.x, c.y)
    love.graphics.rotate(c.rot)
    love.graphics.setColor(c.color[1], c.color[2], c.color[3], 0.92)
    if c.kind == "heart" then
      drawHeart(0, 0, c.w * 0.85)
    else
      love.graphics.rectangle("fill", -c.w * 0.5, -c.h * 0.5, c.w, c.h, 2, 2)
    end
    love.graphics.pop()
  end

  -- Wordless joyful dancing princess in the center!
  local cx = World.W * 0.5 + math.sin(timer * 5.2) * 26
  local cy = 245 - math.abs(math.sin(timer * 6.5)) * 28
  local sway = math.sin(timer * 6.5) * 0.14

  -- Glowing rainbow star halo behind her
  for i = 1, 6 do
    local col = World.BRICK_COLORS[i]
    local a = timer * 2.2 + i * (math.pi / 3)
    local sx = cx + math.cos(a) * 78
    local sy = cy + math.sin(a) * 60
    love.graphics.setColor(col[1], col[2], col[3], 0.88)
    drawStar(sx, sy, 13, 5.8, 5, timer * 3 + i)
  end

  love.graphics.push()
  love.graphics.translate(cx, cy)
  love.graphics.rotate(sway)

  -- Princess pastel pink ballgown
  love.graphics.setColor(1.0, 0.56, 0.80)
  love.graphics.polygon("fill", -30, 50, 30, 50, 12, 8, -12, 8)
  love.graphics.setColor(1.0, 0.86, 0.94, 0.72)
  love.graphics.polygon("fill", -15, 50, 15, 50, 6, 12, -6, 12)
  love.graphics.setColor(0.28, 0.14, 0.36, 0.85)
  love.graphics.setLineWidth(2)
  love.graphics.polygon("line", -30, 50, 30, 50, 12, 8, -12, 8)

  -- Cheerful waving arms (warm tan skin)
  love.graphics.setColor(0.84, 0.62, 0.46)
  love.graphics.setLineWidth(6)
  local wave = math.sin(timer * 10) * 10
  love.graphics.line(-12, 16, -32, -4 + wave)
  love.graphics.line(12, 16, 32, -4 - wave)

  -- Happy princess head
  drawPrincessHead(0, -14, 1.55, true, timer, false)
  love.graphics.pop()

  -- Soft fluffy cloud pedestal below her
  love.graphics.setColor(1.0, 0.94, 0.99, 0.92)
  love.graphics.ellipse("fill", World.W * 0.5, 342, 92, 22)
  love.graphics.circle("fill", World.W * 0.5 - 64, 342, 18)
  love.graphics.circle("fill", World.W * 0.5 + 64, 342, 18)
end

return Draw
