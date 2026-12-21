-- Drawing module: princess shapes, rotating-crown snake, dancing snake, balloons
local Draw = {}

Draw.PRINCESS_COLORS = {
  { 0.64, 0.42, 0.96 }, -- royal lavender (great contrast behind golden crown & pink jewels)
  { 1.00, 0.68, 0.84 }, -- cotton candy pink
  { 0.45, 0.82, 1.00 }, -- princess sky blue
  { 1.00, 0.86, 0.45 }, -- princess gold
  { 1.00, 0.74, 0.65 }, -- soft peach
  { 0.96, 0.54, 0.86 }, -- orchid pink
}

function Draw.starShape(cx, cy, outerR, innerR)
  local points = {}
  for i = 0, 9 do
    local angle = (i * math.pi / 5) - math.pi / 2
    local r = (i % 2 == 0) and outerR or innerR
    table.insert(points, cx + math.cos(angle) * r)
    table.insert(points, cy + math.sin(angle) * r)
  end
  love.graphics.polygon("fill", points)
end

function Draw.heart(cx, cy, size)
  local r = size * 0.55
  love.graphics.circle("fill", cx - r * 0.72, cy - r * 0.35, r)
  love.graphics.circle("fill", cx + r * 0.72, cy - r * 0.35, r)
  love.graphics.polygon("fill",
    cx - r * 1.55, cy - r * 0.05,
    cx + r * 1.55, cy - r * 0.05,
    cx, cy + r * 1.75
  )
end

function Draw.crown(cx, cy, scale, angle)
  scale = scale or 1
  angle = angle or 0
  love.graphics.push()
  love.graphics.translate(cx, cy)
  love.graphics.rotate(angle)
  love.graphics.scale(scale, scale)

  -- Golden crown base
  love.graphics.setColor(1.0, 0.84, 0.22)
  love.graphics.polygon("fill",
    -13, 6,
    -15, -7,
    -6, 0,
    0, -12,
    6, 0,
    15, -7,
    13, 6
  )
  -- Soft gold outline
  love.graphics.setColor(0.88, 0.65, 0.10)
  love.graphics.setLineWidth(1.5)
  love.graphics.polygon("line",
    -13, 6,
    -15, -7,
    -6, 0,
    0, -12,
    6, 0,
    15, -7,
    13, 6
  )
  -- Pink & purple jewels on tips & center
  love.graphics.setColor(1.0, 0.32, 0.68)
  love.graphics.circle("fill", 0, -12, 2.6)
  love.graphics.circle("fill", -15, -7, 2.2)
  love.graphics.circle("fill", 15, -7, 2.2)
  love.graphics.setColor(0.85, 0.35, 1.0)
  love.graphics.circle("fill", 0, 1, 2.5)

  love.graphics.pop()
end

