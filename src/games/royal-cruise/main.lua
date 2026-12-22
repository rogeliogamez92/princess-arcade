-- Royal Cruise: No-Fail 3-Lane Royal Convertible Game for R36H (640x480)
-- Controls: Left/Right (steer lanes), A/B/X/Y or Space (musical horn "Beep-Beep!")
-- Quit: Escape (PC) or Start + Select (R36H)

local Audio = require("audio")
local World = require("world")
local Draw = require("draw")

local DEADZONE = 0.50
local RELEASE_DEADZONE = 0.25
local LANE_COOLDOWN = 0.28
local state = nil
local stickDir = 0
local laneCooldown = 0

local function tryChangeLane(delta)
  if laneCooldown > 0 then return end
  World.changeLane(state, delta, Audio)
  laneCooldown = LANE_COOLDOWN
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

local function isHornKey(key)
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
    tryChangeLane(-1)
  elseif key == "right" or key == "d" then
    tryChangeLane(1)
  elseif isHornKey(key) then
    World.triggerHorn(state, Audio)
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
    tryChangeLane(-1)
  elseif button == "dpright" then
    tryChangeLane(1)
  elseif button == "a" or button == "b" or button == "x" or button == "y" then
    World.triggerHorn(state, Audio)
  end
end

function love.update(dt)
  dt = math.min(dt, 0.05)

  if checkQuitCombo() then
    love.event.quit()
    return
  end

  if laneCooldown > 0 then
    laneCooldown = math.max(0, laneCooldown - dt)
  end

  -- Left-stick discrete lane switching on R36H (with hysteresis & cooldown)
  if state.mode == "playing" and love.joystick then
    local ax = 0
    for _, joy in ipairs(love.joystick.getJoysticks()) do
      if joy:isGamepad() then
        local v = joy:getGamepadAxis("leftx")
        if math.abs(v) > math.abs(ax) then ax = v end
      end
    end
    local newDir = stickDir
    if ax < -DEADZONE then
      newDir = -1
    elseif ax > DEADZONE then
      newDir = 1
    elseif math.abs(ax) < RELEASE_DEADZONE then
      newDir = 0
    end
    if newDir ~= 0 and newDir ~= stickDir then
      tryChangeLane(newDir)
    end
    stickDir = newDir
  else
    stickDir = 0
  end

  World.update(state, dt, Audio)
end

function love.draw()
  Draw.render(state)
end
