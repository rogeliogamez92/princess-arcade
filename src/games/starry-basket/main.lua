-- Starry Basket: No-Fail Catching Game for R36H (640x480)
-- Controls: Left / Right (D-Pad, Left Stick, Arrow Keys, A/D) + Princess Skip (A/B/X/Y, Space, Up, W)
-- Quit: Escape (PC) or Start + Select (R36H)

local Audio = require("audio")
local World = require("world")
local Draw = require("draw")

local DEADZONE = 0.40
local state = nil

local function checkQuitCombo()
  if not love.joystick then return false end
  for _, joy in ipairs(love.joystick.getJoysticks()) do
    if joy:isGamepad() and joy:isGamepadDown("start") and joy:isGamepadDown("back") then
      return true
    end
  end
  return false
end

local function getHorizontalInput()
  local dir = 0
  if package.config:sub(1, 1) == "\\" then
    if love.keyboard.isDown("left", "a") then dir = dir - 1 end
    if love.keyboard.isDown("right", "d") then dir = dir + 1 end
  end

  if love.joystick then
    for _, joy in ipairs(love.joystick.getJoysticks()) do
      if joy:isGamepad() then
        if joy:isGamepadDown("dpleft") then dir = dir - 1 end
        if joy:isGamepadDown("dpright") then dir = dir + 1 end
        local ax = joy:getGamepadAxis("leftx")
        if math.abs(ax) > DEADZONE then dir = dir + ax end
      else
        local ax = joy:getAxis(1) or 0
        if math.abs(ax) > DEADZONE then dir = dir + ax end
      end
    end
  end

  if dir < -1 then dir = -1 end
  if dir > 1 then dir = 1 end
  return dir
end

local function isAnyStartPressed()
  if package.config:sub(1, 1) == "\\" and love.keyboard.isDown("space", "return", "up", "w", "left", "right", "a", "d") then
    return true
  end
  if love.joystick then
    for _, joy in ipairs(love.joystick.getJoysticks()) do
      if joy:isGamepad() then
        if joy:isGamepadDown("a", "b", "x", "y", "start", "dpleft", "dpright") then
          return true
        end
        if math.abs(joy:getGamepadAxis("leftx")) > DEADZONE then
          return true
        end
      end
    end
  end
  return false
end

local function isSkipKey(key)
  return key == "space" or key == "up" or key == "w"
end

function love.load()
  love.math.setRandomSeed(os.time())
  Audio.load()
  state = World.newState()
  Audio.play(Audio.start)
end

function love.keypressed(key)
  if package.config:sub(1, 1) ~= "\\" then return end
  if key == "escape" then
    love.event.quit()
    return
  end
  if state.mode == "intro" then
    if state.introTimer > 0.35 then
      state.mode = "playing"
      if isSkipKey(key) then
        state.princess.skipBuffer = 0.16
      end
    end
    return
  end
  if state.mode == "win" then
    if state.winTimer > 1.5 then
      World.startNextLevel(state)
    end
    return
  end
  if isSkipKey(key) then
    state.princess.skipBuffer = 0.16
  end
end

function love.gamepadpressed(joy, button)
  if button == "a" or button == "b" or button == "x" or button == "y" then
    if state.mode == "intro" then
      if state.introTimer > 0.35 then
        state.mode = "playing"
        state.princess.skipBuffer = 0.16
      end
      return
    elseif state.mode == "win" then
      if state.winTimer > 1.5 then
        World.startNextLevel(state)
      end
      return
    end
    state.princess.skipBuffer = 0.16
  end
end

function love.update(dt)
  dt = math.min(dt, 0.05)
  state.bgTime = state.bgTime + dt

  if checkQuitCombo() then
    love.event.quit()
    return
  end

  if state.mode == "intro" then
    state.introTimer = state.introTimer + dt
    World.updateIntro(state, dt)
    if state.introTimer >= 3.8 or (state.introTimer > 0.35 and isAnyStartPressed()) then
      state.mode = "playing"
    end
    return
  end

  if state.mode == "win" then
    World.updateWin(state, dt)
    if state.winTimer >= 3.0 or (state.winTimer > 1.5 and isAnyStartPressed()) then
      World.startNextLevel(state)
    end
    return
  end

  local inputX = getHorizontalInput()
  World.update(state, dt, inputX, Audio)
end

function love.draw()
  Draw.world(state)
end
