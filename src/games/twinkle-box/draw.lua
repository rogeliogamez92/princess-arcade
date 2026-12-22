-- Twinkle Box: Cozy Twilight Scene, Crowned Cat, Rainbow Arc & Particles

local World = require("world")

local Draw = {}

local RAINBOW_BANDS = {
  { 1.00, 0.50, 0.72 }, -- Pink
  { 1.00, 0.70, 0.48 }, -- Peach
  { 1.00, 0.90, 0.46 }, -- Gold
  { 0.54, 0.95, 0.74 }, -- Mint
  { 0.54, 0.82, 1.00 }, -- Sky
  { 0.78, 0.62, 1.00 }, -- Lavender
}

local function drawStarShape(x, y, r, rot)
  love.graphics.push()
  love.graphics.translate(x, y)
  love.graphics.rotate(rot or 0)
  local pts = {}
  for i = 0, 7 do
    local a = (i * math.pi / 4)
    local rad = (i % 2 == 0) and r or (r * 0.38)
    table.insert(pts, math.cos(a) * rad)
    table.insert(pts, math.sin(a) * rad)
  end
  love.graphics.polygon("fill", pts)
  love.graphics.pop()
end

local function drawHeartShape(x, y, size, rot)
  love.graphics.push()
  love.graphics.translate(x, y)
  love.graphics.rotate(rot or 0)
  local s = size * 0.55
  love.graphics.circle("fill", -s * 0.5, -s * 0.25, s * 0.58)
  love.graphics.circle("fill", s * 0.5, -s * 0.25, s * 0.58)
  love.graphics.polygon("fill",
    -s * 1.04, -s * 0.05,
    s * 1.04, -s * 0.05,
    0, s * 1.15
  )
  love.graphics.pop()
end

local function drawNoteSymbol(x, y, scale, double)
  love.graphics.push()
  love.graphics.translate(x, y)
  love.graphics.scale(scale or 1, scale or 1)
  if double then
    love.graphics.ellipse("fill", -6, 6, 5.5, 4)
    love.graphics.ellipse("fill", 7, 4, 5.5, 4)
    love.graphics.setLineWidth(2.4)
    love.graphics.line(-1, 5, -1, -11)
    love.graphics.line(12, 3, 12, -13)
    love.graphics.setLineWidth(3.2)
    love.graphics.line(-1, -11, 12, -13)
  else
    love.graphics.ellipse("fill", -2, 6, 5.8, 4.2)
    love.graphics.setLineWidth(2.4)
    love.graphics.line(3, 5, 3, -12)
    love.graphics.line(3, -12, 10, -8)
  end
  love.graphics.pop()
end

