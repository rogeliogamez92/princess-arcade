-- Star Pop: No-Fail Princess Magic Wand Game for R36H (640x480)
-- Controls: D-Pad / Left Stick (R36H) or Arrow Keys / WASD (PC) to move
--           A / B / X / Y / Up (R36H) or Space / Enter / Up / W (PC) to cast starbeam
-- Quit: Escape (PC) or Start + Select (R36H)

local Audio = require("audio")
local World = require("world")
local Draw  = require("draw")

local DEADZONE = 0.40
local fireQueued = false
local prevGamepadFire = false

function love.load()
  math.randomseed(os.time())
  Audio.load()
  Draw.load()
  World.load()
  Audio.playStart()
end

local IS_WINDOWS = package.config:sub(1, 1) == "\\"

function love.keypressed(key, _, isrepeat)
  if not IS_WINDOWS or isrepeat then return end

  if key == "escape" then
    love.event.quit()
    return
  end

  if World.state == "intro" and World.introTimer > 0.35 then
    World.startPlayingFromIntro()
    return
  end

  if World.state == "win" and World.winTimer > 1.4 then
    World.advanceFromWin()
    return
  end

  if key == "space" or key == "return" or key == "up" or key == "w" or key == "z" or key == "x" then
    fireQueued = true
  end
end

local function readInput()
  local dx = 0
  local anySkip = false
  local fireHeld = false

  if IS_WINDOWS and love.keyboard.isDown("left", "a") then dx = dx - 1 end
  if IS_WINDOWS and love.keyboard.isDown("right", "d") then dx = dx + 1 end
  if IS_WINDOWS and love.keyboard.isDown("space", "return", "up", "w", "z", "x") then
    fireHeld = true
    anySkip = true
  end
  if dx ~= 0 then
    anySkip = true
  end

  local gamepadFireNow = false
  local j = love.joystick and love.joystick.getJoysticks()[1]
  if j then
    if j:isGamepadDown("start") and j:isGamepadDown("back") then
      love.event.quit()
    end

    local ax = j:isGamepad() and j:getGamepadAxis("leftx") or (j:getAxis(1) or 0)
    if math.abs(ax) > DEADZONE then
      dx = ax
      anySkip = true
    end

    if j:isGamepadDown("dpleft") then
      dx = -1
      anySkip = true
    elseif j:isGamepadDown("dpright") then
      dx = 1
      anySkip = true
    end

    if j:isGamepadDown("a", "b", "x", "y", "dpup") then
      gamepadFireNow = true
      fireHeld = true
      anySkip = true
    elseif j:isGamepadDown("start") then
      anySkip = true
    end
  end

  local firePressed = fireQueued or (gamepadFireNow and not prevGamepadFire)
  prevGamepadFire = gamepadFireNow
  fireQueued = false

  return dx, firePressed, fireHeld, anySkip
end

function love.update(dt)
  dt = math.min(dt, 0.05)
  local dx, firePressed, fireHeld, anySkip = readInput()
  World.update(dt, dx, firePressed, fireHeld, anySkip)
end

function love.draw()
  Draw.render()
end
