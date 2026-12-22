-- Princess Snake: No-Fail Game for R36H (640x480)
-- Controls: D-Pad / Left Stick (R36H) or Arrow Keys / WASD (PC)
-- Quit: Escape (PC) or Start + Select (R36H)

local Audio = require("audio")
local Foods = require("foods")
local Draw  = require("draw")

local W, H = 640, 480
local SPEED = 175
local DEADZONE = 0.40
local HEAD_RADIUS = 20
local FOOD_RADIUS = 22
local SEGMENT_SPACING = 18
local START_SEGMENTS = 5
local MAX_SEGMENTS = 60
local FRUITS_PER_LEVEL = 10

local state = "intro" -- "intro", "playing", or "win"
local level = 1
local score = 0
local introTimer = 0
local winTimer = 0
local bgTime = 0

local head = { x = W / 2, y = H / 2, dirX = 1, dirY = 0, happyTimer = 0, mouthOpen = 0 }
local trail = {}
local segments = START_SEGMENTS
local trailSparkleTimer = 0

local food = { x = 460, y = 240, vx = 0, vy = 0, pulse = 0, kind = 1 }
local particles = {}
local balloons = {}
local bgSparkles = {}
local hudFont = nil

local function getFoodSpeed(lvl)
  if lvl <= 1 then return 0 end
  return math.min(135, 35 + (lvl - 2) * 25)
end

