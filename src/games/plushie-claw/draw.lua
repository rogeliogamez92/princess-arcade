-- draw.lua: Cozy pastel princess claw cabinet, plushies, filler trinkets, golden claw,
-- Press-A prompt (matching Pony Hop), HUD, wordless intro & dancing win celebration

local World = require("world")

local Draw = {}

local PLUSHIE_ROW = {
  unicorn = 0,
  bunny = 1,
  kitten = 2,
  bear = 3,
  doll = 4,
  puppy = 5,
  butterfly = 6,
  mermaid = 7,
  cupcake = 8,
  panda = 9,
}

local spriteSheet = nil
local spriteQuads = nil
local clawSheet = nil
local clawQuads = nil

local function ensureSpritesLoaded()
  if spriteSheet ~= nil then return end
  if love.filesystem.getInfo("assets/plushies.png") then
    spriteSheet = love.graphics.newImage("assets/plushies.png")
    spriteSheet:setFilter("linear", "linear")
    local sw, sh = spriteSheet:getDimensions()
    spriteQuads = {}
    for row = 0, 9 do
      spriteQuads[row] = {}
      for col = 0, 3 do
        spriteQuads[row][col + 1] = love.graphics.newQuad(col * 128, row * 128, 128, 128, sw, sh)
      end
    end
  else
    spriteSheet = false
  end

  if love.filesystem.getInfo("assets/claw.png") then
    clawSheet = love.graphics.newImage("assets/claw.png")
    clawSheet:setFilter("linear", "linear")
    local cw, ch = clawSheet:getDimensions()
    clawQuads = {}
    for col = 0, 2 do
      clawQuads[col + 1] = love.graphics.newQuad(col * 160, 0, 160, 160, cw, ch)
    end
  else
    clawSheet = false
  end
end

local function drawStar(x, y, r, rot)
  local innerR = r * 0.44
  for i = 0, 4 do
    local a0 = (rot or 0) + (i * 2) * math.pi / 5 - math.pi / 2
    local a1 = (rot or 0) + (i * 2 + 1) * math.pi / 5 - math.pi / 2
    local aPrev = (rot or 0) + (i * 2 - 1) * math.pi / 5 - math.pi / 2
    love.graphics.polygon("fill",
      x, y,
      x + math.cos(aPrev) * innerR, y + math.sin(aPrev) * innerR,
      x + math.cos(a0) * r, y + math.sin(a0) * r,
      x + math.cos(a1) * innerR, y + math.sin(a1) * innerR
    )
  end
end

local function drawHeart(x, y, s)
  love.graphics.circle("fill", x - s * 0.42, y - s * 0.22, s * 0.50)
  love.graphics.circle("fill", x + s * 0.42, y - s * 0.22, s * 0.50)
  love.graphics.polygon("fill",
    x - s * 0.88, y - s * 0.05,
    x + s * 0.88, y - s * 0.05,
    x, y + s * 0.96
  )
end

local function drawCrown(x, y, s)
  love.graphics.setColor(1.00, 0.84, 0.28, 1.0)
  love.graphics.polygon("fill",
    x - s, y + s * 0.45,
    x - s * 1.12, y - s * 0.45,
    x - s * 0.40, y + s * 0.05,
    x, y - s * 0.65,
    x + s * 0.40, y + s * 0.05,
    x + s * 1.12, y - s * 0.45,
    x + s, y + s * 0.45
  )
  love.graphics.setColor(0.65, 0.42, 0.10, 0.9)
  love.graphics.setLineWidth(1.5)
  love.graphics.polygon("line",
    x - s, y + s * 0.45,
    x - s * 1.12, y - s * 0.45,
    x - s * 0.40, y + s * 0.05,
    x, y - s * 0.65,
    x + s * 0.40, y + s * 0.05,
    x + s * 1.12, y - s * 0.45,
    x + s, y + s * 0.45
  )
  love.graphics.setColor(1.00, 0.45, 0.72, 1.0)
  love.graphics.circle("fill", x, y + s * 0.14, s * 0.20)
end

-- Exact same crisp Press-A button prompt style as Pony Hop
local function drawAButtonPrompt(x, y, pulse)
  local r = 15 * pulse
  -- Soft golden outer glow
  love.graphics.setColor(1.00, 0.92, 0.56, 0.52)
  love.graphics.circle("fill", x, y, r + 5)
  -- Black circular button body
  love.graphics.setColor(0.10, 0.10, 0.13, 0.96)
  love.graphics.circle("fill", x, y, r)
  -- Crisp light rim
  love.graphics.setColor(0.88, 0.88, 0.92, 0.92)
  love.graphics.setLineWidth(2.0)
  love.graphics.circle("line", x, y, r)
  -- Bold red "A" drawn with clean vector strokes
  love.graphics.setColor(0.96, 0.22, 0.26, 1.0)
  love.graphics.setLineWidth(2.8 * pulse)
  local h = 7.2 * pulse
  local w = 5.6 * pulse
  love.graphics.line(x - w, y + h, x, y - h, x + w, y + h)
  love.graphics.line(x - w * 0.62, y + h * 0.25, x + w * 0.62, y + h * 0.25)
