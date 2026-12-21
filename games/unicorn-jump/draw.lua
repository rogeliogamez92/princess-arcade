-- draw.lua: Visuals, sky, stars, platforms, unicorn, HUD & dancing intro

local World = require("world")

local Draw = {}
local SPRITE_CELL = 256
local SPRITE_SCALE = 0.56
local unicornSheet = nil
local unicornQuads = nil

local function ensureUnicornSprite()
  if unicornSheet then
    return
  end
  unicornSheet = love.graphics.newImage("assets/unicorn.png")
  unicornSheet:setFilter("linear", "linear")
  local sw, sh = unicornSheet:getDimensions()
  unicornQuads = {}
  for i = 0, 3 do
    unicornQuads[i + 1] = love.graphics.newQuad(i * SPRITE_CELL, 0, SPRITE_CELL, SPRITE_CELL, sw, sh)
  end
end

local function lerp(a, b, t)
  return a + (b - a) * t
end

function Draw.starShape(cx, cy, outerR, innerR, rot)
  local baseRot = (rot or 0) - math.pi / 2
  local vx, vy = {}, {}
  for i = 0, 9 do
    local ang = baseRot + i * math.pi / 5
    local r = (i % 2 == 0) and outerR or innerR
    vx[i + 1] = cx + math.cos(ang) * r
    vy[i + 1] = cy + math.sin(ang) * r
  end
  for i = 1, 10 do
    local j = (i % 10) + 1
    love.graphics.polygon("fill", cx, cy, vx[i], vy[i], vx[j], vy[j])
  end
end

function Draw.collectibleStar(cx, cy, r, rot)
  love.graphics.setColor(1.00, 0.86, 0.30, 0.14)
  love.graphics.circle("fill", cx, cy, r * 1.65)
  love.graphics.setColor(1.00, 0.92, 0.50, 0.18)
  love.graphics.circle("fill", cx, cy, r * 1.25)

  love.graphics.setColor(1.00, 0.72, 0.16)
  Draw.starShape(cx, cy, r * 1.08, r * 0.48, rot)

  love.graphics.setColor(1.00, 0.88, 0.30)
  Draw.starShape(cx, cy, r * 0.94, r * 0.42, rot)

  love.graphics.setColor(1.00, 0.98, 0.82, 0.9)
  Draw.starShape(cx, cy, r * 0.46, r * 0.20, rot)
end

function Draw.heart(cx, cy, size)
  love.graphics.push()
  love.graphics.translate(cx, cy)
  love.graphics.circle("fill", -size * 0.35, -size * 0.2, size * 0.42)
  love.graphics.circle("fill", size * 0.35, -size * 0.2, size * 0.42)
  love.graphics.polygon("fill", -size * 0.75, -size * 0.05, size * 0.75, -size * 0.05, 0, size * 0.85)
  love.graphics.pop()
end

function Draw.crown(cx, cy, sc)
  love.graphics.push()
  love.graphics.translate(cx, cy)
  love.graphics.scale(sc, sc)
  love.graphics.setColor(1.00, 0.84, 0.24)
  love.graphics.polygon("fill", -18, 10, -22, -8, -8, 2, 0, -14, 8, 2, 22, -8, 18, 10)
  love.graphics.setColor(1.00, 0.45, 0.75)
  love.graphics.circle("fill", 0, -14, 3.2)
  love.graphics.circle("fill", -22, -8, 2.6)
  love.graphics.circle("fill", 22, -8, 2.6)
  love.graphics.pop()
end

local function drawFluffyCloud(cx, cy, sc, tint)
  love.graphics.push()
  love.graphics.translate(cx, cy)
  love.graphics.scale(sc, sc)
  love.graphics.setColor(tint[1], tint[2], tint[3], 0.92)
  love.graphics.circle("fill", -22, 6, 18)
  love.graphics.circle("fill", 22, 6, 18)
  love.graphics.circle("fill", 0, -4, 24)
  love.graphics.rectangle("fill", -22, 4, 44, 20, 8, 8)
  love.graphics.pop()
end