local function spawnFood()
  local marginX, marginTop, marginBot = 65, 80, 65
  local fx, fy
  for _ = 1, 10 do
    fx = math.random(marginX, W - marginX)
    fy = math.random(marginTop, H - marginBot)
    if math.sqrt((fx - head.x) ^ 2 + (fy - head.y) ^ 2) > 110 then
      break
    end
  end
  food.x = fx
  food.y = fy
  food.kind = (food.kind % #Foods.LIST) + 1

  local spd = getFoodSpeed(level)
  if spd > 0 then
    local angle = math.random() * math.pi * 2
    food.vx = math.cos(angle) * spd
    food.vy = math.sin(angle) * spd
  else
    food.vx = 0
    food.vy = 0
  end
end

local function spawnSparkles(x, y, count)
  count = count or 20
  local colors = Draw.PRINCESS_COLORS
  local shapes = { "heart", "star", "dot" }
  for _ = 1, count do
    local angle = math.random() * math.pi * 2
    local spd = math.random(55, 200)
    table.insert(particles, {
      x = x,
      y = y,
      vx = math.cos(angle) * spd,
      vy = math.sin(angle) * spd,
      life = 0.6 + math.random() * 0.35,
      maxLife = 0.95,
      size = math.random(5, 10),
      color = colors[math.random(#colors)],
      shape = shapes[math.random(#shapes)],
    })
  end
end

local function spawnBalloons()
  balloons = {}
  local balloonColors = {
    { 1.00, 0.42, 0.72 },
    { 1.00, 0.84, 0.32 },
    { 0.78, 0.52, 1.00 },
    { 0.42, 0.84, 1.00 },
    { 1.00, 0.64, 0.50 },
    { 0.52, 0.92, 0.62 },
  }
  for i = 1, 16 do
    table.insert(balloons, {
      x = 45 + ((i - 1) / 15) * (W - 90) + math.random(-18, 18),
      y = H + math.random(25, 220),
      vy = math.random(75, 125),
      swayPhase = math.random() * math.pi * 2,
      swaySpeed = 1.8 + math.random() * 1.4,
      swayAmp = 10 + math.random() * 14,
      r = math.random(18, 25),
      color = balloonColors[((i - 1) % #balloonColors) + 1],
    })
  end
end

local function resetRound()
  score = 0
  segments = START_SEGMENTS
  head.x = W / 2
  head.y = H / 2
  head.dirX = 1
  head.dirY = 0
  head.happyTimer = 0
  head.mouthOpen = 0
  trail = {}
  for i = 0, segments * 4 do
    table.insert(trail, { x = head.x - i * 4, y = head.y })
  end
  spawnFood()
end

function love.load()
  math.randomseed(os.time())
  love.graphics.setBackgroundColor(0.22, 0.10, 0.24)
  hudFont = love.graphics.newFont(22)

  Audio.load()
  Audio.playStart()

  for _ = 1, 28 do
    table.insert(bgSparkles, {
      x = math.random(25, W - 25),
      y = math.random(25, H - 25),
      phase = math.random() * math.pi * 2,
      speed = 1.5 + math.random() * 2.0,
      size = 3 + math.random() * 4,
      isHeart = (math.random() < 0.35),
    })
  end

  resetRound()
end

local IS_WINDOWS = package.config:sub(1, 1) == "\\"

function love.keypressed(key)
  if not IS_WINDOWS then return end
  if key == "escape" then
    love.event.quit()
  end
  if state == "intro" then
    state = "playing"
    return
  end
  if state == "win" and winTimer > 2.5 then
    level = level + 1
    state = "playing"
    resetRound()
  end
end

local function getInput()
  local dx, dy = 0, 0

  if IS_WINDOWS then
    if love.keyboard.isDown("left", "a") then dx = dx - 1 end
    if love.keyboard.isDown("right", "d") then dx = dx + 1 end
    if love.keyboard.isDown("up", "w") then dy = dy - 1 end
    if love.keyboard.isDown("down", "s") then dy = dy + 1 end
  end

  local j = love.joystick and love.joystick.getJoysticks()[1]
  local anyGamepadPress = false
  if j then
    if j:isGamepadDown("start") and j:isGamepadDown("back") then
      love.event.quit()
    end
    local ax = j:isGamepad() and j:getGamepadAxis("leftx") or (j:getAxis(1) or 0)
    local ay = j:isGamepad() and j:getGamepadAxis("lefty") or (j:getAxis(2) or 0)
    if math.abs(ax) > DEADZONE then dx = ax end
    if math.abs(ay) > DEADZONE then dy = ay end

    if j:isGamepadDown("dpleft") then dx = -1 end
    if j:isGamepadDown("dpright") then dx = 1 end
    if j:isGamepadDown("dpup") then dy = -1 end
    if j:isGamepadDown("dpdown") then dy = 1 end

    if j:isGamepadDown("a", "b", "x", "y", "start") then
      anyGamepadPress = true
    end
  end

  local len = math.sqrt(dx * dx + dy * dy)
  if len > 1 then
    dx, dy = dx / len, dy / len
  end
  return dx, dy, anyGamepadPress
end

function love.update(dt)
  bgTime = bgTime + dt
  food.pulse = food.pulse + dt * 4

  for i = #particles, 1, -1 do
    local p = particles[i]
    p.x = p.x + p.vx * dt
    p.y = p.y + p.vy * dt
    p.life = p.life - dt
    if p.life <= 0 then
      table.remove(particles, i)
    end
  end

  local dx, dy, anyGamepadPress = getInput()

  if state == "intro" then
    introTimer = introTimer + dt
    if introTimer >= 3.8 or (introTimer > 0.35 and (dx ~= 0 or dy ~= 0 or anyGamepadPress)) then
      state = "playing"
    end
    return
  end

  if state == "win" then
    winTimer = winTimer + dt
    for _, b in ipairs(balloons) do
      b.y = b.y - b.vy * dt
      b.swayPhase = b.swayPhase + b.swaySpeed * dt
    end
    if math.random() < dt * 4 then
      spawnSparkles(math.random(80, W - 80), math.random(80, H - 80), 8)
    end
    if winTimer >= 5.5 or (winTimer > 2.5 and anyGamepadPress) then
      level = level + 1
      state = "playing"
      resetRound()
    end
    return
  end

  if head.happyTimer > 0 then
    head.happyTimer = math.max(0, head.happyTimer - dt)
  end

  -- Move snake
  if dx ~= 0 or dy ~= 0 then
    local len = math.sqrt(dx * dx + dy * dy)
    head.dirX = dx / len
    head.dirY = dy / len

    head.x = (head.x + dx * SPEED * dt) % W
    head.y = (head.y + dy * SPEED * dt) % H

    local last = trail[1]
    local dist = math.sqrt((head.x - last.x) ^ 2 + (head.y - last.y) ^ 2)
    if dist >= 4 or dist > 100 then
      table.insert(trail, 1, { x = head.x, y = head.y })
      local maxTrail = (MAX_SEGMENTS + 2) * 6
      while #trail > maxTrail do
        table.remove(trail)
      end
    end

    trailSparkleTimer = trailSparkleTimer + dt
    if trailSparkleTimer >= 0.08 then
      trailSparkleTimer = 0
      local tailIdx = math.min(#trail, segments * math.max(1, math.floor(SEGMENT_SPACING / 4)) + 1)
      local tailPt = trail[tailIdx]
      if tailPt then
        local colors = Draw.PRINCESS_COLORS
        table.insert(particles, {
          x = tailPt.x + math.random(-6, 6),
          y = tailPt.y + math.random(-6, 6),
          vx = math.random(-15, 15),
          vy = math.random(-15, 15),
          life = 0.45,
          maxLife = 0.45,
          size = math.random(3, 5),
          color = colors[math.random(#colors)],
          shape = (math.random() < 0.4) and "star" or "dot",
        })
      end
    end
  end

  -- Move food on Level 2+
  if food.vx ~= 0 or food.vy ~= 0 then
    food.x = food.x + food.vx * dt
    food.y = food.y + food.vy * dt

    local padX, padTop, padBot = 45, 70, 45
    if food.x < padX then
      food.x, food.vx = padX, math.abs(food.vx)
    elseif food.x > W - padX then
      food.x, food.vx = W - padX, -math.abs(food.vx)
    end
    if food.y < padTop then
      food.y, food.vy = padTop, math.abs(food.vy)
    elseif food.y > H - padBot then
      food.y, food.vy = H - padBot, -math.abs(food.vy)
    end
  end

  -- Check food proximity & collection
  local distToFood = math.sqrt((head.x - food.x) ^ 2 + (head.y - food.y) ^ 2)
  local targetOpen = (distToFood < 95) and 1 or 0
  head.mouthOpen = head.mouthOpen + (targetOpen - head.mouthOpen) * math.min(1, dt * 14)

  if distToFood < HEAD_RADIUS + FOOD_RADIUS then
    score = score + 1
    head.happyTimer = 0.65
    if segments < MAX_SEGMENTS then
      segments = segments + 1
    end
    spawnSparkles(food.x, food.y, 22)

    if score >= FRUITS_PER_LEVEL then
      state = "win"
      winTimer = 0
      spawnBalloons()
      spawnSparkles(W / 2, H / 2, 40)
      Audio.playWin()
    else
      Audio.playEat(score)
      spawnFood()
    end
  end
end

function love.draw()
  -- Cozy royal berry/rose ambient glows
  love.graphics.setColor(0.36, 0.14, 0.34, 0.45)
  love.graphics.circle("fill", W * 0.2, H * 0.25, 180)
  love.graphics.setColor(0.30, 0.12, 0.38, 0.45)
  love.graphics.circle("fill", W * 0.8, H * 0.75, 200)

  -- Twinkling background hearts & stars
  for _, s in ipairs(bgSparkles) do
    local a = 0.16 + 0.22 * (0.5 + 0.5 * math.sin(bgTime * s.speed + s.phase))
    love.graphics.setColor(1.0, 0.62, 0.85, a)
    if s.isHeart then
      Draw.heart(s.x, s.y, s.size)
    else
      Draw.starShape(s.x, s.y, s.size, s.size * 0.45)
    end
  end

  -- Intro showcase of all foods
  if state == "intro" then
    Draw.crown(W / 2, 46, 1.8)
    local cols = 5
    local startX, startY = 100, 145
    local gapX, gapY = 110, 110
    for i, kindName in ipairs(Foods.LIST) do
      local col = (i - 1) % cols
      local row = math.floor((i - 1) / cols)
      local fx = startX + col * gapX
      local fy = startY + row * gapY
      local pop = math.min(1, math.max(0, (introTimer - (i - 1) * 0.06) * 5))
      local bob = math.sin(introTimer * 5 + i * 0.6) * 5
      local wiggle = math.sin(introTimer * 6 + i) * 0.12
      if pop > 0 then
        love.graphics.push()
        love.graphics.translate(fx, fy + bob)
        love.graphics.rotate(wiggle)
        Foods.draw(kindName, 0, 0, 1.05 * pop, FOOD_RADIUS)
        love.graphics.pop()
      end
    end
    return
  end

  -- Playing food & snake
  if state == "playing" then
    local scale = 1.12 + math.sin(food.pulse) * 0.10
    Foods.draw(Foods.LIST[food.kind], food.x, food.y, scale, FOOD_RADIUS)
    Draw.snake(head, trail, segments, HEAD_RADIUS, SEGMENT_SPACING, bgTime)
  end

  -- Sparkle particles
  for _, p in ipairs(particles) do
    local alpha = math.max(0, p.life / p.maxLife)
    love.graphics.setColor(p.color[1], p.color[2], p.color[3], alpha)
    if p.shape == "heart" then
      Draw.heart(p.x, p.y, p.size * alpha)
    elseif p.shape == "star" then
      Draw.starShape(p.x, p.y, p.size * alpha, p.size * 0.45 * alpha)
    else
      love.graphics.circle("fill", p.x, p.y, p.size * 0.7 * alpha)
    end
  end

  -- Friendly Princess HUD (top bar)
  love.graphics.setFont(hudFont)
  love.graphics.setColor(0.14, 0.06, 0.18, 0.85)
  love.graphics.rectangle("fill", 12, 10, 138, 38, 18, 18)
  love.graphics.setColor(1.0, 0.55, 0.80, 0.70)
  love.graphics.setLineWidth(2)
  love.graphics.rectangle("line", 12, 10, 138, 38, 18, 18)
  love.graphics.setColor(1.0, 0.40, 0.70)
  Draw.heart(32, 29, 10)
  love.graphics.setColor(1.0, 0.92, 0.97)
  love.graphics.print(string.format("%d / %d", score, FRUITS_PER_LEVEL), 52, 16)

  love.graphics.setColor(0.14, 0.06, 0.18, 0.85)
  love.graphics.rectangle("fill", W - 118, 10, 106, 38, 18, 18)
  love.graphics.setColor(1.0, 0.55, 0.80, 0.70)
  love.graphics.setLineWidth(2)
  love.graphics.rectangle("line", W - 118, 10, 106, 38, 18, 18)
  Draw.crown(W - 92, 30, 0.75)
  love.graphics.setColor(1.0, 0.92, 0.97)
  love.graphics.print(tostring(level), W - 64, 16)

  -- No-reading win celebration: balloons + dancing princess snake + dancing foods!
  if state == "win" then
    love.graphics.setColor(0.14, 0.05, 0.18, 0.45)
    love.graphics.rectangle("fill", 0, 0, W, H)

    Draw.balloons(balloons)
    Draw.dancingSnake(W / 2, H / 2 - 20, winTimer, HEAD_RADIUS)

    -- Dancing fruits & veggies along the bottom
    local count = 8
    local spacing = (W - 90) / (count - 1)
    for i = 1, count do
      local kindName = Foods.LIST[((level * 3 + i - 1) % #Foods.LIST) + 1]
      local fx = 45 + (i - 1) * spacing
      local hop = math.abs(math.sin(winTimer * 5.5 + i * 0.7)) * 22
      local tilt = math.sin(winTimer * 5.5 + i * 0.7) * 0.25
      love.graphics.push()
      love.graphics.translate(fx, H - 62 - hop)
      love.graphics.rotate(tilt)
      Foods.draw(kindName, 0, 0, 0.82, FOOD_RADIUS)
      love.graphics.pop()
    end
  end
end
