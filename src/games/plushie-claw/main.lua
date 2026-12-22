-- Plushie Claw: No-Fail Pastel Claw Machine for R36H (640x480)
-- Controls: Left/Right (move claw), A/B/X/Y or Space (drop claw)
-- Quit: Escape (PC) or Start + Select (R36H)

local Audio = require("audio")
local World = require("world")
local Draw = require("draw")

local DEADZONE = 0.30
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

local function isDropKey(key)
  return key == "space" or key == "return" or key == "z" or key == "x"
end

local function readMoveDir()
  local dir = 0
  if package.config:sub(1, 1) == "\\" then
    if love.keyboard.isDown("left", "a") then dir = dir - 1 end
    if love.keyboard.isDown("right", "d") then dir = dir + 1 end
  end

  if dir == 0 and love.joystick then
    for _, joy in ipairs(love.joystick.getJoysticks()) do
      if joy:isGamepad() then
        if joy:isGamepadDown("dpleft") then dir = dir - 1 end
        if joy:isGamepadDown("dpright") then dir = dir + 1 end
        if dir == 0 then
          local ax = joy:getGamepadAxis("leftx")
          if ax < -DEADZONE then
            dir = -1
          elseif ax > DEADZONE then
            dir = 1
          end
        end
      end
    end
  end

  if dir < 0 then return -1 end
  if dir > 0 then return 1 end
  return 0
end

function love.load()
  love.math.setRandomSeed(os.time())
  Audio.load()
  state = World.newState()
  Audio.play(Audio.start)
end

function love.keypressed(key, _, isrepeat)
  if package.config:sub(1, 1) ~= "\\" or isrepeat then return end
  if key == "escape" then
    love.event.quit()
    return
  end

  if state.mode == "intro" then
    if state.introTimer > 0.35 then
      state.mode = "playing"
    end
    return
  end

  if state.mode == "win" then
    if state.winTimer > 1.5 then
      World.startNextLevel(state)
    end
    return
  end

  if isDropKey(key) then
    World.triggerDrop(state, Audio)
  end
end

function love.gamepadpressed(_, button)
  if checkQuitCombo() then
    love.event.quit()
    return
  end

  if state.mode == "intro" then
    if state.introTimer > 0.35 then
      state.mode = "playing"
    end
    return
  end

  if state.mode == "win" then
    if state.winTimer > 1.5 then
      World.startNextLevel(state)
    end
    return
  end

  if button == "a" or button == "b" or button == "x" or button == "y" then
    World.triggerDrop(state, Audio)
  end
end

function love.update(dt)
  dt = math.min(dt, 0.05)

  if checkQuitCombo() then
    love.event.quit()
    return
  end

  local moveDir = (state.mode == "playing") and readMoveDir() or 0
  World.update(state, dt, moveDir, Audio)
end

function love.draw()
  Draw.render(state)
end
