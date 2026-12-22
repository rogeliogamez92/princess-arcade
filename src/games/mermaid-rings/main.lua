-- Mermaid Rings: Underwater Ring-Toss Toy for R36H (640x480)
-- Controls:
--   A / B / X / Y (or Space / Right / Up / D): Right-side water jet
--   D-Pad Left / Left Arrow / A: Left-side water jet
--   Escape (PC) or Start + Select (R36H): Quit

local Audio = require("audio")
local World = require("world")
local Draw = require("draw")

local state = nil
local hudFont = nil
local stickLeftCooldown = 0
local stickRightCooldown = 0
local l2Held = false
local r2Held = false
local lastAYSide = "right" -- tracks last pressed between A ("right") and Y ("left")

local function checkQuitCombo()
  if not love.joystick then return false end
  for _, joy in ipairs(love.joystick.getJoysticks()) do
    if joy:isGamepad() and joy:isGamepadDown("start") and joy:isGamepadDown("back") then
      return true
    end
  end
  return false
end

local function handleAction(side)
  if state.mode == "intro" then
    if state.introTimer >= World.INTRO_SKIP_DELAY then
      state.mode = "playing"
      World.fireJet(state, side)
    end
    return
  end

  if state.mode == "win" then
    if state.winTimer >= 1.5 then
      World.startLevel(state, state.level + 1)
    end
    return
  end

  World.fireJet(state, side)
end

function love.load()
  love.math.setRandomSeed(os.time())
  hudFont = love.graphics.newFont(22)
  Audio.load()
  state = World.newState()
  Audio.play(Audio.start)
end

local IS_WINDOWS = package.config:sub(1, 1) == "\\"

function love.keypressed(key)
  if not IS_WINDOWS then return end
  if key == "escape" then
    love.event.quit()
    return
  end

  if key == "left" or key == "a" or key == "q" then
    handleAction("left")
  elseif key == "space" or key == "return" or key == "right" or key == "up" or key == "d" or key == "w" or key == "z" or key == "x" or key == "e" then
    handleAction("right")
  end
end

function love.gamepadpressed(_, button)
  if button == "a" then
    lastAYSide = "right"
    handleAction("right")
  elseif button == "y" then
    lastAYSide = "left"
    handleAction("left")
  elseif button == "b" or button == "x" then
    local opposite = (lastAYSide == "right") and "left" or "right"
    handleAction(opposite)
  elseif button == "dpright" or button == "dpup"
    or button == "rightshoulder" or button == "righttrigger" then
    handleAction("right")
  elseif button == "dpleft" or button == "leftshoulder" or button == "lefttrigger" then
    handleAction("left")
  elseif button == "start" then
    if state.mode == "intro" and state.introTimer >= World.INTRO_SKIP_DELAY then
      state.mode = "playing"
    elseif state.mode == "win" and state.winTimer >= 1.5 then
      World.startLevel(state, state.level + 1)
    end
  end
end

function love.update(dt)
  dt = math.min(dt, 0.05)

  if checkQuitCombo() then
    love.event.quit()
    return
  end

  Audio.update(dt)

  -- Optional left-stick flick support on R36H
  if stickLeftCooldown > 0 then stickLeftCooldown = math.max(0, stickLeftCooldown - dt) end
  if stickRightCooldown > 0 then stickRightCooldown = math.max(0, stickRightCooldown - dt) end

  if love.joystick then
    local anyL2 = false
    local anyR2 = false
    for _, joy in ipairs(love.joystick.getJoysticks()) do
      if joy:isGamepad() then
        local ax = joy:getGamepadAxis("leftx")
        if ax < -0.55 and stickLeftCooldown <= 0 then
          stickLeftCooldown = 0.28
          handleAction("left")
        elseif ax > 0.55 and stickRightCooldown <= 0 then
          stickRightCooldown = 0.28
          handleAction("right")
        end
        -- R36H L2 / R2 analog trigger support
        if (joy:getGamepadAxis("triggerleft") or 0) > 0.45 then
          anyL2 = true
        end
        if (joy:getGamepadAxis("triggerright") or 0) > 0.45 then
          anyR2 = true
        end
      end
    end
    if anyL2 and not l2Held then
      handleAction("left")
    end
    if anyR2 and not r2Held then
      handleAction("right")
    end
    l2Held = anyL2
    r2Held = anyR2
  end

  World.update(state, dt)
end

function love.draw()
  Draw.render(state, hudFont)
end
