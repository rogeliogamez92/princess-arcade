-- draw.lua: Storybook-quality pastel backyard hedge maze, crowned puppy, kibble, running steaks & drumsticks

local World = require("world")

local Draw = {}

local FLOWER_COLORS = {
  { 1.00, 0.64, 0.78 }, -- pastel rose
  { 1.00, 0.88, 0.44 }, -- buttercup gold
  { 0.80, 0.70, 1.00 }, -- soft lavender
  { 0.68, 0.90, 1.00 }, -- baby sky blue
}

-- Soft dark-plum storybook outline color
local OUTLINE = { 0.28, 0.16, 0.22 }

-- Lazy-loaded 4x3 Yorkie sprite sheet (128x128 cells: Row 1=idle, Row 2=run, Row 3=chomp/hop)
local puppySheet = nil
local puppyQuads = nil

local function ensurePuppySprite()
  if puppySheet ~= nil then return puppySheet ~= false end
  if love.filesystem.getInfo("assets/puppy_sheet.png") then
    puppySheet = love.graphics.newImage("assets/puppy_sheet.png")
    puppySheet:setFilter("linear", "linear")
    local sw, sh = puppySheet:getDimensions()
    puppyQuads = {}
    for row = 1, 3 do
      puppyQuads[row] = {}
      for col = 1, 4 do
        puppyQuads[row][col] = love.graphics.newQuad((col - 1) * 128, (row - 1) * 128, 128, 128, sw, sh)
      end
    end
    return true
  end
  puppySheet = false
  return false
end

local function drawHeart(x, y, size)
  love.graphics.push()
  love.graphics.translate(x, y)
  local r = size * 0.48
  love.graphics.circle("fill", -r * 0.72, -r * 0.25, r)
  love.graphics.circle("fill",  r * 0.72, -r * 0.25, r)
  love.graphics.polygon("fill",
    -r * 1.62, -r * 0.02,
     r * 1.62, -r * 0.02,
     0,         r * 1.65)
  love.graphics.pop()
end

local function drawSparkle(x, y, size, rot)
  -- Two overlapping convex diamonds so LÖVE2D renders a crisp, symmetrical 4-point star
  love.graphics.push()
  love.graphics.translate(x, y)
  love.graphics.rotate(rot or 0)
  local w = size * 0.28
  love.graphics.polygon("fill", 0, -size,  w, 0,  0, size, -w, 0)
  love.graphics.polygon("fill", -size, 0,  0, -w,  size, 0,  0, w)
  love.graphics.pop()
end

local function drawPawPrint(x, y, scale)
  love.graphics.push()
  love.graphics.translate(x, y)
  love.graphics.scale(scale or 1, scale or 1)
  love.graphics.ellipse("fill", 0, 2, 5.2, 4.2)
  love.graphics.circle("fill", -5.2, -3.2, 2.2)
  love.graphics.circle("fill", -1.8, -5.2, 2.3)
  love.graphics.circle("fill",  1.8, -5.2, 2.3)
  love.graphics.circle("fill",  5.2, -3.2, 2.2)
  love.graphics.pop()
end

local function drawBone(x, y, scale, rot)
  love.graphics.push()
  love.graphics.translate(x, y)
  love.graphics.rotate(rot or 0)
  love.graphics.scale(scale or 1, scale or 1)
  -- Storybook plum outline
  love.graphics.setColor(OUTLINE[1], OUTLINE[2], OUTLINE[3])
  love.graphics.rectangle("fill", -9.5, -4.4, 19, 8.8, 3.5, 3.5)
  love.graphics.circle("fill", -9.5, -4.2, 5.0)
  love.graphics.circle("fill", -9.5,  4.2, 5.0)
  love.graphics.circle("fill",  9.5, -4.2, 5.0)
  love.graphics.circle("fill",  9.5,  4.2, 5.0)
  -- Warm golden-baked biscuit crust
  love.graphics.setColor(0.92, 0.78, 0.56)
  love.graphics.rectangle("fill", -8.2, -3.2, 16.4, 6.4, 2.5, 2.5)
  love.graphics.circle("fill", -8.8, -3.6, 3.7)
  love.graphics.circle("fill", -8.8,  3.6, 3.7)
  love.graphics.circle("fill",  8.8, -3.6, 3.7)
  love.graphics.circle("fill",  8.8,  3.6, 3.7)
  -- Creamy sunlit highlight
  love.graphics.setColor(1.0, 0.96, 0.86)
  love.graphics.rectangle("fill", -7.2, -2.4, 14.4, 3.2, 1.5, 1.5)
  love.graphics.circle("fill", -8.8, -3.8, 2.1)
  love.graphics.circle("fill",  8.8, -3.8, 2.1)
  love.graphics.pop()
end

local function drawCrown(x, y, scale, rot)
  love.graphics.push()
  love.graphics.translate(x, y)
  love.graphics.rotate(rot or 0)
  love.graphics.scale(scale or 1, scale or 1)
  -- Outline
  love.graphics.setColor(OUTLINE[1], OUTLINE[2], OUTLINE[3])
  love.graphics.polygon("fill", -11, 5.5, -13, -6.5, -4.5, -1.5, 0, -10, 4.5, -1.5, 13, -6.5, 11, 5.5)
  -- Rich gold base
  love.graphics.setColor(0.96, 0.74, 0.22)
  love.graphics.polygon("fill", -9.2, 4, -10.8, -4.8, -4.2, -0.2, 0, -7.8, 4.2, -0.2, 10.8, -4.8, 9.2, 4)
  -- Bright sunlit gold highlight
  love.graphics.setColor(1.0, 0.90, 0.44)
  love.graphics.polygon("fill", -7.5, 1.5, -8.5, -3.5, -3.8, -0.5, 0, -6.5, 3.8, -0.5, 8.5, -3.5, 7.5, 1.5)
  -- Little crown pearls on tips
  love.graphics.setColor(1.0, 0.96, 0.78)
  love.graphics.circle("fill", -11, -6.2, 1.6)
  love.graphics.circle("fill",   0, -9.2, 1.9)
  love.graphics.circle("fill",  11, -6.2, 1.6)
  -- Center pink heart-gem + tiny side gems
  love.graphics.setColor(1.0, 0.44, 0.68)
  love.graphics.circle("fill", 0, 0.6, 2.4)
  love.graphics.setColor(0.62, 0.88, 1.0)
  love.graphics.circle("fill", -5.2, 1.4, 1.5)
  love.graphics.circle("fill",  5.2, 1.4, 1.5)
  -- Gem gloss
  love.graphics.setColor(1, 1, 1, 0.85)
  love.graphics.circle("fill", -0.7, -0.2, 0.8)
  love.graphics.pop()