function Draw.skyBackground(state)
  local W, H = World.W, World.H
  local heightFactor = math.min(1, math.max(0, -state.cameraY / 3500))
  local topR = lerp(0.12, 0.08, heightFactor)
  local topG = lerp(0.14, 0.10, heightFactor)
  local topB = lerp(0.28, 0.24, heightFactor)

  local botR = lerp(0.24, 0.18, heightFactor)
  local botG = lerp(0.19, 0.14, heightFactor)
  local botB = lerp(0.38, 0.34, heightFactor)

  local bands = 24
  local bandH = H / bands
  for i = 0, bands - 1 do
    local t = i / (bands - 1)
    love.graphics.setColor(lerp(topR, botR, t), lerp(topG, botG, t), lerp(topB, botB, t))
    love.graphics.rectangle("fill", 0, i * bandH, W, bandH + 1)
  end

  -- Soft glowing golden crescent moon with sleepy storybook face
  local moonX, moonY = W - 82, 74
  local moonPulse = 1 + math.sin(state.bgTime * 1.4) * 0.04
  -- Layered soft radial glow (no hard ring edge!)
  for g = 5, 1, -1 do
    local r = (24 + g * 8.5) * moonPulse
    local a = 0.028 * (6 - g) * 0.65
    love.graphics.setColor(1.00, 0.94, 0.68, a)
    love.graphics.circle("fill", moonX - 2, moonY + 1, r, 40)
  end

  -- True stencil-masked crescent so the cutout never punches a hole in the glow
  love.graphics.stencil(function()
    love.graphics.circle("fill", moonX + 10, moonY - 5, 22, 40)
  end, "replace", 1)
  love.graphics.setStencilTest("equal", 0)

  -- Warm golden outer rim & creamy inner body
  love.graphics.setColor(0.98, 0.80, 0.36, 0.96)
  love.graphics.circle("fill", moonX, moonY, 26, 40)
  love.graphics.setColor(1.00, 0.94, 0.68, 0.98)
  love.graphics.circle("fill", moonX - 1.5, moonY - 1, 23.5, 40)
  love.graphics.setColor(1.00, 0.98, 0.86, 0.70)
  love.graphics.circle("fill", moonX - 6, moonY - 3, 14, 32)

  -- Subtle pastel craters
  love.graphics.setColor(0.94, 0.78, 0.42, 0.35)
  love.graphics.circle("fill", moonX - 14, moonY - 8, 3.2)
  love.graphics.circle("fill", moonX - 9, moonY + 13, 2.4)

  -- Cute peaceful sleeping face (closed eye, rosy cheek, tiny smile)
  love.graphics.setColor(1.00, 0.66, 0.72, 0.48)
  love.graphics.ellipse("fill", moonX - 11.5, moonY + 4.5, 3.2, 2.0)
  love.graphics.setColor(0.56, 0.40, 0.28, 0.75)
  love.graphics.setLineWidth(1.5)
  love.graphics.arc("line", "open", moonX - 12.5, moonY + 0.5, 2.8, 0.2, math.pi - 0.2)
  love.graphics.arc("line", "open", moonX - 8.5, moonY + 6.5, 2.4, 0.25, math.pi - 0.35)

  love.graphics.setStencilTest()

  -- Static twinkling stars
  for _, sp in ipairs(state.bgSparkles) do
    local alpha = 0.25 + 0.50 * (0.5 + 0.5 * math.sin(state.bgTime * 2.2 + sp.phase))
    love.graphics.setColor(1.00, 0.96, 0.82, alpha)
    local s = sp.size
    love.graphics.polygon("fill", sp.x, sp.y - s * 1.4, sp.x + s * 0.35, sp.y, sp.x, sp.y + s * 1.4, sp.x - s * 0.35, sp.y)
    love.graphics.polygon("fill", sp.x - s * 1.4, sp.y, sp.x, sp.y - s * 0.35, sp.x + s * 1.4, sp.y, sp.x, sp.y + s * 0.35)
  end
end