end

local function drawCuteFace(x, y, s, happy)
  -- Glossy dark eyes
  love.graphics.setColor(0.16, 0.10, 0.18, 1.0)
  if happy then
    love.graphics.setLineWidth(2.2 * s)
    love.graphics.arc("line", "open", x - 6.5 * s, y - 1 * s, 3.6 * s, math.pi * 1.1, math.pi * 1.9)
    love.graphics.arc("line", "open", x + 6.5 * s, y - 1 * s, 3.6 * s, math.pi * 1.1, math.pi * 1.9)
  else
    love.graphics.circle("fill", x - 6.5 * s, y - 1 * s, 3.3 * s)
    love.graphics.circle("fill", x + 6.5 * s, y - 1 * s, 3.3 * s)
    love.graphics.setColor(1, 1, 1, 0.95)
    love.graphics.circle("fill", x - 7.5 * s, y - 2.3 * s, 1.3 * s)
    love.graphics.circle("fill", x + 5.5 * s, y - 2.3 * s, 1.3 * s)
  end
  -- Rosy cheeks
  love.graphics.setColor(1.00, 0.54, 0.68, 0.62)
  love.graphics.ellipse("fill", x - 10.5 * s, y + 3.2 * s, 3.6 * s, 2.2 * s)
  love.graphics.ellipse("fill", x + 10.5 * s, y + 3.2 * s, 3.6 * s, 2.2 * s)
  -- Sweet smile
  love.graphics.setColor(0.32, 0.16, 0.24, 1.0)
  love.graphics.setLineWidth(1.8 * s)
  love.graphics.arc("line", "open", x, y + 2.0 * s, 4.2 * s, 0.18 * math.pi, 0.82 * math.pi)
end

