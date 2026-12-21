-- draw.lua: Cozy twilight meadow, fairy princess, woven basket, treasures, HUD & celebration

local World = require("world")
local Draw = {}

local function drawStarShape(x, y, outerR, innerR, rot)
  -- Fan triangles from center so concave 5-pointed stars render crisply in LÖVE2D
  local vx, vy = {}, {}
  for i = 0, 9 do
    local ang = rot + (i * math.pi / 5) - math.pi * 0.5
    local r = (i % 2 == 0) and outerR or innerR
    vx[i + 1] = x + math.cos(ang) * r
    vy[i + 1] = y + math.sin(ang) * r
  end
  for i = 1, 10 do
    local nxt = (i % 10) + 1
    love.graphics.polygon("fill", x, y, vx[i], vy[i], vx[nxt], vy[nxt])
  end
end

local function drawSparkle4(x, y, r, rot)
  local vx, vy = {}, {}
  for i = 0, 7 do
    local ang = rot + i * (math.pi / 4)
    local rad = (i % 2 == 0) and r or (r * 0.28)
    vx[i + 1] = x + math.cos(ang) * rad
    vy[i + 1] = y + math.sin(ang) * rad
  end
  for i = 1, 8 do
    local nxt = (i % 8) + 1
    love.graphics.polygon("fill", x, y, vx[i], vy[i], vx[nxt], vy[nxt])
  end
end

local function drawHeartShape(x, y, r)
  love.graphics.circle("fill", x - r * 0.42, y - r * 0.22, r * 0.48)
  love.graphics.circle("fill", x + r * 0.42, y - r * 0.22, r * 0.48)
  love.graphics.polygon("fill",
    x - r * 0.86, y - r * 0.05,
    x + r * 0.86, y - r * 0.05,
    x, y + r * 0.92
  )
end

local function drawTinyCrown(x, y, s)
  love.graphics.setColor(1.0, 0.84, 0.26)
  love.graphics.polygon("fill",
    x - 9 * s, y + 4 * s,
    x - 10 * s, y - 5 * s,
    x - 4 * s, y - 1 * s,
    x, y - 8 * s,
    x + 4 * s, y - 1 * s,
    x + 10 * s, y - 5 * s,
    x + 9 * s, y + 4 * s
  )
  love.graphics.setColor(0.35, 0.18, 0.35, 0.7)
  love.graphics.setLineWidth(1.2)
  love.graphics.polygon("line",
    x - 9 * s, y + 4 * s,
    x - 10 * s, y - 5 * s,
    x - 4 * s, y - 1 * s,
    x, y - 8 * s,
    x + 4 * s, y - 1 * s,
    x + 10 * s, y - 5 * s,
    x + 9 * s, y + 4 * s
  )
  -- Tiny pink jewel
  love.graphics.setColor(1.0, 0.45, 0.76)
  love.graphics.circle("fill", x, y + 0.5 * s, 2.2 * s)
end