function Draw.platform(p, bgTime)
  local bounceY = math.sin(p.bounce * math.pi) * 5
  local px, py = p.x, p.y + bounceY

  love.graphics.setColor(0.65, 0.50, 0.72, 0.25)
  love.graphics.rectangle("fill", px + 3, py + 5, p.w, p.h, 9, 9)

  if p.moving then
    love.graphics.setColor(0.86, 0.72, 1.00)
    love.graphics.rectangle("fill", px, py, p.w, p.h, 9, 9)
    love.graphics.setColor(1.00, 0.90, 0.55)
    love.graphics.rectangle("fill", px + 4, py + 2, p.w - 8, 6, 4, 4)

    local flap = math.sin(bgTime * 9 + p.index) * 4
    love.graphics.setColor(1, 1, 1, 0.95)
    love.graphics.ellipse("fill", px - 6, py + 6 + flap, 10, 5)
    love.graphics.ellipse("fill", px + p.w + 6, py + 6 + flap, 10, 5)
  else
    if p.style == 1 then
      love.graphics.setColor(0.98, 0.76, 0.88)
      love.graphics.rectangle("fill", px, py, p.w, p.h, 9, 9)
      love.graphics.setColor(1.00, 0.92, 0.96)
      love.graphics.rectangle("fill", px + 4, py + 2, p.w - 8, 6, 4, 4)
    elseif p.style == 2 then
      love.graphics.setColor(0.68, 0.94, 0.78)
      love.graphics.rectangle("fill", px, py, p.w, p.h, 9, 9)
      love.graphics.setColor(0.88, 1.00, 0.92)
      love.graphics.rectangle("fill", px + 4, py + 2, p.w - 8, 6, 4, 4)
    else
      love.graphics.setColor(0.74, 0.90, 1.00)
      love.graphics.rectangle("fill", px, py, p.w, p.h, 9, 9)
      love.graphics.setColor(0.94, 0.98, 1.00)
      love.graphics.rectangle("fill", px + 4, py + 2, p.w - 8, 6, 4, 4)
    end
  end

  love.graphics.setColor(1, 1, 1, 0.8)
  love.graphics.setLineWidth(2)
  love.graphics.rectangle("line", px, py, p.w, p.h, 9, 9)
end

function Draw.rainbowFloor(cameraY)
  local W, H = World.W, World.H
  local floorY = cameraY + H - World.FLOOR_HEIGHT

  local stripeH = 3
  for i, col in ipairs(World.RAINBOW) do
    love.graphics.setColor(col[1], col[2], col[3], 0.32)
    love.graphics.rectangle("fill", 0, floorY - 4 + (i - 1) * stripeH, W, stripeH + 1)
  end

  local backPuffs = {
    { 24, 14, 34 }, { 82, 8, 42 }, { 146, 15, 36 }, { 210, 6, 46 },
    { 278, 13, 38 }, { 342, 7, 44 }, { 408, 14, 36 }, { 474, 8, 45 },
    { 540, 14, 38 }, { 606, 9, 42 },
  }
  love.graphics.setColor(0.84, 0.78, 0.96, 0.88)
  for _, pf in ipairs(backPuffs) do
    love.graphics.circle("fill", pf[1], floorY + pf[2], pf[3])
  end

  local frontPuffs = {
    { 0, 22, 30 }, { 52, 18, 34 }, { 112, 22, 32 }, { 176, 16, 36 },
    { 242, 21, 33 }, { 308, 17, 37 }, { 374, 22, 32 }, { 440, 16, 36 },
    { 506, 21, 34 }, { 572, 18, 35 }, { 632, 22, 32 },
  }
  love.graphics.setColor(0.96, 0.94, 1.00, 0.96)
  for _, pf in ipairs(frontPuffs) do
    love.graphics.circle("fill", pf[1], floorY + pf[2], pf[3])
  end

  love.graphics.setColor(0.88, 0.82, 0.98, 0.96)
  love.graphics.rectangle("fill", 0, floorY + 18, W, World.FLOOR_HEIGHT)
end

