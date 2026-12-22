-- main.lua: Candy Drop (R36H LÖVE2D 640x480)

local Audio = require("audio")
local World = require("world")
local Draw = require("draw")

local state = "intro" -- "intro" | "playing" | "win"
local introTimer = 0
local winTimer = 0
local world = nil

-- Shared discrete-input cooldown & stick hysteresis (prevents R36H double-moves)
local moveCooldown = 0
local MOVE_COOLDOWN = 0.28
local stickDir = 0
local STICK_ENGAGE = 0.50
local STICK_RELEASE = 0.25

local function startPlaying(level)
  state = "playing"
  world = World.init(level or 1)
  moveCooldown = 0.20
  Audio.play(Audio.start)
end

local function checkQuitCombo()
  if not love.joystick then return end
  for _, js in ipairs(love.joystick.getJoysticks()) do
    local startDown = js:isGamepadDown("start") or js:isDown(8) or js:isDown(10)
    local selectDown = js:isGamepadDown("back") or js:isDown(7) or js:isDown(9)
    if startDown and selectDown then
      love.event.quit()
      return
    end
  end
end

local function handleDirection(dir)
  if state == "intro" then
    if introTimer >= 0.35 then
      startPlaying(1)
    end
    return
  elseif state == "win" then
    if winTimer >= 1.5 then
      startPlaying(world.level + 1)
    end
    return
  end

  if moveCooldown <= 0 and world then
    if World.moveLane(world, dir, Audio) then
      moveCooldown = MOVE_COOLDOWN
    end
  end
end

local function handleDrop()
  if state == "intro" then
    if introTimer >= 0.35 then
      startPlaying(1)
    end
    return
  elseif state == "win" then
    if winTimer >= 1.5 then
      startPlaying(world.level + 1)
    end
    return
  end

  if world then
    World.tryDrop(world, Audio)
  end
end

function love.load()
  love.math.setRandomSeed(os.time())
  Audio.load()
  Draw.load()
  state = "intro"
  introTimer = 0
  Audio.play(Audio.start)
end

function love.update(dt)
  dt = math.min(dt, 0.05)
  checkQuitCombo()

  if moveCooldown > 0 then
    moveCooldown = math.max(0, moveCooldown - dt)
  end

  -- Left-stick hysteresis polling for R36H
  if love.joystick then
    local axisX = 0
    for _, js in ipairs(love.joystick.getJoysticks()) do
      local gx = js:getGamepadAxis("leftx")
      if math.abs(gx) > math.abs(axisX) then
        axisX = gx
      end
    end
    if stickDir == 0 then
      if axisX <= -STICK_ENGAGE then
        stickDir = -1
        handleDirection(-1)
      elseif axisX >= STICK_ENGAGE then
        stickDir = 1
        handleDirection(1)
      end
    else
      if math.abs(axisX) < STICK_RELEASE then
        stickDir = 0
      end
    end
  end

  if state == "intro" then
    introTimer = introTimer + dt
    if introTimer >= 3.8 then
      startPlaying(1)
    end
  elseif state == "playing" then
    World.update(world, dt, Audio)
    if world.levelComplete then
      state = "win"
      winTimer = 0
    end
  elseif state == "win" then
    winTimer = winTimer + dt
    World.update(world, dt, nil)
    if winTimer >= 3.0 then
      startPlaying(world.level + 1)
    end
  end
end

function love.draw()
  if state == "intro" then
    Draw.drawIntro(introTimer)
  elseif state == "playing" then
    Draw.drawWorld(world)
  elseif state == "win" then
    Draw.drawWin(world, winTimer)
  end
end

local IS_WINDOWS = package.config:sub(1, 1) == "\\"

function love.keypressed(key, _, isrepeat)
  if not IS_WINDOWS or isrepeat then return end
  if key == "escape" then
    love.event.quit()
    return
  end
  if key == "left" or key == "a" then
    handleDirection(-1)
  elseif key == "right" or key == "d" then
    handleDirection(1)
  elseif key == "space" or key == "down" or key == "s" or key == "return" or key == "z" or key == "x" then
    handleDrop()
  end
end

function love.gamepadpressed(_, button)
  if button == "dpleft" then
    handleDirection(-1)
  elseif button == "dpright" then
    handleDirection(1)
  elseif button == "a" or button == "b" or button == "x" or button == "y" or button == "dpdown" then
    handleDrop()
  end
end
