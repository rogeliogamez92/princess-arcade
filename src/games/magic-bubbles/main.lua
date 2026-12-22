-- Magic Bubbles: No-Fail Fairy Bubble Game for R36H (640x480)
-- Controls: D-Pad / Left Stick (R36H) or Arrow Keys / WASD (PC) to fly
--           A / B / X / Y (R36H) or Space / Enter (PC) to wave magic wand
-- Quit: Escape (PC) or Start + Select (R36H)

local Audio = require("audio")
local World = require("world")
local Draw  = require("draw")

local DEADZONE = 0.40
local actionQueued = false
local prevGamepadAction = false

function love.load()
  math.randomseed(os.time())
  Audio.load()
  Draw.load()
  World.load()
  Audio.playStart()
end

local IS_WINDOWS = package.config:sub(1, 1) == "\\"

function love.keypressed(key)
  if not IS_WINDOWS then return end
  if key == "escape" then
    love.event.quit()
    return
  end

  if World.state == "intro" and World.introTimer > 0.35 then
    World.startPlayingFromIntro()
    return
  end

  if World.state == "win" and World.winTimer > 1.5 then
    World.advanceFromWin()
    return
  end

  if key == "space" or key == "return" or key == "z" or key == "x" then
    actionQueued = true
  end
end

local function readInput()
  local dx, dy = 0, 0
  local anySkip = false

  if IS_WINDOWS then
    if love.keyboard.isDown("left", "a") then dx = dx - 1 end
    if love.keyboard.isDown("right", "d") then dx = dx + 1 end
    if love.keyboard.isDown("up", "w") then dy = dy - 1 end
    if love.keyboard.isDown("down", "s") then dy = dy + 1 end
  end

  if dx ~= 0 or dy ~= 0 then
    anySkip = true
  end

  local gamepadActionNow = false
  local j = love.joystick and love.joystick.getJoysticks()[1]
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

    if j:isGamepadDown("a", "b", "x", "y") then
      gamepadActionNow = true
      anySkip = true
    elseif j:isGamepadDown("start") then
      anySkip = true
    end
  end

  local actionPressed = actionQueued or (gamepadActionNow and not prevGamepadAction)
  prevGamepadAction = gamepadActionNow
  actionQueued = false

  return dx, dy, actionPressed, anySkip
end

function love.update(dt)
  dt = math.min(dt, 0.05)
  local dx, dy, actionPressed, anySkip = readInput()
  World.update(dt, dx, dy, actionPressed, anySkip)
end

function love.draw()
  Draw.render()
end
