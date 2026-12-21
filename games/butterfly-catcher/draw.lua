-- Drawing module for Butterfly Catcher (R36H, 640x480)
local World = require("world")

local Draw = {}

local hudFont = nil

function Draw.load()
  hudFont = love.graphics.newFont(18)
end

local function drawStar(x, y, r, rot)
  love.graphics.push()
  love.graphics.translate(x, y)
  love.graphics.rotate(rot or 0)
  local pts = {}
  for i = 0, 9 do
    local a = (i * math.pi / 5) - math.pi / 2
    local rad = (i % 2 == 0) and r or (r * 0.45)
    pts[#pts + 1] = math.cos(a) * rad
    pts[#pts + 1] = math.sin(a) * rad
  end
  love.graphics.polygon("fill", pts)
  love.graphics.pop()
end

local function drawHeart(x, y, r)
  love.graphics.push()
  love.graphics.translate(x, y)
  love.graphics.circle("fill", -r * 0.38, -r * 0.15, r * 0.45)
  love.graphics.circle("fill", r * 0.38, -r * 0.15, r * 0.45)
  love.graphics.polygon("fill", -r * 0.80, 0, r * 0.80, 0, 0, r * 0.95)
  love.graphics.pop()
end

local function drawBackground()
  -- Cozy deep indigo-plum twilight meadow
  love.graphics.setColor(0.13, 0.09, 0.22)
  love.graphics.rectangle("fill", 0, 0, World.W, World.H)

  -- Subtle soft twilight meadow glow in center
  love.graphics.setColor(0.20, 0.14, 0.32, 0.55)
  love.graphics.ellipse("fill", World.W * 0.5, World.H * 0.55, 290, 195)
  love.graphics.setColor(0.24, 0.17, 0.37, 0.35)
  love.graphics.ellipse("fill", World.W * 0.5, World.H * 0.55, 195, 130)

  -- Gentle starry garden border frame
  love.graphics.setColor(0.32, 0.22, 0.48, 0.45)
  love.graphics.setLineWidth(3)
  love.graphics.rectangle("line", 10, 68, World.W - 20, World.H - 78, 18, 18)
  love.graphics.setLineWidth(1)
end

local function drawFlowers()
  -- Soft, muted twilight meadow flowers (no bright halos so butterflies stand out)
  for _, f in ipairs(World.flowers) do
    local gentle = math.sin(World.time * 1.4 + f.phase) * 0.05 + f.sway
    local fx = f.x + gentle * 6
    local fy = f.y

    -- Muted twilight leaves
    love.graphics.setColor(0.20, 0.34, 0.34, 0.45)
    love.graphics.ellipse("fill", fx - f.size * 0.65, fy + f.size * 0.4, f.size * 0.5, f.size * 0.24)
    love.graphics.ellipse("fill", fx + f.size * 0.65, fy + f.size * 0.4, f.size * 0.5, f.size * 0.24)

    -- Softly desaturated petals blended toward twilight plum
    local pr = f.color[1] * 0.38 + 0.14
    local pg = f.color[2] * 0.35 + 0.10
    local pb = f.color[3] * 0.42 + 0.20
    love.graphics.setColor(pr, pg, pb, 0.48)
    for i = 1, f.petals do
      local a = (i / f.petals) * math.pi * 2 + gentle
      local px = fx + math.cos(a) * (f.size * 0.52)
      local py = fy + math.sin(a) * (f.size * 0.52)
      love.graphics.circle("fill", px, py, f.size * 0.38)
    end

    -- Subtle dim center
    love.graphics.setColor(0.62, 0.54, 0.46, 0.45)
    love.graphics.circle("fill", fx, fy, f.size * 0.26)
  end
end

local function drawFireflies()
  -- Tiny, faint ambient twilight motes
  for _, ff in ipairs(World.fireflies) do
    local glow = 0.20 + 0.45 * (0.5 + 0.5 * math.sin(ff.phase))
    love.graphics.setColor(0.95, 0.90, 0.65, glow * 0.45)
    love.graphics.circle("fill", ff.x, ff.y, ff.size)
  end
end

local function drawButterfly(x, y, color, wingPhase, scale, isRainbow, alpha)
  alpha = alpha or 1
  scale = scale or 1
  local flap = 0.35 + 0.65 * math.abs(math.sin(wingPhase))
  local c = color
  if isRainbow then
    local h = (World.time * 1.4 + wingPhase * 0.1) % 1
    local idx = math.floor(h * #World.PALETTE) + 1
    c = World.PALETTE[idx]
  end

  love.graphics.push()
  love.graphics.translate(x, y)
  love.graphics.scale(scale, scale)

  -- Soft aura
  love.graphics.setColor(c[1], c[2], c[3], 0.20 * alpha)
  love.graphics.circle("fill", 0, 0, 20)

  -- Upper wings
  love.graphics.setColor(c[1], c[2], c[3], 0.95 * alpha)
  love.graphics.ellipse("fill", -10 * flap, -5, 11 * flap, 8)
  love.graphics.ellipse("fill", 10 * flap, -5, 11 * flap, 8)

  -- Lower wings (slightly lighter)
  love.graphics.setColor(
    math.min(1, c[1] + 0.12),
    math.min(1, c[2] + 0.12),
    math.min(1, c[3] + 0.12),
    0.92 * alpha
  )
  love.graphics.ellipse("fill", -8 * flap, 6, 8 * flap, 6)
  love.graphics.ellipse("fill", 8 * flap, 6, 8 * flap, 6)

  -- Wing sparkle dots
  love.graphics.setColor(1, 1, 1, 0.75 * alpha)
  love.graphics.circle("fill", -11 * flap, -6, 2.3)
  love.graphics.circle("fill", 11 * flap, -6, 2.3)

  -- Cute plum body & antennae
  love.graphics.setColor(0.24, 0.14, 0.30, alpha)
  love.graphics.ellipse("fill", 0, 1, 3.2, 8.5)
  love.graphics.setLineWidth(1.5)
  love.graphics.line(-1, -6, -5, -13)
  love.graphics.line(1, -6, 5, -13)
  love.graphics.setLineWidth(1)

  love.graphics.pop()
end

local function drawFairy(x, y, wingPhase, scale, alpha)
  alpha = alpha or 1
  scale = scale or 1
  local flap = 0.45 + 0.55 * math.abs(math.sin(wingPhase))

  love.graphics.push()
  love.graphics.translate(x, y)
  love.graphics.scale(scale, scale)

  -- Delicate iridescent shimmer (no muddy circle)
  love.graphics.setColor(0.90, 0.78, 1.0, 0.16 * alpha)
  love.graphics.circle("fill", 0, 0, 17)

  -- Graceful pointed fairy wings (upper angled up, lower angled down)
  love.graphics.setColor(0.84, 0.96, 1.0, 0.78 * alpha)
  love.graphics.push()
  love.graphics.rotate(-0.35)
  love.graphics.ellipse("fill", -10 * flap, -3, 10.5 * flap, 4.6)
  love.graphics.pop()
  love.graphics.push()
  love.graphics.rotate(0.35)
  love.graphics.ellipse("fill", 10 * flap, -3, 10.5 * flap, 4.6)
  love.graphics.pop()

  love.graphics.setColor(1.0, 0.86, 0.98, 0.72 * alpha)
  love.graphics.push()
  love.graphics.rotate(0.35)
  love.graphics.ellipse("fill", -7.5 * flap, 4, 7.5 * flap, 3.6)
  love.graphics.pop()
  love.graphics.push()
  love.graphics.rotate(-0.35)
  love.graphics.ellipse("fill", 7.5 * flap, 4, 7.5 * flap, 3.6)
  love.graphics.pop()

  -- Tiny magic star wand held to the right
  love.graphics.setColor(1.0, 0.90, 0.55, alpha)
  love.graphics.setLineWidth(1.5)
  love.graphics.line(5, 1, 13, -5)
  love.graphics.setLineWidth(1)
  love.graphics.setColor(1.0, 0.95, 0.42, alpha)
  drawStar(14, -6, 4.2, World.time * 2.5)

  -- Cute fairy petal dress (layered mint/pink)
  love.graphics.setColor(0.30, 0.14, 0.34, alpha)
  love.graphics.polygon("fill", 0, -2, -7.5, 9.5, 7.5, 9.5)
  love.graphics.setColor(1.0, 0.58, 0.84, alpha)
  love.graphics.polygon("fill", 0, -1, -6.5, 8.5, 6.5, 8.5)
  love.graphics.setColor(0.68, 0.96, 0.86, alpha)
  love.graphics.polygon("fill", 0, 1, -4, 8.5, 4, 8.5)

  -- Dark hair & cute bun
  love.graphics.setColor(0.16, 0.12, 0.14, alpha)
  love.graphics.circle("fill", 0, -11.5, 3.2) -- top bun
  love.graphics.circle("fill", 0, -6.2, 6.2)

  -- Head & cute face (warm tan skin)
  love.graphics.setColor(0.84, 0.62, 0.46, alpha)
  love.graphics.circle("fill", 0, -5.8, 5.2)
  -- Bangs
  love.graphics.setColor(0.18, 0.13, 0.15, alpha)
  love.graphics.arc("fill", 0, -6.8, 5.4, math.pi * 1.05, math.pi * 1.95)
  -- Tiny glossy eyes & rosy cheeks
  love.graphics.setColor(0.24, 0.12, 0.28, alpha)
  love.graphics.circle("fill", -1.9, -5.5, 1.0)
  love.graphics.circle("fill", 1.9, -5.5, 1.0)
  love.graphics.setColor(1.0, 0.58, 0.74, 0.65 * alpha)
  love.graphics.circle("fill", -3.2, -4.3, 1.1)
  love.graphics.circle("fill", 3.2, -4.3, 1.1)

  love.graphics.pop()
end

local function drawBee(x, y, wingPhase, scale, alpha)
  alpha = alpha or 1
  scale = scale or 1
  local flap = 0.45 + 0.55 * math.abs(math.sin(wingPhase))

  love.graphics.push()
  love.graphics.translate(x, y)
  love.graphics.scale(scale, scale)

  -- Soft sunny glow
  love.graphics.setColor(1.00, 0.88, 0.36, 0.18 * alpha)
  love.graphics.circle("fill", 0, 0, 18)

  -- Fluttering translucent wings
  love.graphics.setColor(0.88, 0.96, 1.0, 0.80 * alpha)
  love.graphics.ellipse("fill", -5, -9 * flap, 6.5, 5.5 * flap)
  love.graphics.ellipse("fill", 5, -9 * flap, 6.5, 5.5 * flap)

  -- Chubby yellow body with plum outline
  love.graphics.setColor(0.24, 0.14, 0.28, alpha)
  love.graphics.ellipse("fill", 0, 1, 12.5, 9.8)
  love.graphics.setColor(1.00, 0.86, 0.28, alpha)
  love.graphics.ellipse("fill", 0, 1, 11, 8.3)

  -- Cute plum stripes
  love.graphics.setColor(0.28, 0.15, 0.32, alpha)
  love.graphics.rectangle("fill", -5.5, -6.5, 3.2, 15, 1.5, 1.5)
  love.graphics.rectangle("fill", 0.5, -7, 3.2, 16, 1.5, 1.5)

  -- Rosy cheek & smiling face on right
  love.graphics.setColor(0.22, 0.10, 0.26, alpha)
  love.graphics.circle("fill", 7, -1, 1.5)
  love.graphics.setColor(1.0, 0.56, 0.72, 0.75 * alpha)
  love.graphics.circle("fill", 6, 2.5, 2.0)

  -- Tiny antennae
  love.graphics.setColor(0.28, 0.15, 0.32, alpha)
  love.graphics.setLineWidth(1.5)
  love.graphics.line(7, -6, 10, -11)
  love.graphics.line(9, -5, 13, -9)
  love.graphics.setLineWidth(1)

  love.graphics.pop()
end

local function drawDragonfly(x, y, color, wingPhase, scale, alpha)
  alpha = alpha or 1
  scale = scale or 1
  local flap = 0.50 + 0.50 * math.abs(math.sin(wingPhase))
  local c = color or { 0.30, 0.90, 0.92 }

  love.graphics.push()
  love.graphics.translate(x, y)
  love.graphics.scale(scale, scale)

  -- Soft shimmering glow
  love.graphics.setColor(c[1], c[2], c[3], 0.18 * alpha)
  love.graphics.circle("fill", 0, 0, 19)

  -- Four elongated iridescent wings
  love.graphics.setColor(0.84, 0.98, 1.0, 0.78 * alpha)
  love.graphics.ellipse("fill", -11 * flap, -4, 11 * flap, 3.4)
  love.graphics.ellipse("fill", 11 * flap, -4, 11 * flap, 3.4)
  love.graphics.setColor(c[1], c[2], c[3], 0.55 * alpha)
  love.graphics.ellipse("fill", -9 * flap, 2, 9.5 * flap, 2.8)
  love.graphics.ellipse("fill", 9 * flap, 2, 9.5 * flap, 2.8)

  -- Long segmented shimmering tail
  love.graphics.setColor(0.22, 0.12, 0.30, alpha)
  love.graphics.ellipse("fill", 0, 5, 3.4, 11.5)
  love.graphics.setColor(c[1], c[2], c[3], alpha)
  love.graphics.ellipse("fill", 0, 5, 2.4, 10.2)

  -- Cute head with big glossy eyes
  love.graphics.setColor(c[1], c[2], c[3], alpha)
  love.graphics.circle("fill", 0, -6.5, 4.5)
  love.graphics.setColor(0.20, 0.10, 0.28, alpha)
  love.graphics.circle("fill", -2.5, -7.5, 2.0)
  love.graphics.circle("fill", 2.5, -7.5, 2.0)
  love.graphics.setColor(1, 1, 1, alpha)
  love.graphics.circle("fill", -3.0, -8.2, 0.8)
  love.graphics.circle("fill", 2.0, -8.2, 0.8)

  love.graphics.pop()
end

local function drawLadybug(x, y, wingPhase, scale, alpha)
  alpha = alpha or 1
  scale = scale or 1
  local flap = 0.45 + 0.55 * math.abs(math.sin(wingPhase))

  love.graphics.push()
  love.graphics.translate(x, y)
  love.graphics.scale(scale, scale)

  -- Soft rosy glow
  love.graphics.setColor(1.00, 0.45, 0.58, 0.18 * alpha)
  love.graphics.circle("fill", 0, 0, 18)

  -- Tiny fluttering wings peeking out
  love.graphics.setColor(1.0, 0.94, 0.98, 0.72 * alpha)
  love.graphics.ellipse("fill", -10 * flap, -2, 7.5 * flap, 4.2)
  love.graphics.ellipse("fill", 10 * flap, -2, 7.5 * flap, 4.2)

  -- Cute plum head
  love.graphics.setColor(0.24, 0.14, 0.28, alpha)
  love.graphics.circle("fill", 0, -8, 5.2)
  love.graphics.setColor(1, 1, 1, alpha)
  love.graphics.circle("fill", -2, -9, 1.3)
  love.graphics.circle("fill", 2, -9, 1.3)

  -- Bright rosy-red dotted shell
  love.graphics.setColor(0.24, 0.12, 0.26, alpha)
  love.graphics.circle("fill", 0, 2, 10.5)
  love.graphics.setColor(1.00, 0.34, 0.46, alpha)
  love.graphics.circle("fill", 0, 2, 9.2)

  -- Center seam & cute spots
  love.graphics.setColor(0.24, 0.12, 0.26, alpha)
  love.graphics.setLineWidth(1.5)
  love.graphics.line(0, -6.5, 0, 11)
  love.graphics.setLineWidth(1)
  love.graphics.circle("fill", -4.2, -1, 1.9)
  love.graphics.circle("fill", 4.2, -1, 1.9)
  love.graphics.circle("fill", -3.8, 5.2, 1.8)
  love.graphics.circle("fill", 3.8, 5.2, 1.8)

  love.graphics.pop()
end

local function drawPegacorn(x, y, wingPhase, scale, alpha)
  alpha = alpha or 1
  scale = scale or 1
  local flap = 0.45 + 0.55 * math.abs(math.sin(wingPhase))

  love.graphics.push()
  love.graphics.translate(x, y)
  love.graphics.scale(scale, scale)

  -- Soft rainbow aura
  love.graphics.setColor(0.95, 0.78, 1.0, 0.18 * alpha)
  love.graphics.circle("fill", 0, 0, 18)

  -- Pastel rainbow tail
  love.graphics.setColor(1.0, 0.52, 0.80, alpha)
  love.graphics.ellipse("fill", -11, 3, 5, 3)
  love.graphics.setColor(0.50, 0.86, 1.0, alpha)
  love.graphics.ellipse("fill", -12, 5.5, 4.5, 2.5)

  -- Cute white-lavender chubby unicorn body
  love.graphics.setColor(0.28, 0.16, 0.34, alpha)
  love.graphics.ellipse("fill", -1, 3, 10.5, 7.5)
  love.graphics.setColor(0.98, 0.95, 1.00, alpha)
  love.graphics.ellipse("fill", -1, 3, 9.2, 6.2)

  -- Tiny legs
  love.graphics.setColor(0.96, 0.92, 1.00, alpha)
  love.graphics.rectangle("fill", -6, 7, 3, 5, 1, 1)
  love.graphics.rectangle("fill", 2, 7, 3, 5, 1, 1)

  -- Little fluttering angel wing
  love.graphics.setColor(1.0, 0.92, 1.0, 0.90 * alpha)
  love.graphics.ellipse("fill", -2, -3 - 3 * flap, 7, 4.5 * flap)

  -- Head & rainbow mane
  love.graphics.setColor(1.0, 0.54, 0.82, alpha)
  love.graphics.circle("fill", 4, -7, 4.5)
  love.graphics.setColor(0.28, 0.16, 0.34, alpha)
  love.graphics.circle("fill", 7.5, -4, 6.5)
  love.graphics.setColor(0.98, 0.95, 1.00, alpha)
  love.graphics.circle("fill", 7.5, -4, 5.4)

  -- Golden unicorn horn!
  love.graphics.setColor(1.0, 0.86, 0.30, alpha)
  love.graphics.polygon("fill", 8, -8, 14, -15, 11.5, -6.5)

  -- Cute eye & rosy cheek
  love.graphics.setColor(0.22, 0.12, 0.28, alpha)
  love.graphics.circle("fill", 9.2, -4.5, 1.3)
  love.graphics.setColor(1.0, 0.60, 0.78, 0.7 * alpha)
  love.graphics.circle("fill", 9.8, -2.0, 1.5)

  love.graphics.pop()
end

local function drawBird(x, y, color, wingPhase, scale, alpha)
  alpha = alpha or 1
  scale = scale or 1
  local flap = math.sin(wingPhase * 1.2)
  local c = color or { 0.44, 0.82, 1.00 }

  love.graphics.push()
  love.graphics.translate(x, y)
  love.graphics.scale(scale, scale)

  -- Soft pastel glow
  love.graphics.setColor(c[1], c[2], c[3], 0.18 * alpha)
  love.graphics.circle("fill", 0, 0, 19)

  -- Fanned tail feathers
  love.graphics.setColor(0.24, 0.14, 0.30, alpha)
  love.graphics.polygon("fill", -7, 2, -17, -2, -16, 7)
  love.graphics.setColor(c[1] * 0.82, c[2] * 0.82, math.min(1, c[3] * 1.05), alpha)
  love.graphics.polygon("fill", -7, 2, -15.5, -1, -14.5, 6)

  -- Cute little head crest tuft
  love.graphics.setColor(c[1], c[2], c[3], alpha)
  love.graphics.ellipse("fill", 3, -11.5, 2.6, 4.2)
  love.graphics.ellipse("fill", 0.5, -10.5, 2.2, 3.4)

  -- Round chubby bird body & head (with dark-plum outline)
  love.graphics.setColor(0.24, 0.14, 0.30, alpha)
  love.graphics.ellipse("fill", -1, 2.5, 10.2, 8.2)
  love.graphics.circle("fill", 4.5, -4, 7.2)

  love.graphics.setColor(c[1], c[2], c[3], alpha)
  love.graphics.ellipse("fill", -1, 2.5, 9.0, 7.0)
  love.graphics.circle("fill", 4.5, -4, 6.0)

  -- Soft creamy belly
  love.graphics.setColor(1.0, 0.96, 0.90, 0.92 * alpha)
  love.graphics.ellipse("fill", 1, 5.2, 6.2, 3.8)

  -- Classic cute golden-orange songbird beak
  love.graphics.setColor(0.26, 0.14, 0.28, alpha)
  love.graphics.polygon("fill", 9.5, -6, 16, -3.5, 9.5, -1)
  love.graphics.setColor(1.0, 0.78, 0.28, alpha)
  love.graphics.polygon("fill", 10, -5.2, 14.8, -3.5, 10, -1.8)

  -- Animated curved wing on side
  love.graphics.setColor(0.24, 0.14, 0.30, alpha)
  love.graphics.ellipse("fill", -2.5, 0.5 - flap * 3.5, 6.8, 4.6)
  love.graphics.setColor(
    math.min(1, c[1] + 0.16),
    math.min(1, c[2] + 0.16),
    math.min(1, c[3] + 0.16),
    alpha
  )
  love.graphics.ellipse("fill", -2.5, 0.5 - flap * 3.5, 5.6, 3.5)

  -- Big glossy eye & rosy cheek
  love.graphics.setColor(0.20, 0.10, 0.26, alpha)
  love.graphics.circle("fill", 6.2, -5.0, 1.8)
  love.graphics.setColor(1, 1, 1, alpha)
  love.graphics.circle("fill", 5.6, -5.6, 0.7)
  love.graphics.setColor(1.0, 0.56, 0.74, 0.75 * alpha)
  love.graphics.circle("fill", 6.5, -2.0, 1.8)

  love.graphics.pop()
end

local function drawCritter(kind, x, y, color, wingPhase, scale, alpha)
  if kind == "fairy" then
    drawFairy(x, y, wingPhase, scale, alpha)
  elseif kind == "bee" then
    drawBee(x, y, wingPhase, scale, alpha)
  elseif kind == "dragonfly" then
    drawDragonfly(x, y, color, wingPhase, scale, alpha)
  elseif kind == "ladybug" then
    drawLadybug(x, y, wingPhase, scale, alpha)
  elseif kind == "pegacorn" then
    drawPegacorn(x, y, wingPhase, scale, alpha)
  elseif kind == "bird" then
    drawBird(x, y, color, wingPhase, scale, alpha)
  else
    drawButterfly(x, y, color, wingPhase, scale, kind == "rainbow", alpha)
  end
end

local function drawCritters()
  if World.state == "intro" then
    local p = World.princess
    for _, sc in ipairs(World.introShowcase) do
      local ang = sc.baseAngle + World.time * 0.55
      local bob = math.sin(sc.bobPhase) * 9
      local cx = p.x + math.cos(ang) * 145
      local cy = p.y + math.sin(ang) * 105 + bob
      drawCritter(sc.kind, cx, cy, sc.color, sc.wingPhase, 1.18, 1)
    end
    return
  end

  for _, c in ipairs(World.critters) do
    local bob = (c.restTimer > 0) and 0 or math.sin(c.bobPhase) * 4
    drawCritter(c.kind, c.x, c.y + bob, c.color, c.wingPhase, c.scale, 1)
  end

  -- Caught critters fluttering upward in a celebratory spiral
  for _, s in ipairs(World.caughtSpirals) do
    local alpha = 1 - (s.timer / s.duration)
    drawCritter(s.kind, s.x, s.y, s.color, s.wingPhase, 1.05, alpha)
  end
end

local function drawPrincessAndNet()
  local p = World.princess
  local bob = p.isMoving and math.abs(math.sin(p.walkCycle)) * 4 or math.sin(World.time * 3) * 1.5
  if World.state == "win" then
    bob = math.abs(math.sin(World.time * 9)) * 9
  end

  local px, py = p.x, p.y

  -- Net swing swoosh arc (drawn behind/around princess)
  if p.swingTimer > 0 then
    local t = 1 - (p.swingTimer / p.swingDuration)
    local sweep = 2.15
    local startA = p.swingAngle - sweep * 0.5 * p.swingDir
    local curA = startA + sweep * t * p.swingDir
    local a1 = math.min(startA, curA)
    local a2 = math.max(startA, curA)

    love.graphics.setColor(1.0, 0.80, 0.96, 0.34 * (1 - t * 0.6))
    love.graphics.arc("fill", "pie", px, py, 92, a1, a2, 24)
    love.graphics.setColor(1.0, 0.94, 0.65, 0.65 * (1 - t * 0.5))
    love.graphics.setLineWidth(4)
    love.graphics.arc("line", "open", px, py, 90, a1, a2, 24)
    love.graphics.setLineWidth(1)
  end

  -- Soft ground shadow
  love.graphics.setColor(0.06, 0.03, 0.12, 0.48)
  love.graphics.ellipse("fill", px, py + 27, 23, 10)

  -- Butterfly net handle + hoop + soft mesh bag
  local netAngle = p.facingAngle + 0.45
  if p.swingTimer > 0 then
    local t = 1 - (p.swingTimer / p.swingDuration)
    netAngle = p.swingAngle + (-0.95 + 1.90 * t) * p.swingDir
  elseif World.state == "intro" then
    netAngle = -0.7 + math.sin(World.time * 5) * 0.45
  elseif World.state == "win" then
    netAngle = -math.pi * 0.5 + math.sin(World.time * 10) * 0.35
  end

  local hx = px + math.cos(netAngle) * 16
  local hy = py - bob + 4 + math.sin(netAngle) * 16
  local tipX = px + math.cos(netAngle) * 58
  local tipY = py - bob + 4 + math.sin(netAngle) * 58

  -- Handle with dark-plum outline
  love.graphics.setColor(0.28, 0.15, 0.30)
  love.graphics.setLineWidth(6.5)
  love.graphics.line(hx, hy, tipX, tipY)
  love.graphics.setColor(0.98, 0.84, 0.48)
  love.graphics.setLineWidth(3.5)
  love.graphics.line(hx, hy, tipX, tipY)
  love.graphics.setLineWidth(1)

  -- Net mesh bag & sparkly hoop
  local hoopX = px + math.cos(netAngle) * 72
  local hoopY = py - bob + 4 + math.sin(netAngle) * 72
  local bagX = hoopX + math.cos(netAngle + 0.35) * 10
  local bagY = hoopY + math.sin(netAngle + 0.35) * 10
  if p.netGlowTimer > 0 then
    love.graphics.setColor(1.0, 0.95, 0.55, 0.45 * (p.netGlowTimer / 0.45))
    love.graphics.circle("fill", hoopX, hoopY, 28)
  end
  love.graphics.setColor(0.94, 0.88, 1.0, 0.32)
  love.graphics.circle("fill", bagX, bagY, 15)
  love.graphics.setColor(0.98, 0.94, 1.0, 0.44)
  love.graphics.circle("fill", hoopX, hoopY, 18)
  love.graphics.setColor(0.32, 0.16, 0.36)
  love.graphics.setLineWidth(5)
  love.graphics.circle("line", hoopX, hoopY, 18)
  love.graphics.setColor(1.0, 0.72, 0.92)
  love.graphics.setLineWidth(2.6)
  love.graphics.circle("line", hoopX, hoopY, 18)
  love.graphics.setLineWidth(1)

  -- Princess body (cozy kawaii 3/4 view with dark-plum outlines)
  love.graphics.push()
  love.graphics.translate(px, py - bob)

  -- Tiny animated shoes peeking under dress
  local step = p.isMoving and math.sin(p.walkCycle) * 3.5 or 0
  love.graphics.setColor(0.86, 0.36, 0.64)
  love.graphics.ellipse("fill", -7, 25 + step, 5.2, 3.4)
  love.graphics.ellipse("fill", 7, 25 - step, 5.2, 3.4)

  -- Flowing wavy back hair (with soft plum outline)
  love.graphics.setColor(0.24, 0.12, 0.24)
  love.graphics.ellipse("fill", 0, -4, 22, 21)
  love.graphics.circle("fill", -14, 7, 9)
  love.graphics.circle("fill", 14, 7, 9)
  love.graphics.setColor(0.16, 0.12, 0.14)
  love.graphics.ellipse("fill", 0, -4, 20, 19)
  love.graphics.circle("fill", -13.5, 6.5, 7.5)
  love.graphics.circle("fill", 13.5, 6.5, 7.5)

  -- Puffy sleeves
  love.graphics.setColor(0.26, 0.12, 0.28)
  love.graphics.circle("fill", -14, 4, 7.5)
  love.graphics.circle("fill", 14, 4, 7.5)
  love.graphics.setColor(1.00, 0.70, 0.88)
  love.graphics.circle("fill", -14, 4, 6)
  love.graphics.circle("fill", 14, 4, 6)

  -- Layered bell-shaped princess gown (outline + fill)
  love.graphics.setColor(0.26, 0.12, 0.28)
  love.graphics.polygon("fill", -8, -1, 8, -1, 22, 24, -22, 24)
  love.graphics.setColor(1.00, 0.50, 0.78)
  love.graphics.polygon("fill", -7, 0, 7, 0, 20, 22.5, -20, 22.5)

  -- Lavender center overskirt panel
  love.graphics.setColor(0.84, 0.62, 1.00)
  love.graphics.polygon("fill", -4, 3, 4, 3, 12, 22.5, -12, 22.5)

  -- Scalloped lace hem
  love.graphics.setColor(1.00, 0.94, 0.78)
  for sx = -16, 16, 8 do
    love.graphics.circle("fill", sx, 22.5, 3.6)
  end

  -- Waist sash & cute golden bow
  love.graphics.setColor(1.00, 0.86, 0.38)
  love.graphics.rectangle("fill", -9, 4, 18, 3.5, 2, 2)
  love.graphics.circle("fill", 0, 5.8, 2.8)

  -- Head (outline + warm tan skin)
  love.graphics.setColor(0.26, 0.12, 0.28)
  love.graphics.circle("fill", 0, -11, 16.5)
  love.graphics.setColor(0.84, 0.62, 0.46)
  love.graphics.circle("fill", 0, -11, 15)

  -- Hair bangs & glossy highlight
  love.graphics.setColor(0.18, 0.13, 0.15)
  love.graphics.arc("fill", 0, -13, 15.6, math.pi * 1.02, math.pi * 1.98)
  -- Side framing locks
  love.graphics.ellipse("fill", -13, -7, 4.5, 8)
  love.graphics.ellipse("fill", 13, -7, 4.5, 8)
  -- Hair shine
  love.graphics.setColor(0.36, 0.28, 0.30, 0.70)
  love.graphics.arc("line", "open", 0, -13, 11.5, math.pi * 1.25, math.pi * 1.75)

  -- Soft rosy cheeks
  love.graphics.setColor(1.00, 0.56, 0.72, 0.62)
  love.graphics.ellipse("fill", -8.5, -7.5, 3.8, 2.5)
  love.graphics.ellipse("fill", 8.5, -7.5, 3.8, 2.5)

  -- Expressive glossy eyes (happy curves on catch/win, big sparkly eyes otherwise)
  if p.happyTimer > 0 or World.state == "win" then
    love.graphics.setColor(0.22, 0.10, 0.26)
    love.graphics.setLineWidth(2.4)
    love.graphics.arc("line", "open", -5.5, -10.5, 3.6, math.pi * 1.1, math.pi * 1.9)
    love.graphics.arc("line", "open", 5.5, -10.5, 3.6, math.pi * 1.1, math.pi * 1.9)
    love.graphics.setLineWidth(1)
  else
    love.graphics.setColor(0.20, 0.10, 0.28)
    love.graphics.ellipse("fill", -5.5, -10.5, 3.1, 3.6)
    love.graphics.ellipse("fill", 5.5, -10.5, 3.1, 3.6)
    -- Double glossy eye sparkles
    love.graphics.setColor(1, 1, 1)
    love.graphics.circle("fill", -6.5, -11.8, 1.3)
    love.graphics.circle("fill", 4.5, -11.8, 1.3)
    love.graphics.circle("fill", -4.6, -9.4, 0.7)
    love.graphics.circle("fill", 6.4, -9.4, 0.7)
  end

  -- Sweet smile
  love.graphics.setColor(0.58, 0.20, 0.36)
  love.graphics.setLineWidth(2.0)
  love.graphics.arc("line", "open", 0, -6.5, 3.8, 0.18, math.pi - 0.18)
  love.graphics.setLineWidth(1)

  -- Golden crown with dark-plum outline & 3 pastel jewels
  love.graphics.setColor(0.28, 0.14, 0.26)
  love.graphics.polygon("fill", -10, -24, -8, -35, -3, -28, 0, -37, 3, -28, 8, -35, 10, -24)
  love.graphics.setColor(1.00, 0.86, 0.30)
  love.graphics.polygon("fill", -8.5, -25, -6.8, -33.5, -2.5, -27.5, 0, -35, 2.5, -27.5, 6.8, -33.5, 8.5, -25)
  -- Crown gems
  love.graphics.setColor(1.00, 0.45, 0.76)
  love.graphics.circle("fill", 0, -28.5, 2.0)
  love.graphics.setColor(0.45, 0.84, 1.00)
  love.graphics.circle("fill", -4.8, -27.5, 1.4)
  love.graphics.circle("fill", 4.8, -27.5, 1.4)

  love.graphics.pop()
end

local function drawCatchRings()
  for _, r in ipairs(World.catchRings) do
    local t = r.timer / r.duration
    local alpha = (1 - t) ^ 1.3
    local rad = 14 + t * 52
    local c = r.color

    -- Soft expanding pastel ring
    love.graphics.setColor(c[1], c[2], c[3], 0.65 * alpha)
    love.graphics.setLineWidth(3.5 * (1 - t * 0.5))
    love.graphics.circle("line", r.x, r.y, rad)
    love.graphics.setLineWidth(1)

    -- 6 tiny twinkling stars riding the ring
    love.graphics.setColor(1.0, 0.96, 0.72, 0.90 * alpha)
    for i = 1, 6 do
      local a = (i / 6) * math.pi * 2 + t * 1.4
      local sx = r.x + math.cos(a) * rad
      local sy = r.y + math.sin(a) * rad
      drawStar(sx, sy, 4.5 * (1 - t * 0.4), a)
    end
  end
end

local function drawParticles()
  for _, pt in ipairs(World.particles) do
    local a = math.max(0, pt.life / pt.maxLife)
    love.graphics.setColor(pt.color[1], pt.color[2], pt.color[3], a)
    if pt.shape == "star" then
      drawStar(pt.x, pt.y, pt.size, pt.rot)
    elseif pt.shape == "heart" then
      drawHeart(pt.x, pt.y, pt.size * 0.85)
    else
      love.graphics.circle("fill", pt.x, pt.y, pt.size * 0.65)
    end
  end
end

local function drawHUD()
  -- Soft translucent plum pill bar at top
  love.graphics.setColor(0.18, 0.11, 0.29, 0.88)
  love.graphics.rectangle("fill", 18, 12, World.W - 36, 44, 22, 22)
  love.graphics.setColor(0.56, 0.40, 0.78, 0.55)
  love.graphics.setLineWidth(2)
  love.graphics.rectangle("line", 18, 12, World.W - 36, 44, 22, 22)
  love.graphics.setLineWidth(1)

  -- Crown + level badge on left
  love.graphics.setColor(1.0, 0.86, 0.34)
  love.graphics.polygon("fill", 36, 40, 38, 28, 43, 34, 47, 25, 51, 34, 56, 28, 58, 40)
  love.graphics.setFont(hudFont)
  love.graphics.setColor(1.0, 0.94, 0.86)
  love.graphics.print(tostring(World.level), 64, 23)

  -- 10 glowing butterfly/star progress slots
  local startX = 114
  local spacing = 48
  for i = 1, World.GOAL do
    local sx = startX + (i - 1) * spacing
    local sy = 34
    local slot = World.caughtSlots[i]
    if slot then
      local popScale = 1 + slot.pop * 0.45
      local c = slot.color
      love.graphics.setColor(c[1], c[2], c[3], 0.32)
      love.graphics.circle("fill", sx, sy, 16 * popScale)
      drawCritter(slot.kind, sx, sy + 1, c, World.time * 6 + i, 0.74 * popScale, 1)
    else
      love.graphics.setColor(0.36, 0.26, 0.52, 0.65)
      love.graphics.circle("fill", sx, sy, 10)
      love.graphics.setColor(0.58, 0.46, 0.76, 0.55)
      love.graphics.circle("line", sx, sy, 10)
    end
  end
end

local function drawWinCelebration()
  local p = World.princess
  for _, wb in ipairs(World.winButterflies) do
    local bx = p.x + math.cos(wb.angle) * wb.radius
    local by = p.y + math.sin(wb.angle) * (wb.radius * 0.72)
    if wb.isFairy then
      drawFairy(bx, by, wb.wingPhase, 1.15, 1)
    else
      drawButterfly(bx, by, wb.color, wb.wingPhase, 1.15, true, 1)
    end
  end
end

function Draw.render()
  drawBackground()
  drawFlowers()
  drawFireflies()
  drawCritters()
  drawPrincessAndNet()
  if World.state == "win" then
    drawWinCelebration()
  end
  drawCatchRings()
  drawParticles()
  drawHUD()
end

return Draw