local function drawSky(state)
  -- Cozy warm plum-berry storybook music room wallpaper (distinct from starry night)
  local bands = 24
  local h = World.HEIGHT / bands
  for i = 0, bands - 1 do
    local t = i / (bands - 1)
    local r = 0.20 + t * 0.12
    local g = 0.11 + t * 0.06
    local b = 0.18 + t * 0.09
    love.graphics.setColor(r, g, b, 1)
    love.graphics.rectangle("fill", 0, i * h, World.WIDTH, h + 1)
  end

  -- Subtle vertical pastel-plum wallpaper stripes
  love.graphics.setColor(1.0, 0.78, 0.88, 0.045)
  for x = 0, World.WIDTH, 40 do
    love.graphics.rectangle("fill", x, 0, 18, 415)
  end

  -- Delicate golden wallpaper diamonds
  love.graphics.setColor(1.0, 0.88, 0.58, 0.08)
  for row = 0, 5 do
    for col = 0, 10 do
      local dx = col * 64 + (row % 2) * 32
      local dy = 32 + row * 68
      love.graphics.polygon("fill", dx, dy - 5, dx + 4, dy, dx, dy + 5, dx - 4, dy)
    end
  end

  -- Soft warm chandelier/stage glow behind the rainbow & kitty
  love.graphics.setColor(1.0, 0.82, 0.64, 0.08)
  love.graphics.circle("fill", 320, 260, 220)
  love.graphics.setColor(1.0, 0.86, 0.70, 0.06)
  love.graphics.circle("fill", 320, 260, 145)

  -- Cozy warm wooden tabletop at the bottom
  love.graphics.setColor(0.24, 0.14, 0.18, 1)
  love.graphics.rectangle("fill", 0, 412, World.WIDTH, 68)
  love.graphics.setColor(0.38, 0.22, 0.26, 1)
  love.graphics.rectangle("fill", 0, 412, World.WIDTH, 8)
  love.graphics.setColor(1.0, 0.86, 0.52, 0.35)
  love.graphics.rectangle("fill", 0, 412, World.WIDTH, 2)

  -- Soft velvet stage curtains framing left and right edges
  love.graphics.setColor(0.36, 0.13, 0.24, 0.92)
  love.graphics.polygon("fill", 0, 0, 74, 0, 54, 150, 32, 310, 46, 420, 0, 420)
  love.graphics.polygon("fill", 640, 0, 566, 0, 586, 150, 608, 310, 594, 420, 640, 420)
  -- Curtain fold highlights & gold trim
  love.graphics.setColor(0.50, 0.20, 0.34, 0.55)
  love.graphics.setLineWidth(4)
  love.graphics.line(22, 0, 14, 418)
  love.graphics.line(618, 0, 626, 418)
  love.graphics.setColor(1.0, 0.84, 0.42, 0.70)
  love.graphics.setLineWidth(3)
  love.graphics.line(74, 0, 54, 150, 32, 310, 46, 418)
  love.graphics.line(566, 0, 586, 150, 608, 310, 594, 418)

  -- Floating warm golden dust motes / fairy lights
  for _, st in ipairs(state.stars) do
    local tw = 0.35 + 0.65 * math.sin(state.time * st.speed + st.phase)
    local driftY = math.sin(state.time * 0.8 + st.phase) * 6
    love.graphics.setColor(1.0, 0.90, 0.64, tw * 0.55)
    love.graphics.circle("fill", st.x, st.y + driftY, st.size * 1.1)
    love.graphics.setColor(1.0, 0.96, 0.82, tw * 0.35)
    love.graphics.circle("fill", st.x, st.y + driftY, st.size * 2.2)
  end
end

local function drawRainbowArc(state)
  local cx, cy = 320, 228
  local baseR = 198
  local bandW = 9
  local fill = state.rainbowDisplay
  local pulse = state.rainbowPulse

  -- Dim guide arc so player sees the rainbow waiting to light up
  for i, col in ipairs(RAINBOW_BANDS) do
    local r = baseR - (i - 1) * bandW
    love.graphics.setLineWidth(bandW - 1)
    love.graphics.setColor(col[1], col[2], col[3], 0.12)
    love.graphics.arc("line", "open", cx, cy, r, math.pi * 1.08, math.pi * 1.92, 48)
  end

  -- Lit portion of the rainbow arc
  if fill > 0.01 then
    local startA = math.pi * 1.08
    local endA = startA + (math.pi * 0.84) * fill
    local glowAlpha = 0.72 + pulse * 0.25
    if state.rainbowShowTimer > 0 then
      glowAlpha = 0.85 + 0.15 * math.sin(state.time * 9)
    end
    for i, col in ipairs(RAINBOW_BANDS) do
      local r = baseR - (i - 1) * bandW
      love.graphics.setLineWidth(bandW + pulse * 2.5)
      love.graphics.setColor(col[1], col[2], col[3], glowAlpha)
      love.graphics.arc("line", "open", cx, cy, r, startA, endA, 48)
    end

    -- Little sparkle at the growing tip
    local tipR = baseR - 22
    local tx = cx + math.cos(endA) * tipR
    local ty = cy + math.sin(endA) * tipR
    love.graphics.setColor(1, 0.98, 0.82, 0.9)
    drawStarShape(tx, ty, 8 + pulse * 5, state.time * 3)
  end
end