local function drawPlushie(kind, x, y, sc, rot, excited, animTime, animPhase)
  ensureSpritesLoaded()
  if spriteSheet and spriteQuads then
    local row = PLUSHIE_ROW[kind] or 0
    local fps = excited and 9.5 or 2.2
    local t = (animTime or 0) * fps + (animPhase or 0)
    local frame = (math.floor(t) % 4) + 1
    local quad = spriteQuads[row][frame]
    local drawScale = (sc or 1.0) * 0.62
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.draw(spriteSheet, quad, x, y + 6, rot or 0, drawScale, drawScale, 64, 68)
    return
  end

  -- Fallback procedural drawing if sprite sheet is missing
  local happy = excited
  love.graphics.push()
  love.graphics.translate(x, y)
  love.graphics.rotate(rot or 0)
  love.graphics.scale(sc or 1, sc or 1)

  -- Soft plum outline color
  local outline = { 0.28, 0.16, 0.30, 0.90 }

  if kind == "unicorn" then
    -- Pastel pink & lavender mane tufts
    love.graphics.setColor(1.00, 0.58, 0.82, 1.0)
    love.graphics.circle("fill", -14, -14, 9)
    love.graphics.setColor(0.76, 0.62, 1.00, 1.0)
    love.graphics.circle("fill", -16, -2, 8)
    -- Plump body
    love.graphics.setColor(0.98, 0.94, 1.00, 1.0)
    love.graphics.ellipse("fill", 0, 12, 17, 15)
    love.graphics.setColor(outline)
    love.graphics.setLineWidth(2)
    love.graphics.ellipse("line", 0, 12, 17, 15)
    -- Little hooves
    love.graphics.setColor(1.00, 0.82, 0.42, 1.0)
    love.graphics.circle("fill", -10, 22, 5.5)
    love.graphics.circle("fill", 10, 22, 5.5)
    -- Ears
    love.graphics.setColor(0.98, 0.94, 1.00, 1.0)
    love.graphics.polygon("fill", -15, -14, -19, -28, -6, -20)
    love.graphics.polygon("fill", 15, -14, 19, -28, 6, -20)
    love.graphics.setColor(1.00, 0.66, 0.82, 1.0)
    love.graphics.polygon("fill", -14, -16, -17, -24, -8, -19)
    love.graphics.polygon("fill", 14, -16, 17, -24, 8, -19)
    -- Head
    love.graphics.setColor(0.98, 0.94, 1.00, 1.0)
    love.graphics.circle("fill", 0, -8, 17)
    love.graphics.setColor(outline)
    love.graphics.circle("line", 0, -8, 17)
    -- Golden spiral horn
    love.graphics.setColor(1.00, 0.84, 0.34, 1.0)
    love.graphics.polygon("fill", -5, -23, 0, -39, 5, -23)
    love.graphics.setColor(outline)
    love.graphics.polygon("line", -5, -23, 0, -39, 5, -23)
    drawCuteFace(0, -7, 1.0, happy)

  elseif kind == "bunny" then
    -- Tall floppy pastel pink ears
    love.graphics.setColor(1.00, 0.82, 0.90, 1.0)
    love.graphics.ellipse("fill", -10, -28, 6.5, 16)
    love.graphics.ellipse("fill", 10, -28, 6.5, 16)
    love.graphics.setColor(1.00, 0.62, 0.78, 1.0)
    love.graphics.ellipse("fill", -10, -27, 3.5, 11)
    love.graphics.ellipse("fill", 10, -27, 3.5, 11)
    -- Body
    love.graphics.setColor(1.00, 0.82, 0.90, 1.0)
    love.graphics.ellipse("fill", 0, 12, 16, 15)
    love.graphics.setColor(1.00, 0.94, 0.96, 1.0)
    love.graphics.ellipse("fill", 0, 14, 10, 10)
    love.graphics.setColor(outline)
    love.graphics.setLineWidth(2)
    love.graphics.ellipse("line", 0, 12, 16, 15)
    -- Head
    love.graphics.setColor(1.00, 0.82, 0.90, 1.0)
    love.graphics.circle("fill", 0, -7, 16.5)
    love.graphics.setColor(outline)
    love.graphics.circle("line", 0, -7, 16.5)
    drawCuteFace(0, -6, 1.0, happy)
    -- Tiny pink nose
    love.graphics.setColor(0.95, 0.42, 0.62, 1.0)
    love.graphics.circle("fill", 0, -5, 2.3)

  elseif kind == "kitten" then
    -- Pointy ears
    love.graphics.setColor(0.84, 0.76, 1.00, 1.0)
    love.graphics.polygon("fill", -16, -12, -18, -28, -4, -20)
    love.graphics.polygon("fill", 16, -12, 18, -28, 4, -20)
    love.graphics.setColor(1.00, 0.68, 0.84, 1.0)
    love.graphics.polygon("fill", -14, -14, -15, -23, -7, -19)
    love.graphics.polygon("fill", 14, -14, 15, -23, 7, -19)
    -- Body
    love.graphics.setColor(0.84, 0.76, 1.00, 1.0)
    love.graphics.ellipse("fill", 0, 12, 16, 14)
    love.graphics.setColor(outline)
    love.graphics.setLineWidth(2)
    love.graphics.ellipse("line", 0, 12, 16, 14)
    -- Cute bow on chest
    love.graphics.setColor(1.00, 0.48, 0.74, 1.0)
    love.graphics.polygon("fill", -8, 2, 0, 6, -8, 10)
    love.graphics.polygon("fill", 8, 2, 0, 6, 8, 10)
    love.graphics.circle("fill", 0, 6, 3)
    -- Head
    love.graphics.setColor(0.84, 0.76, 1.00, 1.0)
    love.graphics.circle("fill", 0, -7, 16.5)
    love.graphics.setColor(outline)
    love.graphics.circle("line", 0, -7, 16.5)
    -- Whiskers
    love.graphics.setColor(0.32, 0.20, 0.36, 0.75)
    love.graphics.setLineWidth(1.4)
    love.graphics.line(-13, -5, -21, -7)
    love.graphics.line(-13, -2, -21, -1)
    love.graphics.line(13, -5, 21, -7)
    love.graphics.line(13, -2, 21, -1)
    drawCuteFace(0, -6, 1.0, happy)

  elseif kind == "bear" then
    -- Round teddy ears
    love.graphics.setColor(0.92, 0.74, 0.56, 1.0)
    love.graphics.circle("fill", -13, -20, 7.5)
    love.graphics.circle("fill", 13, -20, 7.5)
    love.graphics.setColor(1.00, 0.86, 0.72, 1.0)
    love.graphics.circle("fill", -13, -20, 4.2)
    love.graphics.circle("fill", 13, -20, 4.2)
    -- Body
    love.graphics.setColor(0.92, 0.74, 0.56, 1.0)
    love.graphics.ellipse("fill", 0, 12, 17, 15)
    love.graphics.setColor(1.00, 0.88, 0.74, 1.0)
    love.graphics.ellipse("fill", 0, 13, 10, 9.5)
    love.graphics.setColor(outline)
    love.graphics.setLineWidth(2)
    love.graphics.ellipse("line", 0, 12, 17, 15)
    -- Head
    love.graphics.setColor(0.92, 0.74, 0.56, 1.0)
    love.graphics.circle("fill", 0, -7, 16.5)
    love.graphics.setColor(outline)
    love.graphics.circle("line", 0, -7, 16.5)
    -- Snout
    love.graphics.setColor(1.00, 0.90, 0.78, 1.0)
    love.graphics.ellipse("fill", 0, -3, 7, 5)
    drawCuteFace(0, -7, 1.0, happy)
    love.graphics.setColor(0.35, 0.20, 0.16, 1.0)
    love.graphics.circle("fill", 0, -5, 2.5)

  else -- "doll" (Little Princess Doll matching AGENTS.md!)
    -- Dark wavy hair back
    love.graphics.setColor(0.16, 0.12, 0.14, 1.0)
    love.graphics.circle("fill", 0, -8, 19)
    love.graphics.ellipse("fill", 0, 4, 18, 14)
    -- Pastel pink ballgown
    love.graphics.setColor(1.00, 0.62, 0.82, 1.0)
    love.graphics.polygon("fill", -10, 2, 10, 2, 18, 24, -18, 24)
    love.graphics.setColor(1.00, 0.80, 0.90, 1.0)
    love.graphics.polygon("fill", -5, 4, 5, 4, 10, 24, -10, 24)
    love.graphics.setColor(outline)
    love.graphics.setLineWidth(1.8)
    love.graphics.polygon("line", -10, 2, 10, 2, 18, 24, -18, 24)
    -- Warm tan face
    love.graphics.setColor(0.84, 0.62, 0.46, 1.0)
    love.graphics.circle("fill", 0, -8, 14.5)
    -- Dark bangs
    love.graphics.setColor(0.18, 0.13, 0.15, 1.0)
    love.graphics.arc("fill", 0, -10, 15, math.pi * 1.05, math.pi * 1.95)
    -- Tiny golden crown
    drawCrown(0, -26, 8)
    drawCuteFace(0, -7, 0.92, happy)
  end

  love.graphics.pop()
