-- draw.lua: Cozy pastel Sweet-Shoppe backdrop, glass lanes, sprites, HUD, intro & win dance

local World = require("world")
local Draw = {}

local princessImg, princessQuads
local candiesImg, candyQuads
local softGlowImg

local function makeSoftGlowImage(size)
  local data = love.image.newImageData(size, size)
  local half = (size - 1) * 0.5
  data:mapPixel(function(x, y)
    local dx = (x - half) / half
    local dy = (y - half) / half
    local d = math.sqrt(dx * dx + dy * dy)
    local a = math.max(0, 1 - d)
    a = a * a * a
    return 1, 0.90, 0.96, a
  end)
  local img = love.graphics.newImage(data)
  img:setFilter("linear", "linear")
  return img
end

function Draw.load()
  softGlowImg = makeSoftGlowImage(128)
  if love.filesystem.getInfo("assets/princess.png") then
    princessImg = love.graphics.newImage("assets/princess.png")
    princessImg:setFilter("linear", "linear")
    local pw, ph = princessImg:getDimensions()
    local cw = math.floor(pw / 4)
    princessQuads = {}
    for i = 1, 4 do
      princessQuads[i] = love.graphics.newQuad((i - 1) * cw, 0, cw, ph, pw, ph)
    end
  end

  if love.filesystem.getInfo("assets/candies.png") then
    candiesImg = love.graphics.newImage("assets/candies.png")
    candiesImg:setFilter("linear", "linear")
    local cwAll, ch = candiesImg:getDimensions()
    local cw = math.floor(cwAll / 5)
    candyQuads = {}
    for i = 1, 5 do
      candyQuads[i] = love.graphics.newQuad((i - 1) * cw, 0, cw, ch, cwAll, ch)
    end
  end
end