local function drawCastleSilhouette(cx, baseY, t)
  -- Cozy distant fairy-tale castle silhouette on the horizon hill
  love.graphics.setColor(0.24, 0.13, 0.28)
  -- Main castle body
  love.graphics.rectangle("fill", cx - 44, baseY - 52, 88, 56, 3, 3)
  -- Left, center, right towers
  love.graphics.rectangle("fill", cx - 58, baseY - 78, 22, 82, 2, 2)
  love.graphics.rectangle("fill", cx - 14, baseY - 96, 28, 100, 2, 2)
  love.graphics.rectangle("fill", cx + 36, baseY - 78, 22, 82, 2, 2)

  -- Pointed fairy-tale roofs (deep royal teal-blue to pop cleanly against the rose-plum sky)
  love.graphics.setColor(0.20, 0.42, 0.58)
  love.graphics.polygon("fill", cx - 62, baseY - 76, cx - 47, baseY - 104, cx - 32, baseY - 76)
  love.graphics.polygon("fill", cx - 19, baseY - 94, cx, baseY - 130, cx + 19, baseY - 94)
  love.graphics.polygon("fill", cx + 32, baseY - 76, cx + 47, baseY - 104, cx + 62, baseY - 76)
  -- Soft roof highlight & trim
  love.graphics.setColor(0.42, 0.68, 0.84, 0.65)
  love.graphics.setLineWidth(1.5)
  love.graphics.line(cx - 62, baseY - 76, cx - 32, baseY - 76)
  love.graphics.line(cx - 19, baseY - 94, cx + 19, baseY - 94)
  love.graphics.line(cx + 32, baseY - 76, cx + 62, baseY - 76)

  -- Tiny fluttering pastel pennant flags
  local wave = math.sin(t * 3.2) * 2.5
  love.graphics.setColor(1.0, 0.68, 0.82, 0.85)
  love.graphics.polygon("fill", cx, baseY - 130, cx + 14, baseY - 125 + wave, cx, baseY - 121)
  love.graphics.setColor(1.0, 0.86, 0.45, 0.85)
  love.graphics.polygon("fill", cx - 47, baseY - 104, cx - 36, baseY - 100 - wave * 0.7, cx - 47, baseY - 96)
  love.graphics.polygon("fill", cx + 47, baseY - 104, cx + 58, baseY - 100 + wave * 0.7, cx + 47, baseY - 96)

  -- Warm glowing castle windows
  local glow = 0.78 + 0.18 * math.sin(t * 2.0)
  love.graphics.setColor(1.0, 0.90, 0.56, glow)
  love.graphics.rectangle("fill", cx - 50, baseY - 64, 6, 11, 3, 3)
  love.graphics.rectangle("fill", cx + 44, baseY - 64, 6, 11, 3, 3)
  love.graphics.rectangle("fill", cx - 4, baseY - 76, 8, 14, 4, 4)
  love.graphics.rectangle("fill", cx - 22, baseY - 34, 7, 11, 3, 3)
  love.graphics.rectangle("fill", cx + 15, baseY - 34, 7, 11, 3, 3)
  -- Arched castle gate
  love.graphics.setColor(0.16, 0.08, 0.20)
  love.graphics.arc("fill", cx, baseY - 6, 11, math.pi, math.pi * 2)
  love.graphics.rectangle("fill", cx - 11, baseY - 6, 22, 10)
end