end

local function drawFiller(kind, x, y, rot)
  love.graphics.push()
  love.graphics.translate(x, y)
  love.graphics.rotate(rot or 0)
  if kind == "ball" then
    love.graphics.setColor(0.56, 0.86, 1.00, 1.0)
    love.graphics.circle("fill", 0, 0, 13)
    love.graphics.setColor(1.00, 0.92, 0.56, 0.9)
    drawStar(0, 0, 6.5, 0)
    love.graphics.setColor(0.28, 0.16, 0.30, 0.75)
    love.graphics.setLineWidth(1.6)
    love.graphics.circle("line", 0, 0, 13)
  elseif kind == "star" then
    love.graphics.setColor(1.00, 0.86, 0.38, 1.0)
    drawStar(0, 0, 14, 0)
  elseif kind == "bow" then
    love.graphics.setColor(1.00, 0.54, 0.76, 1.0)
    love.graphics.polygon("fill", -13, -7, 0, 0, -13, 7)
    love.graphics.polygon("fill", 13, -7, 0, 0, 13, 7)
    love.graphics.setColor(1.00, 0.82, 0.40, 1.0)
    love.graphics.circle("fill", 0, 0, 4.5)
  else -- candy
    love.graphics.setColor(0.68, 0.96, 0.78, 1.0)
    love.graphics.polygon("fill", -16, -6, -9, 0, -16, 6)
    love.graphics.polygon("fill", 16, -6, 9, 0, 16, 6)
    love.graphics.setColor(1.00, 0.64, 0.82, 1.0)
    love.graphics.ellipse("fill", 0, 0, 10, 7.5)
  end
  love.graphics.pop()
end