local function drawMusicBoxStage(state)
  local hop = math.sin(state.stageHop * math.pi) * 8
  local cx, cy = 320, 392 - hop

  -- Soft shadow under pedestal
  love.graphics.setColor(0.06, 0.04, 0.14, 0.55)
  love.graphics.ellipse("fill", cx, 456, 155, 16)

  -- Spinning golden wind-up key on the right side
  love.graphics.push()
  love.graphics.translate(cx + 132, cy + 16)
  love.graphics.setColor(0.95, 0.76, 0.28, 1)
  love.graphics.rectangle("fill", -14, -5, 28, 10, 4, 4)
  local keyScaleY = math.cos(state.keySpin)
  love.graphics.push()
  love.graphics.translate(22, 0)
  love.graphics.scale(1, math.max(0.22, math.abs(keyScaleY)))
  love.graphics.setColor(1.0, 0.86, 0.36, 1)
  love.graphics.setLineWidth(5)
  love.graphics.circle("line", 0, -14, 12)
  love.graphics.circle("line", 0, 14, 12)
  love.graphics.setColor(0.32, 0.18, 0.42, 0.6)
  love.graphics.setLineWidth(1.8)
  love.graphics.circle("line", 0, -14, 15)
  love.graphics.circle("line", 0, 14, 15)
  love.graphics.pop()
  love.graphics.pop()

  -- Main music box body (pastel plum/pink with gold trim)
  love.graphics.setColor(0.68, 0.42, 0.78, 1)
  love.graphics.rectangle("fill", cx - 122, cy - 18, 244, 72, 18, 18)

  -- Front panel highlight
  love.graphics.setColor(0.84, 0.56, 0.86, 1)
  love.graphics.rectangle("fill", cx - 110, cy - 8, 220, 52, 12, 12)

  -- Gold trim & scalloped top rim
  love.graphics.setColor(1.0, 0.86, 0.44, 1)
  love.graphics.setLineWidth(3.5)
  love.graphics.rectangle("line", cx - 122, cy - 18, 244, 72, 18, 18)

  -- Top velvet stage cushion
  love.graphics.setColor(0.95, 0.64, 0.84, 1)
  love.graphics.ellipse("fill", cx, cy - 18, 126, 22)
  love.graphics.setColor(1.0, 0.86, 0.46, 1)
  love.graphics.setLineWidth(3)
  love.graphics.ellipse("line", cx, cy - 18, 126, 22)

  -- Cute golden heart emblem on front of music box
  love.graphics.setColor(1.0, 0.88, 0.48, 1)
  drawHeartShape(cx, cy + 18, 18, 0)
  love.graphics.setColor(1.0, 0.60, 0.80, 1)
  drawHeartShape(cx, cy + 18, 12, 0)
end

