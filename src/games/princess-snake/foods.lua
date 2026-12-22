-- Foods module: 15 nutritious & tasty foods drawn with crisp 2D vector art
local Foods = {}

Foods.LIST = {
  "apple",
  "broccoli",
  "banana",
  "carrot",
  "corn",
  "strawberry",
  "grapes",
  "tomato",
  "lime",
  "avocado",
  "mushroom",
  "orange",
  "pear",
  "taco",
  "chicken_leg",
}

function Foods.draw(kindName, x, y, scale, foodRadius)
  foodRadius = foodRadius or 22
  love.graphics.push()
  love.graphics.translate(x, y)
  love.graphics.scale(scale, scale)

  -- Cozy glowing ring behind food for high contrast
  love.graphics.setColor(1.0, 0.55, 0.82, 0.22)
  love.graphics.circle("fill", 0, 0, foodRadius * 1.48)
  love.graphics.setColor(0.14, 0.06, 0.18, 0.84)
  love.graphics.circle("fill", 0, 0, foodRadius * 1.22)
  love.graphics.setColor(1.0, 0.68, 0.88, 0.65)
  love.graphics.setLineWidth(2)
  love.graphics.circle("line", 0, 0, foodRadius * 1.22)

  if kindName == "apple" then
    love.graphics.setColor(0.76, 0.10, 0.16)
    love.graphics.circle("fill", -5.5, 1.5, 11.5)
    love.graphics.circle("fill", 5.5, 1.5, 11.5)
    love.graphics.polygon("fill", -15, 5, 15, 5, 8, 16, 0, 14, -8, 16)

    love.graphics.setColor(0.96, 0.20, 0.24)
    love.graphics.circle("fill", -5.2, 0.5, 10.2)
    love.graphics.circle("fill", 5.2, 0.5, 10.2)
    love.graphics.polygon("fill", -13.5, 4, 13.5, 4, 7, 14.5, 0, 12.8, -7, 14.5)

    love.graphics.setColor(1.0, 0.72, 0.74, 0.75)
    love.graphics.ellipse("fill", -8.5, -2.5, 3.2, 5.5)
    love.graphics.setColor(1, 1, 1, 0.85)
    love.graphics.circle("fill", -9.5, -5.5, 1.8)

    love.graphics.setColor(0.60, 0.08, 0.12)
    love.graphics.ellipse("fill", 0, -7.5, 4, 2)

    love.graphics.setColor(0.46, 0.26, 0.12)
    love.graphics.setLineWidth(3)
    love.graphics.line(0, -8, 1, -14, 3.5, -17.5)

    love.graphics.push()
    love.graphics.translate(7.5, -13.5)
    love.graphics.rotate(-0.45)
    love.graphics.setColor(0.18, 0.68, 0.24)
    love.graphics.ellipse("fill", 0, 0, 7.5, 4.0)
    love.graphics.setColor(0.36, 0.86, 0.36)
    love.graphics.ellipse("fill", -1, -0.8, 5.5, 2.2)
    love.graphics.setColor(0.14, 0.52, 0.18)
    love.graphics.setLineWidth(1.2)
    love.graphics.line(-5, 0, 5, 0)
    love.graphics.pop()

  elseif kindName == "broccoli" then
    love.graphics.setColor(0.42, 0.72, 0.24)
    love.graphics.polygon("fill", -6.5, 0, 6.5, 0, 4.5, 16, -4.5, 16)
    love.graphics.circle("fill", 0, 15.5, 4.5)
    love.graphics.setColor(0.62, 0.88, 0.40)
    love.graphics.polygon("fill", -3.5, 2, 0.5, 2, -0.5, 14, -2.8, 14)

    love.graphics.setColor(0.11, 0.46, 0.18)
    local backPuffs = {
      { -11, -2, 8.5 }, { 11, -2, 8.5 }, { 0, -10, 9.5 },
      { -7, -8, 8.0 },  { 7, -8, 8.0 },  { 0, -2, 8.5 },
    }
    for _, p in ipairs(backPuffs) do
      love.graphics.circle("fill", p[1], p[2], p[3])
    end

    love.graphics.setColor(0.20, 0.66, 0.26)
    local midPuffs = {
      { -10, -3, 6.8 }, { 10, -3, 6.8 }, { 0, -10.5, 7.8 },
      { -6, -8, 6.2 },  { 6, -8, 6.2 },  { 0, -3, 6.8 },
    }
    for _, p in ipairs(midPuffs) do
      love.graphics.circle("fill", p[1], p[2], p[3])
    end

    love.graphics.setColor(0.40, 0.84, 0.38)
    love.graphics.circle("fill", -10.5, -5, 3.6)
    love.graphics.circle("fill", -5.5, -10, 3.6)
    love.graphics.circle("fill", 0, -13, 4.2)
    love.graphics.circle("fill", 6, -9.5, 3.4)
    love.graphics.circle("fill", 10, -5, 3.4)
    love.graphics.circle("fill", -1, -5, 3.4)

  elseif kindName == "banana" then
    local p0x, p0y = 10, -14
    local p1x, p1y = 14, 12
    local p2x, p2y = -15, 9
    local leftPts, rightPts = {}, {}
    local steps = 16

    for i = 0, steps do
      local t = i / steps
      local mt = 1 - t
      local bx = mt * mt * p0x + 2 * mt * t * p1x + t * t * p2x
      local by = mt * mt * p0y + 2 * mt * t * p1y + t * t * p2y
      local tx = 2 * mt * (p1x - p0x) + 2 * t * (p2x - p1x)
      local ty = 2 * mt * (p1y - p0y) + 2 * t * (p2y - p1y)
      local tlen = math.sqrt(tx * tx + ty * ty)
      local nx, ny = -ty / tlen, tx / tlen
      local w = 1.2 + 4.4 * math.sin(t * math.pi)
      table.insert(leftPts, { bx + nx * w, by + ny * w })
      table.insert(rightPts, { bx - nx * w, by - ny * w })
    end

    love.graphics.setColor(1.0, 0.88, 0.16)
    for i = 1, steps do
      love.graphics.polygon("fill",
        leftPts[i][1], leftPts[i][2],
        leftPts[i + 1][1], leftPts[i + 1][2],
        rightPts[i + 1][1], rightPts[i + 1][2],
        rightPts[i][1], rightPts[i][2]
      )
    end

    local outerLine, innerLine = {}, {}
    for i = 1, steps + 1 do
      table.insert(outerLine, leftPts[i][1])
      table.insert(outerLine, leftPts[i][2])
      table.insert(innerLine, rightPts[i][1])
      table.insert(innerLine, rightPts[i][2])
    end
    love.graphics.setColor(0.82, 0.58, 0.04)
    love.graphics.setLineWidth(1.6)
    love.graphics.line(outerLine)
    love.graphics.line(innerLine)

    local hiPts = {}
    for i = 4, 12 do
      local t = i / steps
      local mt = 1 - t
      local bx = mt * mt * p0x + 2 * mt * t * p1x + t * t * p2x
      local by = mt * mt * p0y + 2 * mt * t * p1y + t * t * p2y
      table.insert(hiPts, bx)
      table.insert(hiPts, by)
    end
    love.graphics.setColor(1.0, 0.98, 0.68, 0.85)
    love.graphics.setLineWidth(2.4)
    love.graphics.line(hiPts)

    love.graphics.setColor(0.46, 0.28, 0.10)
    love.graphics.setLineWidth(2.8)
    love.graphics.line(p0x, p0y, p0x + 2.2, p0y - 4.2)
    love.graphics.circle("fill", p2x, p2y, 1.8)

  elseif kindName == "carrot" then
    love.graphics.push()
    love.graphics.rotate(0.42)

    love.graphics.setColor(0.16, 0.62, 0.22)
    love.graphics.push()
    love.graphics.translate(-4.5, -13.5)
    love.graphics.rotate(-0.45)
    love.graphics.ellipse("fill", 0, 0, 2.8, 7.2)
    love.graphics.pop()
    love.graphics.push()
    love.graphics.translate(4.5, -13.5)
    love.graphics.rotate(0.45)
    love.graphics.ellipse("fill", 0, 0, 2.8, 7.2)
    love.graphics.pop()
    love.graphics.setColor(0.28, 0.82, 0.30)
    love.graphics.ellipse("fill", 0, -15.5, 3.0, 8.0)

    love.graphics.setColor(0.80, 0.32, 0.04)
    love.graphics.ellipse("fill", 0, -7.5, 8.2, 4.5)
    love.graphics.polygon("fill", -8.2, -7.5, 8.2, -7.5, 2.0, 17.5, -2.0, 17.5)
    love.graphics.circle("fill", 0, 17.5, 2.0)

    love.graphics.setColor(1.0, 0.48, 0.08)
    love.graphics.ellipse("fill", 0, -7.5, 7.0, 3.6)
    love.graphics.polygon("fill", -7.0, -7.5, 7.0, -7.5, 1.5, 16.5, -1.5, 16.5)
    love.graphics.circle("fill", 0, 16.5, 1.5)

    love.graphics.setColor(1.0, 0.74, 0.36, 0.75)
    love.graphics.polygon("fill", -4.5, -8, -1.8, -8, -0.8, 12, -2.4, 12)

    love.graphics.setColor(0.78, 0.30, 0.04)
    love.graphics.setLineWidth(1.6)
    love.graphics.line(-5.5, -3.0, 1.5, -3.0)
    love.graphics.line(-1.0, 2.5, 4.5, 2.5)
    love.graphics.line(-3.2, 8.0, 1.8, 8.0)
    love.graphics.line(-1.0, 12.5, 2.2, 12.5)
    love.graphics.pop()

  elseif kindName == "strawberry" then
    love.graphics.setColor(0.76, 0.08, 0.24)
    love.graphics.circle("fill", -5.5, -3, 9.2)
    love.graphics.circle("fill", 5.5, -3, 9.2)
    love.graphics.polygon("fill", -14.2, -1, 14.2, -1, 4.5, 15.5, 0, 17.5, -4.5, 15.5)

    love.graphics.setColor(0.98, 0.18, 0.36)
    love.graphics.circle("fill", -5.2, -3.2, 8.0)
    love.graphics.circle("fill", 5.2, -3.2, 8.0)
    love.graphics.polygon("fill", -12.8, -1, 12.8, -1, 3.8, 14.2, 0, 16.0, -3.8, 14.2)

    love.graphics.setColor(1.0, 0.65, 0.75, 0.65)
    love.graphics.ellipse("fill", -6.5, -2, 2.5, 4.5)

    love.graphics.setColor(1.0, 0.92, 0.45)
    local seeds = {
      { -6.5, 0 }, { -1.5, -1 }, { 3.5, -1 }, { 7.5, 0.5 },
      { -4.5, 5 }, { 0.5, 5.5 }, { 5.0, 5 },
      { -2.0, 10.5 }, { 2.2, 10.5 },
    }
    for _, s in ipairs(seeds) do
      love.graphics.ellipse("fill", s[1], s[2], 1.2, 1.8)
    end

    love.graphics.setColor(0.18, 0.68, 0.26)
    love.graphics.polygon("fill",
      -12, -9, -5, -12, 0, -9, 5, -12, 12, -9,
      6, -5.5, 0, -7.5, -6, -5.5
    )
    love.graphics.setColor(0.32, 0.84, 0.36)
    love.graphics.polygon("fill", -8, -10.5, 0, -13, 8, -10.5, 0, -8)
    love.graphics.setColor(0.20, 0.62, 0.22)
    love.graphics.setLineWidth(2.4)
    love.graphics.line(0, -12, 0, -17)

  elseif kindName == "grapes" then
    love.graphics.setColor(0.46, 0.28, 0.14)
    love.graphics.setLineWidth(2.6)
    love.graphics.line(0, -9, 0, -16, 3, -18)
    love.graphics.push()
    love.graphics.translate(7.5, -14.5)
    love.graphics.rotate(-0.3)
    love.graphics.setColor(0.22, 0.76, 0.30)
    love.graphics.ellipse("fill", 0, 0, 6.5, 3.5)
    love.graphics.pop()

    local cluster = {
      { -8.5, -5.5 }, { 0, -6.5 }, { 8.5, -5.5 },
      { -6.0, 1.5 },  { 0, 1.0 },  { 6.0, 1.5 },
      { -3.5, 8.0 },  { 3.5, 8.0 },
      { 0, 14.0 },
    }
    for _, g in ipairs(cluster) do
      love.graphics.setColor(0.36, 0.10, 0.56)
      love.graphics.circle("fill", g[1], g[2], 5.8)
      love.graphics.setColor(0.62, 0.24, 0.88)
      love.graphics.circle("fill", g[1], g[2] - 0.3, 4.7)
      love.graphics.setColor(0.92, 0.80, 1.0, 0.90)
      love.graphics.circle("fill", g[1] - 1.6, g[2] - 1.8, 1.5)
    end

  elseif kindName == "corn" then
    love.graphics.setColor(0.84, 0.60, 0.06)
    love.graphics.ellipse("fill", 0, -3, 8.2, 13.8)
    love.graphics.setColor(1.0, 0.86, 0.18)
    love.graphics.ellipse("fill", 0, -3, 6.8, 12.4)

    for row = -11, 4, 3.8 do
      for col = -3.8, 3.8, 3.8 do
        love.graphics.setColor(0.86, 0.62, 0.06, 0.85)
        love.graphics.circle("fill", col, row, 1.8)
        love.graphics.setColor(1.0, 0.94, 0.44)
        love.graphics.circle("fill", col - 0.3, row - 0.3, 1.2)
      end
    end

    love.graphics.push()
    love.graphics.translate(-7.5, 6.5)
    love.graphics.rotate(-0.48)
    love.graphics.setColor(0.16, 0.62, 0.22)
    love.graphics.ellipse("fill", 0, 0, 4.4, 10.5)
    love.graphics.setColor(0.32, 0.82, 0.34)
    love.graphics.ellipse("fill", -0.6, -0.5, 2.8, 8.2)
    love.graphics.pop()

    love.graphics.push()
    love.graphics.translate(7.5, 6.5)
    love.graphics.rotate(0.48)
    love.graphics.setColor(0.16, 0.62, 0.22)
    love.graphics.ellipse("fill", 0, 0, 4.4, 10.5)
    love.graphics.setColor(0.32, 0.82, 0.34)
    love.graphics.ellipse("fill", 0.6, -0.5, 2.8, 8.2)
    love.graphics.pop()

    love.graphics.setColor(0.20, 0.68, 0.26)
    love.graphics.ellipse("fill", 0, 12.5, 6.5, 4.2)

  elseif kindName == "tomato" then
    love.graphics.setColor(0.72, 0.08, 0.08)
    love.graphics.ellipse("fill", 0, 3.0, 15.2, 12.6)
    love.graphics.setColor(0.95, 0.18, 0.14)
    love.graphics.ellipse("fill", 0, 2.2, 13.8, 11.2)
    love.graphics.setColor(1.0, 0.42, 0.36, 0.55)
    love.graphics.ellipse("fill", -3.5, -1.5, 7.0, 4.5)
    love.graphics.setColor(1, 1, 1, 0.85)
    love.graphics.ellipse("fill", -7.5, -1.5, 2.2, 3.8)
    love.graphics.circle("fill", -7.0, 4.0, 1.3)

    local calyxAngles = { -2.7, -2.0, -1.1, -0.4, 0.35 }
    for _, ang in ipairs(calyxAngles) do
      love.graphics.push()
      love.graphics.translate(0, -8.5)
      love.graphics.rotate(ang)
      love.graphics.setColor(0.14, 0.54, 0.18)
      love.graphics.ellipse("fill", 5.5, 0, 5.5, 2.0)
      love.graphics.setColor(0.24, 0.78, 0.28)
      love.graphics.ellipse("fill", 5.0, -0.3, 4.5, 1.3)
      love.graphics.pop()
    end
    love.graphics.setColor(0.16, 0.60, 0.20)
    love.graphics.circle("fill", 0, -8.8, 2.8)
    love.graphics.setLineWidth(2.6)
    love.graphics.line(0, -9.5, 0.8, -14.0, 3.5, -16.0)

  elseif kindName == "lime" then
    love.graphics.push()
    love.graphics.rotate(-0.35)
    love.graphics.setColor(0.14, 0.48, 0.10)
    love.graphics.ellipse("fill", 0, 0, 14.5, 10.6)
    love.graphics.circle("fill", -14.5, 0, 3.6)
    love.graphics.circle("fill", 14.5, 0, 3.6)

    love.graphics.setColor(0.42, 0.86, 0.18)
    love.graphics.ellipse("fill", 0, 0, 13.0, 9.4)
    love.graphics.circle("fill", -13.5, 0, 2.6)
    love.graphics.circle("fill", 13.5, 0, 2.6)

    love.graphics.setColor(0.82, 1.0, 0.62, 0.85)
    love.graphics.ellipse("fill", -3.5, -4.2, 6.2, 2.4)

    love.graphics.setColor(0.18, 0.56, 0.12, 0.65)
    love.graphics.circle("fill", 4, 3.5, 1.0)
    love.graphics.circle("fill", 0, 5.2, 1.0)
    love.graphics.circle("fill", 7, 1.0, 1.0)

    love.graphics.push()
    love.graphics.translate(12.5, -6.5)
    love.graphics.rotate(-0.4)
    love.graphics.setColor(0.16, 0.62, 0.22)
    love.graphics.ellipse("fill", 0, 0, 5.5, 2.8)
    love.graphics.pop()
    love.graphics.pop()

  elseif kindName == "avocado" then
    love.graphics.setColor(0.14, 0.36, 0.14)
    love.graphics.circle("fill", 0, 5, 11.5)
    love.graphics.circle("fill", 0, -6.5, 7.5)
    love.graphics.polygon("fill", -11.2, 4, -7.2, -7, 7.2, -7, 11.2, 4)

    love.graphics.setColor(0.68, 0.88, 0.34)
    love.graphics.circle("fill", 0, 5, 9.4)
    love.graphics.circle("fill", 0, -6.2, 5.8)
    love.graphics.polygon("fill", -9.2, 4, -5.6, -6.5, 5.6, -6.5, 9.2, 4)

    love.graphics.setColor(0.86, 0.94, 0.48)
    love.graphics.circle("fill", 0, 5, 6.8)

    love.graphics.setColor(0.48, 0.28, 0.12)
    love.graphics.circle("fill", 0, 5.5, 5.0)
    love.graphics.setColor(0.72, 0.50, 0.30, 0.8)
    love.graphics.circle("fill", -1.6, 3.8, 1.6)

  elseif kindName == "mushroom" then
    love.graphics.setColor(0.76, 0.68, 0.60)
    love.graphics.polygon("fill", -5.2, 1, 5.2, 1, 6.8, 14.5, -6.8, 14.5)
    love.graphics.ellipse("fill", 0, 14.5, 6.8, 2.5)
    love.graphics.setColor(0.95, 0.91, 0.86)
    love.graphics.polygon("fill", -4.0, 1, 4.0, 1, 5.4, 13.8, -5.4, 13.8)
    love.graphics.ellipse("fill", 0, 13.8, 5.4, 2.0)

    love.graphics.setColor(0.56, 0.42, 0.32)
    love.graphics.ellipse("fill", 0, 2.2, 14.0, 4.0)

    love.graphics.setColor(0.76, 0.68, 0.60)
    love.graphics.arc("fill", "closed", 0, 1.5, 15.2, math.pi, math.pi * 2)
    love.graphics.setColor(0.96, 0.92, 0.86)
    love.graphics.arc("fill", "closed", 0, 1.2, 13.8, math.pi, math.pi * 2)

    love.graphics.setColor(0.86, 0.78, 0.68, 0.65)
    love.graphics.arc("fill", "closed", 2, 1.2, 11.5, -math.pi * 0.45, 0)
    love.graphics.setColor(1, 1, 1, 0.9)
    love.graphics.ellipse("fill", -5.5, -5.5, 3.8, 2.2)

  elseif kindName == "orange" then
    love.graphics.setColor(0.86, 0.42, 0.04)
    love.graphics.circle("fill", 0, 2, 13.8)
    love.graphics.setColor(1.0, 0.60, 0.08)
    love.graphics.circle("fill", 0, 1.4, 12.4)
    love.graphics.setColor(1.0, 0.84, 0.44, 0.8)
    love.graphics.ellipse("fill", -5.2, -2.5, 3.2, 5.0)
    love.graphics.setColor(0.90, 0.46, 0.04, 0.6)
    love.graphics.circle("fill", 5, 4, 1.0)
    love.graphics.circle("fill", 2, 8, 1.0)
    love.graphics.circle("fill", 7, -1, 1.0)
    love.graphics.setColor(0.20, 0.66, 0.24)
    love.graphics.circle("fill", 0, -10.5, 2.2)
    love.graphics.push()
    love.graphics.translate(5.5, -12.5)
    love.graphics.rotate(-0.4)
    love.graphics.ellipse("fill", 0, 0, 5.5, 2.8)
    love.graphics.pop()

  elseif kindName == "pear" then
    love.graphics.setColor(0.48, 0.68, 0.12)
    love.graphics.circle("fill", 0, 6, 10.8)
    love.graphics.circle("fill", 0, -5.5, 6.5)
    love.graphics.polygon("fill", -10.5, 5, -6.2, -6, 6.2, -6, 10.5, 5)

    love.graphics.setColor(0.72, 0.88, 0.24)
    love.graphics.circle("fill", 0, 5.5, 9.4)
    love.graphics.circle("fill", 0, -5.5, 5.4)
    love.graphics.polygon("fill", -9.2, 4.5, -5.2, -5.8, 5.2, -5.8, 9.2, 4.5)

    love.graphics.setColor(1.0, 0.62, 0.48, 0.45)
    love.graphics.circle("fill", 4.5, 6.5, 4.0)
    love.graphics.setColor(0.94, 1.0, 0.68, 0.8)
    love.graphics.ellipse("fill", -4.5, 4.5, 2.2, 4.5)

    love.graphics.setColor(0.46, 0.28, 0.12)
    love.graphics.setLineWidth(2.6)
    love.graphics.line(0, -10.5, 1.5, -16)
    love.graphics.push()
    love.graphics.translate(6.0, -13.5)
    love.graphics.rotate(-0.35)
    love.graphics.setColor(0.24, 0.72, 0.28)
    love.graphics.ellipse("fill", 0, 0, 5.2, 2.8)
    love.graphics.pop()

  elseif kindName == "taco" then
    love.graphics.setColor(0.24, 0.78, 0.28)
    love.graphics.circle("fill", -9, -1, 5.5)
    love.graphics.circle("fill", -3, -3.5, 5.8)
    love.graphics.circle("fill", 4, -3.5, 5.8)
    love.graphics.circle("fill", 9.5, -1, 5.2)
    love.graphics.setColor(0.95, 0.22, 0.22)
    love.graphics.circle("fill", -5.5, -2.5, 2.6)
    love.graphics.circle("fill", 2.5, -4.0, 2.6)
    love.graphics.circle("fill", 7.5, -1.5, 2.4)
    love.graphics.setColor(1.0, 0.86, 0.22)
    love.graphics.setLineWidth(2.2)
    love.graphics.line(-8, -3, -4, -1)
    love.graphics.line(-1, -4, 3, -1)
    love.graphics.line(5, -3.5, 9, -1)

    love.graphics.setColor(0.82, 0.56, 0.14)
    love.graphics.arc("fill", "closed", 0, 10, 16.5, math.pi, math.pi * 2)
    love.graphics.setColor(0.98, 0.76, 0.28)
    love.graphics.arc("fill", "closed", 0, 9.5, 15.0, math.pi, math.pi * 2)

    love.graphics.setColor(0.76, 0.48, 0.12, 0.75)
    love.graphics.circle("fill", -7, 4, 1.3)
    love.graphics.circle("fill", 0, 1, 1.4)
    love.graphics.circle("fill", 6.5, 5.5, 1.3)
    love.graphics.circle("fill", -2, 6.5, 1.1)

  elseif kindName == "chicken_leg" then
    love.graphics.push()
    love.graphics.rotate(-0.55)
    love.graphics.setColor(0.95, 0.93, 0.88)
    love.graphics.rectangle("fill", 4, -3.2, 11, 6.4, 2, 2)
    love.graphics.circle("fill", 15, -3.0, 3.6)
    love.graphics.circle("fill", 15, 3.0, 3.6)

    love.graphics.setColor(0.62, 0.30, 0.10)
    love.graphics.ellipse("fill", -4.5, 0, 12.2, 9.2)
    love.graphics.setColor(0.84, 0.46, 0.18)
    love.graphics.ellipse("fill", -5.0, -0.5, 10.8, 7.8)
    love.graphics.setColor(0.98, 0.74, 0.46, 0.8)
    love.graphics.ellipse("fill", -7.5, -3.5, 4.5, 2.2)
    love.graphics.pop()
  end

  love.graphics.pop()
end

return Foods