local function drawClaw(state, overrideX, overrideY, overrideOpen)
  local claw = state.claw
  local cx = overrideX or claw.x
  local cy = overrideY or claw.y
  local openAmt = (overrideOpen ~= nil) and overrideOpen or claw.openAmount

  -- Guided auto-stop shimmer beam when locked on top of a plushie (Levels 1-2)
  if not overrideX and state.mode == "playing" and claw.phase == "aim" and claw.lockedTarget then
    local target = claw.lockedTarget
    local pulse = 0.55 + 0.45 * math.sin(state.time * 7)
    love.graphics.setColor(1.00, 0.92, 0.52, 0.18 * pulse)
    love.graphics.rectangle("fill", cx - 28, cy + 14, 56, target.y - cy - 14, 14, 14)
    love.graphics.setColor(1.00, 0.94, 0.62, 0.65 * pulse)
    love.graphics.setLineWidth(2.5)
    love.graphics.line(cx, cy + 20, cx, target.y - 36)
  end

  -- Extendable braided golden rope from rail to claw collar
  local ropeTop = World.RAIL_Y + 4
  local ropeBot = cy - 12
  love.graphics.setColor(0.48, 0.28, 0.16, 0.95)
  love.graphics.setLineWidth(9)
  love.graphics.line(cx, ropeTop, cx, ropeBot)
  love.graphics.setColor(0.96, 0.78, 0.36, 1.0)
  love.graphics.setLineWidth(5.5)
  love.graphics.line(cx, ropeTop, cx, ropeBot)
  -- Diagonal braided rope notches
  love.graphics.setColor(0.68, 0.44, 0.18, 0.75)
  love.graphics.setLineWidth(1.6)
  for ry = ropeTop + 4, ropeBot - 4, 8 do
    love.graphics.line(cx - 2.5, ry - 2, cx + 2.5, ry + 2)
  end

  -- Trolley carriage on top rail
  love.graphics.setColor(1.00, 0.58, 0.78, 1.0)
  love.graphics.rectangle("fill", cx - 28, World.RAIL_Y - 14, 56, 22, 9, 9)
  love.graphics.setColor(0.45, 0.24, 0.38, 0.85)
  love.graphics.setLineWidth(2)
  love.graphics.rectangle("line", cx - 28, World.RAIL_Y - 14, 56, 22, 9, 9)
  love.graphics.setColor(1.00, 0.86, 0.38, 1.0)
  love.graphics.circle("fill", cx - 14, World.RAIL_Y - 3, 5)
  love.graphics.circle("fill", cx + 14, World.RAIL_Y - 3, 5)

  ensureSpritesLoaded()
  if clawSheet and clawQuads then
    -- 3-frame illustrated claw sprite: 1 = wide open, 2 = half open, 3 = closed
    local frame = 1
    if openAmt <= 0.25 then
      frame = 3
    elseif openAmt <= 0.70 then
      frame = 2
    end
    local clawScale = 0.64
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.draw(clawSheet, clawQuads[frame], cx, cy - 18, 0, clawScale, clawScale, 80, 12)
  else
    -- Fallback procedural prongs
    local elbowOut = 18 + openAmt * 22
    local elbowDown = 24 - openAmt * 4
    local tipOut = 11 + openAmt * 27
    local tipDown = 54 - openAmt * 6

    for _, side in ipairs({ -1, 1 }) do
      local shoulderX = cx + side * 9
      local shoulderY = cy + 4
      local elbowX = cx + side * elbowOut
      local elbowY = cy + elbowDown
      local tipX = cx + side * tipOut
      local tipY = cy + tipDown

      love.graphics.setColor(0.45, 0.24, 0.38, 0.90)
      love.graphics.setLineWidth(10)
      love.graphics.line(shoulderX, shoulderY, elbowX, elbowY, tipX, tipY)
      love.graphics.setColor(0.98, 0.84, 0.40, 1.0)
      love.graphics.setLineWidth(6)
      love.graphics.line(shoulderX, shoulderY, elbowX, elbowY, tipX, tipY)
      love.graphics.setColor(1.00, 0.56, 0.78, 1.0)
      love.graphics.circle("fill", elbowX, elbowY, 6)
      love.graphics.circle("fill", tipX, tipY, 5.2)
    end

    love.graphics.setColor(1.00, 0.84, 0.36, 1.0)
    love.graphics.circle("fill", cx, cy, 18)
    love.graphics.setColor(0.45, 0.24, 0.38, 0.90)
    love.graphics.setLineWidth(2.4)
    love.graphics.circle("line", cx, cy, 18)
    love.graphics.setColor(1.00, 0.44, 0.72, 1.0)
    drawHeart(cx, cy + 1, 9.5)
  end

  -- Press-A prompt right next to the claw when stopped on top of a plushie (Levels 1-2)
  if not overrideX and state.mode == "playing" and claw.phase == "aim" and claw.lockedTarget then
    local pulse = 1.0 + 0.10 * math.sin(state.time * 7.5)
    local promptX = cx + 56
    if promptX > World.CAB_RIGHT - 28 then
      promptX = cx - 56
    end
    drawAButtonPrompt(promptX, cy + 8, pulse)
  end
end