local function drawBackground(state)
  local W, H = World.W, World.H
  local t = state.bgTime

  -- Smooth Enchanted Dusk Rose-Berry sky gradient (eye-friendly, distinct from Unicorn Jump)
  local steps = 32
  local bandH = math.ceil(390 / steps)
  for i = 0, steps - 1 do
    local p = i / (steps - 1)
    local r = 0.16 + p * 0.28
    local g = 0.08 + p * 0.14
    local b = 0.21 + p * 0.13
    love.graphics.setColor(r, g, b)
    love.graphics.rectangle("fill", 0, i * bandH, W, bandH + 1)
  end

  -- Soft warm peach-rose horizon glow behind the castle
  love.graphics.setColor(0.86, 0.52, 0.58, 0.14)
  love.graphics.ellipse("fill", W * 0.5, 368, 280, 95)
  love.graphics.setColor(0.95, 0.68, 0.62, 0.12)
  love.graphics.ellipse("fill", W * 0.5, 378, 170, 55)

  -- Subtle early-evening twinkling stars near the top
  for _, s in ipairs(state.bgStars) do
    if s.y < 235 then
      local tw = (0.35 + 0.55 * math.sin(t * s.speed + s.phase)) * (1 - s.y / 260)
      love.graphics.setColor(1.0, 0.94, 0.84, tw)
      love.graphics.circle("fill", s.x, s.y, s.r * 0.85)
    end
  end

  -- Soft seamless dusk clouds (solid muted rose-mauve, no dark circle seams)
  for _, c in ipairs(state.bgClouds) do
    local sc = c.scale
    love.graphics.setColor(0.45, 0.24, 0.40)
    love.graphics.rectangle("fill", c.x - 32 * sc, c.y - 2 * sc, 64 * sc, 18 * sc, 9 * sc, 9 * sc)
    love.graphics.circle("fill", c.x - 14 * sc, c.y - 4 * sc, 15 * sc)
    love.graphics.circle("fill", c.x + 8 * sc, c.y - 8 * sc, 19 * sc)
    love.graphics.circle("fill", c.x + 22 * sc, c.y + 1 * sc, 12 * sc)
  end

  -- Distant fairy-tale castle on the horizon
  drawCastleSilhouette(W * 0.5, 372, t)

  -- Rolling deep emerald-teal & sage fairy meadow hills
  love.graphics.setColor(0.11, 0.24, 0.23)
  love.graphics.ellipse("fill", 130, 412, 230, 75)
  love.graphics.ellipse("fill", 520, 416, 240, 72)

  love.graphics.setColor(0.14, 0.31, 0.28)
  love.graphics.ellipse("fill", 320, 432, 340, 68)

  love.graphics.setColor(0.18, 0.38, 0.33)
  love.graphics.rectangle("fill", 0, World.GROUND_Y + 4, W, H - World.GROUND_Y)

  -- Soft sunlit meadow rim
  love.graphics.setColor(0.32, 0.58, 0.48, 0.65)
  love.graphics.setLineWidth(2.5)
  love.graphics.line(0, World.GROUND_Y + 5, W, World.GROUND_Y + 5)

  -- Cute pastel meadow wildflowers with little petals
  for _, f in ipairs(state.flowers) do
    local sway = math.sin(t * 1.8 + f.phase) * 1.5
    local fx, fy = f.x + sway, f.y
    love.graphics.setColor(0.12, 0.28, 0.24, 0.85)
    love.graphics.setLineWidth(1.5)
    love.graphics.line(f.x, fy + 6, fx, fy)
    love.graphics.setColor(f.color[1], f.color[2], f.color[3], 0.92)
    love.graphics.circle("fill", fx, fy, f.size)
    love.graphics.setColor(1.0, 0.96, 0.72)
    love.graphics.circle("fill", fx, fy, f.size * 0.42)
  end

  -- Ambient meadow fireflies
  for _, fl in ipairs(state.bgFireflies) do
    local fx = fl.x + math.sin(t * fl.speed + fl.phase) * fl.drift
    local fy = fl.y + math.cos(t * fl.speed * 0.8 + fl.phase) * 8
    local glow = 0.35 + 0.55 * math.sin(t * 2.6 + fl.phase)
    love.graphics.setColor(1.0, 0.96, 0.60, glow * 0.32)
    love.graphics.circle("fill", fx, fy, 7)
    love.graphics.setColor(1.0, 0.98, 0.78, glow)
    love.graphics.circle("fill", fx, fy, 2.4)
  end
end