local function drawCat(state)
  local c = state.cat
  local stageHop = math.sin(state.stageHop * math.pi) * 8
  local x = c.x
  local y = c.y + c.hopY - stageHop
  local breathe = math.sin(state.time * 3.0) * 1.2

  love.graphics.push()
  love.graphics.translate(x, y)
  love.graphics.rotate(c.tilt + c.spin)

  -- Soft contact shadow on the music box cushion
  local shadowScale = math.max(0.55, 1 - math.abs(c.hopY) / 140)
  love.graphics.setColor(0.32, 0.14, 0.34, 0.28 * shadowScale)
  love.graphics.ellipse("fill", 0, 56 - c.hopY, 34 * shadowScale, 8 * shadowScale)

  -- Fluffy curled swishing tail (behind body)
  local tailSway = math.sin(state.time * 4.2) * 0.22
  love.graphics.push()
  love.graphics.translate(-26, 38)
  love.graphics.rotate(tailSway)
  love.graphics.setColor(0.30, 0.16, 0.38, 0.70)
  love.graphics.setLineWidth(16)
  love.graphics.arc("line", "open", -16, -12, 24, math.pi * 0.35, math.pi * 1.48)
  love.graphics.setColor(1.0, 0.96, 0.97, 1)
  love.graphics.setLineWidth(11.5)
  love.graphics.arc("line", "open", -16, -12, 24, math.pi * 0.35, math.pi * 1.48)
  -- Soft lavender stripe & fluffy pink tail tip
  love.graphics.setColor(0.92, 0.78, 0.98, 0.85)
  love.graphics.circle("fill", -36, -18, 5.5)
  love.graphics.setColor(1.0, 0.74, 0.88, 1)
  love.graphics.circle("fill", -18, -35, 7.5)
  love.graphics.setColor(1, 0.92, 0.96, 0.6)
  love.graphics.circle("fill", -20, -37, 3.2)
  love.graphics.pop()

  -- Seated kitty body (pear-shaped, soft warm cream with subtle lavender bottom shading)
  love.graphics.setColor(1.0, 0.96, 0.97, 1)
  love.graphics.ellipse("fill", 0, 31, 33, 28 + breathe * 0.4)
  love.graphics.setColor(0.96, 0.88, 0.95, 0.55)
  love.graphics.arc("fill", 0, 33, 31, 0.15, math.pi - 0.15)
  -- Fluffy cream chest tuft
  love.graphics.setColor(1.0, 0.99, 1.0, 0.95)
  love.graphics.ellipse("fill", 0, 26, 17, 15)
  love.graphics.circle("fill", -6, 20, 6)
  love.graphics.circle("fill", 6, 20, 6)
  love.graphics.circle("fill", 0, 23, 7)
  -- Body outline
  love.graphics.setColor(0.30, 0.16, 0.38, 0.72)
  love.graphics.setLineWidth(2.4)
  love.graphics.ellipse("line", 0, 31, 33, 28 + breathe * 0.4)

  -- Cute sitting paws (lift happily during hop, showing tiny pink paw pads)
  local pawLift = math.min(12, math.abs(c.hopY) * 0.30)
  for idx, px in ipairs({ -16, 16 }) do
    local lift = (idx == 1) and pawLift or (pawLift * 0.7)
    love.graphics.setColor(1.0, 0.96, 0.97, 1)
    love.graphics.ellipse("fill", px, 52 - lift, 10.5, 7.5)
    love.graphics.setColor(0.30, 0.16, 0.38, 0.72)
    love.graphics.setLineWidth(2.0)
    love.graphics.ellipse("line", px, 52 - lift, 10.5, 7.5)
    -- Tiny toe lines
    love.graphics.setLineWidth(1.4)
    love.graphics.line(px - 3, 55 - lift, px - 3, 58 - lift)
    love.graphics.line(px + 3, 55 - lift, px + 3, 58 - lift)
    if lift > 3 then
      love.graphics.setColor(1.0, 0.70, 0.84, 0.85)
      love.graphics.circle("fill", px, 53 - lift, 3.2)
    end
  end

  -- Pastel pink ribbon bow collar & golden bell
  love.graphics.setColor(1.0, 0.56, 0.78, 1)
  love.graphics.setLineWidth(5)
  love.graphics.arc("line", "open", 0, 8, 22, 0.38, math.pi - 0.38)
  -- Bow loops
  love.graphics.setColor(1.0, 0.54, 0.78, 1)
  love.graphics.polygon("fill", -2, 16, -15, 11, -13, 22)
  love.graphics.polygon("fill", 2, 16, 15, 11, 13, 22)
  love.graphics.setColor(0.30, 0.16, 0.38, 0.55)
  love.graphics.setLineWidth(1.6)
  love.graphics.polygon("line", -2, 16, -15, 11, -13, 22)
  love.graphics.polygon("line", 2, 16, 15, 11, 13, 22)
  -- Golden bell center
  love.graphics.setColor(1.0, 0.86, 0.36, 1)
  love.graphics.circle("fill", 0, 17, 5.8)
  love.graphics.setColor(1, 0.98, 0.82, 0.85)
  love.graphics.circle("fill", -1.8, 15.2, 1.8)
  love.graphics.setColor(0.30, 0.16, 0.38, 0.65)
  love.graphics.setLineWidth(1.6)
  love.graphics.circle("line", 0, 17, 5.8)

  -- Pointed fluffy cat ears (wiggle on note press)
  local earRot = math.sin(c.earWiggle * math.pi * 2) * 0.22
  -- Left ear
  love.graphics.push()
  love.graphics.translate(-23, -31)
  love.graphics.rotate(-0.24 + earRot)
  love.graphics.setColor(1.0, 0.96, 0.97, 1)
  love.graphics.polygon("fill", -14, 13, -2, -23, 14, 8)
  love.graphics.setColor(1.0, 0.72, 0.85, 1)
  love.graphics.polygon("fill", -8, 9, -2, -13, 8, 6)
  love.graphics.setColor(1.0, 0.96, 0.97, 0.85)
  love.graphics.polygon("fill", -6, 8, -2, 1, 2, 8)
  love.graphics.setColor(0.30, 0.16, 0.38, 0.72)
  love.graphics.setLineWidth(2.3)
  love.graphics.polygon("line", -14, 13, -2, -23, 14, 8)
  love.graphics.pop()

  -- Right ear
  love.graphics.push()
  love.graphics.translate(23, -31)
  love.graphics.rotate(0.24 - earRot)
  love.graphics.setColor(1.0, 0.96, 0.97, 1)
  love.graphics.polygon("fill", -14, 8, 2, -23, 14, 13)
  love.graphics.setColor(1.0, 0.72, 0.85, 1)
  love.graphics.polygon("fill", -8, 6, 2, -13, 8, 9)
  love.graphics.setColor(1.0, 0.96, 0.97, 0.85)
  love.graphics.polygon("fill", -2, 8, 2, 1, 6, 8)
  love.graphics.setColor(0.30, 0.16, 0.38, 0.72)
  love.graphics.setLineWidth(2.3)
  love.graphics.polygon("line", -14, 8, 2, -23, 14, 13)
  love.graphics.pop()

  -- Round chubby kitty head with fluffy cheek tufts
  love.graphics.setColor(1.0, 0.96, 0.97, 1)
  love.graphics.ellipse("fill", 0, -14, 36, 29)
  -- Cheek fluff
  love.graphics.polygon("fill", -33, -12, -41, -8, -34, -3)
  love.graphics.polygon("fill", 33, -12, 41, -8, 34, -3)
  -- Subtle forehead pastel-lavender tabby stripes
  love.graphics.setColor(0.88, 0.74, 0.96, 0.75)
  love.graphics.ellipse("fill", 0, -36, 3.2, 7.5)
  love.graphics.ellipse("fill", -9, -34, 2.6, 6.0)
  love.graphics.ellipse("fill", 9, -34, 2.6, 6.0)
  -- Head outline
  love.graphics.setColor(0.30, 0.16, 0.38, 0.72)
  love.graphics.setLineWidth(2.4)
  love.graphics.ellipse("line", 0, -14, 36, 29)

  -- Jewel-topped golden princess crown
  love.graphics.setColor(1.0, 0.84, 0.30, 1)
  love.graphics.polygon("fill",
    -13, -40, -16, -54, -6, -46, 0, -58, 6, -46, 16, -54, 13, -40
  )
  love.graphics.setColor(1.0, 0.94, 0.62, 0.75)
  love.graphics.rectangle("fill", -12, -43, 24, 3.5, 2, 2)
  love.graphics.setColor(0.30, 0.16, 0.38, 0.62)
  love.graphics.setLineWidth(1.8)
  love.graphics.polygon("line",
    -13, -40, -16, -54, -6, -46, 0, -58, 6, -46, 16, -54, 13, -40
  )
  -- Crown gems
  love.graphics.setColor(1.0, 0.45, 0.76, 1)
  love.graphics.circle("fill", 0, -45, 3.2)
  love.graphics.setColor(0.56, 0.86, 1.00, 1)
  love.graphics.circle("fill", -8, -44, 2.0)
  love.graphics.circle("fill", 8, -44, 2.0)

  -- Soft rosy cheeks
  love.graphics.setColor(1.0, 0.60, 0.78, 0.58)
  love.graphics.ellipse("fill", -21, -7, 8, 4.8)
  love.graphics.ellipse("fill", 21, -7, 8, 4.8)

  -- Delicate whiskers
  love.graphics.setColor(0.32, 0.18, 0.42, 0.55)
  love.graphics.setLineWidth(1.7)
  love.graphics.line(-26, -10, -43, -14)
  love.graphics.line(-27, -6, -44, -6)
  love.graphics.line(-25, -2, -41, 1)
  love.graphics.line(26, -10, 43, -14)
  love.graphics.line(27, -6, 44, -6)
  love.graphics.line(25, -2, 41, 1)

  -- Big expressive kawaii eyes
  if c.happyTimer > 0 or c.blinking then
    love.graphics.setColor(0.24, 0.14, 0.34, 1)
    love.graphics.setLineWidth(3.2)
    love.graphics.arc("line", "open", -13, -15, 6.8, math.pi * 1.12, math.pi * 1.88)
    love.graphics.arc("line", "open", 13, -15, 6.8, math.pi * 1.12, math.pi * 1.88)
  else
    for _, ex in ipairs({ -13, 13 }) do
      -- Outer dark-plum eye
      love.graphics.setColor(0.20, 0.11, 0.30, 1)
      love.graphics.ellipse("fill", ex, -16, 7.2, 8.0)
      -- Soft lavender-pink lower iris glow
      love.graphics.setColor(0.76, 0.52, 0.94, 0.85)
      love.graphics.arc("fill", ex, -14.5, 5.2, 0.2, math.pi - 0.2)
      -- Crisp double glossy catchlights
      love.graphics.setColor(1, 1, 1, 1)
      love.graphics.circle("fill", ex - 2.3, -19.2, 2.8)
      love.graphics.circle("fill", ex + 2.4, -13.5, 1.3)
    end
    -- Cute tiny outer eyelashes
    love.graphics.setColor(0.24, 0.14, 0.34, 0.9)
    love.graphics.setLineWidth(2.0)
    love.graphics.line(-20, -20, -24, -22)
    love.graphics.line(20, -20, 24, -22)
  end

  -- Cute pink triangle nose & kitty ":3" smile
  love.graphics.setColor(1.0, 0.56, 0.76, 1)
  love.graphics.polygon("fill", -4, -10.5, 4, -10.5, 0, -6.8)
  love.graphics.setColor(0.30, 0.16, 0.38, 1)
  love.graphics.setLineWidth(2.2)
  love.graphics.arc("line", "open", -4.2, -5.8, 4.4, 0.1, math.pi - 0.1)
  love.graphics.arc("line", "open", 4.2, -5.8, 4.4, 0.1, math.pi - 0.1)

  love.graphics.pop()