end

local function drawFluffyPuff(x, y, rx, ry, col, outlineCol)
  if outlineCol then
    love.graphics.setColor(outlineCol[1], outlineCol[2], outlineCol[3])
    love.graphics.ellipse("fill", x, y, rx + 1.4, ry + 1.4)
  end
  love.graphics.setColor(col[1], col[2], col[3], col[4] or 1)
  love.graphics.ellipse("fill", x, y, rx, ry)
end

local function drawYorkieEar(x, y, side, wiggle)
  -- Clean, pointy Yorkie terrier ear (slightly larger & proud!)
  love.graphics.push()
  love.graphics.translate(x, y)
  love.graphics.rotate(side * 0.34 + wiggle)
  -- Outer plum outline
  love.graphics.setColor(OUTLINE[1], OUTLINE[2], OUTLINE[3])
  love.graphics.polygon("fill", -6.2, 2.8,  -3.4, -5.4,  0, -12.6,  3.4, -5.4,  6.2, 2.8,  0, 5.0)
  -- Dark charcoal outer ear fur
  love.graphics.setColor(0.22, 0.20, 0.22)
  love.graphics.polygon("fill", -4.6, 2.2,  -2.4, -4.6,  0, -10.4,  2.4, -4.6,  4.6, 2.2,  0, 3.8)
  -- Warm soft tan-brown inner ear
  love.graphics.setColor(0.56, 0.44, 0.38)
  love.graphics.polygon("fill", -2.5, 1.6,  -1.2, -3.0,  0, -6.8,  1.2, -3.0,  2.5, 1.6,  0, 2.6)
  love.graphics.pop()
end

