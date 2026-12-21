-- draw.lua: Upgraded mermaid, fish, organic seabed, glowing spikes, rings, and wordless HUD

local World = require("world")

local Draw = {}

local function drawStar(x, y, r, rot)
  love.graphics.push()
  love.graphics.translate(x, y)
  love.graphics.rotate(rot or 0)
  local pts = {}
  for i = 0, 9 do
    local ang = (i * math.pi / 5) - math.pi / 2
    local rad = (i % 2 == 0) and r or (r * 0.44)
    pts[#pts + 1] = math.cos(ang) * rad
    pts[#pts + 1] = math.sin(ang) * rad
  end
  love.graphics.polygon("fill", pts)
  love.graphics.pop()
end

local function drawSmoothLimb(x1, y1, x2, y2, w)
  love.graphics.setLineWidth(w)
  love.graphics.line(x1, y1, x2, y2)
  love.graphics.circle("fill", x1, y1, w * 0.5)
  love.graphics.circle("fill", x2, y2, w * 0.5)
end

local function drawMermaid(x, y, scale, t, cheering)
  love.graphics.push()
  love.graphics.translate(x, y)
  local bob = cheering and (math.sin(t * 7.5) * 8) or (math.sin(t * 2.2) * 5)
  local tilt = cheering and (math.sin(t * 5.5) * 0.14) or (math.sin(t * 1.4) * 0.06)
  love.graphics.translate(0, bob)
  love.graphics.rotate(tilt)
  love.graphics.scale(scale, scale)

  local wave1 = math.sin(t * 3.4) * 3.5
  local wave2 = math.sin(t * 3.4 + 1.1) * 4.5
  local tailWag = math.sin(t * (cheering and 9.0 or 3.8)) * 7.5

  -- 1. Flowing wavy hair behind (layered strands for a soft storybook silhouette)
  love.graphics.setColor(0.14, 0.10, 0.13, 0.96)
  love.graphics.ellipse("fill", -11 + wave1 * 0.3, -12, 16, 19)
  love.graphics.ellipse("fill", -19 + wave1 * 0.7, 2, 13, 16)
  love.graphics.ellipse("fill", -13 + wave2, 15, 11, 12)
  love.graphics.ellipse("fill", 10 - wave1 * 0.2, -13, 13, 16)
  love.graphics.ellipse("fill", 15 - wave1 * 0.5, -1, 9, 12)

  -- Soft dark espresso hair sheen
  love.graphics.setColor(0.24, 0.18, 0.20, 0.88)
  love.graphics.ellipse("fill", -12 + wave1 * 0.4, -14, 12, 15)
  love.graphics.ellipse("fill", -18 + wave1 * 0.8, 0, 9, 12)
  love.graphics.ellipse("fill", 9 - wave1 * 0.2, -14, 10, 13)

  -- 2. Graceful curved mermaid tail (multi-segment taper)
  local segs = {
    { x = 0,               y = 11, rx = 9.5 },
    { x = tailWag * 0.12,  y = 19, rx = 8.4 },
    { x = tailWag * 0.28,  y = 27, rx = 6.8 },
    { x = tailWag * 0.48,  y = 35, rx = 4.8 },
    { x = tailWag * 0.68,  y = 42, rx = 3.0 },
  }
  -- Tail body
  love.graphics.setColor(0.24, 0.82, 0.82, 0.98)
  for i = 1, #segs - 1 do
    local a, b = segs[i], segs[i + 1]
    love.graphics.polygon("fill",
      a.x - a.rx, a.y,
      a.x + a.rx, a.y,
      b.x + b.rx, b.y,
      b.x - b.rx, b.y
    )
  end
  -- Iridescent teal-mint highlight down the center of tail
  love.graphics.setColor(0.56, 0.98, 0.94, 0.42)
  for i = 1, #segs - 1 do
    local a, b = segs[i], segs[i + 1]
    love.graphics.polygon("fill",
      a.x - a.rx * 0.45, a.y,
      a.x + a.rx * 0.35, a.y,
      b.x + b.rx * 0.35, b.y,
      b.x - b.rx * 0.45, b.y
    )
  end
  -- Delicate scalloped scale arcs
  love.graphics.setColor(0.80, 1.00, 0.98, 0.55)
  love.graphics.setLineWidth(1.2)
  love.graphics.arc("line", "open", -3.2 + tailWag * 0.1, 17, 3.2, 0.1, math.pi - 0.1)
  love.graphics.arc("line", "open",  3.2 + tailWag * 0.1, 17, 3.2, 0.1, math.pi - 0.1)
  love.graphics.arc("line", "open",  0.0 + tailWag * 0.2, 23, 3.2, 0.1, math.pi - 0.1)
  love.graphics.arc("line", "open", -2.5 + tailWag * 0.3, 29, 2.6, 0.1, math.pi - 0.1)
  love.graphics.arc("line", "open",  2.5 + tailWag * 0.3, 29, 2.6, 0.1, math.pi - 0.1)

  -- Flowing translucent heart-shaped tail fluke (fin)
  local fx, fy = segs[#segs].x, segs[#segs].y
  love.graphics.setColor(0.42, 0.94, 0.94, 0.90)
  love.graphics.polygon("fill",
    fx, fy - 2,
    fx - 15 + tailWag * 0.4, fy + 6,
    fx - 19 + tailWag * 0.5, fy + 16,
    fx - 7  + tailWag * 0.3, fy + 12,
    fx, fy + 5
  )
  love.graphics.polygon("fill",
    fx, fy - 2,
    fx + 15 + tailWag * 0.4, fy + 6,
    fx + 19 + tailWag * 0.5, fy + 16,
    fx + 7  + tailWag * 0.3, fy + 12,
    fx, fy + 5
  )
  -- Fin shimmer rays
  love.graphics.setColor(0.86, 1.00, 1.00, 0.55)
  love.graphics.setLineWidth(1.1)
  love.graphics.line(fx, fy + 1, fx - 13 + tailWag * 0.4, fy + 11)
  love.graphics.line(fx, fy + 1, fx + 13 + tailWag * 0.4, fy + 11)

  -- Cute waist fin ruffle
  love.graphics.setColor(0.62, 0.98, 0.94, 0.85)
  love.graphics.ellipse("fill", -6, 11, 5, 2.6)
  love.graphics.ellipse("fill",  0, 12, 5, 2.8)
  love.graphics.ellipse("fill",  6, 11, 5, 2.6)

  -- 3. Torso, neck, and smooth rounded arms (warm tan skin)
  love.graphics.setColor(0.84, 0.62, 0.46, 1)
  love.graphics.rectangle("fill", -3.2, -9, 6.4, 7, 3, 3) -- neck
  love.graphics.ellipse("fill", 0, 2, 8.5, 10)            -- torso

  if cheering then
    local lWave = math.sin(t * 11) * 3
    drawSmoothLimb(-7.5, -2, -16, -9 + lWave, 4.2)
    drawSmoothLimb(-16, -9 + lWave, -21, -17 + lWave, 3.6)
    drawSmoothLimb(7.5, -2, 16, -9 - lWave, 4.2)
    drawSmoothLimb(16, -9 - lWave, 21, -17 - lWave, 3.6)
  else
    local aWave = math.sin(t * 3.2) * 2.5
    drawSmoothLimb(-7.5, -2, -15, 4 + aWave, 4.2)
    drawSmoothLimb(-15, 4 + aWave, -20, 1 + aWave, 3.5)
    drawSmoothLimb(7.5, -2, 15, -6 - aWave, 4.2)
    drawSmoothLimb(15, -6 - aWave, 21, -12 - aWave, 3.5)
  end

  -- Scalloped lavender seashell top + pearl center
  love.graphics.setColor(0.78, 0.48, 0.98, 1)
  love.graphics.circle("fill", -4.2, 0.5, 4.6)
  love.graphics.circle("fill",  4.2, 0.5, 4.6)
  love.graphics.setColor(0.92, 0.74, 1.00, 0.65)
  love.graphics.circle("fill", -4.8, -0.5, 2.0)
  love.graphics.circle("fill",  3.6, -0.5, 2.0)
  love.graphics.setColor(1.00, 0.96, 0.86, 1)
  love.graphics.circle("fill", 0, 1.5, 2.0)

  -- 4. Head & expressive face (warm tan skin)
  love.graphics.setColor(0.84, 0.62, 0.46, 1)
  love.graphics.circle("fill", 0, -18, 12.5)

  -- Soft side bangs
  love.graphics.setColor(0.18, 0.13, 0.15, 1)
  love.graphics.arc("fill", 0, -20, 13.0, math.pi * 1.02, math.pi * 1.98)
  love.graphics.ellipse("fill", -10, -20, 4.5, 7)
  love.graphics.ellipse("fill",  10, -20, 4.5, 7)
  -- Hair highlight arc
  love.graphics.setColor(0.38, 0.29, 0.31, 0.65)
  love.graphics.setLineWidth(2)
  love.graphics.arc("line", "open", 0, -20, 9.5, math.pi * 1.18, math.pi * 1.65)

  -- Big sparkling eyes
  love.graphics.setColor(0.16, 0.12, 0.28, 1)
  love.graphics.ellipse("fill", -4.5, -16.5, 2.3, 2.7)
  love.graphics.ellipse("fill",  4.5, -16.5, 2.3, 2.7)
  -- White catchlights
  love.graphics.setColor(1, 1, 1, 0.95)
  love.graphics.circle("fill", -5.2, -17.4, 0.95)
  love.graphics.circle("fill",  3.8, -17.4, 0.95)
  love.graphics.circle("fill", -3.9, -15.7, 0.45)
  love.graphics.circle("fill",  5.1, -15.7, 0.45)

  -- Rosy cheeks
  love.graphics.setColor(1.00, 0.58, 0.72, 0.55)
  love.graphics.ellipse("fill", -7.8, -13.2, 2.6, 1.6)
  love.graphics.ellipse("fill",  7.8, -13.2, 2.6, 1.6)

  -- Sweet smile
  love.graphics.setColor(0.56, 0.20, 0.36, 1)
  love.graphics.setLineWidth(1.6)
  love.graphics.arc("line", "open", 0, -14.2, 3.6, 0.25, math.pi - 0.25)

  -- Golden princess tiara with jewels
  love.graphics.setColor(1.00, 0.86, 0.28, 1)
  love.graphics.polygon("fill", -8, -28, -6, -35, -2, -30, 0, -37.5, 2, -30, 6, -35, 8, -28)
  love.graphics.setColor(1.00, 0.42, 0.78, 1)
  love.graphics.circle("fill", 0, -31.5, 2.0)
  love.graphics.setColor(0.45, 0.94, 0.96, 1)
  love.graphics.circle("fill", -4.5, -30.2, 1.3)
  love.graphics.circle("fill",  4.5, -30.2, 1.3)

  -- Cute starfish hair clip
  love.graphics.setColor(1.00, 0.76, 0.38, 1)
  drawStar(-10.5, -24.5, 4.2, 0.2)

  love.graphics.pop()
end

local function drawFish(f, t)
  love.graphics.push()
  love.graphics.translate(f.x, f.y)
  love.graphics.scale(f.dir, 1)

  local wag = math.sin(t * 7.8 + f.phase) * 3.8
  local finFlutter = math.sin(t * 9.0 + f.phase) * 0.25
  local s = f.size

  -- Graceful forked tail fin
  love.graphics.setColor(f.palette.fin[1], f.palette.fin[2], f.palette.fin[3], 0.88)
  love.graphics.polygon("fill",
    -s * 0.72, 0,
    -s * 1.48, -s * 0.62 + wag,
    -s * 1.18, wag * 0.4,
    -s * 1.48, s * 0.62 + wag
  )

  -- Scalloped dorsal (top) fin
  love.graphics.ellipse("fill", -s * 0.12, -s * 0.56, s * 0.48, s * 0.26)
  love.graphics.ellipse("fill", -s * 0.36, -s * 0.48, s * 0.26, s * 0.20)

  -- Small bottom fin
  love.graphics.ellipse("fill", -s * 0.18, s * 0.52, s * 0.28, s * 0.16)

  -- Rounded body
  love.graphics.setColor(f.palette.body[1], f.palette.body[2], f.palette.body[3], 0.94)
  love.graphics.ellipse("fill", 0, 0, s, s * 0.66)

  -- Soft pastel belly highlight
  love.graphics.setColor(1, 1, 1, 0.24)
  love.graphics.ellipse("fill", s * 0.08, s * 0.22, s * 0.68, s * 0.30)

  -- Cute curved body stripes
  love.graphics.setColor(f.palette.fin[1], f.palette.fin[2], f.palette.fin[3], 0.42)
  love.graphics.setLineWidth(math.max(2, s * 0.16))
  love.graphics.arc("line", "open", -s * 0.05, 0, s * 0.48, -0.75, 0.75)
  love.graphics.arc("line", "open", -s * 0.36, 0, s * 0.42, -0.65, 0.65)

  -- Fluttering pectoral side fin
  love.graphics.push()
  love.graphics.translate(s * 0.05, s * 0.14)
  love.graphics.rotate(0.35 + finFlutter)
  love.graphics.setColor(f.palette.fin[1], f.palette.fin[2], f.palette.fin[3], 0.85)
  love.graphics.ellipse("fill", -s * 0.16, s * 0.08, s * 0.26, s * 0.15)
  love.graphics.pop()

  -- Big glossy eye with catchlight
  love.graphics.setColor(1, 1, 1, 0.98)
  love.graphics.circle("fill", s * 0.46, -s * 0.12, s * 0.23)
  love.graphics.setColor(0.14, 0.10, 0.24, 1)
  love.graphics.circle("fill", s * 0.51, -s * 0.12, s * 0.13)
  love.graphics.setColor(1, 1, 1, 0.95)
  love.graphics.circle("fill", s * 0.47, -s * 0.17, s * 0.055)

  -- Rosy cheek & tiny smile
  love.graphics.setColor(1, 0.58, 0.72, 0.45)
  love.graphics.circle("fill", s * 0.46, s * 0.14, s * 0.11)
  love.graphics.setColor(0.28, 0.14, 0.26, 0.75)
  love.graphics.setLineWidth(1.3)
  love.graphics.arc("line", "open", s * 0.76, s * 0.06, s * 0.16, 0.2, 1.35)

  love.graphics.pop()
end

-- Organic wavy kelp frond with swaying leaves
local function drawKelp(baseX, baseY, height, phase, t, tint)
  local segs = 6
  local prevX, prevY = baseX, baseY
  for i = 1, segs do
    local p = i / segs
    local sway = math.sin(t * 2.1 + phase + p * 2.4) * (10 * p)
    local nx = baseX + sway
    local ny = baseY - height * p

    love.graphics.setColor(tint[1], tint[2], tint[3], 0.62)
    love.graphics.setLineWidth(3.6 - p * 1.4)
    love.graphics.line(prevX, prevY, nx, ny)

    -- Cute swaying leaf blade alternating left/right
    if i >= 2 then
      local side = (i % 2 == 0) and 1 or -1
      love.graphics.push()
      love.graphics.translate(nx, ny)
      love.graphics.rotate(side * 0.55 + math.sin(t * 2.6 + phase + i) * 0.18)
      love.graphics.setColor(tint[1] + 0.08, tint[2] + 0.10, tint[3] + 0.06, 0.55)
      love.graphics.ellipse("fill", side * 8, 0, 9.5 * (1 - p * 0.25), 3.8)
      love.graphics.pop()
    end

    prevX, prevY = nx, ny
  end
end

-- Cute branching pastel coral
local function drawCoral(x, y, scale, color)
  love.graphics.push()
  love.graphics.translate(x, y)
  love.graphics.scale(scale, scale)
  love.graphics.setColor(color[1], color[2], color[3], 0.78)
  drawSmoothLimb(0, 0, 0, -24, 6.5)
  drawSmoothLimb(0, -10, -12, -22, 5.2)
  drawSmoothLimb(-12, -22, -16, -32, 4.2)
  drawSmoothLimb(0, -12, 13, -24, 5.2)
  drawSmoothLimb(13, -24, 17, -33, 4.2)
  drawSmoothLimb(0, -20, -4, -34, 4.4)
  love.graphics.pop()
end

-- Glowing clam/pearl bubble vent on the seabed
local function drawBubbleVent(x, y, glow, color)
  -- Soft glow halo when firing
  love.graphics.setColor(color[1], color[2], color[3], 0.18 + glow * 0.45)
  love.graphics.ellipse("fill", x, y - 2, 28 + glow * 10, 12 + glow * 5)

  -- Scalloped shell base
  love.graphics.setColor(0.46, 0.30, 0.64, 0.92)
  love.graphics.arc("fill", x, y + 4, 22, math.pi, math.pi * 2)
  love.graphics.setColor(0.72, 0.56, 0.90, 0.65)
  love.graphics.setLineWidth(1.5)
  love.graphics.line(x, y + 4, x - 14, y - 10)
  love.graphics.line(x, y + 4, x, y - 16)
  love.graphics.line(x, y + 4, x + 14, y - 10)

  -- Glowing pearl inside
  love.graphics.setColor(color[1], color[2], color[3], 0.75 + glow * 0.25)
  love.graphics.circle("fill", x, y - 3, 7 + glow * 2)
  love.graphics.setColor(1, 1, 1, 0.85)
  love.graphics.circle("fill", x - 2, y - 5, 2.5)
end

local function drawWaterTankBackground(state)
  local L, R, T, B = World.TANK_LEFT, World.TANK_RIGHT, World.TANK_TOP, World.TANK_BOTTOM
  local W, H = R - L, B - T

  -- Cozy deep-ocean twilight gradient (non-bright, eye-friendly)
  local bands = 18
  for i = 0, bands - 1 do
    local p = i / (bands - 1)
    local r = 0.07 + p * 0.05
    local g = 0.19 - p * 0.08
    local b = 0.37 - p * 0.10
    love.graphics.setColor(r, g, b, 1)
    love.graphics.rectangle("fill", L, T + (H / bands) * i, W, (H / bands) + 1)
  end

  -- Soft shimmering underwater light rays
  for i = 1, 6 do
    local rx = L + 55 + (i - 1) * 110 + math.sin(state.bgTime * 0.65 + i) * 20
    love.graphics.setColor(0.48, 0.85, 0.96, 0.05)
    love.graphics.polygon("fill", rx - 18, T, rx + 28, T, rx + 70, B, rx - 42, B)
  end

  -- Distant soft underwater reef silhouette
  love.graphics.setColor(0.14, 0.12, 0.28, 0.72)
  love.graphics.ellipse("fill", 120, B - 12, 165, 58)
  love.graphics.ellipse("fill", 340, B - 6, 195, 50)
  love.graphics.ellipse("fill", 540, B - 14, 155, 56)

  -- Organic swaying kelp fronds behind the seabed ridge
  local kelps = {
    { x = 36,  h = 92, p = 0.2, c = { 0.22, 0.64, 0.58 } },
    { x = 86,  h = 68, p = 1.4, c = { 0.28, 0.70, 0.62 } },
    { x = 158, h = 76, p = 2.6, c = { 0.20, 0.58, 0.56 } },
    { x = 285, h = 64, p = 0.9, c = { 0.24, 0.64, 0.58 } },
    { x = 365, h = 70, p = 2.1, c = { 0.28, 0.68, 0.60 } },
    { x = 492, h = 78, p = 3.2, c = { 0.20, 0.60, 0.56 } },
    { x = 598, h = 95, p = 1.8, c = { 0.24, 0.66, 0.60 } },
  }
  for _, k in ipairs(kelps) do
    drawKelp(k.x, World.floorY(k.x) + 6, k.h, k.p, state.bgTime, k.c)
  end

  -- Cute branching pastel coral clusters
  drawCoral(118, World.floorY(118) + 4, 0.95, { 0.96, 0.48, 0.68 })
  drawCoral(322, World.floorY(322) + 4, 0.85, { 0.98, 0.64, 0.52 })
  drawCoral(526, World.floorY(526) + 4, 0.95, { 0.82, 0.52, 0.96 })

  -- Foreground curved seabed floor (matches World.floorY)
  local floorPts = {}
  local steps = 36
  for i = 0, steps do
    local fx = L + (W * i / steps)
    floorPts[#floorPts + 1] = fx
    floorPts[#floorPts + 1] = World.floorY(fx)
  end
  floorPts[#floorPts + 1] = R
  floorPts[#floorPts + 1] = B
  floorPts[#floorPts + 1] = L
  floorPts[#floorPts + 1] = B
  love.graphics.setColor(0.24, 0.17, 0.38, 0.98)
  love.graphics.polygon("fill", floorPts)

  -- Soft lavender-sand top rim
  love.graphics.setColor(0.58, 0.46, 0.80, 0.62)
  love.graphics.setLineWidth(3)
  for i = 0, steps - 1 do
    local x1 = L + (W * i / steps)
    local x2 = L + (W * (i + 1) / steps)
    love.graphics.line(x1, World.floorY(x1), x2, World.floorY(x2))
  end

  -- Smooth ocean pebbles & a cute starfish along the seabed
  local pebbles = {
    { x = 148, y = 468, rx = 12, ry = 6, c = { 0.36, 0.28, 0.54 } },
    { x = 262, y = 466, rx = 14, ry = 6, c = { 0.40, 0.30, 0.58 } },
    { x = 382, y = 468, rx = 11, ry = 5, c = { 0.34, 0.26, 0.50 } },
    { x = 472, y = 470, rx = 13, ry = 6, c = { 0.38, 0.28, 0.56 } },
  }
  for _, p in ipairs(pebbles) do
    love.graphics.setColor(p.c[1], p.c[2], p.c[3], 0.85)
    love.graphics.ellipse("fill", p.x, p.y, p.rx, p.ry)
  end

  -- Cute glowing pastel starfish resting on the center mound
  love.graphics.setColor(1.00, 0.66, 0.54, 0.92)
  drawStar(320, World.floorY(320) + 9, 10, -0.15)
  love.graphics.setColor(1.00, 0.88, 0.72, 0.7)
  love.graphics.circle("fill", 320, World.floorY(320) + 9, 2.5)

  -- Glowing pearl-clam bubble vents on bottom-left and bottom-right
  drawBubbleVent(R - 56, B - 8, state.rightJetPulse, { 1.00, 0.84, 0.35 })
  drawBubbleVent(L + 56, B - 8, state.leftJetPulse, { 0.45, 0.92, 0.92 })
end

local function drawSpike(sp, t)
  local tipY = sp.y - sp.length

  -- Subtle glow when moving or pulsing on catch
  if sp.speed > 0 or sp.pulse > 0 then
    local glowA = (sp.speed > 0 and 0.16 or 0) + sp.pulse * 0.35
    love.graphics.setColor(sp.color[1], sp.color[2], sp.color[3], glowA)
    love.graphics.ellipse("fill", sp.x, sp.y - sp.length * 0.5, 16 + sp.pulse * 10, sp.length * 0.58)
  end

  -- Tapered coral/pearl peg shaft
  love.graphics.setColor(sp.color[1], sp.color[2], sp.color[3], 0.95)
  love.graphics.polygon("fill",
    sp.x - 6, sp.y,
    sp.x + 6, sp.y,
    sp.x + 3.5, tipY,
    sp.x - 3.5, tipY
  )

  -- Glossy highlight along shaft
  love.graphics.setColor(1, 1, 1, 0.45)
  love.graphics.setLineWidth(2)
  love.graphics.line(sp.x - 2, sp.y - 8, sp.x - 1, tipY + 6)

  -- Rounded pearl bulb at base
  love.graphics.setColor(sp.color[1], sp.color[2], sp.color[3], 1)
  love.graphics.circle("fill", sp.x, sp.y + 4, 13)
  love.graphics.setColor(1, 1, 1, 0.55)
  love.graphics.circle("fill", sp.x - 4, sp.y, 4)

  -- Cute golden tip cap
  love.graphics.setColor(1.00, 0.90, 0.45, 1)
  love.graphics.circle("fill", sp.x, tipY, 4.5 + math.sin(t * 4 + sp.id) * 0.6)
end

local function drawRing(ring)
  love.graphics.push()
  love.graphics.translate(ring.x, ring.y)
  love.graphics.rotate(ring.angle)

  local r = ring.radius
  local col = ring.color

  if ring.state == "hooked" then
    -- Slightly foreshortened oval so it looks looped around the spike!
    love.graphics.scale(1.05, 0.46)
  end

  -- Soft outer shadow for depth
  love.graphics.setColor(0.06, 0.08, 0.18, 0.35)
  love.graphics.setLineWidth(7.5)
  love.graphics.circle("line", 1.5, 2, r - 3)

  -- Main colorful ring body
  love.graphics.setColor(col[1], col[2], col[3], 0.98)
  love.graphics.setLineWidth(6.5)
  love.graphics.circle("line", 0, 0, r - 3)

  -- Glossy white highlight arc
  love.graphics.setColor(1, 1, 1, 0.62)
  love.graphics.setLineWidth(2.2)
  love.graphics.arc("line", "open", 0, 0, r - 3, -math.pi * 0.85, -math.pi * 0.25)

  -- Catch flash glow
  if ring.catchFlash > 0 then
    love.graphics.setColor(1, 1, 0.85, ring.catchFlash * 0.7)
    love.graphics.setLineWidth(3)
    love.graphics.circle("line", 0, 0, r + (1 - ring.catchFlash) * 10)
  end

  love.graphics.pop()
end

local function drawHUD(state, hudFont)
  -- Soft translucent top pill bar for the wordless HUD
  love.graphics.setColor(0.08, 0.08, 0.20, 0.52)
  love.graphics.rectangle("fill", 18, 12, 604, 38, 18, 18)

  -- Level crown badge (left)
  love.graphics.setColor(1.00, 0.86, 0.30, 1)
  love.graphics.polygon("fill", 32, 40, 35, 25, 41, 33, 46, 22, 51, 33, 57, 25, 60, 40)
  love.graphics.setFont(hudFont)
  love.graphics.setColor(1, 0.96, 0.85, 1)
  love.graphics.print(tostring(state.level), 68, 18)

  -- 10 ring-catch progress indicators
  local startX = 140
  local spacing = 48
  for i = 1, World.TARGET_RINGS do
    local cx = startX + (i - 1) * spacing
    local cy = 31
    if i <= state.caughtTotal then
      local col = state.rings[i] and state.rings[i].color or { 1, 0.85, 0.35 }
      love.graphics.setColor(col[1], col[2], col[3], 1)
      love.graphics.setLineWidth(4)
      love.graphics.circle("line", cx, cy, 10)
      love.graphics.setColor(1, 1, 0.85, 0.85)
      love.graphics.circle("fill", cx, cy, 3)
    else
      love.graphics.setColor(0.75, 0.85, 0.98, 0.28)
      love.graphics.setLineWidth(3)
      love.graphics.circle("line", cx, cy, 9)
    end
  end
end

-- Magical wordless intro showcase (no spikes, rings, or HUD yet!)
local function drawIntroShowcase(state)
  local t = state.introTimer

  -- Mermaid swims gracefully in a gentle figure-8 around center, waving
  local mx = 320 + math.sin(t * 1.6) * 58
  local my = 215 + math.sin(t * 3.2) * 18

  -- Orbiting cute little fish & bubbles swimming around the mermaid
  local introPalettes = {
    { body = { 1.00, 0.64, 0.80 }, fin = { 1.00, 0.86, 0.48 } }, -- rose-pink & gold
    { body = { 1.00, 0.78, 0.42 }, fin = { 1.00, 0.56, 0.76 } }, -- sunny peach & pink
    { body = { 0.68, 0.88, 1.00 }, fin = { 0.86, 0.68, 1.00 } }, -- sky blue & lavender
    { body = { 0.84, 0.68, 1.00 }, fin = { 0.60, 0.96, 0.88 } }, -- lavender & mint
    { body = { 0.62, 0.96, 0.82 }, fin = { 1.00, 0.76, 0.52 } }, -- mint & coral
  }
  for i = 1, 10 do
    local ang = t * 1.4 + (i * math.pi * 2 / 10)
    local radX = 118 + math.sin(t * 2.5 + i) * 14
    local radY = 78 + math.cos(t * 2.0 + i) * 10
    local sx = mx + math.cos(ang) * radX
    local sy = my + math.sin(ang) * radY
    local pulse = 0.55 + 0.45 * math.sin(t * 5 + i)
    if i % 2 == 0 then
      local pal = introPalettes[((i / 2 - 1) % #introPalettes) + 1]
      local dir = (-math.sin(ang) >= 0) and 1 or -1
      drawFish({
        x = sx,
        y = sy,
        dir = dir,
        size = 11,
        phase = i * 1.3,
        palette = pal,
      }, state.bgTime)
    else
      love.graphics.setColor(0.74, 0.96, 1.00, pulse * 0.75)
      love.graphics.setLineWidth(2)
      love.graphics.circle("line", sx, sy, 5 + pulse * 3)
    end
  end

  -- Cute fish swimming playfully
  for _, f in ipairs(state.fish) do
    drawFish(f, state.bgTime)
  end

  -- Mermaid front and center
  drawMermaid(mx, my, 2.05, state.bgTime, true)
end

function Draw.render(state, hudFont)
  drawWaterTankBackground(state)

  -- Ambient bubbles
  for _, b in ipairs(state.ambientBubbles) do
    love.graphics.setColor(0.78, 0.96, 1.00, b.alpha)
    love.graphics.setLineWidth(1.5)
    love.graphics.circle("line", b.x, b.y, b.r)
    love.graphics.setColor(1, 1, 1, b.alpha * 0.8)
    love.graphics.circle("fill", b.x - b.r * 0.3, b.y - b.r * 0.3, b.r * 0.25)
  end

  -- Intro mode: pure mermaid + fish showcase (hide spikes, rings, and HUD)
  if state.mode == "intro" then
    drawIntroShowcase(state)
    return
  end

  -- Mermaid princess swimming behind the pegs
  local mCheering = (state.mode == "win") or (state.mermaid.cheerTimer > 0)
  if state.mode == "win" then
    drawMermaid(320, 225, 1.9, state.bgTime, true)
  else
    drawMermaid(state.mermaid.x, state.mermaid.y, 1.15, state.bgTime, mCheering)
  end

  -- Cute pastel fish
  for _, f in ipairs(state.fish) do
    drawFish(f, state.bgTime)
  end

  -- Spikes (pegs)
  for _, sp in ipairs(state.spikes) do
    drawSpike(sp, state.bgTime)
  end

  -- Rings (draw hooked rings first, then free floating rings on top)
  for _, ring in ipairs(state.rings) do
    if ring.state == "hooked" then
      drawRing(ring)
    end
  end
  for _, ring in ipairs(state.rings) do
    if ring.state == "free" then
      drawRing(ring)
    end
  end

  -- Rising water-jet bubbles
  for _, b in ipairs(state.jetBubbles) do
    local alpha = math.min(0.85, (b.life / b.maxLife) * 0.95)
    love.graphics.setColor(0.72, 0.96, 1.00, alpha)
    love.graphics.setLineWidth(1.8)
    love.graphics.circle("line", b.x, b.y, b.r)
    love.graphics.setColor(1, 1, 1, alpha * 0.8)
    love.graphics.circle("fill", b.x - b.r * 0.3, b.y - b.r * 0.3, b.r * 0.28)
  end

  -- Catch sparkles
  for _, s in ipairs(state.sparkles) do
    local a = math.max(0, s.life / s.maxLife)
    love.graphics.setColor(s.color[1], s.color[2], s.color[3], a)
    drawStar(s.x, s.y, s.size * a, state.bgTime * 4)
  end

  -- Wordless win celebration confetti
  if state.mode == "win" then
    for _, c in ipairs(state.confetti) do
      love.graphics.push()
      love.graphics.translate(c.x, c.y)
      love.graphics.rotate(c.angle)
      love.graphics.setColor(c.color[1], c.color[2], c.color[3], 0.95)
      love.graphics.rectangle("fill", -c.size * 0.5, -c.size * 0.35, c.size, c.size * 0.7, 2, 2)
      love.graphics.pop()
    end
  end

  -- Wordless HUD overlay at top
  drawHUD(state, hudFont)
end

return Draw