end

local function drawOrbs(state)
  for _, orb in ipairs(state.orbs) do
    local bob = math.sin(state.time * 2.4 + orb.index * 0.7) * 3.5
    local x, y = orb.x, orb.y + bob
    local r = orb.baseRadius + orb.pulse * 9
    local c = orb.color

    -- Outer magical glow
    local glowA = 0.22 + orb.glow * 0.45
    love.graphics.setColor(c[1], c[2], c[3], glowA)
    love.graphics.circle("fill", x, y, r + 10 + orb.pulse * 8)

    -- Main pastel orb
    love.graphics.setColor(c[1], c[2], c[3], 0.88 + orb.glow * 0.12)
    love.graphics.circle("fill", x, y, r)

    -- Glossy highlight
    love.graphics.setColor(1, 1, 1, 0.55)
    love.graphics.ellipse("fill", x - r * 0.28, y - r * 0.30, r * 0.35, r * 0.20)

    -- Soft plum outline
    love.graphics.setColor(0.30, 0.18, 0.42, 0.65)
    love.graphics.setLineWidth(2.2)
    love.graphics.circle("line", x, y, r)

    -- Musical note icon inside orb
    love.graphics.setColor(1, 1, 1, 0.95)
    drawNoteSymbol(x - 1, y + 1, 0.85 + orb.pulse * 0.2, orb.index >= 5)
  end