local function drawPuppy(x, y, scale, facing, walkPhase, tailPhase, chompTimer, hopTimer, zoomiesTimer, time, isMoving)
  local hopOffset = 0
  if hopTimer and hopTimer > 0 then
    local p = hopTimer / 0.36
    hopOffset = -math.sin(p * math.pi) * 20
  end

  if ensurePuppySprite() then
    love.graphics.push()
    love.graphics.translate(x, y + hopOffset)

    -- Subtle sparkle ring only during active zoomies boost
    if zoomiesTimer and zoomiesTimer > 0 then
      local pulse = 1 + math.sin((time or 0) * 10) * 0.08
      love.graphics.setColor(1.0, 0.90, 0.48, 0.30)
      love.graphics.setLineWidth(2.6)
      love.graphics.circle("line", 0, -2, 26 * (scale or 1) * pulse)
      love.graphics.setLineWidth(1)
    end

    -- Soft ground shadow
    love.graphics.setColor(0.16, 0.20, 0.18, 0.26)
    love.graphics.ellipse("fill", 0, 18 * (scale or 1) - hopOffset * 0.45, 18 * (scale or 1), 6 * (scale or 1))

    -- Pick animation (row, frame) + lively trot/intro bounce & squash-and-stretch
    local row, frame = 1, 1
    local trotBob = 0
    local tilt = 0
    local sxMul, syMul = 1, 1

    if hopTimer and hopTimer > 0 then
      row = 3
      local p = 1 - (hopTimer / 0.36)
      frame = math.max(1, math.min(4, math.floor(p * 4) + 1))
      tilt = -0.08 * math.sin(p * math.pi)
    elseif isMoving then
      -- True 4-beat lively puppy bound/trot combining gathered, reaching, mid-hop, and landing poses!
      local trotSeq = {
        { 1, 1 }, -- gathered paws
        { 2, 1 }, -- reaching forward
        { 3, 2 }, -- bouncy mid-stride hop
        { 2, 3 }, -- landing stride
      }
      local beat = (math.floor((walkPhase or 0) * 0.85) % 4) + 1
      row, frame = trotSeq[beat][1], trotSeq[beat][2]
      trotBob = -math.abs(math.sin(walkPhase or 0)) * 7.5
      tilt = math.sin(walkPhase or 0) * 0.08
      local sq = math.sin((walkPhase or 0) * 2) * 0.045
      sxMul = 1 + sq
      syMul = 1 - sq
    else
      -- Gentle, lively idle breathing & happy ear/tail bounce
      row = 1
      frame = (math.floor((time or 0) * 5) % 4) + 1
      local breath = math.sin((time or 0) * 4.5)
      sxMul = 1 + breath * 0.025
      syMul = 1 - breath * 0.025
      tilt = math.sin((time or 0) * 2.5) * 0.03
    end

    -- Base draw scale: 128px cell -> ~55px at scale=1.0, ~78px at scale=1.42, ~150px on intro/win
    local s = 0.43 * (scale or 1)
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.draw(
      puppySheet,
      puppyQuads[row][frame],
      0,
      22 * (scale or 1) + trotBob,
      tilt * (facing or 1),
      (facing or 1) * s * sxMul,
      s * syMul,
      64,
      122
    )
    love.graphics.pop()
    return
  end

  -- Fallback procedural Yorkie if sprite sheet is missing
  love.graphics.push()
  local walkBob = math.abs(math.sin(walkPhase or 0)) * 2.8
  love.graphics.translate(x, y + hopOffset - walkBob)
  love.graphics.scale((facing or 1) * (scale or 1), scale or 1)

  -- Subtle sparkle ring only during active zoomies boost
  if zoomiesTimer and zoomiesTimer > 0 then
    local pulse = 1 + math.sin((time or 0) * 10) * 0.08
    love.graphics.setColor(1.0, 0.90, 0.48, 0.24)
    love.graphics.setLineWidth(2.4)
    love.graphics.circle("line", 0, -2, 24 * pulse)
    love.graphics.setLineWidth(1)
  end

  -- Soft ground shadow
  love.graphics.setColor(0.16, 0.20, 0.18, 0.24)
  love.graphics.ellipse("fill", 0, 17 - hopOffset * 0.45, 13.5, 4.5)

  -- Pointy, curved-up fluffy Yorkie tail (dark charcoal base + pointy white plume tip!)
  local wag = math.sin(tailPhase or 0) * 0.38
  love.graphics.push()
  love.graphics.translate(-9.5, 2.8)
  love.graphics.rotate(-0.35 + wag)
  -- Outer plum outline of curved pointy tail
  love.graphics.setColor(OUTLINE[1], OUTLINE[2], OUTLINE[3])
  love.graphics.polygon("fill", 0.5, 2.5,  -4.8, 1.2,  -9.2, -3.5,  -11.2, -10.2,  -5.6, -6.2,  -1.2, -1.8)
  -- Dark charcoal tail base
  love.graphics.setColor(0.24, 0.22, 0.24)
  love.graphics.polygon("fill", -0.2, 1.5,  -4.2, 0.5,  -6.6, -2.8,  -3.6, -3.6,  -0.8, -1.2)
  -- Pointy fluffy white plume tip
  love.graphics.setColor(0.98, 0.98, 0.96)
  love.graphics.polygon("fill", -4.4, -0.4,  -8.0, -3.2,  -9.8, -8.6,  -5.4, -5.4,  -3.2, -2.4)
  love.graphics.pop()

  -- Cute tapered fluffy legs & rounded paws (back pair)
  local pawSwing = math.sin(walkPhase or 0) * 3.8
  local function drawLeg(lx, ly, swing, shade)
    love.graphics.push()
    love.graphics.translate(lx, ly)
    love.graphics.rotate(swing * 0.07)
    love.graphics.setColor(OUTLINE[1], OUTLINE[2], OUTLINE[3])
    love.graphics.ellipse("fill", 0, 5.0, 3.3, 6.2)
    love.graphics.ellipse("fill", 1.0, 10.2, 3.6, 2.4)
    love.graphics.setColor(shade, shade, shade - 0.02)
    love.graphics.ellipse("fill", 0, 4.8, 2.1, 5.0)
    love.graphics.ellipse("fill", 1.0, 10.1, 2.5, 1.5)
    love.graphics.pop()
  end

  drawLeg(-7.5, 6.2,  pawSwing, 0.88)
  drawLeg( 3.5, 6.2, -pawSwing, 0.88)

  -- Slim fluffy white body
  love.graphics.setColor(OUTLINE[1], OUTLINE[2], OUTLINE[3])
  love.graphics.ellipse("fill", -1.5, 5.2, 11.2, 7.6)
  love.graphics.circle("fill", 5.5, 4.0, 6.6)
  love.graphics.setColor(0.95, 0.95, 0.93)
  love.graphics.ellipse("fill", -1.5, 5.4, 9.8, 6.3)
  love.graphics.setColor(0.99, 0.99, 0.98)
  love.graphics.circle("fill", 5.8, 3.6, 5.4)
  love.graphics.circle("fill", 8.2, 5.2, 3.6)

  -- Purple plaid harness hugging the slim torso + perky purple bow
  love.graphics.setColor(OUTLINE[1], OUTLINE[2], OUTLINE[3])
  love.graphics.ellipse("fill", -1.0, 4.8, 6.8, 7.2)
  love.graphics.setColor(0.38, 0.28, 0.56)
  love.graphics.ellipse("fill", -1.0, 4.8, 5.6, 6.0)
  love.graphics.setColor(0.62, 0.50, 0.84, 0.80)
  love.graphics.rectangle("fill", -6.0, 3.6, 10.0, 1.8)
  love.graphics.rectangle("fill", -2.2, -0.5, 1.8, 10.6)
  love.graphics.setColor(0.24, 0.18, 0.36, 0.55)
  love.graphics.rectangle("fill", -5.5, 6.2, 9.0, 1.1)

  -- Perky purple bow on back of harness
  love.graphics.push()
  love.graphics.translate(-6.2, -1.2)
  love.graphics.rotate(-0.28)
  drawFluffyPuff(-2.8, -1.4, 3.6, 2.3, { 0.54, 0.38, 0.78 }, OUTLINE)
  drawFluffyPuff( 2.8, -1.4, 3.6, 2.3, { 0.54, 0.38, 0.78 }, OUTLINE)
  drawFluffyPuff( 0.0, -1.4, 1.8, 1.6, { 0.74, 0.60, 0.94 }, OUTLINE)
  love.graphics.pop()

  -- Front pair of fluffy white legs
  drawLeg(-5.2, 6.8, -pawSwing, 0.98)
  drawLeg( 5.8, 6.8,  pawSwing, 0.98)

  -- === YORKIE HEAD (soft tapered ears + fluffy rounded puppy-cut Yorkie mustache!) ===
  local hx, hy = 5.2, -7.0
  local earWiggle = math.sin((walkPhase or 0) * 1.1) * 0.07

  -- Pointy Yorkie ears angled outward
  drawYorkieEar(hx + 6.8, hy - 5.6,  1,  earWiggle)
  drawYorkieEar(hx - 7.0, hy - 5.4, -1, -earWiggle)

  -- Clean, gentle Yorkie head outline (no puffed chipmunk cheeks!)
  love.graphics.setColor(OUTLINE[1], OUTLINE[2], OUTLINE[3])
  love.graphics.ellipse("fill", hx, hy, 11.4, 10.2)
  love.graphics.ellipse("fill", hx + 0.4, hy + 4.4, 9.2, 5.6)

  -- Soft charcoal-gray Yorkie eye mask & upper head
  love.graphics.setColor(0.30, 0.28, 0.32)
  love.graphics.ellipse("fill", hx, hy - 0.6, 10.0, 8.6)

  -- Softly blended silver-white fluffy forehead tufts
  love.graphics.setColor(0.72, 0.72, 0.74)
  love.graphics.ellipse("fill", hx, hy - 5.6, 7.0, 3.6)
  love.graphics.setColor(0.92, 0.92, 0.91)
  love.graphics.circle("fill", hx - 2.6, hy - 6.6, 2.7)
  love.graphics.circle("fill", hx + 0.2, hy - 7.2, 2.9)
  love.graphics.circle("fill", hx + 2.8, hy - 6.6, 2.6)

  -- Neat, soft cream & golden-tan Yorkie mustache & chin beard (tucked cleanly into face!)
  love.graphics.setColor(0.84, 0.68, 0.48)
  love.graphics.ellipse("fill", hx + 0.4, hy + 4.4, 8.2, 4.6)

  love.graphics.setColor(0.98, 0.95, 0.88)
  love.graphics.ellipse("fill", hx - 2.8, hy + 3.4, 4.4, 2.8)
  love.graphics.ellipse("fill", hx + 3.8, hy + 3.4, 4.2, 2.8)
  love.graphics.ellipse("fill", hx + 0.5, hy + 4.8, 5.4, 3.2)

  -- Both big, warm, expressive dark Yorkie eyes
  love.graphics.setColor(0.10, 0.06, 0.08)
  love.graphics.circle("fill", hx - 3.6, hy - 1.2, 2.5)
  love.graphics.circle("fill", hx + 5.0, hy - 1.2, 2.4)
  love.graphics.setColor(1, 1, 1)
  love.graphics.circle("fill", hx - 2.8, hy - 1.9, 1.0)
  love.graphics.circle("fill", hx + 5.8, hy - 1.9, 0.95)
  love.graphics.circle("fill", hx - 4.2, hy - 0.6, 0.45)
  love.graphics.circle("fill", hx + 4.4, hy - 0.6, 0.42)

  -- Happy open pink puppy smile & tongue
  if chompTimer and chompTimer > 0 then
    love.graphics.setColor(0.76, 0.22, 0.34)
    love.graphics.ellipse("fill", hx + 0.8, hy + 5.2, 3.0, 2.4)
    love.graphics.setColor(1.0, 0.56, 0.68)
    love.graphics.ellipse("fill", hx + 0.8, hy + 6.2, 2.1, 1.4)
  else
    love.graphics.setColor(0.68, 0.22, 0.34)
    love.graphics.arc("fill", "pie", hx + 0.8, hy + 3.9, 2.6, 0.05, math.pi - 0.05)
    love.graphics.setColor(1.0, 0.58, 0.70)
    love.graphics.ellipse("fill", hx + 0.8, hy + 5.4, 1.7, 1.1)
  end

  -- Distinct, cute drooping Yorkie mustache ("stache") sweeping out under the nose!
  -- Subtle tan underside shadow so the mustache pops clearly against the cream chin
  love.graphics.setColor(0.74, 0.56, 0.38)
  love.graphics.ellipse("fill", hx - 3.6, hy + 3.8, 4.4, 1.9)
  love.graphics.ellipse("fill", hx + 5.2, hy + 3.8, 4.4, 1.9)
  -- Fluffy cream-white mustache tufts curving out left & right
  love.graphics.setColor(1.0, 0.98, 0.92)
  love.graphics.polygon("fill", hx + 0.4, hy + 1.8,  hx - 5.2, hy + 2.2,  hx - 8.4, hy + 4.4,  hx - 3.2, hy + 4.2)
  love.graphics.polygon("fill", hx + 1.2, hy + 1.8,  hx + 6.8, hy + 2.2,  hx + 10.0, hy + 4.4, hx + 4.8, hy + 4.2)

  -- Glossy black button nose right on top of the mustache center
  love.graphics.setColor(0.08, 0.06, 0.08)
  love.graphics.ellipse("fill", hx + 0.8, hy + 1.6, 2.4, 1.8)
  love.graphics.setColor(1, 1, 1, 0.85)
  love.graphics.circle("fill", hx + 0.2, hy + 1.0, 0.7)

  -- Tiny gleaming golden crown nestled neatly BETWEEN the Yorkie ears
  drawCrown(hx, hy - 11.4, 0.50, 0)

  love.graphics.pop()
