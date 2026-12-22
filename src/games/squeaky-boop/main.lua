-- Squeaky Boop: No-Fail Whac-A-Mole Fairy Garden Game for R36H (640x480)
-- Controls: Left/Right (move between mushroom spots), A/B/X/Y or Space (squeaky boop!)
-- Quit: Escape (PC) or Start + Select (R36H)

local Audio = require("audio")
local World = require("world")
local Draw = require("draw")

local DEADZONE = 0.50
local RELEASE_DEADZONE = 0.25
local MOVE_COOLDOWN = 0.28

local state = nil
local stickDir = 0
local moveCooldown = 0

local function tryMove(delta)
  if moveCooldown > 0 then return end
  World.moveSpot(state, delta, Audio)
  moveCooldown = MOVE_COOLDOWN
end

local function checkQuitCombo()
  if not love.joystick then return false end
  for _, joy in ipairs(love.joystick.getJoysticks()) do
    if joy:isGamepad() and joy:isGamepadDown("start") and joy:isGamepadDown("back") then
      return true
    end
  end
  return false
end

local function isBoopKey(key)
  return key == "space" or key == "return" or key == "z" or key == "x"
end

function love.load()
  love.math.setRandomSeed(os.time())
  Audio.load()
  state = World.newState()
  Audio.play(Audio.start)
end

local IS_WINDOWS = package.config:sub(1, 1) == "\\"

function love.keypressed(key, _, isrepeat)
  if not IS_WINDOWS or isrepeat then return end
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

  if key == "left" or key == "a" then
    tryMove(-1)
  elseif key == "right" or key == "d" then
    tryMove(1)
  elseif isBoopKey(key) then
    World.triggerBoop(state, Audio)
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

  if button == "dpleft" then
    tryMove(-1)
  elseif button == "dpright" then
    tryMove(1)
  elseif button == "a" or button == "b" or button == "x" or button == "y" then
    World.triggerBoop(state, Audio)
  end
end

local function pollStick()
  if not love.joystick then return end
  local axis = 0
  for _, joy in ipairs(love.joystick.getJoysticks()) do
    if joy:isGamepad() then
      local lx = joy:getGamepadAxis("leftx")
      if math.abs(lx) > math.abs(axis) then
        axis = lx
      end
    end
  end

  if stickDir == 0 then
    if axis <= -DEADZONE then
      stickDir = -1
      if state.mode == "intro" and state.introTimer > 0.35 then
        state.mode = "playing"
      elseif state.mode == "playing" then
        tryMove(-1)
      end
    elseif axis >= DEADZONE then
      stickDir = 1
      if state.mode == "intro" and state.introTimer > 0.35 then
        state.mode = "playing"
      elseif state.mode == "playing" then
        tryMove(1)
      end
    end
  else
    if math.abs(axis) < RELEASE_DEADZONE then
      stickDir = 0
    end
  end
end

function love.update(dt)
  if checkQuitCombo() then
    love.event.quit()
    return
  end

  if moveCooldown > 0 then
    moveCooldown = math.max(0, moveCooldown - dt)
  end

  pollStick()
  World.update(state, dt, Audio)
end

function love.draw()
  Draw.render(state)
end
