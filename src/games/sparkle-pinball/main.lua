-- Princess Sparkle Pinball: Cozy No-Fail Fairy-Tale Pinball for R36H (640x480)
-- Controls (same lever mapping as Mermaid Rings):
--   R36H: A = Right flipper, Y = Left flipper, B/X = Opposite of last A/Y
--         D-Pad Left / Left Stick Left / L1 / L2 = Left flipper
--         D-Pad Right / D-Pad Up / Left Stick Right / R1 / R2 = Right flipper
--   PC:   Left / A / Q = Left flipper
--         Right / D / Space / Enter / Up / W / Z / X / E = Right flipper
--   Quit: Start + Select (R36H) or Escape (PC)

local Audio = require("audio")
local World = require("world")
local Draw = require("draw")

local state = nil
local stickLeftCooldown = 0
local stickRightCooldown = 0
local stickLeftHeld = false
local stickRightHeld = false
local l2Held = false
local r2Held = false
local lastAYSide = "right"

local function checkQuitCombo()
  if not love.joystick then return false end
  for _, joy in ipairs(love.joystick.getJoysticks()) do
    if joy:isGamepad() and joy:isGamepadDown("start") and joy:isGamepadDown("back") then
      return true
    end
  end
  return false
end

local function handleFlip(side)
  if state.mode == "intro" then
    if state.introTimer >= World.INTRO_SKIP_DELAY then
      World.startLevel(state, 1)
      World.flip(state, side)
    end
    return
  end

  if state.mode == "win" then
    if state.winTimer >= World.WIN_SKIP_DELAY then
      World.startLevel(state, state.level + 1)
    end
    return
  end

  World.flip(state, side)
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

  if key == "left" or key == "a" or key == "q" then
    handleFlip("left")
  elseif key == "right" or key == "d" or key == "space" or key == "return"
    or key == "up" or key == "w" or key == "z" or key == "x" or key == "e" then
    handleFlip("right")
  end
end

function love.gamepadpressed(_, button)
  if button == "a" then
    lastAYSide = "right"
    handleFlip("right")
  elseif button == "y" then
    lastAYSide = "left"
    handleFlip("left")
  elseif button == "b" or button == "x" then
    local opposite = (lastAYSide == "right") and "left" or "right"
    handleFlip(opposite)
  elseif button == "dpright" or button == "dpup"
    or button == "rightshoulder" or button == "righttrigger" then
    handleFlip("right")
  elseif button == "dpleft" or button == "leftshoulder" or button == "lefttrigger" then
    handleFlip("left")
  elseif button == "start" then
    if state.mode == "intro" and state.introTimer >= World.INTRO_SKIP_DELAY then
      World.startLevel(state, 1)
    elseif state.mode == "win" and state.winTimer >= World.WIN_SKIP_DELAY then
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

  if stickLeftCooldown > 0 then stickLeftCooldown = math.max(0, stickLeftCooldown - dt) end
  if stickRightCooldown > 0 then stickRightCooldown = math.max(0, stickRightCooldown - dt) end

  if love.joystick then
    local anyL2 = false
    local anyR2 = false
    local anyStickL = false
    local anyStickR = false
    for _, joy in ipairs(love.joystick.getJoysticks()) do
      if joy:isGamepad() then
        local ax = joy:getGamepadAxis("leftx") or 0
        if ax < -0.50 then
          anyStickL = true
        elseif ax > -0.25 then
          stickLeftHeld = false
        end
        if ax > 0.50 then
          anyStickR = true
        elseif ax < 0.25 then
          stickRightHeld = false
        end

        if (joy:getGamepadAxis("triggerleft") or 0) > 0.45 then
          anyL2 = true
        end
        if (joy:getGamepadAxis("triggerright") or 0) > 0.45 then
          anyR2 = true
        end
      end
    end

    if anyStickL and not stickLeftHeld and stickLeftCooldown <= 0 then
      stickLeftHeld = true
      stickLeftCooldown = 0.28
      handleFlip("left")
    end
    if anyStickR and not stickRightHeld and stickRightCooldown <= 0 then
      stickRightHeld = true
      stickRightCooldown = 0.28
      handleFlip("right")
    end
    if anyL2 and not l2Held then
      handleFlip("left")
    end
    if anyR2 and not r2Held then
      handleFlip("right")
    end
    l2Held = anyL2
    r2Held = anyR2
  end

  World.update(state, dt)
end

function love.draw()
  Draw.render(state)
end
