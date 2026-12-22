-- draw.lua: Cozy twilight arena, two-colored balls, princess hippo, and celebrations

local World = require("world")

local Draw = {}

local OUTLINE = { 0.08, 0.08, 0.14 }
local HIPPO_PINK = { 1.00, 0.41, 0.46 }
local HIPPO_LIGHT = { 1.00, 0.58, 0.62 }
local HIPPO_DARK = { 0.82, 0.25, 0.32 }
local BALL_BLUE = { 0.12, 0.76, 0.98 }
local BALL_BLUE_LIGHT = { 0.55, 0.92, 1.00 }
local GOLD = { 1.00, 0.85, 0.30 }

local function drawStar(cx, cy, outerR, innerR, rot)
  local pts = {}
  for i = 0, 9 do
    local ang = rot + (i * math.pi / 5) - math.pi * 0.5
    local r = (i % 2 == 0) and outerR or innerR
    pts[#pts + 1] = cx + math.cos(ang) * r
    pts[#pts + 1] = cy + math.sin(ang) * r
  end
  love.graphics.polygon("fill", pts)
end

local function drawLilyPad(cx, cy, r, rot, hasFlower, t)
  local bob = math.sin(t * 1.4 + cx * 0.02) * 2.5
  love.graphics.push()
  love.graphics.translate(cx, cy + bob)
  love.graphics.rotate(rot + math.sin(t * 0.8 + cy * 0.02) * 0.06)

  -- Soft water shadow
  love.graphics.setColor(0.08, 0.11, 0.22, 0.45)
  love.graphics.arc("fill", "pie", 3, 5, r, 0.25, math.pi * 2 - 0.25)

  -- Muted deep-teal lily pad (cozy, low-contrast)
  love.graphics.setColor(0.16, 0.30, 0.36, 0.85)
  love.graphics.arc("fill", "pie", 0, 0, r, 0.25, math.pi * 2 - 0.25)

  -- Subtle leaf veins
  love.graphics.setColor(0.22, 0.40, 0.46, 0.45)
  love.graphics.setLineWidth(1.8)
  for i = 1, 5 do
    local ang = 0.65 + (i - 1) * 1.0
    love.graphics.line(0, 0, math.cos(ang) * (r * 0.78), math.sin(ang) * (r * 0.78))
  end

  -- Optional tiny muted pastel lotus blossom
  if hasFlower then
    for i = 0, 5 do
      local ang = i * (math.pi / 3)
      love.graphics.setColor(0.68, 0.38, 0.56, 0.82)
      love.graphics.ellipse("fill", math.cos(ang) * 7, math.sin(ang) * 7, 6.5, 4)
    end
    love.graphics.setColor(0.85, 0.72, 0.42, 0.85)
    love.graphics.circle("fill", 0, 0, 4)
  end

  love.graphics.pop()
end

local function drawBackground(state)
  local t = state.bgTime

  -- Soft vertical twilight pond gradient (dark, cozy, eye-friendly)
  local bands = 12
  local bandH = World.SCREEN_H / bands
  for i = 0, bands - 1 do
    local p = i / (bands - 1)
    local r = 0.13 + p * 0.06
    local g = 0.17 + p * 0.04
    local b = 0.31 + p * 0.05
    love.graphics.setColor(r, g, b, 1)
    love.graphics.rectangle("fill", 0, i * bandH, World.SCREEN_W, bandH + 1)
  end

  -- Gentle slow-expanding concentric water ripples
  local ripples = {
    { x = 150, y = 160, phase = 0.0 },
    { x = 490, y = 135, phase = 1.7 },
    { x = 320, y = 260, phase = 3.1 },
    { x = 130, y = 365, phase = 4.4 },
    { x = 515, y = 350, phase = 2.5 },
  }
  love.graphics.setLineWidth(2)
  for _, rp in ipairs(ripples) do
    local prog = ((t * 0.22 + rp.phase) % 1)
    local rad = 12 + prog * 68
    local alpha = (1 - prog) * 0.14
    love.graphics.setColor(0.55, 0.75, 0.95, alpha)
    love.graphics.circle("line", rp.x, rp.y, rad)
  end

  -- Muted lily pads tucked around the edges of the pond
  drawLilyPad(58, 125, 32, 0.5, true, t)
  drawLilyPad(584, 155, 36, 2.7, false, t)
  drawLilyPad(72, 415, 38, -0.8, false, t)
  drawLilyPad(568, 408, 34, 2.2, true, t)
  drawLilyPad(315, 68, 24, 1.4, false, t)

  -- Soft drifting twilight fireflies / water sparkles
  for i = 1, 20 do
    local bx = ((i * 137) % 600) + 20 + math.sin(t * 0.6 + i) * 14
    local by = ((i * 97) % 440) + 20 + math.cos(t * 0.5 + i * 1.4) * 10
    local alpha = 0.14 + 0.16 * math.sin(t * 2.0 + i * 1.3)
    if i % 3 == 0 then
      love.graphics.setColor(1.0, 0.90, 0.58, alpha)
    else
      love.graphics.setColor(0.78, 0.88, 1.0, alpha)
    end
    love.graphics.circle("fill", bx, by, (i % 3 == 0) and 2.6 or 1.7)
  end
end

local function drawBall(b)
  local r = b.r * b.scale
  if r <= 1 then return end

  -- Soft drop shadow
  love.graphics.setColor(0.08, 0.10, 0.20, 0.42)
  love.graphics.circle("fill", b.x + 3, b.y + 5, r)

  -- Main colored body
  if b.kind == "pink" then
    love.graphics.setColor(HIPPO_PINK)
  else
    love.graphics.setColor(BALL_BLUE)
  end
  love.graphics.circle("fill", b.x, b.y, r)

  -- Glossy highlight
  if b.kind == "pink" then
    love.graphics.setColor(HIPPO_LIGHT[1], HIPPO_LIGHT[2], HIPPO_LIGHT[3], 0.75)
  else
    love.graphics.setColor(BALL_BLUE_LIGHT[1], BALL_BLUE_LIGHT[2], BALL_BLUE_LIGHT[3], 0.75)
  end
  love.graphics.circle("fill", b.x - r * 0.28, b.y - r * 0.28, r * 0.34)

  -- Crisp cartoon outline (matching screenshot)
  love.graphics.setColor(OUTLINE)
  love.graphics.setLineWidth(3.5)
  love.graphics.circle("line", b.x, b.y, r)
end

local function drawHippoFace(scale, mouthOpen, happy, silly, lookX, lookY, tilt)
  love.graphics.push()
  love.graphics.scale(scale, scale)

  -- 1. Open mouth peek when chomping (with two cute little hippo teeth!)
  if mouthOpen > 0.08 then
    local openH = 26 * mouthOpen
    local my = -40 - openH * 0.35
    love.graphics.setColor(HIPPO_DARK)
    love.graphics.ellipse("fill", 0, my, 34, 14 + openH * 0.5)
    -- Cute pink tongue
    love.graphics.setColor(1.0, 0.68, 0.78)
    love.graphics.ellipse("fill", 0, my - 2, 18, 8 + openH * 0.25)
    -- Two cute rounded buck teeth peeking out
    love.graphics.setColor(1, 1, 1)
    love.graphics.rectangle("fill", -17, my - 4, 10, 9, 4, 4)
    love.graphics.rectangle("fill", 7, my - 4, 10, 9, 4, 4)
    love.graphics.setColor(OUTLINE)
    love.graphics.setLineWidth(2.2)
    love.graphics.rectangle("line", -17, my - 4, 10, 9, 4, 4)
    love.graphics.rectangle("line", 7, my - 4, 10, 9, 4, 4)
    -- Mouth outline
    love.graphics.setColor(OUTLINE)
    love.graphics.setLineWidth(4)
    love.graphics.ellipse("line", 0, my, 34, 14 + openH * 0.5)
  end

  -- 2. Head drop shadow
  love.graphics.setColor(0.08, 0.10, 0.20, 0.35)
  love.graphics.ellipse("fill", 5, 8, 48, 52)

  -- 3. Cute sculpted rounded ears sticking out from the back-sides
  for _, side in ipairs({ -1, 1 }) do
    love.graphics.push()
    love.graphics.translate(side * 33, 28)
    love.graphics.rotate(side * 0.45)
    love.graphics.setColor(HIPPO_PINK)
    love.graphics.ellipse("fill", 0, 0, 14, 11)
    love.graphics.setColor(1.0, 0.72, 0.80)
    love.graphics.ellipse("fill", 0, 0, 8, 6)
    love.graphics.setColor(OUTLINE)
    love.graphics.setLineWidth(4.2)
    love.graphics.ellipse("line", 0, 0, 14, 11)
    love.graphics.pop()
  end

  -- 4. Chubby Hippo Head Silhouette (wider, rounder, extra-cute!)
  love.graphics.setColor(HIPPO_PINK)
  love.graphics.ellipse("fill", 0, 15, 44, 34)
  love.graphics.ellipse("fill", 0, -21, 48, 31)
  love.graphics.rectangle("fill", -40, -19, 80, 36)

  -- Outer cartoon outline
  love.graphics.setColor(OUTLINE)
  love.graphics.setLineWidth(4.8)
  love.graphics.ellipse("line", 0, -21, 48, 31)
  love.graphics.ellipse("line", 0, 15, 44, 34)

  -- Refill inner head to hide internal overlap lines
  love.graphics.setColor(HIPPO_PINK)
  love.graphics.ellipse("fill", 0, -21, 45.5, 28.5)
  love.graphics.ellipse("fill", 0, 15, 41.5, 31.5)
  love.graphics.rectangle("fill", -38, -17, 76, 32)

  -- Soft glossy snout highlight + cute forehead shine
  love.graphics.setColor(HIPPO_LIGHT[1], HIPPO_LIGHT[2], HIPPO_LIGHT[3], 0.62)
  love.graphics.ellipse("fill", 0, -27, 33, 13)
  love.graphics.setColor(1.0, 0.82, 0.86, 0.45)
  love.graphics.ellipse("fill", -14, -30, 10, 4.5)

  -- 5. Cute tilted nostrils on the snout
  for _, side in ipairs({ -1, 1 }) do
    love.graphics.push()
    love.graphics.translate(side * 19, -32)
    love.graphics.rotate(side * -0.22)
    love.graphics.setColor(HIPPO_DARK)
    love.graphics.ellipse("fill", 0, 0, 7.2, 4.6)
    love.graphics.setColor(OUTLINE)
    love.graphics.setLineWidth(2.6)
    love.graphics.ellipse("line", 0, 0, 7.2, 4.6)
    love.graphics.pop()
  end

  -- 6. Always-on cute rosy cheeks (glow brighter when happy!)
  local blushAlpha = happy and 0.78 or 0.42
  love.graphics.setColor(1.0, 0.62, 0.78, blushAlpha)
  love.graphics.ellipse("fill", -30, 2, 11, 6.5)
  love.graphics.ellipse("fill", 30, 2, 11, 6.5)

  -- 7. Big glossy kawaii eyes with eyelashes & double catchlights
  local cosT, sinT = math.cos(-tilt), math.sin(-tilt)
  local ldx = lookX * cosT - lookY * sinT
  local ldy = lookX * sinT + lookY * cosT
  local dist = math.sqrt(ldx * ldx + ldy * ldy)
  local px, py = 0, -2
  if dist > 1 then
    px = (ldx / dist) * 3.0
    py = (ldy / dist) * 3.0
  end

  local eyeR = silly and 12.5 or 11.2
  for _, side in ipairs({ -1, 1 }) do
    local ex = side * 14.5
    local ey = 2

    -- Cute tiny eyelashes on outer corner
    love.graphics.setColor(OUTLINE)
    love.graphics.setLineWidth(2.4)
    love.graphics.line(ex + side * 9, ey - 5, ex + side * 14, ey - 8)
    love.graphics.line(ex + side * 10, ey - 1, ex + side * 15, ey - 2)

    -- Eye white + outline
    love.graphics.setColor(1, 1, 1)
    love.graphics.circle("fill", ex, ey, eyeR)
    love.graphics.setColor(OUTLINE)
    love.graphics.setLineWidth(2.6)
    love.graphics.circle("line", ex, ey, eyeR)

    if happy then
      -- Super cute happy smiling arc eyes
      love.graphics.setColor(OUTLINE)
      love.graphics.setLineWidth(3.4)
      love.graphics.arc("line", "open", ex, ey + 3, 6.2, math.pi * 1.15, math.pi * 1.85)
    else
      -- Big dark glossy pupil + double kawaii sparkles
      love.graphics.setColor(OUTLINE)
      love.graphics.circle("fill", ex + px, ey + py, 6.2)
      love.graphics.setColor(1, 1, 1)
      love.graphics.circle("fill", ex + px - 2.1, ey + py - 2.2, 2.4)
      love.graphics.circle("fill", ex + px + 2.2, ey + py + 1.8, 1.1)
    end
  end

  love.graphics.pop()
end

local function drawHippo(state)
  local h = state.hippo
  local hx = h.baseX + math.sin(h.tilt) * (26 + h.reach)
  local hy = h.baseY - math.cos(h.tilt) * h.reach

  if h.sillyTimer > 0 then
    hx = hx + math.sin(h.sillyTimer * 36) * 4
  end

  -- Stretchy Neck extending from bottom-center anchor up to the tilted head
  local anchorX = h.baseX
  local anchorY = World.SCREEN_H + 18
  local neckEndX = hx - math.sin(h.tilt) * 38
  local neckEndY = hy + math.cos(h.tilt) * 38
  local dxN = neckEndX - anchorX
  local dyN = neckEndY - anchorY
  local neckLen = math.sqrt(dxN * dxN + dyN * dyN)
  local neckAng = math.atan2(dxN, -dyN)
  local neckW = 48

  love.graphics.push()
  love.graphics.translate(anchorX, anchorY)
  love.graphics.rotate(neckAng)
  love.graphics.setColor(0.08, 0.10, 0.20, 0.35)
  love.graphics.rectangle("fill", -neckW * 0.5 + 6, -neckLen, neckW, neckLen)
  love.graphics.setColor(HIPPO_PINK)
  love.graphics.rectangle("fill", -neckW * 0.5, -neckLen, neckW, neckLen)
  love.graphics.setColor(OUTLINE)
  love.graphics.setLineWidth(5.5)
  love.graphics.line(-neckW * 0.5, -neckLen, -neckW * 0.5, 0)
  love.graphics.line(neckW * 0.5, -neckLen, neckW * 0.5, 0)
  love.graphics.pop()

  -- Big hippo head rotated by h.tilt (1.45x scale!)
  love.graphics.push()
  love.graphics.translate(hx, hy)
  love.graphics.rotate(h.tilt)
  drawHippoFace(1.45, h.mouthOpen, h.happyTimer > 0.25, h.sillyTimer > 0, h.lookX - hx, h.lookY - hy, h.tilt)
  love.graphics.pop()
end

local function drawIntroShowcase(state)
  local t = state.introTimer
  -- Smooth ease-out for balls dancing in from outside the screen
  local p = math.min(1, t / 1.1)
  local ease = 1 - (1 - p) * (1 - p) * (1 - p)
  local cx, cy = 320, 240

  -- 10 alternating pink & blue balls dancing in a bouncy, swirling ring
  local count = 10
  for i = 1, count do
    local baseAng = (i - 1) * (math.pi * 2 / count) + t * 1.35
    local targetR = 162 + math.sin(t * 4.5 + i * 1.1) * 18
    local orbitR = 390 + (targetR - 390) * ease
    local bx = cx + math.cos(baseAng) * orbitR
    local by = cy + math.sin(baseAng) * orbitR * 0.82
    local kind = (i % 2 == 1) and "pink" or "blue"
    local bounceScale = 0.88 + 0.16 * math.sin(t * 6.0 + i)
    drawBall({ x = bx, y = by, r = 21, scale = bounceScale, kind = kind })
  end

  -- Twinkling golden sparkles around the happy hippo
  for i = 1, 6 do
    local ang = (i - 1) * (math.pi * 2 / 6) - t * 0.9
    local sr = 112 + math.sin(t * 3.5 + i) * 10
    local sx = cx + math.cos(ang) * sr
    local sy = cy + math.sin(ang) * sr
    local sz = 7 + 3 * math.sin(t * 5 + i * 2)
    love.graphics.setColor(GOLD[1], GOLD[2], GOLD[3], 0.85 * ease)
    drawStar(sx, sy, sz, sz * 0.45, t * 2.5 + i)
  end

  -- Big happy hippo face right in the middle, gently bobbing & tilting!
  local popScale = 0.4 + 1.35 * ease
  local tilt = math.sin(t * 3.6) * 0.18
  local bobY = math.sin(t * 5.2) * 8
  local chomp = math.max(0, math.sin(t * 4.4)) * 0.45

  love.graphics.push()
  love.graphics.translate(cx, cy + bobY)
  love.graphics.rotate(tilt)
  drawHippoFace(popScale, chomp, true, false, 0, -50, tilt)
  love.graphics.pop()
end

local function drawParticles(state)
  for _, p in ipairs(state.particles) do
    local t = p.life / p.maxLife
    local alpha = 1 - t
    love.graphics.setColor(p.color[1], p.color[2], p.color[3], alpha)
    if p.shape == "star" then
      drawStar(p.x, p.y, p.size * (1 - t * 0.4), p.size * 0.45, p.life * 5)
    else
      love.graphics.circle("fill", p.x, p.y, p.size * (1 - t * 0.4))
    end
  end

  for _, c in ipairs(state.confetti) do
    local alpha = math.min(1, (c.maxLife - c.life) * 2)
    love.graphics.push()
    love.graphics.translate(c.x, c.y)
    love.graphics.rotate(c.rot)
    love.graphics.setColor(c.color[1], c.color[2], c.color[3], alpha)
    love.graphics.rectangle("fill", -c.w * 0.5, -c.h * 0.5, c.w, c.h, 2, 2)
    love.graphics.pop()
  end

  for _, bl in ipairs(state.balloons) do
    -- String
    love.graphics.setColor(0.95, 0.92, 1.0, 0.7)
    love.graphics.setLineWidth(2)
    love.graphics.line(bl.x, bl.y + bl.r, bl.x + math.sin(state.bgTime * 4 + bl.phase) * 5, bl.y + bl.r + 34)
    -- Balloon
    love.graphics.setColor(bl.color[1], bl.color[2], bl.color[3], 0.92)
    love.graphics.ellipse("fill", bl.x, bl.y, bl.r * 0.85, bl.r)
    love.graphics.setColor(1, 1, 1, 0.45)
    love.graphics.ellipse("fill", bl.x - bl.r * 0.28, bl.y - bl.r * 0.28, bl.r * 0.22, bl.r * 0.34)
  end
end

local function drawHUD(state, hudFont)
  -- Top-left translucent pill: 8 glowing pink pearl progress pips (no reading needed!)
  love.graphics.setColor(0.14, 0.16, 0.28, 0.78)
  love.graphics.rectangle("fill", 14, 12, 224, 34, 17, 17)
  love.graphics.setColor(0.42, 0.46, 0.68, 0.6)
  love.graphics.setLineWidth(2)
  love.graphics.rectangle("line", 14, 12, 224, 34, 17, 17)

  for i = 1, World.ROUND_GOAL do
    local cx = 32 + (i - 1) * 26.5
    local cy = 29
    local filled = i <= state.roundScore
    if filled then
      love.graphics.setColor(HIPPO_PINK)
      love.graphics.circle("fill", cx, cy, 9)
      love.graphics.setColor(HIPPO_LIGHT)
      love.graphics.circle("fill", cx - 2.5, cy - 2.5, 3)
    else
      love.graphics.setColor(0.10, 0.12, 0.22)
      love.graphics.circle("fill", cx, cy, 7.5)
    end
    love.graphics.setColor(OUTLINE)
    love.graphics.setLineWidth(2)
    love.graphics.circle("line", cx, cy, filled and 9 or 7.5)
  end

  -- Top-right translucent pill: pink ball icon + total score number
  love.graphics.setColor(0.14, 0.16, 0.28, 0.78)
  love.graphics.rectangle("fill", 542, 12, 84, 34, 17, 17)
  love.graphics.setColor(0.42, 0.46, 0.68, 0.6)
  love.graphics.setLineWidth(2)
  love.graphics.rectangle("line", 542, 12, 84, 34, 17, 17)

  love.graphics.setColor(HIPPO_PINK)
  love.graphics.circle("fill", 562, 29, 9.5)
  love.graphics.setColor(HIPPO_LIGHT)
  love.graphics.circle("fill", 559, 26, 3.2)
  love.graphics.setColor(OUTLINE)
  love.graphics.setLineWidth(2)
  love.graphics.circle("line", 562, 29, 9.5)

  love.graphics.setFont(hudFont)
  love.graphics.setColor(1.0, 0.92, 0.96)
  love.graphics.printf(tostring(state.totalEaten), 576, 16, 44, "center")
end

function Draw.world(state, hudFont, bigFont)
  drawBackground(state)

  if state.mode == "intro" then
    drawIntroShowcase(state)
    return
  end

  for _, b in ipairs(state.balls) do
    drawBall(b)
  end

  drawHippo(state)
  drawParticles(state)
  drawHUD(state, hudFont)
end

return Draw