local function drawTreasure(tr, t)
  local x, y = tr.x, tr.y
  local col = tr.color

  if tr.isRainbow then
    local hue = (t * 2.5 + tr.swayPhase) % 1
    local r = 0.65 + 0.35 * math.sin(hue * math.pi * 2)
    local g = 0.65 + 0.35 * math.sin(hue * math.pi * 2 + 2.1)
    local b = 0.65 + 0.35 * math.sin(hue * math.pi * 2 + 4.2)
    col = { r, g, b }
  end

  -- Soft magical halo
  local pulse = 1 + 0.1 * math.sin(t * 5 + tr.swayPhase)
  love.graphics.setColor(col[1], col[2], col[3], 0.24)
  love.graphics.circle("fill", x, y, 22 * pulse)

  if tr.kind == "star" or tr.kind == "rainbow_star" then
    love.graphics.setColor(col[1], col[2], col[3])
    drawStarShape(x, y, 15, 7, tr.rot)
    love.graphics.setColor(1, 1, 1, 0.75)
    drawStarShape(x - 2, y - 2, 6, 3, tr.rot)
  elseif tr.kind == "heart" then
    love.graphics.setColor(col[1], col[2], col[3])
    drawHeartShape(x, y, 13)
    love.graphics.setColor(1, 1, 1, 0.6)
    love.graphics.circle("fill", x - 4, y - 4, 3)
  elseif tr.kind == "cupcake" then
    -- Wrapper
    love.graphics.setColor(0.96, 0.80, 0.56)
    love.graphics.polygon("fill", x - 10, y + 1, x + 10, y + 1, x + 7, y + 12, x - 7, y + 12)
    -- Pastel frosting
    love.graphics.setColor(1.0, 0.66, 0.86)
    love.graphics.circle("fill", x - 6, y - 1, 7)
    love.graphics.circle("fill", x + 6, y - 1, 7)
    love.graphics.circle("fill", x, y - 6, 8)
    -- Cherry on top
    love.graphics.setColor(1.0, 0.35, 0.50)
    love.graphics.circle("fill", x, y - 13, 3.5)
  elseif tr.kind == "firefly" then
    local flap = math.sin(t * 22 + tr.swayPhase) * 4
    love.graphics.setColor(0.88, 0.96, 1.0, 0.65)
    love.graphics.ellipse("fill", x - 8, y - 4 + flap * 0.4, 7, 4)
    love.graphics.ellipse("fill", x + 8, y - 4 - flap * 0.4, 7, 4)
    love.graphics.setColor(0.85, 1.0, 0.50)
    love.graphics.circle("fill", x, y, 8)
    love.graphics.setColor(1.0, 1.0, 0.85)
    love.graphics.circle("fill", x, y, 4)
  elseif tr.kind == "crown" then
    drawTinyCrown(x, y, 1.35)
  elseif tr.kind == "donut" then
    -- Glazed pastel donut with sprinkles
    love.graphics.setColor(0.95, 0.76, 0.50)
    love.graphics.circle("fill", x, y, 13)
    love.graphics.setColor(1.0, 0.64, 0.86)
    love.graphics.circle("fill", x, y - 0.5, 11)
    -- Donut hole
    love.graphics.setColor(0.28, 0.15, 0.32)
    love.graphics.circle("fill", x, y, 4.2)
    -- Cute sprinkles
    love.graphics.setColor(1.0, 0.92, 0.42)
    love.graphics.circle("fill", x - 6, y - 4, 1.6)
    love.graphics.setColor(0.55, 0.94, 0.90)
    love.graphics.circle("fill", x + 6, y - 3, 1.6)
    love.graphics.setColor(1.0, 1.0, 1.0)
    love.graphics.circle("fill", x + 1, y + 7, 1.6)
    love.graphics.setColor(0.80, 0.68, 1.0)
    love.graphics.circle("fill", x - 5, y + 5, 1.6)
  elseif tr.kind == "rainbow" then
    -- Cute mini pastel rainbow with fluffy cloud puffs
    love.graphics.setLineWidth(3.2)
    love.graphics.setColor(1.00, 0.52, 0.70)
    love.graphics.arc("line", "open", x, y + 5, 13, math.pi, math.pi * 2)
    love.graphics.setColor(1.00, 0.88, 0.40)
    love.graphics.arc("line", "open", x, y + 5, 10, math.pi, math.pi * 2)
    love.graphics.setColor(0.55, 0.92, 0.98)
    love.graphics.arc("line", "open", x, y + 5, 7, math.pi, math.pi * 2)
    -- Fluffy cloud ends
    love.graphics.setColor(1, 1, 1, 0.95)
    love.graphics.circle("fill", x - 11, y + 6, 4.8)
    love.graphics.circle("fill", x - 7, y + 7, 3.8)
    love.graphics.circle("fill", x + 11, y + 6, 4.8)
    love.graphics.circle("fill", x + 7, y + 7, 3.8)
  elseif tr.kind == "unicorn" then
    -- Cute tiny pastel unicorn head charm
    -- Golden horn
    love.graphics.setColor(1.0, 0.86, 0.32)
    love.graphics.polygon("fill", x - 2, y - 8, x + 2, y - 18, x + 5, y - 7)
    -- Little ear
    love.graphics.setColor(1.0, 0.96, 1.0)
    love.graphics.polygon("fill", x - 7, y - 7, x - 9, y - 14, x - 3, y - 9)
    -- Pastel pink & lavender mane tufts
    love.graphics.setColor(1.0, 0.60, 0.86)
    love.graphics.circle("fill", x - 7, y - 4, 4.5)
    love.graphics.setColor(0.76, 0.62, 1.0)
    love.graphics.circle("fill", x - 9, y + 2, 4.2)
    -- Unicorn head & muzzle
    love.graphics.setColor(1.0, 0.97, 1.0)
    love.graphics.circle("fill", x - 1, y, 8.5)
    love.graphics.ellipse("fill", x + 6, y + 2, 6, 5)
    -- Rosy cheek & cute glossy eye
    love.graphics.setColor(1.0, 0.62, 0.78, 0.75)
    love.graphics.circle("fill", x + 3, y + 3, 2.3)
    love.graphics.setColor(0.24, 0.12, 0.30)
    love.graphics.circle("fill", x + 1, y - 1.5, 1.8)
    love.graphics.setColor(1, 1, 1)
    love.graphics.circle("fill", x + 1.5, y - 2.1, 0.7)
  elseif tr.kind == "lollipop" then
    -- Cute pastel swirl lollipop on a white stick
    love.graphics.setColor(1, 1, 1, 0.92)
    love.graphics.setLineWidth(2.6)
    love.graphics.line(x, y + 4, x, y + 16)
    love.graphics.setColor(1.0, 0.56, 0.80)
    love.graphics.circle("fill", x, y - 3, 10)
    love.graphics.setColor(1.0, 0.94, 0.60)
    love.graphics.setLineWidth(2.2)
    love.graphics.arc("line", "open", x, y - 3, 6.5, 0, math.pi * 1.45)
    love.graphics.setColor(0.65, 0.92, 1.0)
    love.graphics.arc("line", "open", x, y - 3, 3.4, math.pi * 0.5, math.pi * 1.9)
    love.graphics.setColor(1, 1, 1, 0.75)
    love.graphics.circle("fill", x - 3.5, y - 6.5, 2)
  elseif tr.kind == "flower" then
    -- Blooming pastel blossom
    love.graphics.setColor(1.0, 0.74, 0.56)
    for p = 0, 4 do
      local ang = tr.rot * 0.5 + p * (math.pi * 2 / 5)
      love.graphics.circle("fill", x + math.cos(ang) * 7.5, y + math.sin(ang) * 7.5, 6)
    end
    love.graphics.setColor(1.0, 0.92, 0.42)
    love.graphics.circle("fill", x, y, 5.5)
  end