end

local function drawRunningTreat(x, y, kind, legPhase, facing, scale, isMoving)
  love.graphics.push()
  local moving = (isMoving == nil) or isMoving
  local bob = moving and (math.abs(math.sin(legPhase or 0)) * 3.5) or (math.sin(legPhase or 0) * 1.8)
  local tilt = moving and (math.sin(legPhase or 0) * 0.08) or (math.sin(legPhase or 0) * 0.04)
  love.graphics.translate(x, y - bob)
  love.graphics.scale((facing or 1) * (scale or 1), scale or 1)
  love.graphics.rotate(tilt)

  -- Soft ground shadow
  love.graphics.setColor(0.16, 0.20, 0.18, 0.24)
  love.graphics.ellipse("fill", 0, 15, 13, 4.8)

  -- Tiny cartoon legs & sneakers (only swing when moving!)
  local legA = moving and (math.sin(legPhase or 0) * 6.0) or 0
  local legB = -legA
  love.graphics.setLineWidth(2.6)
  love.graphics.setColor(OUTLINE[1], OUTLINE[2], OUTLINE[3])
  love.graphics.line(-4, 7, -4 + legA, 14)
  love.graphics.line( 4, 7,  4 + legB, 14)
  love.graphics.setColor(OUTLINE[1], OUTLINE[2], OUTLINE[3])
  love.graphics.ellipse("fill", -2.5 + legA, 14.5, 4.2, 2.6)
  love.graphics.ellipse("fill",  5.5 + legB, 14.5, 4.2, 2.6)
  love.graphics.setColor(1.0, 0.80, 0.36)
  love.graphics.ellipse("fill", -2.5 + legA, 14.3, 3.0, 1.7)
  love.graphics.ellipse("fill",  5.5 + legB, 14.3, 3.0, 1.7)
  love.graphics.setLineWidth(1)

  if kind == "drumstick" then
    -- Clean classic cartoon chicken drumstick (angled slightly upward for unmistakable silhouette)
    love.graphics.push()
    love.graphics.rotate(-0.18)
    -- Bone handle sticking out left
    love.graphics.setColor(OUTLINE[1], OUTLINE[2], OUTLINE[3])
    love.graphics.rectangle("fill", -19, -3.6, 12, 7.2, 3, 3)
    love.graphics.circle("fill", -19, -3.4, 4.2)
    love.graphics.circle("fill", -19,  3.4, 4.2)
    love.graphics.setColor(0.99, 0.96, 0.88)
    love.graphics.rectangle("fill", -18, -2.2, 10, 4.4, 2, 2)
    love.graphics.circle("fill", -18.4, -2.8, 2.6)
    love.graphics.circle("fill", -18.4,  2.8, 2.6)

    -- Crispy golden-brown meat (teardrop/pear drumstick shape)
    love.graphics.setColor(OUTLINE[1], OUTLINE[2], OUTLINE[3])
    love.graphics.ellipse("fill", -2, 0, 9.5, 8.2)
    love.graphics.ellipse("fill",  6, -1, 11.8, 10.6)
    love.graphics.setColor(0.80, 0.42, 0.16)
    love.graphics.ellipse("fill", -2, 0.2, 8.0, 6.8)
    love.graphics.ellipse("fill",  6, -0.6, 10.2, 9.0)
    love.graphics.setColor(0.92, 0.56, 0.24)
    love.graphics.ellipse("fill",  5.5, -2.2, 8.8, 7.2)
    -- Warm crispy highlight
    love.graphics.setColor(1.0, 0.82, 0.52, 0.78)
    love.graphics.ellipse("fill", 4.5, -6.2, 5.2, 2.3)
    love.graphics.pop()
  elseif kind == "salmon" then
    -- Storybook thick salmon fillet cut with glossy silver skin & curved marbling!
    -- Outer plum outline
    love.graphics.setColor(OUTLINE[1], OUTLINE[2], OUTLINE[3])
    love.graphics.rectangle("fill", -16.5, -10.5, 33, 18.5, 6, 6)
    -- Glossy silver-blue skin along the bottom edge
    love.graphics.setColor(0.50, 0.62, 0.74)
    love.graphics.rectangle("fill", -14.8, 1.5, 29.6, 5.0, 3, 3)
    love.graphics.setColor(0.76, 0.86, 0.94, 0.75)
    love.graphics.rectangle("fill", -13.0, 2.6, 26.0, 1.6, 1, 1)
    -- Rich coral-orange salmon fillet body
    love.graphics.setColor(0.96, 0.46, 0.34)
    love.graphics.rectangle("fill", -14.8, -8.8, 29.6, 11.4, 5, 5)
    -- Warm sunlit top edge
    love.graphics.setColor(1.0, 0.66, 0.50)
    love.graphics.rectangle("fill", -13.6, -8.4, 27.2, 5.2, 4, 4)
    -- Crisp curved white marbling lines
    love.graphics.setColor(1.0, 0.92, 0.86, 0.88)
    love.graphics.setLineWidth(2.0)
    love.graphics.line(-10.5, -8.0, -7.0, 1.8)
    love.graphics.line( -4.5, -8.0, -1.0, 1.8)
    love.graphics.line(  1.5, -8.0,  5.0, 1.8)
    love.graphics.line(  7.5, -8.0, 10.8, 1.8)
    love.graphics.setLineWidth(1)
    -- Subtle glossy top highlight
    love.graphics.setColor(1, 1, 1, 0.45)
    love.graphics.ellipse("fill", -5, -6.5, 6.5, 1.4)
  elseif kind == "carrot" then
    -- Storybook plump crunchy carrot with 3 feathery green fronds & rounded tip!
    -- 3 feathery green leafy fronds on left
    love.graphics.setColor(OUTLINE[1], OUTLINE[2], OUTLINE[3])
    love.graphics.ellipse("fill", -15.5, -5.8, 6.2, 2.8)
    love.graphics.ellipse("fill", -17.5, -0.8, 6.8, 2.8)
    love.graphics.ellipse("fill", -15.0,  4.2, 5.8, 2.6)
    love.graphics.setColor(0.30, 0.68, 0.32)
    love.graphics.ellipse("fill", -15.5, -5.8, 4.8, 1.8)
    love.graphics.ellipse("fill", -17.5, -0.8, 5.4, 1.8)
    love.graphics.ellipse("fill", -15.0,  4.2, 4.4, 1.6)
    love.graphics.setColor(0.50, 0.84, 0.42)
    love.graphics.ellipse("fill", -16.5, -1.2, 3.8, 1.0)
    -- Smooth tapered carrot body with rounded tip
    love.graphics.setColor(OUTLINE[1], OUTLINE[2], OUTLINE[3])
    love.graphics.polygon("fill", -9, -10.5,  15.5, -3.2,  15.5, 3.2,  -9, 10.5)
    love.graphics.circle("fill", -8.5, 0, 10.5)
    love.graphics.circle("fill", 15.2, 0, 3.4)
    -- Rich carrot orange base + warm golden top shading
    love.graphics.setColor(0.92, 0.44, 0.12)
    love.graphics.polygon("fill", -8.5, -8.8,  14.8, -2.0,  14.8, 2.0,  -8.5, 8.8)
    love.graphics.circle("fill", -8.2, 0, 8.8)
    love.graphics.circle("fill", 14.6, 0, 2.1)
    love.graphics.setColor(1.0, 0.58, 0.18)
    love.graphics.polygon("fill", -8.0, -8.2,  14.2, -1.6,  14.2, 0.4,  -8.0, 4.2)
    love.graphics.ellipse("fill", -7.8, -2.0, 7.6, 6.2)
    -- Subtle carrot crease lines
    love.graphics.setColor(0.76, 0.32, 0.08, 0.65)
    love.graphics.setLineWidth(1.5)
    love.graphics.line(-4, -7.2, -4, -3.2)
    love.graphics.line( 2,  3.0,  2,  6.2)
    love.graphics.line( 8, -4.0,  8, -1.2)
    love.graphics.setLineWidth(1)
    -- Glossy highlight along top
    love.graphics.setColor(1.0, 0.84, 0.50, 0.78)
    love.graphics.ellipse("fill", -4.5, -5.8, 5.2, 1.6)
  elseif kind == "apple" then
    -- Storybook whole shiny red apple with dimple, curved stem & veined green leaf!
    -- Curved brown stem
    love.graphics.setColor(OUTLINE[1], OUTLINE[2], OUTLINE[3])
    love.graphics.setLineWidth(3.2)
    love.graphics.line(0, -9.5, 1.8, -16.2)
    love.graphics.setColor(0.56, 0.34, 0.20)
    love.graphics.setLineWidth(1.6)
    love.graphics.line(0, -9.5, 1.6, -15.8)
    love.graphics.setLineWidth(1)
    -- Veined bright green leaf
    love.graphics.setColor(OUTLINE[1], OUTLINE[2], OUTLINE[3])
    love.graphics.ellipse("fill", 6.8, -13.2, 5.8, 3.2)
    love.graphics.setColor(0.34, 0.76, 0.36)
    love.graphics.ellipse("fill", 6.8, -13.2, 4.4, 2.2)
    love.graphics.setColor(0.56, 0.90, 0.48)
    love.graphics.line(3.6, -13.2, 9.6, -13.2)
    -- Plump double-lobed apple outline
    love.graphics.setColor(OUTLINE[1], OUTLINE[2], OUTLINE[3])
    love.graphics.circle("fill", -4.6, -0.8, 10.8)
    love.graphics.circle("fill",  4.6, -0.8, 10.8)
    -- Deep crimson lower shading
    love.graphics.setColor(0.80, 0.16, 0.24)
    love.graphics.circle("fill", -4.3, -0.6, 9.2)
    love.graphics.circle("fill",  4.3, -0.6, 9.2)
    -- Bright glossy red main apple body
    love.graphics.setColor(0.95, 0.28, 0.32)
    love.graphics.circle("fill", -4.2, -1.8, 8.2)
    love.graphics.circle("fill",  4.2, -1.8, 8.2)
    -- Subtle top dimple shadow where stem meets apple
    love.graphics.setColor(0.66, 0.12, 0.20, 0.65)
    love.graphics.arc("line", "open", 0, -9.2, 3.6, 0.25, math.pi - 0.25)
    -- Crisp curved white shine on upper-left cheek
    love.graphics.setColor(1, 1, 1, 0.80)
    love.graphics.ellipse("fill", -7.8, -4.6, 2.4, 4.4)
    love.graphics.circle("fill", -6.2, 1.2, 1.2)
  else
    -- Clean, appetizing cartoon T-bone steak!
    love.graphics.setColor(OUTLINE[1], OUTLINE[2], OUTLINE[3])
    love.graphics.ellipse("fill", -3, -1, 14.5, 11.5)
    love.graphics.ellipse("fill",  6, -2, 11.8, 10.2)
    -- Creamy outer rim
    love.graphics.setColor(0.99, 0.93, 0.84)
    love.graphics.ellipse("fill", -3, -1, 12.8, 9.8)
    love.graphics.ellipse("fill",  6, -2, 10.2, 8.6)
    -- Juicy seared steak meat
    love.graphics.setColor(0.76, 0.28, 0.30)
    love.graphics.ellipse("fill", -2.5, -1, 10.6, 7.8)
    love.graphics.ellipse("fill",  5.5, -2, 8.2, 6.8)
    love.graphics.setColor(0.88, 0.40, 0.40)
    love.graphics.ellipse("fill",  1.5, -2.5, 9.5, 5.8)
    -- Clean white T-bone on left side
    love.graphics.setColor(0.99, 0.96, 0.90)
    love.graphics.rectangle("fill", -10.5, -3.5, 7.5, 2.8, 1.2, 1.2)
    love.graphics.rectangle("fill", -7.8, -3.5, 2.6, 7.5, 1.2, 1.2)
  end

  -- Cute cartoon eyes & happy smile
  love.graphics.setColor(OUTLINE[1], OUTLINE[2], OUTLINE[3])
  love.graphics.circle("fill", 3.5, -3.5, 3.4)
  love.graphics.circle("fill", 9.5, -3.5, 3.4)
  love.graphics.setColor(1, 1, 1)
  love.graphics.circle("fill", 3.5, -3.5, 2.6)
  love.graphics.circle("fill", 9.5, -3.5, 2.6)
  love.graphics.setColor(0.16, 0.10, 0.16)
  love.graphics.circle("fill", 4.2, -3.5, 1.4)
  love.graphics.circle("fill", 10.2, -3.5, 1.4)
  love.graphics.setColor(1.0, 0.56, 0.68, 0.72)
  love.graphics.ellipse("fill", 1.8, 0.6, 1.8, 1.2)
  love.graphics.ellipse("fill", 11.2, 0.6, 1.8, 1.2)
  love.graphics.setColor(0.58, 0.18, 0.28)
  love.graphics.arc("fill", "pie", 6.5, 0.2, 2.6, 0.1, math.pi - 0.1)

  love.graphics.pop()