local function drawCabinet(state)
  -- Cozy, eye-friendly muted plum-lavender room backdrop
  love.graphics.setColor(0.20, 0.14, 0.26, 1.0)
  love.graphics.rectangle("fill", 0, 0, World.W, World.H)

  -- Soft pastel wallpaper stripes
  love.graphics.setColor(0.24, 0.17, 0.31, 0.65)
  for x = 0, World.W, 48 do
    love.graphics.rectangle("fill", x, 0, 24, World.H)
  end

  -- Outer pastel-pink cabinet body (flush square edges, no outer yellow border)
  love.graphics.setColor(0.86, 0.48, 0.68, 1.0)
  love.graphics.rectangle("fill", 0, 0, World.W, World.H)

  -- Cabinet interior: cozy twilight-lavender to dusty-rose vertical gradient
  local bands = 18
  local cabW = World.CAB_RIGHT - World.CAB_LEFT
  local cabH = World.CAB_BOTTOM - World.CAB_TOP
  for i = 0, bands - 1 do
    local f = i / (bands - 1)
    local r = 0.25 + f * 0.14
    local g = 0.17 + f * 0.10
    local b = 0.36 + f * 0.12
    love.graphics.setColor(r, g, b, 1.0)
    love.graphics.rectangle("fill", World.CAB_LEFT, World.CAB_TOP + (i / bands) * cabH, cabW, cabH / bands + 2)
  end

  -- Soft pastel rainbow arc reaching all the way down into the floor platform
  local rbX, rbY = World.W * 0.54, World.FLOOR_Y - 10
  local rbColors = {
    { 1.00, 0.58, 0.76, 0.14 },
    { 1.00, 0.80, 0.54, 0.14 },
    { 1.00, 0.94, 0.62, 0.14 },
    { 0.62, 0.92, 0.80, 0.14 },
    { 0.66, 0.82, 1.00, 0.14 },
  }
  love.graphics.setLineWidth(14)
  for i, col in ipairs(rbColors) do
    love.graphics.setColor(col)
    love.graphics.arc("line", "open", rbX, rbY, 218 - (i - 1) * 14, math.pi, math.pi * 2)
  end

  -- Seamless, fluffy clouds drifting smoothly across the cabinet (clipped to cabinet interior)
  local function drawCloud(cx, cy, sc)
    -- Soft shadow underside (opaque so circles never show Venn-diagram seams)
    love.graphics.setColor(0.39, 0.28, 0.51, 1.0)
    love.graphics.circle("fill", cx - 30 * sc, cy + 8 * sc, 21 * sc)
    love.graphics.circle("fill", cx - 8 * sc, cy - 3 * sc, 27 * sc)
    love.graphics.circle("fill", cx + 18 * sc, cy + 1 * sc, 24 * sc)
    love.graphics.circle("fill", cx + 36 * sc, cy + 9 * sc, 18 * sc)
    love.graphics.rectangle("fill", cx - 32 * sc, cy + 8 * sc, 68 * sc, 20 * sc, 10 * sc, 10 * sc)
    -- Soft pastel highlight puffs on top
    love.graphics.setColor(0.46, 0.35, 0.59, 1.0)
    love.graphics.circle("fill", cx - 28 * sc, cy + 5 * sc, 18 * sc)
    love.graphics.circle("fill", cx - 8 * sc, cy - 6 * sc, 24 * sc)
    love.graphics.circle("fill", cx + 17 * sc, cy - 2 * sc, 21 * sc)
    love.graphics.circle("fill", cx + 34 * sc, cy + 6 * sc, 15 * sc)
    love.graphics.rectangle("fill", cx - 28 * sc, cy + 6 * sc, 62 * sc, 16 * sc, 8 * sc, 8 * sc)
  end
  love.graphics.setScissor(World.CAB_LEFT, World.CAB_TOP, cabW, cabH)
  local span = cabW + 180
  local c1x = World.CAB_LEFT - 90 + ((state.time * 10 + 120) % span)
  local c2x = World.CAB_LEFT - 90 + ((state.time * 7 + 440) % span)
  local c3x = World.CAB_LEFT - 90 + ((state.time * 13 + 270) % span)
  drawCloud(c1x, 178, 0.95)
  drawCloud(c2x, 148, 1.05)
  drawCloud(c3x, 252, 0.80)
  love.graphics.setScissor()

  -- Twinkling ambient stars inside the cabinet back wall
  for i = 1, 13 do
    local sx = World.CAB_LEFT + 38 + (i - 1) * 46
    local sy = World.CAB_TOP + 62 + ((i * 43) % 190)
    local tw = 0.45 + 0.55 * math.sin(state.time * 2.4 + i)
    love.graphics.setColor(1.00, 0.94, 0.70, 0.45 * tw)
    drawStar(sx, sy, 4.2 + (i % 2) * 1.6, state.time * 0.35 + i)
  end

  -- Chunky, cozy 3D plush prize platform across the bottom
  love.graphics.setColor(0.42, 0.28, 0.54, 1.0)
  love.graphics.rectangle("fill", World.CAB_LEFT + 4, World.FLOOR_Y - 18,
    cabW - 8, World.CAB_BOTTOM - World.FLOOR_Y + 14, 10, 10)
  love.graphics.setColor(0.66, 0.48, 0.78, 1.0)
  love.graphics.rectangle("fill", World.CAB_LEFT + 4, World.FLOOR_Y - 22,
    cabW - 8, 14, 7, 7)
  love.graphics.setColor(0.80, 0.64, 0.90, 0.65)
  love.graphics.rectangle("fill", World.CAB_LEFT + 12, World.FLOOR_Y - 19,
    cabW - 24, 5, 3, 3)

  -- Prize chute back wall & dark open top mouth on the left (front panel + heart drawn after falling items)
  love.graphics.setColor(0.16, 0.10, 0.24, 1.0)
  love.graphics.rectangle("fill", World.CAB_LEFT + 8, World.CHUTE_TOP_Y, 84, World.CAB_BOTTOM - World.CHUTE_TOP_Y - 4, 10, 10)
  love.graphics.setColor(0.10, 0.06, 0.16, 0.95)
  love.graphics.ellipse("fill", World.CHUTE_X, World.CHUTE_TOP_Y + 10, 38, 9)

  -- Top metal rail with mounting brackets & metallic sheen
  love.graphics.setColor(0.62, 0.42, 0.18, 1.0)
  love.graphics.rectangle("fill", World.CAB_LEFT + 4, World.RAIL_Y - 9, 12, 18, 4, 4)
  love.graphics.rectangle("fill", World.CAB_RIGHT - 16, World.RAIL_Y - 9, 12, 18, 4, 4)
  love.graphics.setColor(0.94, 0.80, 0.44, 1.0)
  love.graphics.rectangle("fill", World.CAB_LEFT + 12, World.RAIL_Y - 5, cabW - 24, 10, 5, 5)
  love.graphics.setColor(1.00, 0.94, 0.74, 0.70)
  love.graphics.rectangle("fill", World.CAB_LEFT + 16, World.RAIL_Y - 3, cabW - 32, 3, 2, 2)

  -- Seamless scalloped pastel pink & gold canopy trim hanging over the top of the glass
  local scallopCount = 14
  local scW = cabW / scallopCount
  local scR = scW * 0.52
  for i = 0, scallopCount - 1 do
    local sx = World.CAB_LEFT + (i + 0.5) * scW
    love.graphics.setColor(0.86, 0.48, 0.68, 1.0)
    love.graphics.circle("fill", sx, World.CAB_TOP, scR)
    love.graphics.setColor(1.00, 0.86, 0.46, 0.95)
    love.graphics.setLineWidth(2.2)
    love.graphics.arc("line", "open", sx, World.CAB_TOP, scR, 0.10 * math.pi, 0.90 * math.pi)
  end
  -- Same pink canopy bar seamlessly covering above the scallops
  love.graphics.setColor(0.86, 0.48, 0.68, 1.0)
  love.graphics.rectangle("fill", 0, 0, World.W, World.CAB_TOP + 2)

  -- Fairy-light string + twinkling pastel bulbs along the top canopy
  love.graphics.setColor(0.55, 0.32, 0.44, 0.70)
  love.graphics.setLineWidth(1.6)
  for i = 0, 10 do
    local x1 = 152 + i * 32
    local x2 = 152 + (i + 1) * 32
    local y1 = 20 + math.sin(i * 0.8) * 3
    local y2 = 20 + math.sin((i + 1) * 0.8) * 3
    love.graphics.line(x1, y1, x2, y2)
  end
  for i = 0, 11 do
    local lx = 152 + i * 32
    local ly = 20 + math.sin(i * 0.8) * 3
    local glow = 0.65 + 0.35 * math.sin(state.time * 4 + i * 0.9)
    local isPink = (i % 2 == 0)
    love.graphics.setColor(1.00, isPink and 0.62 or 0.90, isPink and 0.84 or 0.48, 0.35 * glow)
    love.graphics.circle("fill", lx, ly, 9.5)
    love.graphics.setColor(1.00, isPink and 0.74 or 0.95, isPink and 0.90 or 0.62, glow)
    love.graphics.circle("fill", lx, ly, 4.5)
  end

  -- Subtle diagonal glass reflection
  love.graphics.setColor(1, 1, 1, 0.05)
  love.graphics.polygon("fill",
    World.CAB_LEFT + 20, World.CAB_TOP + 10,
    World.CAB_LEFT + 90, World.CAB_TOP + 10,
    World.CAB_LEFT + 35, World.CAB_BOTTOM - 20,
    World.CAB_LEFT + 8, World.CAB_BOTTOM - 20
  )