function Draw.unicorn(x, y, facing, vy, squash, happy, bgTime, extraScale, rot)
  ensureUnicornSprite()

  local frame = 3
  if happy then
    frame = 4
  elseif squash and squash > 0.15 then
    frame = 1
  elseif vy < -40 then
    frame = 2
  elseif vy < 40 then
    frame = 1
  else
    frame = 3
  end

  local baseScale = (extraScale or 1.0) * SPRITE_SCALE
  local sq = squash or 0
  local sx = facing * baseScale * (1 + sq * 0.14)
  local sy = baseScale * (1 - sq * 0.14)
  if vy < -120 then
    sx = facing * baseScale * 0.95
    sy = baseScale * 1.05
  end

  love.graphics.push()
  love.graphics.translate(x, y + 32 * (extraScale or 1.0))
  if rot then
    love.graphics.rotate(rot)
  end
  love.graphics.setColor(1, 1, 1, 1)
  love.graphics.draw(unicornSheet, unicornQuads[frame], 0, 0, 0, sx, sy, SPRITE_CELL * 0.5, SPRITE_CELL - 10)
  love.graphics.pop()
end

function Draw.intro(state)
  local W, H = World.W, World.H
  local t = state.introTimer

  -- Sweeping pastel rainbow arch that blooms across the sky
  local arcProgress = math.min(1, t / 0.85)
  local arcEase = 1 - (1 - arcProgress) * (1 - arcProgress)
  local startAng = math.pi
  local endAng = math.pi + math.pi * arcEase
  for i, col in ipairs(World.RAINBOW) do
    love.graphics.setColor(col[1], col[2], col[3], 0.42)
    love.graphics.setLineWidth(8)
    love.graphics.arc("line", "open", W / 2, H / 2 + 64, 168 - i * 8, startAng, endAng)
  end

  -- Decorative pastel clouds framing the scene (like the cover art)
  local sideClouds = {
    { x = 104, y = 148 + math.sin(t * 1.8) * 5,       sc = 0.85, col = { 1.00, 0.82, 0.90 } },
    { x = 536, y = 162 + math.sin(t * 1.8 + 1.5) * 5, sc = 0.82, col = { 0.78, 0.92, 1.00 } },
    { x = 132, y = 338 + math.sin(t * 2.1 + 0.8) * 4, sc = 0.95, col = { 0.80, 0.96, 0.86 } },
    { x = 508, y = 332 + math.sin(t * 2.1 + 2.4) * 4, sc = 0.95, col = { 0.88, 0.80, 1.00 } },
  }
  for _, cl in ipairs(sideClouds) do
    drawFluffyCloud(cl.x, cl.y, cl.sc, cl.col)
  end

  -- Soft glowing royal crown bobbing at top
  local crownY = 58 + math.sin(t * 3.2) * 4
  love.graphics.setColor(1.00, 0.88, 0.42, 0.16)
  love.graphics.circle("fill", W / 2, crownY, 34)
  Draw.crown(W / 2, crownY, 1.75)

  -- Twinkling golden stars popping in above the pastel clouds
  local starSpots = {
    { 104, 118 },
    { 536, 132 },
    { 132, 304 },
    { 508, 298 },
    { W / 2 - 110, H / 2 - 58 },
    { W / 2 + 110, H / 2 - 58 },
  }
  for i, pt in ipairs(starSpots) do
    local pop = math.min(1, math.max(0, (t - 0.15 - (i - 1) * 0.10) * 4.5))
    if pop > 0 then
      local pulse = 1 + math.sin(t * 4.2 + i) * 0.12
      Draw.collectibleStar(pt[1], pt[2], 11.5 * pop * pulse, math.sin(t * 2 + i) * 0.15)
    end
  end

  -- Center fluffy cloud perch (bounces gently when the unicorn lands!)
  local landBounce = 0
  if t >= 0.95 and t < 1.45 then
    landBounce = math.sin(((t - 0.95) / 0.5) * math.pi) * 9
  end
  drawFluffyCloud(W / 2, H / 2 + 94 + landBounce, 1.75, { 0.97, 0.95, 1.00 })

  -- Unicorn + princess graceful leap-in from left, then happy pose on the cloud
  local ux, uy, uvy, usquash, uhappy, urot
  if t < 0.95 then
    local p = t / 0.95
    local ease = 1 - (1 - p) * (1 - p)
    ux = lerp(-70, W / 2, ease)
    local arcH = math.sin(p * math.pi) * 115
    uy = lerp(H / 2 + 60, H / 2 + 26, p) - arcH
    uvy = (p < 0.52) and -180 or 120
    usquash = 0
    uhappy = false
    urot = (p < 0.52) and -0.10 or 0.06

    -- Rainbow sparkle trail behind the leaping unicorn
    for k = 1, 7 do
      local tp = math.max(0, p - k * 0.045)
      local te = 1 - (1 - tp) * (1 - tp)
      local tx = lerp(-70, W / 2, te) - 24
      local ty = lerp(H / 2 + 60, H / 2 + 26, tp) - math.sin(tp * math.pi) * 115 + 16
      local col = World.RAINBOW[((k - 1) % #World.RAINBOW) + 1]
      love.graphics.setColor(col[1], col[2], col[3], (1 - k / 8) * 0.65)
      love.graphics.circle("fill", tx, ty, 10 - k * 0.9)
    end
  else
    local st = t - 0.95
    ux = W / 2
    local landSq = math.max(0, 1 - st * 4.0) * 0.55
    local trotBob = -math.abs(math.sin(st * 4.5)) * 6
    uy = H / 2 + 26 + landBounce + trotBob
    uvy = 0
    usquash = landSq
    uhappy = (st > 0.25)
    urot = math.sin(st * 4.5) * 0.06
  end

  Draw.unicorn(ux, uy, 1, uvy, usquash, uhappy, state.bgTime, 1.25, urot)

  -- Gentle rising sparkles around the center cloud
  for i = 1, 8 do
    local phase = (t * 0.9 + i * 0.37) % 1
    local sx = W / 2 + math.sin(i * 2.3 + t * 1.5) * 95
    local sy = H / 2 + 80 - phase * 140
    local col = World.RAINBOW[((i - 1) % #World.RAINBOW) + 1]
    love.graphics.setColor(col[1], col[2], col[3], math.sin(phase * math.pi) * 0.75)
    Draw.starShape(sx, sy, 5.5, 2.5, t * 2 + i)
  end
end

function Draw.winCelebration(state)
  local W, H = World.W, World.H
  local t = state.winTimer

  -- Soft translucent twilight veil over the world
  love.graphics.setColor(0.10, 0.08, 0.22, 0.55)
  love.graphics.rectangle("fill", 0, 0, W, H)

  -- Rainbow arch behind the dancing unicorn
  for i, col in ipairs(World.RAINBOW) do
    love.graphics.setColor(col[1], col[2], col[3], 0.52)
    love.graphics.setLineWidth(7)
    love.graphics.arc("line", "open", W / 2, H / 2 + 48, 155 - i * 8, math.pi, math.pi * 2)
  end

  -- Crown bobbing above
  Draw.crown(W / 2, 74 + math.sin(t * 6) * 5, 1.55)

  -- Orbiting golden stars
  local starCount = 6
  for i = 1, starCount do
    local ang = t * 2.2 + (i - 1) * (math.pi * 2 / starCount)
    local sx = W / 2 + math.cos(ang) * 118
    local sy = H / 2 + 6 + math.sin(ang) * 66
    Draw.collectibleStar(sx, sy, 12, ang * 0.6)
  end

  -- Joyful dancing unicorn in the center (no text!)
  local danceBounce = math.abs(math.sin(t * 7.5)) * -24
  local danceSway = math.sin(t * 3.75) * 0.16
  local danceFacing = (math.sin(t * 2.2) >= 0) and 1 or -1
  Draw.unicorn(W / 2, H / 2 + 24 + danceBounce, danceFacing, danceBounce < -8 and -140 or 0, 0, true, state.bgTime, 1.25, danceSway)
end

function Draw.hud(state, hudFont)
  love.graphics.setColor(0.20, 0.15, 0.34, 0.82)
  love.graphics.rectangle("fill", 12, 12, 168, 38, 14, 14)
  love.graphics.setColor(0.84, 0.62, 1.00, 0.55)
  love.graphics.setLineWidth(2)
  love.graphics.rectangle("line", 12, 12, 168, 38, 14, 14)

  -- Gold star icon + total stars collected
  love.graphics.setColor(1.00, 0.84, 0.28)
  Draw.starShape(32, 31, 11, 5, 0)
  love.graphics.setFont(hudFont)
  love.graphics.setColor(1.00, 0.94, 1.00)
  love.graphics.print(tostring(state.starsCollected), 48, 18)

  -- Crown icon + current level
  Draw.crown(110, 31, 0.58)
  love.graphics.setColor(1.00, 0.94, 1.00)
  love.graphics.print(tostring(state.level), 130, 18)
end

function Draw.world(state, hudFont)
  Draw.skyBackground(state)

  if state.mode == "intro" then
    Draw.intro(state)
    return
  end

  local u = state.unicorn

  love.graphics.push()
  love.graphics.translate(0, -state.cameraY)

  -- Rainbow trail
  for i, tr in ipairs(u.rainbowTrail) do
    local col = World.RAINBOW[((i - 1) % #World.RAINBOW) + 1]
    local a = (tr.life / 0.35) * 0.55
    love.graphics.setColor(col[1], col[2], col[3], a)
    love.graphics.circle("fill", tr.x, tr.y, 8 * (tr.life / 0.35))
  end

  -- Platforms
  for _, p in ipairs(state.platforms) do
    Draw.platform(p, state.bgTime)
  end

  -- Collectible stars
  for _, s in ipairs(state.stars) do
    if not s.collected then
      local bob = math.sin(s.pulse) * 4
      local sc = 1 + math.sin(s.pulse * 1.5) * 0.08
      Draw.collectibleStar(s.x, s.y + bob, 13 * sc, math.sin(s.pulse * 0.5) * 0.18)
    end
  end

  -- Bottom rainbow cloud floor
  Draw.rainbowFloor(state.cameraY)

  -- Unicorn (with playful walk tilt & trot bob when moving)
  local walkRot = 0
  local walkBob = 0
  local speedRatio = math.min(1, math.abs(u.vx) / World.MOVE_SPEED)
  if u.grounded and speedRatio > 0.08 then
    walkRot = math.sin(state.bgTime * 14) * 0.09 * speedRatio + (u.vx / World.MOVE_SPEED) * 0.04
    walkBob = -math.abs(math.sin(state.bgTime * 14)) * 4.5 * speedRatio
  elseif not u.grounded then
    walkRot = (u.vx / World.MOVE_SPEED) * 0.06
  end
  Draw.unicorn(u.x, u.y + walkBob, u.facing, u.vy, u.squash, u.happyTimer > 0, state.bgTime, 1.0, walkRot)

  -- Sparkle particles
  for _, pt in ipairs(state.particles) do
    local a = math.max(0, pt.life / pt.maxLife)
    love.graphics.setColor(pt.color[1], pt.color[2], pt.color[3], a)
    Draw.starShape(pt.x, pt.y, pt.size, pt.size * 0.45, pt.life * 4)
  end

  love.graphics.pop()

  -- Wordless dancing celebration overlay when leveling up
  if state.mode == "win" then
    Draw.winCelebration(state)
    for _, c in ipairs(state.winConfetti) do
      love.graphics.setColor(c.color[1], c.color[2], c.color[3], 0.92)
      if c.kind == 1 then
        Draw.starShape(c.x, c.y, c.size, c.size * 0.45, c.rot)
      elseif c.kind == 2 then
        Draw.heart(c.x, c.y, c.size)
      else
        love.graphics.push()
        love.graphics.translate(c.x, c.y)
        love.graphics.rotate(c.rot)
        love.graphics.rectangle("fill", -c.size * 0.6, -c.size * 0.25, c.size * 1.2, c.size * 0.5, 2, 2)
        love.graphics.pop()
      end
    end
  end

  Draw.hud(state, hudFont)
end

return Draw