-- Crisp 4-point star drawn as convex triangles from center (never mangles in LÖVE2D)
local function drawStar4(cx, cy, rOuter, rInner, rot)
  local pts = {}
  for i = 0, 7 do
    local a = (rot or 0) + i * (math.pi / 4)
    local r = (i % 2 == 0) and rOuter or rInner
    pts[#pts + 1] = cx + math.cos(a) * r
    pts[#pts + 1] = cy + math.sin(a) * r
  end
  for i = 1, 8 do
    local j = (i % 8) + 1
    love.graphics.polygon("fill",
      cx, cy,
      pts[(i - 1) * 2 + 1], pts[(i - 1) * 2 + 2],
      pts[(j - 1) * 2 + 1], pts[(j - 1) * 2 + 2]
    )
  end
end

local function drawHeart(cx, cy, s)
  love.graphics.circle("fill", cx - s * 0.35, cy - s * 0.15, s * 0.42)
  love.graphics.circle("fill", cx + s * 0.35, cy - s * 0.15, s * 0.42)
  love.graphics.polygon("fill",
    cx - s * 0.74, cy - s * 0.02,
    cx + s * 0.74, cy - s * 0.02,
    cx, cy + s * 0.82
  )
end

local function drawCandy(colorIdx, x, y, size, squish, rot)
  local sq = squish or 0
  local sx = 1 + sq * 0.22
  local sy = 1 - sq * 0.18
  if candiesImg and candyQuads and candyQuads[colorIdx] then
    local _, _, qw, qh = candyQuads[colorIdx]:getViewport()
    local scale = (size or 56) / qw
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.draw(candiesImg, candyQuads[colorIdx], x, y, rot or 0, scale * sx, scale * sy, qw * 0.5, qh * 0.5)
  else
    local col = World.CANDY_COLORS[colorIdx] or { 1, 0.7, 0.8 }
    love.graphics.setColor(col[1], col[2], col[3], 1)
    love.graphics.ellipse("fill", x, y, (size or 56) * 0.44 * sx, (size or 56) * 0.44 * sy)
  end
end

local function drawPrincess(pose, x, footY, height, rot, sxMul)
  local idx = math.max(1, math.min(4, pose or 1))
  if princessImg and princessQuads and princessQuads[idx] then
    local _, _, qw, qh = princessQuads[idx]:getViewport()
    local scale = (height or 126) / qh
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.draw(
      princessImg,
      princessQuads[idx],
      x,
      footY,
      rot or 0,
      scale * (sxMul or 1),
      scale,
      qw * 0.5,
      qh - 10
    )
  end
end

local function drawBackdrop(time)
  -- Cozy muted cocoa-berry / soft rose-plum sweet-shoppe wallpaper (eye-friendly, non-bright)
  love.graphics.setColor(0.27, 0.17, 0.26, 1)
  love.graphics.rectangle("fill", 0, 0, World.W, World.H)

  -- Soft vertical pastel wallpaper stripes
  love.graphics.setColor(0.32, 0.20, 0.30, 0.55)
  for x = 0, World.W, 40 do
    love.graphics.rectangle("fill", x, 0, 20, World.H)
  end

  -- Warm counter table along the bottom
  love.graphics.setColor(0.38, 0.24, 0.33, 1)
  love.graphics.rectangle("fill", 0, 444, World.W, 36)
  love.graphics.setColor(0.55, 0.37, 0.48, 0.85)
  love.graphics.rectangle("fill", 0, 444, World.W, 5)

  -- Slim striped sweet-shoppe awning across the very top (leaves clean dark space behind the princess's crown)
  local stripeW = 24
  for i = 0, math.ceil(World.W / stripeW) do
    local sx = i * stripeW
    if i % 2 == 0 then
      love.graphics.setColor(0.74, 0.38, 0.52, 1)
    else
      love.graphics.setColor(0.90, 0.80, 0.74, 1)
    end
    love.graphics.rectangle("fill", sx, 0, stripeW, 10)
    love.graphics.circle("fill", sx + stripeW * 0.5, 10, stripeW * 0.42)
  end

  -- Twinkling fairy lights tucked neatly along the slim awning edge
  love.graphics.setColor(0.68, 0.52, 0.62, 0.65)
  love.graphics.setLineWidth(1.5)
  for i = 0, 15 do
    local x1 = i * 42
    local x2 = (i + 1) * 42
    local y1 = 19 + math.sin(i * 0.7) * 3
    local y2 = 19 + math.sin((i + 1) * 0.7) * 3
    love.graphics.line(x1, y1, x2, y2)
  end
  local lightCols = {
    { 1.00, 0.88, 0.52 },
    { 1.00, 0.66, 0.82 },
    { 0.64, 0.94, 0.84 },
    { 0.82, 0.72, 1.00 },
  }
  for i = 1, 15 do
    local lx = i * 42 - 12
    local ly = 21 + math.sin(i * 0.7) * 3
    local tw = 0.65 + 0.35 * math.sin(time * 3.0 + i * 1.1)
    local lc = lightCols[((i - 1) % #lightCols) + 1]
    love.graphics.setColor(lc[1], lc[2], lc[3], tw)
    love.graphics.circle("fill", lx, ly, 3.6)
  end

  -- Subtle twinkling background stars on the side margins
  for i = 1, 8 do
    local side = (i % 2 == 0) and 1 or -1
    local sx = (side == -1) and (36 + (i * 19) % 80) or (World.W - 36 - (i * 23) % 80)
    local sy = 90 + (i * 44) % 310
    local tw = 0.25 + 0.35 * (0.5 + 0.5 * math.sin(time * 2.2 + i * 1.7))
    love.graphics.setColor(1.0, 0.92, 0.72, tw)
    drawStar4(sx, sy, 6, 2.2, time * 0.4 + i)
  end
end

local function drawGlassLanes(w)
  local hintLane = World.getHintLane(w)

  for l = 1, World.NUM_LANES do
    local cx = World.LANE_X[l]
    local x0 = cx - World.TUBE_W * 0.5
    local y0 = World.TUBE_TOP
    local h = World.TUBE_BOTTOM - World.TUBE_TOP
    local isSelected = (l == w.lane)
    local isHint = (l == hintLane)
    local isBlocked = World.isLaneBlocked(w, l)
    local boingOff = 0
    if w.boingLane == l and w.boingTimer > 0 then
      boingOff = math.sin(w.boingTimer * 45) * 4
    end

    -- Soft hint pulse behind matching lane
    if isHint then
      local pulse = 0.22 + 0.16 * math.sin(w.time * 5.2)
      love.graphics.setColor(1.0, 0.88, 0.48, pulse)
      love.graphics.rectangle("fill", x0 - 7, y0 - 6, World.TUBE_W + 14, h + 12, 22, 22)
    end

    -- Glass tube interior
    if isBlocked then
      love.graphics.setColor(0.26, 0.18, 0.28, 0.72)
    elseif isSelected then
      love.graphics.setColor(0.42, 0.29, 0.43, 0.72)
    else
      love.graphics.setColor(0.33, 0.22, 0.34, 0.62)
    end
    love.graphics.rectangle("fill", x0 + boingOff, y0, World.TUBE_W, h, 18, 18)

    -- Subtle glass reflection streak
    love.graphics.setColor(1, 1, 1, isBlocked and 0.04 or 0.08)
    love.graphics.rectangle("fill", x0 + 9 + boingOff, y0 + 12, 12, h - 24, 6, 6)

    -- Tube rim & outline
    love.graphics.setLineWidth(isSelected and 3.5 or 2.2)
    if isBlocked then
      love.graphics.setColor(0.58, 0.46, 0.58, 0.55)
    elseif isHint then
      love.graphics.setColor(1.0, 0.90, 0.55, 0.95)
    elseif isSelected then
      love.graphics.setColor(0.98, 0.76, 0.88, 0.92)
    else
      love.graphics.setColor(0.72, 0.56, 0.70, 0.65)
    end
    love.graphics.rectangle("line", x0 + boingOff, y0, World.TUBE_W, h, 18, 18)

    -- Cute pastel jar lid cap when tube is gently blocked
    if isBlocked then
      local lidX = x0 - 4 + boingOff
      local lidY = y0 - 7
      local lidW = World.TUBE_W + 8
      love.graphics.setColor(0.84, 0.54, 0.68, 0.96)
      love.graphics.rectangle("fill", lidX, lidY, lidW, 16, 8, 8)
      love.graphics.setColor(0.98, 0.84, 0.90, 0.90)
      love.graphics.setLineWidth(2)
      love.graphics.rectangle("line", lidX, lidY, lidW, 16, 8, 8)
      -- Little golden knob on top of the lid
      love.graphics.setColor(1.0, 0.86, 0.44, 0.95)
      love.graphics.circle("fill", cx + boingOff, lidY - 3, 6)
    end

    -- Cute pastel saucer base
    love.graphics.setColor(0.86, 0.62, 0.76, 0.95)
    love.graphics.rectangle("fill", x0 - 6 + boingOff, World.TUBE_BOTTOM - 4, World.TUBE_W + 12, 12, 6, 6)
  end
end

local function drawPrincessCloud(w)
  local bob = math.sin(w.time * 3.2) * 3
  local px = w.princessX
  local footY = World.PRINCESS_Y + bob

  -- Fluffy pastel cloud balcony under her feet
  love.graphics.setColor(0.98, 0.92, 0.96, 0.92)
  love.graphics.circle("fill", px - 24, footY + 1, 11)
  love.graphics.circle("fill", px + 24, footY + 1, 11)
  love.graphics.circle("fill", px - 11, footY - 1, 13)
  love.graphics.circle("fill", px + 11, footY - 1, 13)
  love.graphics.circle("fill", px, footY + 2, 12)

  -- Soft feathered glow behind the princess so her dark hair pops cleanly off the backdrop
  if softGlowImg then
    love.graphics.setColor(1.0, 0.88, 0.96, 0.42)
    love.graphics.draw(softGlowImg, px, footY - 76, 0, 1.35, 1.35, 64, 64)
  end

  -- Princess sprite
  drawPrincess(w.princessPose, px, footY + 1, 136, 0, 1)

  -- Held next candy (when not currently falling)
  if not w.falling and not w.levelComplete then
    local cy = World.HELD_CANDY_Y + bob + math.sin(w.time * 5.0) * 2
    local heldSize = 50 * w.heldScale
    -- Soft warm-white/gold glow so pastel candies pop cleanly off her pink dress
    if softGlowImg then
      local gScale = (heldSize / 50) * 0.72
      love.graphics.setColor(1.0, 0.98, 0.86, 0.75)
      love.graphics.draw(softGlowImg, px, cy, 0, gScale, gScale, 64, 64)
    end
    drawCandy(w.heldCandy, px, cy, heldSize, 0)
    -- Little twinkling sparkle on Rainbow Wild
    if w.heldCandy == World.WILD then
      local tw = 0.5 + 0.5 * math.sin(w.time * 7)
      love.graphics.setColor(1, 0.96, 0.70, tw)
      drawStar4(px + 22, cy - 16, 8, 2.5, w.time * 2)
    end
  end
end

local function drawHUD(w)
  -- Wordless star progress bar on the left margin inside a cozy rounded pill bar
  local goal = w.goalPops or World.GOAL_POPS
  local startX = 58
  local stepY = (goal <= 5) and 48 or 34
  local totalH = (goal - 1) * stepY
  local startY = 268 - totalH * 0.5

  local barW = 46
  local barPadY = 26
  local barY = startY - barPadY
  local barH = totalH + barPadY * 2
  love.graphics.setColor(0.18, 0.10, 0.20, 0.78)
  love.graphics.rectangle("fill", startX - barW * 0.5, barY, barW, barH, 23, 23)
  love.graphics.setLineWidth(2.2)
  love.graphics.setColor(0.95, 0.74, 0.88, 0.75)
  love.graphics.rectangle("line", startX - barW * 0.5, barY, barW, barH, 23, 23)

  for i = 1, goal do
    local sy = startY + (i - 1) * stepY
    local filled = (i <= w.pops)
    if filled then
      local pulse = 1 + 0.08 * math.sin(w.time * 4 + i)
      love.graphics.setColor(1.00, 0.86, 0.36, 1)
      drawStar4(startX, sy, 14 * pulse, 5.5 * pulse, math.pi / 4)
      love.graphics.setColor(1, 0.98, 0.85, 0.9)
      love.graphics.circle("fill", startX, sy, 3.4)
    else
      love.graphics.setColor(0.68, 0.52, 0.66, 0.65)
      drawStar4(startX, sy, 11, 4.2, math.pi / 4)
    end
  end

  -- Level indicator on right margin inside a matching rounded pill bar
  local rx = World.W - 58
  local maxHearts = math.min(6, w.level)
  local hStep = 30
  local hTotal = (maxHearts - 1) * hStep
  local hStartY = 128
  local hBarY = hStartY - 24
  local hBarH = hTotal + 48
  love.graphics.setColor(0.18, 0.10, 0.20, 0.78)
  love.graphics.rectangle("fill", rx - barW * 0.5, hBarY, barW, hBarH, 23, 23)
  love.graphics.setLineWidth(2.2)
  love.graphics.setColor(0.95, 0.74, 0.88, 0.75)
  love.graphics.rectangle("line", rx - barW * 0.5, hBarY, barW, hBarH, 23, 23)

  for i = 1, maxHearts do
    local hy = hStartY + (i - 1) * hStep
    love.graphics.setColor(0.98, 0.56, 0.74, 0.96)
    drawHeart(rx, hy, 12)
  end
end

function Draw.drawWorld(w)
  drawBackdrop(w.time)
  drawGlassLanes(w)

  -- Grid candies with a cheerful little idle dance (wiggle, gentle hop & jelly squish)
  for l = 1, World.NUM_LANES do
    local col = w.grid[l]
    for r = 1, #col do
      local c = col[r]
      local phase = w.time * 4.2 + l * 1.4 + r * 0.9
      local hop = math.abs(math.sin(phase)) * 3.0
      local wiggle = math.sin(phase) * 0.09
      local idleSquish = math.cos(phase * 2) * 0.16
      drawCandy(c.color, World.LANE_X[l], c.y - hop, 52, (c.squish or 0) + idleSquish, wiggle)
    end
  end

  -- Princess on her cloud above the lanes
  drawPrincessCloud(w)

  -- Falling candy (drawn in front of the princess & cloud as she drops it)
  if w.falling then
    drawCandy(w.falling.color, w.falling.x, w.falling.y, 52, 0)
  end

  -- Pop sparkle flashes
  for _, fl in ipairs(w.popFlashes) do
    local p = fl.life / fl.maxLife
    local alpha = 1 - p
    love.graphics.setColor(1, 0.96, 0.80, alpha * 0.9)
    drawStar4(fl.x, fl.y, 14 + p * 26, 4 + p * 6, p * 1.4)
  end

  -- Particles
  for _, pt in ipairs(w.particles) do
    local alpha = 1 - (pt.life / pt.maxLife)
    love.graphics.setColor(pt.color[1], pt.color[2], pt.color[3], alpha)
    if pt.kind == "heart" then
      drawHeart(pt.x, pt.y, pt.size * 0.7)
    else
      drawStar4(pt.x, pt.y, pt.size, pt.size * 0.36, pt.rot)
    end
  end

  drawHUD(w)
end

function Draw.drawIntro(time)
  drawBackdrop(time)

  local cx = World.W * 0.5

  -- Soft pastel rainbow arch behind the showcase
  local rainbow = {
    { 1.00, 0.56, 0.74, 0.28 },
    { 1.00, 0.86, 0.42, 0.28 },
    { 0.54, 0.92, 0.78, 0.28 },
    { 0.78, 0.62, 1.00, 0.28 },
  }
  love.graphics.setLineWidth(14)
  for i, col in ipairs(rainbow) do
    love.graphics.setColor(col[1], col[2], col[3], col[4])
    love.graphics.arc("line", "open", cx, 360, 235 - (i - 1) * 16, math.pi, math.pi * 2, 40)
  end

  -- 3 shimmering background candy tubes with playfully bouncing candies inside
  for l = 1, 3 do
    local lx = World.LANE_X[l]
    local x0 = lx - 38
    local y0 = 265
    local h = 175
    love.graphics.setColor(0.36, 0.24, 0.38, 0.55)
    love.graphics.rectangle("fill", x0, y0, 76, h, 16, 16)
    love.graphics.setLineWidth(2.2)
    love.graphics.setColor(0.90, 0.72, 0.86, 0.55)
    love.graphics.rectangle("line", x0, y0, 76, h, 16, 16)
    -- Two smiling candies stacked happily inside each tube
    local bounce = math.abs(math.sin(time * 3.8 + l * 0.9)) * 6
    drawCandy(l, lx, 412 - bounce * 0.4, 46, 0)
    drawCandy(((l) % 4) + 1, lx, 362 - bounce, 46, 0)
  end

  -- Princess swooping gently in on her fluffy cloud
  local enterP = math.min(1, time / 0.65)
  local easeOut = 1 - (1 - enterP) * (1 - enterP)
  local px = cx + math.sin(time * 1.9) * 34 * easeOut
  local cy = 300 - (1 - easeOut) * 70
  local hop = math.abs(math.sin(time * 4.4)) * 12
  local tilt = math.sin(time * 2.2) * 0.05
  local poseCycle = { 1, 3, 4, 3 }
  local pose = poseCycle[(math.floor(time * 2.2) % #poseCycle) + 1]

  -- Fluffy cloud pedestal
  love.graphics.setColor(0.98, 0.92, 0.96, 0.95)
  love.graphics.circle("fill", px - 46, cy + 16, 22)
  love.graphics.circle("fill", px + 46, cy + 16, 22)
  love.graphics.circle("fill", px - 18, cy + 12, 26)
  love.graphics.circle("fill", px + 18, cy + 12, 26)
  love.graphics.circle("fill", px, cy + 18, 24)

  drawPrincess(pose, px, cy + 14 - hop, 206, tilt, 1)

  -- 5 smiling candies orbiting gracefully in a lively wave around her
  for i = 1, 5 do
    local baseAng = -math.pi * 0.92 + (i - 1) * (math.pi * 0.84 / 4)
    local ang = baseAng + math.sin(time * 1.6 + i) * 0.08
    local rx = cx + math.cos(ang) * 215
    local ry = 235 + math.sin(ang) * 125 + math.sin(time * 4.0 + i * 1.1) * 10
    local popScale = 1 + 0.08 * math.sin(time * 5.0 + i)
    drawCandy(i, rx, ry, 62 * popScale, 0)
  end

  -- Floating pastel hearts & twinkling 4-point sparkles
  for i = 1, 8 do
    local sx = 76 + (i - 1) * 70
    local sy = 88 + math.sin(time * 2.8 + i * 1.2) * 20
    local tw = 0.55 + 0.45 * math.sin(time * 4.5 + i * 1.5)
    if i % 3 == 0 then
      love.graphics.setColor(1.0, 0.62, 0.80, tw)
      drawHeart(sx, sy, 9)
    else
      love.graphics.setColor(1.0, 0.92, 0.58, tw)
      drawStar4(sx, sy, 11, 3.6, time * 1.2 + i)
    end
  end
end

function Draw.drawWin(w, winTimer)
  Draw.drawWorld(w)

  -- Soft rosy celebratory tint
  love.graphics.setColor(0.24, 0.14, 0.26, 0.58)
  love.graphics.rectangle("fill", 0, 0, World.W, World.H)

  -- Confetti shower
  for _, cf in ipairs(w.confetti) do
    love.graphics.setColor(cf.color[1], cf.color[2], cf.color[3], 0.95)
    if cf.kind == "star" then
      drawStar4(cf.x, cf.y, cf.size, cf.size * 0.38, cf.rot)
    else
      love.graphics.push()
      love.graphics.translate(cf.x, cf.y)
      love.graphics.rotate(cf.rot)
      love.graphics.rectangle("fill", -cf.size * 0.6, -cf.size * 0.3, cf.size * 1.2, cf.size * 0.6, 2, 2)
      love.graphics.pop()
    end
  end

  -- Dancing princess in center (alternating happy dance poses 3 & 4)
  local cx, cy = World.W * 0.5, 345
  local hop = math.abs(math.sin(winTimer * 6.5)) * 18
  local tilt = math.sin(winTimer * 6.5) * 0.08
  local pose = (math.floor(winTimer * 4.0) % 2 == 0) and 3 or 4

  -- Orbiting celebration candies
  for i = 1, 5 do
    local a = winTimer * 2.0 + (i - 1) * (math.pi * 2 / 5)
    local ox = cx + math.cos(a) * 145
    local oy = 245 + math.sin(a) * 65
    drawCandy(i, ox, oy, 54, 0)
  end

  drawPrincess(pose, cx, cy - hop, 220, tilt, 1)
end

return Draw