end

local function drawHUD(state)
  -- Plushie progress hearts in top-left canopy bar
  local startX = 28
  local y = 21
  for i = 1, state.targetCount do
    local hx = startX + (i - 1) * 24
    if i <= state.collectedCount then
      love.graphics.setColor(1.00, 0.92, 0.46, 1.0)
      drawHeart(hx, y, 9.5)
      love.graphics.setColor(1.00, 1.00, 0.82, 0.95)
      drawStar(hx + 6, y - 6, 3.8, state.time * 2 + i)
    else
      love.graphics.setColor(0.45, 0.24, 0.38, 0.72)
      drawHeart(hx, y, 9.5)
    end
  end

  -- Crown level badge in top-right canopy bar
  local bx = World.W - 56
  love.graphics.setColor(0.32, 0.20, 0.42, 0.92)
  love.graphics.rectangle("fill", bx - 26, 7, 66, 28, 13, 13)
  drawCrown(bx - 8, 21, 8)
  love.graphics.setColor(1.00, 0.94, 0.72, 1.0)
  love.graphics.print(tostring(state.level), bx + 12, 14)
end

local function drawParticles(state)
  for _, p in ipairs(state.particles) do
    local alpha = math.max(0, 1 - p.life / p.maxLife)
    love.graphics.setColor(p.color[1], p.color[2], p.color[3], alpha)
    if p.kind == "heart" then
      drawHeart(p.x, p.y, p.size)
    else
      drawStar(p.x, p.y, p.size, p.rot)
    end
  end
end