end

local function drawBackground(state)
  -- Layered warm-sage dusk-meadow backdrop
  love.graphics.clear(0.20, 0.30, 0.28)
  love.graphics.setColor(0.24, 0.36, 0.32)
  love.graphics.rectangle("fill", 0, 56, 640, 424)
  love.graphics.setColor(0.27, 0.40, 0.34, 0.55)
  love.graphics.ellipse("fill", 320, 290, 360, 220)
end

local function drawMaze(state)
  drawBackground(state)

  local T = World.TILE

  -- 1. Walkable sandstone garden paths with soft stepping stones
  for r = 1, World.ROWS do
    for c = 1, World.COLS do
      if not World.isWall(state, c, r) then
        local x = World.OFFSET_X + (c - 1) * T
        local y = World.OFFSET_Y + (r - 1) * T
        -- Grassy-brown soil border
        love.graphics.setColor(0.66, 0.59, 0.48)
        love.graphics.rectangle("fill", x - 3, y - 3, T + 6, T + 6, 10, 10)
        -- Warm cream-sandstone walkway
        love.graphics.setColor(0.84, 0.78, 0.67)
        love.graphics.rectangle("fill", x - 1, y - 1, T + 2, T + 2, 8, 8)
        -- Decorative rounded stepping stone with subtle top highlight
        love.graphics.setColor(0.78, 0.72, 0.60, 0.75)
        love.graphics.rectangle("fill", x + 7, y + 8, T - 14, T - 14, 11, 11)
        love.graphics.setColor(0.90, 0.85, 0.75, 0.72)
        love.graphics.rectangle("fill", x + 7, y + 6, T - 14, T - 16, 11, 11)
      end
    end
  end

  -- 2. Connected lush pastel flower-hedges (layered shadows + leafy puffs)
  for r = 1, World.ROWS do
    for c = 1, World.COLS do
      if World.isWall(state, c, r) then
        local x = World.OFFSET_X + (c - 1) * T
        local y = World.OFFSET_Y + (r - 1) * T
        local hasRight = World.isWall(state, c + 1, r)
        local hasDown  = World.isWall(state, c, r + 1)

        -- Deep shadow under hedge
        love.graphics.setColor(0.15, 0.25, 0.20, 0.85)
        love.graphics.rectangle("fill", x + 1, y + 5, T - 2 + (hasRight and 6 or 0), T - 2 + (hasDown and 6 or 0), 14, 14)

        -- Connected dark-sage hedge body
        love.graphics.setColor(0.24, 0.44, 0.34)
        love.graphics.rectangle("fill", x + 1, y + 1, T - 2 + (hasRight and 6 or 0), T - 4 + (hasDown and 6 or 0), 14, 14)
      end
    end
  end

  -- 3. Fluffy sunlit leafy canopy puffs on top of hedges
  for r = 1, World.ROWS do
    for c = 1, World.COLS do
      if World.isWall(state, c, r) then
        local cx, cy = World.tileCenter(c, r)
        -- Mid-sage foliage puffs
        love.graphics.setColor(0.32, 0.56, 0.42)
        love.graphics.circle("fill", cx - 12, cy - 4, 16)
        love.graphics.circle("fill", cx + 12, cy - 4, 16)
        love.graphics.circle("fill", cx,      cy - 10, 17)
        love.graphics.circle("fill", cx - 8,  cy + 8, 14)
        love.graphics.circle("fill", cx + 8,  cy + 8, 14)

        -- Soft sunlit mint-sage top highlights
        love.graphics.setColor(0.46, 0.70, 0.50, 0.75)
        love.graphics.ellipse("fill", cx - 7, cy - 12, 11, 7)
        love.graphics.ellipse("fill", cx + 9, cy - 10, 9, 6)
      end
    end
  end

  -- 4. Multi-petal pastel blossoms with tiny leaves
  for _, fl in ipairs(state.flowers) do
    local cx, cy = World.tileCenter(fl.col, fl.row)
    local fx = cx + fl.ox
    local fy = cy + fl.oy + math.sin(state.time * 2.2 + fl.phase) * 1.4
    local col = FLOWER_COLORS[fl.colorIdx]
    -- Tiny leaf pair
    love.graphics.setColor(0.22, 0.46, 0.32)
    love.graphics.ellipse("fill", fx - 5, fy + 4, 4.2, 2.2)
    love.graphics.ellipse("fill", fx + 5, fy + 4, 4.2, 2.2)
    -- Petals
    love.graphics.setColor(col[1], col[2], col[3])
    for a = 0, 4 do
      local ang = a * (math.pi * 2 / 5) + fl.phase
      love.graphics.circle("fill", fx + math.cos(ang) * 4.2, fy + math.sin(ang) * 4.2, 3.3)
    end
    -- Sunny center
    love.graphics.setColor(1.0, 0.92, 0.46)
    love.graphics.circle("fill", fx, fy, 2.6)
  end