function Draw.snake(head, trail, segments, headRadius, segmentSpacing, bgTime)
  local colors = Draw.PRINCESS_COLORS
  local step = math.max(1, math.floor(segmentSpacing / 4))

  -- Draw princess pastel tail segments (back to front)
  for i = segments, 1, -1 do
    local idx = math.min(#trail, i * step + 1)
    local pt = trail[idx]
    if pt then
      local col = colors[((i - 1) % #colors) + 1]
      local radius = headRadius * (0.90 - (i / (segments + 10)) * 0.38)
      love.graphics.setColor(1, 0.92, 0.98, 0.55)
      love.graphics.circle("fill", pt.x, pt.y, radius + 2)
      love.graphics.setColor(col)
      love.graphics.circle("fill", pt.x, pt.y, radius)
      love.graphics.setColor(1, 1, 1, 0.35)
      love.graphics.ellipse("fill", pt.x - radius * 0.25, pt.y - radius * 0.32, radius * 0.42, radius * 0.24)
    end
  end

  local perpX, perpY = -head.dirY, head.dirX

  -- Occasional tiny playful pink forked tongue
  if head.mouthOpen < 0.2 and head.happyTimer <= 0 and (bgTime % 3.2) < 0.28 then
    local tx = head.x + head.dirX * (headRadius + 8)
    local ty = head.y + head.dirY * (headRadius + 8)
    love.graphics.setColor(1.0, 0.28, 0.52)
    love.graphics.setLineWidth(2.4)
    love.graphics.line(head.x + head.dirX * headRadius, head.y + head.dirY * headRadius, tx, ty)
    love.graphics.line(tx, ty, tx + head.dirX * 4 + perpX * 3.5, ty + head.dirY * 4 + perpY * 3.5)
    love.graphics.line(tx, ty, tx + head.dirX * 4 - perpX * 3.5, ty + head.dirY * 4 - perpY * 3.5)
  end

  -- Head outline + bright princess pink fill + glossy sheen
  love.graphics.setColor(1, 0.90, 0.96, 0.75)
  love.graphics.circle("fill", head.x, head.y, headRadius + 2.5)
  love.graphics.setColor(1.0, 0.50, 0.76)
  love.graphics.circle("fill", head.x, head.y, headRadius)
  love.graphics.setColor(1, 0.80, 0.92, 0.45)
  love.graphics.ellipse("fill", head.x - 4, head.y - 8, 10, 5.5)

  -- Rosy blushing cheeks
  for _, side in ipairs({ -1, 1 }) do
    local cx = head.x + head.dirX * 4 + perpX * 13 * side
    local cy = head.y + head.dirY * 4 + perpY * 13 * side
    love.graphics.setColor(1.0, 0.28, 0.54, 0.60)
    love.graphics.circle("fill", cx, cy, 4.6)
  end

  -- Expressive mouth
  local mx = head.x + head.dirX * 13
  local my = head.y + head.dirY * 13
  if head.mouthOpen > 0.15 and head.happyTimer <= 0 then
    local mr = 3 + head.mouthOpen * 5.5
    love.graphics.setColor(0.55, 0.08, 0.28)
    love.graphics.circle("fill", mx, my, mr)
    love.graphics.setColor(1.0, 0.48, 0.66)
    love.graphics.circle("fill", mx - head.dirX * 1.5, my - head.dirY * 1.5, mr * 0.55)
  elseif head.happyTimer > 0 then
    love.graphics.setColor(0.55, 0.08, 0.28)
    love.graphics.circle("fill", mx, my, 5.5)
    love.graphics.setColor(1.0, 0.48, 0.66)
    love.graphics.circle("fill", mx, my + 1.5, 3.0)
  end

  -- Cute big princess eyes with eyelashes (or happy ^ ^ eyes!)
  local eyeFwd = 5
  local eyeSpread = 8.5
  for _, side in ipairs({ -1, 1 }) do
    local ex = head.x + head.dirX * eyeFwd + perpX * eyeSpread * side
    local ey = head.y + head.dirY * eyeFwd + perpY * eyeSpread * side
    if head.happyTimer > 0 then
      love.graphics.setColor(0.28, 0.06, 0.24)
      love.graphics.setLineWidth(2.6)
      love.graphics.arc("line", "open", ex, ey + 2, 5.2, math.pi * 1.15, math.pi * 1.85)
    else
      love.graphics.setColor(1, 1, 1)
      love.graphics.circle("fill", ex, ey, 6.4)
      love.graphics.setColor(0.22, 0.06, 0.26)
      love.graphics.circle("fill", ex + head.dirX * 2.2, ey + head.dirY * 2.2, 3.6)
      love.graphics.setColor(1, 1, 1)
      love.graphics.circle("fill", ex + head.dirX * 1.0 - 1.5, ey + head.dirY * 1.0 - 1.6, 1.7)
      love.graphics.circle("fill", ex + head.dirX * 2.4 + 1.2, ey + head.dirY * 2.4 + 1.2, 0.9)
      love.graphics.setColor(0.28, 0.06, 0.24)
      love.graphics.setLineWidth(1.6)
      love.graphics.line(
        ex + perpX * 5.2 * side, ey + perpY * 5.2 * side,
        ex + perpX * 8.2 * side - head.dirX * 1.5, ey + perpY * 8.2 * side - head.dirY * 1.5
      )
      love.graphics.line(
        ex + perpX * 4.5 * side + head.dirX * 2.5, ey + perpY * 4.5 * side + head.dirY * 2.5,
        ex + perpX * 7.5 * side + head.dirX * 3.5, ey + perpY * 7.5 * side + head.dirY * 3.5
      )
    end
  end

  -- Golden princess tiara rotated to sit behind the eyes facing movement direction!
  local headAngle = math.atan2(head.dirY, head.dirX)
  local crownX = head.x - head.dirX * (headRadius + 2)
  local crownY = head.y - head.dirY * (headRadius + 2)
  Draw.crown(crownX, crownY, 0.90, headAngle - math.pi / 2)
end

-- Joyful figure-8 dancing princess snake in the center of the screen for the win celebration!
function Draw.dancingSnake(cx, cy, t, headRadius)
  local segCount = 9
  local colors = Draw.PRINCESS_COLORS

  local function dancePos(timeVal)
    local x = cx + math.sin(timeVal * 2.4) * 115
    local y = cy + math.sin(timeVal * 4.8) * 44
    return x, y
  end

  -- Draw body segments trailing behind along the figure-8 curve
  for i = segCount, 1, -1 do
    local px, py = dancePos(t - i * 0.11)
    local col = colors[((i - 1) % #colors) + 1]
    local radius = headRadius * (0.95 - (i / (segCount + 8)) * 0.35)
    love.graphics.setColor(1, 0.92, 0.98, 0.6)
    love.graphics.circle("fill", px, py, radius + 2)
    love.graphics.setColor(col)
    love.graphics.circle("fill", px, py, radius)
    love.graphics.setColor(1, 1, 1, 0.35)
    love.graphics.ellipse("fill", px - radius * 0.25, py - radius * 0.32, radius * 0.42, radius * 0.24)
  end

  -- Compute head position & facing direction along the dance path
  local hx, hy = dancePos(t)
  local nx, ny = dancePos(t + 0.03)
  local dx, dy = nx - hx, ny - hy
  local len = math.sqrt(dx * dx + dy * dy)
  if len < 0.001 then dx, dy = 1, 0 else dx, dy = dx / len, dy / len end

  local danceHead = {
    x = hx,
    y = hy,
    dirX = dx,
    dirY = dy,
    happyTimer = 1.0, -- big happy ^ ^ smiling eyes & grin!
    mouthOpen = 0,
  }
  Draw.snake(danceHead, {}, 0, headRadius * 1.15, 18, t)
end

function Draw.balloons(balloons)
  for _, b in ipairs(balloons) do
    local bx = b.x + math.sin(b.swayPhase) * b.swayAmp
    local by = b.y
    love.graphics.setColor(1, 1, 1, 0.7)
    love.graphics.setLineWidth(1.6)
    love.graphics.line(bx, by + b.r * 1.15, bx + math.sin(b.swayPhase * 1.5) * 6, by + b.r * 1.15 + 34)
    love.graphics.setColor(b.color[1] * 0.85, b.color[2] * 0.85, b.color[3] * 0.85)
    love.graphics.polygon("fill", bx - 4, by + b.r * 1.12, bx + 4, by + b.r * 1.12, bx, by + b.r * 0.95)
    love.graphics.setColor(b.color)
    love.graphics.ellipse("fill", bx, by, b.r * 0.88, b.r * 1.08)
    love.graphics.setColor(1, 1, 1, 0.55)
    love.graphics.ellipse("fill", bx - b.r * 0.30, by - b.r * 0.35, b.r * 0.18, b.r * 0.32)
  end
end

return Draw