function Draw.render(state)
  drawCabinet(state)

  if state.mode == "intro" then
    -- Lively wordless intro: claw glides across the rail, playfully opening & closing
    -- while plushies bounce in a cheerful wave with sparkling rainbow stars!
    local t = state.introTimer
    local introClawX = 320 + math.sin(t * 2.1) * 165
    local introClawY = World.RAIL_Y + 52 + math.sin(t * 3.4) * 24
    local introOpen = 0.5 + 0.5 * math.sin(t * 5.2)

    -- Show all 10 plushies in two cheerful staggered rows!
    local backRow = { "unicorn", "kitten", "doll", "butterfly", "cupcake" }
    local frontRow = { "bunny", "bear", "puppy", "mermaid", "panda" }
    for i, kind in ipairs(backRow) do
      local sx = 126 + (i - 1) * 102
      local wave = math.max(0, math.sin(t * 4.5 - i * 0.65))
      local hop = wave * 28
      local wiggle = math.sin(t * 5 + i) * 0.08
      drawPlushie(kind, sx, World.FLOOR_Y - 94 - hop, 0.96, wiggle, true, state.time, i * 1.1)
    end
    for i, kind in ipairs(frontRow) do
      local sx = 166 + (i - 1) * 96
      local wave = math.max(0, math.sin(t * 4.5 - (i + 0.5) * 0.65))
      local hop = wave * 32
      local wiggle = math.sin(t * 5 + i + 2) * 0.08
      love.graphics.setColor(0.16, 0.08, 0.22, 0.24)
      love.graphics.ellipse("fill", sx, World.FLOOR_Y + 4, 26, 6)
      drawPlushie(kind, sx, World.FLOOR_Y - 38 - hop, 1.08, wiggle, true, state.time, i * 1.4)
    end

    drawClaw(state, introClawX, introClawY, introOpen)

    -- Sparkling star trail around the gliding claw
    for i = 1, 8 do
      local sx = introClawX + math.cos(t * 3.5 + i * 0.8) * (46 + (i % 3) * 14)
      local sy = introClawY + 24 + math.sin(t * 4.2 + i * 1.1) * 32
      love.graphics.setColor(1.00, 0.92, 0.56, 0.85)
      drawStar(sx, sy, 5.5 + math.sin(t * 6 + i) * 2, t * 2 + i)
    end
    return
  end

  if state.mode == "win" then
    -- Wordless celebration: all collected plushies bounce & dance in a confetti shower!
    local n = math.max(1, #state.collectedPlushies)
    for i, kind in ipairs(state.collectedPlushies) do
      local spacing = math.min(92, 380 / n)
      local sx = World.W * 0.5 + (i - (n + 1) * 0.5) * spacing
      local hop = math.abs(math.sin(state.winTimer * 6.5 + i * 0.8)) * 42
      local wiggle = math.sin(state.winTimer * 8 + i) * 0.14
      drawPlushie(kind, sx, 310 - hop, 1.35, wiggle, true, state.time, i * 1.1)
    end

    for _, c in ipairs(state.confetti) do
      love.graphics.setColor(c.color)
      if c.shape == "star" then
        drawStar(c.x, c.y, c.size, c.rot)
      else
        love.graphics.push()
        love.graphics.translate(c.x, c.y)
        love.graphics.rotate(c.rot)
        love.graphics.ellipse("fill", 0, 0, c.size, c.size * 0.55)
        love.graphics.pop()
      end
    end

    drawHUD(state)
    return
  end

  -- Draw falling items behind the chute front rim so they visibly drop INTO the chute
  for _, item in ipairs(state.items) do
    if item.state == "falling" then
      if item.isPlushie then
        drawPlushie(item.kind, item.x, item.y, 1.15, item.rot, true, state.time, item.bobPhase)
      else
        drawFiller(item.kind, item.x, item.y, item.rot)
      end
    end
  end

  -- Front panel of the prize chute (drawn after falling items so plushies visibly drop inside!)
  love.graphics.setColor(0.28, 0.18, 0.38, 1.0)
  love.graphics.rectangle("fill", World.CAB_LEFT + 8, World.CHUTE_TOP_Y + 20, 84, World.CAB_BOTTOM - World.CHUTE_TOP_Y - 24, 10, 10)
  love.graphics.setColor(1.00, 0.84, 0.42, 0.95)
  love.graphics.setLineWidth(3)
  love.graphics.rectangle("line", World.CAB_LEFT + 8, World.CHUTE_TOP_Y, 84, World.CAB_BOTTOM - World.CHUTE_TOP_Y - 4, 10, 10)
  love.graphics.line(World.CAB_LEFT + 10, World.CHUTE_TOP_Y + 20, World.CAB_LEFT + 90, World.CHUTE_TOP_Y + 20)
  -- Single glossy heart emblem on the chute front
  love.graphics.setColor(1.00, 0.52, 0.76, 1.0)
  drawHeart(World.CHUTE_X, World.CHUTE_TOP_Y + 76, 17)
  love.graphics.setColor(1, 1, 1, 0.55)
  love.graphics.circle("fill", World.CHUTE_X - 6, World.CHUTE_TOP_Y + 70, 3.2)

  -- Playing mode: draw items on the floor
  for _, item in ipairs(state.items) do
    if item.state == "floor" then
      local bob = math.sin(state.time * 3.0 + item.bobPhase) * 2.5
      if item.isPlushie then
        -- Centered soft shadow directly beneath the plushie
        love.graphics.setColor(0.16, 0.08, 0.22, 0.24)
        love.graphics.ellipse("fill", item.x, World.FLOOR_Y + 4, 26, 6)
        drawPlushie(item.kind, item.x, item.y + bob, 1.15, item.rot, false, state.time, item.bobPhase)
      else
        drawFiller(item.kind, item.x, item.y + bob, item.rot)
      end
    end
  end

  -- Draw claw and any currently grabbed item
  if state.claw.grabbed then
    local g = state.claw.grabbed
    if g.isPlushie then
      drawPlushie(g.kind, g.x, g.y, 1.15, math.sin(state.time * 9) * 0.09, true, state.time, g.bobPhase)
    else
      drawFiller(g.kind, g.x, g.y, state.time * 2)
    end
  end
  drawClaw(state)

  drawParticles(state)
  drawHUD(state)
end

return Draw