end

local function drawAmbientFireflies(state)
  -- Soft drifting golden garden motes
  for i = 1, 10 do
    local x = ((i * 73 + state.time * (8 + (i % 4) * 3)) % 620) + 10
    local y = 78 + ((i * 53) % 380) + math.sin(state.time * 1.6 + i) * 14
    local alpha = 0.25 + 0.30 * math.sin(state.time * 2.8 + i * 1.7)
    love.graphics.setColor(1.0, 0.94, 0.62, alpha)
    love.graphics.circle("fill", x, y, 3.2)
    love.graphics.setColor(1.0, 0.98, 0.84, alpha * 1.3)
    love.graphics.circle("fill", x, y, 1.5)
  end
end

local function drawKibble(state)
  for _, k in ipairs(state.kibble) do
    if not k.eaten then
      local bob = math.sin(state.time * 3.2 + k.bobPhase) * 2.2
      -- Soft warm inviting glow beneath each treat
      love.graphics.setColor(1.0, 0.92, 0.64, 0.22)
      love.graphics.circle("fill", k.x, k.y + bob, k.isBiscuit and 15 or 12)

      if k.isBiscuit then
        drawBone(k.x, k.y + bob, 1.15, math.sin(state.time * 2 + k.bobPhase) * 0.14)
      else
        -- Big, plump glossy crunchy kibble bite
        love.graphics.setColor(OUTLINE[1], OUTLINE[2], OUTLINE[3])
        love.graphics.ellipse("fill", k.x, k.y + bob, 11.2, 9.6)
        love.graphics.setColor(0.68, 0.40, 0.20)
        love.graphics.ellipse("fill", k.x, k.y + bob + 0.7, 9.0, 7.5)
        love.graphics.setColor(0.82, 0.54, 0.30)
        love.graphics.ellipse("fill", k.x, k.y + bob - 0.7, 7.8, 6.0)
        -- Glossy highlight
        love.graphics.setColor(0.98, 0.82, 0.58, 0.85)
        love.graphics.ellipse("fill", k.x - 2.8, k.y + bob - 2.6, 3.2, 2.0)
      end
    end
  end