end

local function drawPrincess(state)
  local p = state.princess
  local x, y = p.x, p.y
  local dir = p.facing
  local bob = (p.skipTimer > 0) and 0 or math.abs(math.sin(p.walkCycle)) * 3.5

  -- Soft ground shadow
  local shadowScale = 1 - math.max(0, (World.GROUND_Y - y) / 90) * 0.45
  love.graphics.setColor(0.10, 0.05, 0.20, 0.42)
  love.graphics.ellipse("fill", x, World.GROUND_Y + 6, 24 * shadowScale, 6 * shadowScale)

  love.graphics.push()
  love.graphics.translate(x, y - bob)

  -- Fluttering translucent fairy wings (behind princess)
  local wingFlap = math.sin(p.wingPhase) * 0.35
  love.graphics.setColor(0.82, 0.92, 1.0, 0.52)
  love.graphics.push()
  love.graphics.translate(-dir * 8, -28)
  love.graphics.rotate(-0.45 + wingFlap)
  love.graphics.ellipse("fill", -12 * dir, -6, 15, 8)
  love.graphics.rotate(0.55 - wingFlap * 0.6)
  love.graphics.ellipse("fill", -10 * dir, 6, 11, 6)
  love.graphics.pop()

  -- Pastel princess ballgown dress
  love.graphics.setColor(1.0, 0.64, 0.86)
  love.graphics.polygon("fill",
    -8, -32,
     8, -32,
    22, -2,
   -22, -2
  )
  -- Ruffled hem
  love.graphics.setColor(1.0, 0.78, 0.93)
  for rx = -16, 16, 8 do
    love.graphics.circle("fill", rx, -2, 6)
  end
  -- Dress sparkle sash
  love.graphics.setColor(0.78, 0.64, 1.0)
  love.graphics.rectangle("fill", -9, -24, 18, 5, 2, 2)

  -- Dark wavy hair (back)
  love.graphics.setColor(0.16, 0.12, 0.14)
  love.graphics.circle("fill", -dir * 8, -42, 11)
  love.graphics.circle("fill", -dir * 12, -34, 8)

  -- Head (warm tan skin)
  love.graphics.setColor(0.84, 0.62, 0.46)
  love.graphics.circle("fill", 0, -45, 14)

  -- Hair bangs
  love.graphics.setColor(0.18, 0.13, 0.15)
  love.graphics.arc("fill", 0, -47, 14, math.pi, math.pi * 2)

  -- Tiny golden princess crown
  drawTinyCrown(0, -61, 0.92)

  -- Rosy cheeks
  love.graphics.setColor(1.0, 0.56, 0.70, 0.65)
  love.graphics.circle("fill", dir * 6 - 5, -42, 3.2)
  love.graphics.circle("fill", dir * 6 + 5, -42, 3.2)

  -- Expressive glossy eyes (happy arcs when catching or celebrating)
  love.graphics.setColor(0.24, 0.12, 0.30)
  love.graphics.setLineWidth(2)
  local ex1, ex2 = dir * 3 - 4.5, dir * 3 + 4.5
  if p.happyTimer > 0 then
    love.graphics.arc("line", "open", ex1, -45, 3, math.pi, math.pi * 2)
    love.graphics.arc("line", "open", ex2, -45, 3, math.pi, math.pi * 2)
  else
    love.graphics.circle("fill", ex1, -46, 2.6)
    love.graphics.circle("fill", ex2, -46, 2.6)
    love.graphics.setColor(1, 1, 1)
    love.graphics.circle("fill", ex1 + 0.8, -47, 0.9)
    love.graphics.circle("fill", ex2 + 0.8, -47, 0.9)
  end

  -- Sweet smile
  love.graphics.setColor(0.45, 0.18, 0.32)
  love.graphics.setLineWidth(1.6)
  love.graphics.arc("line", "open", dir * 3, -41, 3.5, 0.15 * math.pi, 0.85 * math.pi)

  -- Cozy glowing woven pastel basket held in front
  local bx = dir * 16
  local by = -24 - p.basketBounce * 6
  love.graphics.setColor(1.0, 0.92, 0.58, 0.22 + p.basketBounce * 0.25)
  love.graphics.circle("fill", bx, by, 22)

  -- Basket handle
  love.graphics.setColor(0.96, 0.78, 0.52)
  love.graphics.setLineWidth(2.6)
  love.graphics.arc("line", "open", bx, by - 2, 13, math.pi, math.pi * 2)

  -- Basket body
  love.graphics.setColor(0.95, 0.74, 0.46)
  love.graphics.polygon("fill",
    bx - 16, by - 2,
    bx + 16, by - 2,
    bx + 12, by + 11,
    bx - 12, by + 11
  )
  -- Pastel ribbon rim
  love.graphics.setColor(1.0, 0.62, 0.84)
  love.graphics.rectangle("fill", bx - 17, by - 4, 34, 4.5, 2, 2)

  love.graphics.pop()