end

local function drawShoulderChimes(state)
  -- Top-left (L2, L1) and Top-right (R1, R2) pastel pill chimes echoing R36H triggers & bumpers
  local order = { "l2", "l1", "r1", "r2" }
  for _, key in ipairs(order) do
    local s = state.shoulders[key]
    local c = s.color
    local scale = 1.0 + s.pulse * 0.24
    if key == "r2" then
      scale = scale + state.voicePop * 0.16
    end

    love.graphics.push()
    love.graphics.translate(s.x, s.y)
    love.graphics.scale(scale, scale)

    local hw, hh = s.w * 0.5, s.h * 0.5

    -- Outer magical glow
    love.graphics.setColor(c[1], c[2], c[3], 0.20 + s.glow * 0.45)
    love.graphics.rectangle("fill", -hw - 5, -hh - 5, s.w + 10, s.h + 10, 16, 16)

    -- Main pastel pill
    love.graphics.setColor(c[1], c[2], c[3], 0.86 + s.glow * 0.14)
    love.graphics.rectangle("fill", -hw, -hh, s.w, s.h, 14, 14)

    -- Glossy top highlight
    love.graphics.setColor(1, 1, 1, 0.42)
    love.graphics.rectangle("fill", -hw + 6, -hh + 3, s.w - 12, 7, 4, 4)

    -- Soft plum outline
    love.graphics.setColor(0.30, 0.18, 0.42, 0.65)
    love.graphics.setLineWidth(2.2)
    love.graphics.rectangle("line", -hw, -hh, s.w, s.h, 14, 14)

    -- Wordless icon inside each shoulder chime
    if key == "l2" then
      -- Shooting star / harp sweep icon
      love.graphics.setColor(1, 1, 1, 0.95)
      love.graphics.setLineWidth(2.2)
      love.graphics.line(-16, 5, 4, -3)
      love.graphics.line(-14, 0, 2, -6)
      drawStarShape(12, -4, 7.5, state.time * 2)
    elseif key == "l1" then
      -- Fairy tambourine / sparkle chime icon
      love.graphics.setColor(1, 1, 1, 0.95)
      love.graphics.setLineWidth(2.4)
      love.graphics.circle("line", 0, 0, 8.5)
      love.graphics.circle("fill", -8.5, 0, 2.3)
      love.graphics.circle("fill", 8.5, 0, 2.3)
      love.graphics.circle("fill", 0, -8.5, 2.3)
      love.graphics.circle("fill", 0, 8.5, 2.3)
    elseif key == "r1" then
      -- Bouncy heart-drum icon
      love.graphics.setColor(1, 1, 1, 0.95)
      drawHeartShape(0, 1, 13, 0)
    else
      -- R2: Current instrument voice icon
      if state.voiceIdx == 1 then
        -- Music Box key
        love.graphics.setColor(1, 1, 1, 0.96)
        love.graphics.setLineWidth(2.4)
        love.graphics.circle("line", -6, -3, 4.5)
        love.graphics.circle("line", 6, -3, 4.5)
        love.graphics.line(0, 1, 0, 10)
        love.graphics.line(-4, 7, 4, 7)
      elseif state.voiceIdx == 2 then
        -- Fairy Harp
        love.graphics.setColor(1, 1, 1, 0.96)
        love.graphics.setLineWidth(2.2)
        love.graphics.arc("line", "open", 2, 0, 9, -math.pi * 0.65, math.pi * 0.65)
        love.graphics.line(-5, -8, -5, 9)
        love.graphics.setLineWidth(1.3)
        love.graphics.line(-1, -7, -1, 8)
        love.graphics.line(3, -7, 3, 7)
      elseif state.voiceIdx == 3 then
        -- Toy Xylophone bars
        love.graphics.setColor(1, 1, 1, 0.96)
        love.graphics.rectangle("fill", -11, -8, 5, 16, 2, 2)
        love.graphics.rectangle("fill", -2.5, -6.5, 5, 13, 2, 2)
        love.graphics.rectangle("fill", 6, -5, 5, 10, 2, 2)
      else
        -- Dreamy Bell
        love.graphics.setColor(1, 1, 1, 0.96)
        love.graphics.arc("fill", 0, 2, 8.5, math.pi, math.pi * 2)
        love.graphics.rectangle("fill", -8.5, 2, 17, 4, 2, 2)
        love.graphics.circle("fill", 0, 8, 2.8)
      end
    end

    love.graphics.pop()
  end