end

local function drawHUD(state)
  -- Cozy storybook pill bar (compact at top so the maze fills the whole screen!)
  love.graphics.setColor(0.14, 0.22, 0.20, 0.90)
  love.graphics.rectangle("fill", 14, 6, 612, 42, 16, 16)
  love.graphics.setColor(0.54, 0.74, 0.60, 0.55)
  love.graphics.setLineWidth(2.2)
  love.graphics.rectangle("line", 14, 6, 612, 42, 16, 16)
  love.graphics.setLineWidth(1)

  -- Golden bone emblem on left
  drawBone(44, 27, 1.08, -0.14)

  -- Shimmering pastel progress bar
  local barX, barY, barW, barH = 76, 17, 342, 20
  love.graphics.setColor(0.22, 0.32, 0.28)
  love.graphics.rectangle("fill", barX, barY, barW, barH, 11, 11)
  love.graphics.setColor(0.36, 0.50, 0.44, 0.6)
  love.graphics.rectangle("line", barX, barY, barW, barH, 11, 11)

  local frac = (state.kibbleTotal > 0) and (state.kibbleEaten / state.kibbleTotal) or 0
  if frac > 0 then
    local fillW = math.max(18, (barW - 4) * frac)
    love.graphics.setColor(1.0, 0.62, 0.78)
    love.graphics.rectangle("fill", barX + 2, barY + 2, fillW, barH - 4, 9, 9)
    love.graphics.setColor(1.0, 0.86, 0.92, 0.60)
    love.graphics.rectangle("fill", barX + 6, barY + 4, math.max(8, fillW - 8), 5.5, 3, 3)
    -- Cute sliding paw print at the tip of the bar
    love.graphics.setColor(1.0, 0.94, 0.62)
    drawPawPrint(barX + fillW - 4, barY + barH * 0.5, 0.72)
  end

  -- Gleaming level crowns on right (wordless level indicator)
  local crownsToShow = math.min(5, state.level)
  for i = 1, crownsToShow do
    drawCrown(452 + (i - 1) * 34, 34, 1.0, math.sin(state.time * 2.5 + i) * 0.06)
  end
end

local function drawParticles(state)
  for _, pt in ipairs(state.particles) do
    local alpha = 1 - (pt.life / pt.maxLife)
    love.graphics.setColor(pt.color[1], pt.color[2], pt.color[3], alpha)
    if pt.kind == "heart" then
      drawHeart(pt.x, pt.y, pt.size)
    else
      drawSparkle(pt.x, pt.y, pt.size, pt.rot)
    end
  end
end