end

local function drawParticles(state)
  for _, p in ipairs(state.particles) do
    local alpha = math.max(0, math.min(1, p.life / (p.maxLife * 0.55)))
    love.graphics.setColor(p.color[1], p.color[2], p.color[3], alpha)
    if p.kind == "heart" then
      drawHeartShape(p.x, p.y, p.size)
    elseif p.kind == "confetti" then
      love.graphics.push()
      love.graphics.translate(p.x, p.y)
      love.graphics.rotate(p.rot)
      love.graphics.rectangle("fill", -p.size * 0.6, -p.size * 0.35, p.size * 1.2, p.size * 0.7)
      love.graphics.pop()
    elseif p.kind == "ring" then
      local prog = 1 - (p.life / p.maxLife)
      local rad = p.size + prog * 36
      love.graphics.setColor(p.color[1], p.color[2], p.color[3], (1 - prog) * 0.85)
      love.graphics.setLineWidth(3.2 * (1 - prog * 0.6))
      love.graphics.circle("line", p.x, p.y, rad)
    elseif p.kind == "poof" then
      love.graphics.circle("fill", p.x, p.y, p.size * alpha)
    else
      drawSparkle4(p.x, p.y, p.size, p.rot)
    end
  end
end

local function drawBalloons(state)
  for _, b in ipairs(state.balloons) do
    love.graphics.setColor(1, 1, 1, 0.5)
    love.graphics.setLineWidth(1.5)
    love.graphics.line(b.x, b.y + b.r, b.x, b.y + b.r + 24)
    love.graphics.setColor(b.color[1], b.color[2], b.color[3], 0.92)
    love.graphics.ellipse("fill", b.x, b.y, b.r * 0.85, b.r)
    love.graphics.setColor(1, 1, 1, 0.5)
    love.graphics.circle("fill", b.x - b.r * 0.28, b.y - b.r * 0.3, b.r * 0.2)
  end