end

local function drawEffects(state)
  -- Expanding sparkle rings
  for _, r in ipairs(state.rings) do
    local a = r.life / r.maxLife
    love.graphics.setColor(r.color[1], r.color[2], r.color[3], a * 0.75)
    love.graphics.setLineWidth(3.5 * a + 1)
    love.graphics.circle("line", r.x, r.y, r.radius)
  end

  -- Shooting stars
  for _, s in ipairs(state.shootingStars) do
    for i = 2, #s.trail do
      local t = i / #s.trail
      love.graphics.setColor(1.0, 0.92, 0.58, t * 0.8)
      love.graphics.setLineWidth(t * 5)
      love.graphics.line(s.trail[i - 1].x, s.trail[i - 1].y, s.trail[i].x, s.trail[i].y)
    end
    love.graphics.setColor(1, 0.98, 0.85, 1)
    drawStarShape(s.x, s.y, 12, state.time * 8)
  end

  -- Floating musical notes
  for _, n in ipairs(state.notes) do
    local a = math.min(1, (n.life / n.maxLife) * 1.4)
    love.graphics.setColor(n.color[1], n.color[2], n.color[3], a)
    drawNoteSymbol(n.x, n.y, n.scale, n.double)
  end

  -- Sparkle / heart particles
  for _, p in ipairs(state.particles) do
    local a = p.life / p.maxLife
    love.graphics.setColor(p.color[1], p.color[2], p.color[3], a)
    if p.kind == "star" then
      drawStarShape(p.x, p.y, p.size * (0.5 + a * 0.6), p.rot)
    elseif p.kind == "heart" then
      drawHeartShape(p.x, p.y, p.size * (0.6 + a * 0.5), p.rot)
    else
      love.graphics.circle("fill", p.x, p.y, p.size * 0.55 * a)
    end
  end
end

function Draw.render(state)
  drawSky(state)
  drawRainbowArc(state)
  drawMusicBoxStage(state)
  drawOrbs(state)
  drawShoulderChimes(state)
  drawCat(state)
  drawEffects(state)
end

return Draw