local function drawIntro(state)
  -- Cozy golden-hour storybook sky gradient
  love.graphics.clear(0.24, 0.34, 0.34)
  love.graphics.setColor(0.32, 0.42, 0.38, 0.7)
  love.graphics.rectangle("fill", 0, 0, 640, 260)
  love.graphics.setColor(0.88, 0.72, 0.56, 0.22)
  love.graphics.circle("fill", 320, 150, 210)

  -- Layered rolling garden hills & hedge backdrop
  love.graphics.setColor(0.24, 0.44, 0.34)
  love.graphics.ellipse("fill", 120, 340, 240, 140)
  love.graphics.ellipse("fill", 520, 340, 240, 140)
  love.graphics.setColor(0.32, 0.54, 0.40)
  love.graphics.ellipse("fill", 320, 440, 440, 190)

  -- Warm sandstone garden path
  love.graphics.setColor(0.84, 0.78, 0.67)
  love.graphics.ellipse("fill", 320, 365, 245, 62)
  love.graphics.setColor(0.90, 0.85, 0.75, 0.65)
  love.graphics.ellipse("fill", 320, 360, 210, 44)

  -- Decorative blossoms along the hills
  for i = 1, 8 do
    local fx = 45 + (i - 1) * 78
    local fy = 285 + (i % 2) * 22
    local col = FLOWER_COLORS[(i % 4) + 1]
    love.graphics.setColor(col[1], col[2], col[3])
    for a = 0, 4 do
      local ang = a * (math.pi * 2 / 5) + i
      love.graphics.circle("fill", fx + math.cos(ang) * 5, fy + math.sin(ang) * 5, 3.8)
    end
    love.graphics.setColor(1.0, 0.92, 0.46)
    love.graphics.circle("fill", fx, fy, 3.0)
  end

  -- Floating golden sparkles
  for i = 1, 12 do
    local sx = 52 + i * 48
    local sy = 65 + math.sin(state.time * 2 + i) * 26 + (i % 3) * 28
    love.graphics.setColor(1.0, 0.92, 0.56, 0.50 + 0.40 * math.sin(state.time * 4 + i))
    drawSparkle(sx, sy, 8.5, state.time + i)
  end

  -- Crunchy kibble & biscuits arranged along the path
  for i = -3, 3 do
    if i ~= 0 then
      local bx = 320 + i * 62
      local by = 355 + math.abs(i) * 5 + math.sin(state.time * 3 + i) * 3
      if i % 2 == 0 then
        drawBone(bx, by, 1.22, i * 0.14)
      else
        love.graphics.setColor(OUTLINE[1], OUTLINE[2], OUTLINE[3])
        love.graphics.ellipse("fill", bx, by, 11, 9.5)
        love.graphics.setColor(0.78, 0.48, 0.26)
        love.graphics.ellipse("fill", bx, by, 8.8, 7.4)
        love.graphics.setColor(0.98, 0.82, 0.58, 0.85)
        love.graphics.ellipse("fill", bx - 2.5, by - 2.2, 3.0, 1.8)
      end
    end
  end

  -- All 5 healthy dog-safe treats peeking out cheerfully around the puppy!
  local peek = math.sin(state.time * 3.5) * 10
  drawRunningTreat(96 + peek,  262, "drumstick", state.time * 9,       1, 1.45, true)
  drawRunningTreat(178 + peek * 0.7, 178, "carrot",    state.time * 9 + 0.8, 1, 1.35, true)
  drawRunningTreat(320,        118 + math.sin(state.time * 3) * 6, "salmon", state.time * 9 + 1.6, 1, 1.35, true)
  drawRunningTreat(462 - peek * 0.7, 178, "apple",     state.time * 9 + 2.4, -1, 1.35, true)
  drawRunningTreat(544 - peek, 262, "steak",     state.time * 9 + 3.2, -1, 1.45, true)

  -- Centered smiling crowned puppy happily hopping & trotting on the intro screen!
  local introHop = (state.time % 1.2 < 0.36) and (0.36 - (state.time % 1.2)) or 0
  drawPuppy(320, 262, 2.45, 1, state.time * 8, state.time * 14, 0, introHop, 0, state.time, true)
end

local function drawWin(state)
  drawMaze(state)
  drawHUD(state)

  -- Cozy twilight-meadow celebration overlay
  love.graphics.setColor(0.14, 0.22, 0.22, 0.62)
  love.graphics.rectangle("fill", 0, 0, 640, 480)

  -- Radiant golden spotlight behind the dancing puppy
  local pulse = 1 + math.sin(state.winTimer * 8) * 0.08
  love.graphics.setColor(1.0, 0.90, 0.50, 0.20)
  love.graphics.circle("fill", 320, 250, 130 * pulse)
  love.graphics.setColor(1.0, 0.70, 0.84, 0.22)
  love.graphics.circle("fill", 320, 250, 92 * pulse)

  -- Joyful spinning zoomies puppy celebration dance (cycles Row 3 happy hop & closed-eye smile frames!)
  local spinFacing = (math.sin(state.winTimer * 5.2) >= 0) and 1 or -1
  local bounce = math.abs(math.sin(state.winTimer * 8.5)) * 28
  local danceHop = 0.36 * (1 - ((state.winTimer * 2.2) % 1))
  drawPuppy(320, 254 - bounce, 2.55, spinFacing, state.winTimer * 14, state.winTimer * 20, 0, danceHop, 2.0, state.time, true)

  -- Orbiting golden bones & pastel hearts
  for i = 1, 8 do
    local ang = state.winTimer * 2.4 + i * (math.pi * 2 / 8)
    local ox = 320 + math.cos(ang) * 124
    local oy = 248 + math.sin(ang) * 76
    if i % 2 == 0 then
      drawBone(ox, oy, 1.15, ang)
    else
      love.graphics.setColor(1.0, 0.62, 0.78)
      drawHeart(ox, oy, 12)
    end
  end

  -- Falling confetti, hearts & sparkles
  for _, c in ipairs(state.confetti) do
    love.graphics.setColor(c.color[1], c.color[2], c.color[3])
    if c.shape == 2 then
      drawHeart(c.x, c.y, c.size)
    elseif c.shape == 3 then
      drawSparkle(c.x, c.y, c.size * 1.15, c.rot)
    else
      love.graphics.push()
      love.graphics.translate(c.x, c.y)
      love.graphics.rotate(c.rot)
      love.graphics.rectangle("fill", -c.size * 0.6, -c.size * 0.35, c.size * 1.2, c.size * 0.7, 2, 2)
      love.graphics.pop()
    end
  end
end

function Draw.render(state)
  if state.mode == "intro" then
    drawIntro(state)
    return
  end

  if state.mode == "win" then
    drawWin(state)
    return
  end

  drawMaze(state)
  drawKibble(state)

  for _, r in ipairs(state.runners) do
    if r.active then
      drawRunningTreat(r.x, r.y, r.kind, r.legPhase, r.facing, 1.32, r.speed > 0)
    end
  end

  local p = state.puppy
  drawPuppy(p.x, p.y, 1.42, p.facing, p.walkPhase, p.tailPhase, p.chompTimer, p.hopTimer, p.zoomiesTimer, state.time, p.moving)

  drawParticles(state)
  drawAmbientFireflies(state)
  drawHUD(state)
end

return Draw