end

local function drawHUD(state)
  -- Wordless top progress bar: 10 glowing star slots
  local total = World.GOAL
  local spacing = 36
  local startX = World.W * 0.5 - ((total - 1) * spacing) * 0.5
  local y = 28

  -- Soft pill backdrop
  love.graphics.setColor(0.14, 0.08, 0.28, 0.62)
  love.graphics.rectangle("fill", startX - 26, y - 16, (total - 1) * spacing + 52, 32, 16, 16)

  for i = 1, total do
    local sx = startX + (i - 1) * spacing
    if i <= state.catches then
      local col = state.caughtColors[i] or { 1.0, 0.88, 0.35 }
      local pulse = 1 + 0.08 * math.sin(state.bgTime * 4 + i * 0.6)
      love.graphics.setColor(col[1], col[2], col[3], 0.30)
      love.graphics.circle("fill", sx, y, 13 * pulse)
      love.graphics.setColor(col[1], col[2], col[3])
      drawStarShape(sx, y, 10.5 * pulse, 5 * pulse, 0)
    else
      love.graphics.setColor(0.75, 0.68, 0.92, 0.32)
      drawStarShape(sx, y, 9, 4.2, 0)
    end
  end

  -- Small crown level badge (top-left, wordless)
  drawTinyCrown(32, 28, 1.15)
  local gems = math.min(state.level, 6)
  for g = 1, gems do
    love.graphics.setColor(1.0, 0.88, 0.45, 0.9)
    love.graphics.circle("fill", 52 + (g - 1) * 10, 29, 3.2)
  end
end

local INTRO_SHOWCASE = {
  { kind = "star",       color = { 1.00, 0.88, 0.35 } },
  { kind = "cupcake",    color = { 1.00, 0.62, 0.82 } },
  { kind = "heart",      color = { 1.00, 0.48, 0.70 } },
  { kind = "firefly",    color = { 0.78, 1.00, 0.55 } },
  { kind = "crown",      color = { 1.00, 0.84, 0.30 } },
  { kind = "donut",      color = { 1.00, 0.70, 0.86 } },
  { kind = "rainbow",    color = { 0.65, 0.90, 1.00 } },
  { kind = "unicorn",    color = { 0.95, 0.82, 1.00 } },
  { kind = "lollipop",   color = { 1.00, 0.56, 0.78 } },
  { kind = "flower",     color = { 1.00, 0.76, 0.52 } },
}

local function drawIntroShowcase(state)
  local t = state.bgTime
  local count = #INTRO_SHOWCASE
  for i, item in ipairs(INTRO_SHOWCASE) do
    -- Graceful dancing rainbow arc across the sky above the princess
    local frac = (i - 1) / (count - 1) -- 0..1
    local x = 76 + frac * (World.W - 152) + math.sin(t * 2.4 + i * 0.7) * 8
    local arch = math.sin(frac * math.pi) * 78
    local bounce = math.sin(t * 4.2 + i * 0.65) * 12
    local y = 248 - arch + bounce
    drawTreasure({
      x = x,
      y = y,
      kind = item.kind,
      color = item.color,
      isRainbow = false,
      swayPhase = i * 0.8,
      rot = math.sin(t * 2.5 + i) * 0.35,
    }, t)
  end
end

function Draw.world(state)
  drawBackground(state)

  if state.mode == "intro" then
    drawIntroShowcase(state)
  end

  for _, tr in ipairs(state.treasures) do
    drawTreasure(tr, state.bgTime)
  end

  drawPrincess(state)
  drawParticles(state)

  if state.mode == "win" then
    drawBalloons(state)
  end

  if state.mode == "playing" or state.mode == "win" then
    drawHUD(state)
  end
end

return Draw
