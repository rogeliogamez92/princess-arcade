-- Twinkle Box: Joyful Musical Toy for R36H (640x480)
-- Every playable button plays a harmonious pentatonic note or magical sound!
-- Escape (PC) or Start + Select (R36H) quits.

local Audio = require("audio")
local World = require("world")
local Draw = require("draw")

local state = nil
local leftStickCooldown = 0
local rightStickCooldown = 0
local l2Held = false
local r2Held = false

local STICK_DEADZONE = 0.35
local STICK_COOLDOWN = 0.18

local function checkQuitCombo()
  if not love.joystick then return false end
  for _, joy in ipairs(love.joystick.getJoysticks()) do
    if joy:isGamepad() and joy:isGamepadDown("start") and joy:isGamepadDown("back") then
      return true
    end
  end
  return false
end

local function handlePlayableAction(fn)
  if state.mode == "intro" then
    if state.introTimer >= World.INTRO_SKIP_DELAY then
      state.mode = "playing"
      state.cat.hopY = 0
      fn()
    end
    return
  end

  fn()
end

function love.load()
  love.math.setRandomSeed(os.time())
  Audio.load()
  state = World.newState()
  Audio.playIntroMelody()
end

local IS_WINDOWS = package.config:sub(1, 1) == "\\"

function love.keypressed(key)
  if not IS_WINDOWS then return end
  if key == "escape" then
    love.event.quit()
    return
  end

  if key == "left" or key == "a" then
    handlePlayableAction(function() World.playNote(state, 1) end)
  elseif key == "down" or key == "s" then
    handlePlayableAction(function() World.playNote(state, 2) end)
  elseif key == "up" or key == "w" then
    handlePlayableAction(function() World.playNote(state, 3) end)
  elseif key == "right" or key == "d" then
    handlePlayableAction(function() World.playNote(state, 4) end)
  elseif key == "j" or key == "u" then
    handlePlayableAction(function() World.playNote(state, 5) end)
  elseif key == "i" or key == "k" then
    handlePlayableAction(function() World.playNote(state, 6) end)
  elseif key == "o" or key == "l" then
    handlePlayableAction(function() World.playNote(state, 7) end)
  elseif key == "space" or key == "return" then
    handlePlayableAction(function() World.playNote(state, 8) end)
  elseif key == "q" then
    handlePlayableAction(function() World.playTambourine(state) end)
  elseif key == "e" then
    handlePlayableAction(function() World.playDrumPop(state) end)
  elseif key == "z" then
    handlePlayableAction(function() World.playGlissando(state) end)
  elseif key == "c" then
    handlePlayableAction(function() World.cycleVoice(state) end)
  elseif key == "tab" then
    handlePlayableAction(function() World.playGiggle(state) end)
  end
end

function love.gamepadpressed(_, button)
  if button == "dpleft" then
    handlePlayableAction(function() World.playNote(state, 1) end)
  elseif button == "dpdown" then
    handlePlayableAction(function() World.playNote(state, 2) end)
  elseif button == "dpup" then
    handlePlayableAction(function() World.playNote(state, 3) end)
  elseif button == "dpright" then
    handlePlayableAction(function() World.playNote(state, 4) end)
  elseif button == "y" then
    handlePlayableAction(function() World.playNote(state, 5) end)
  elseif button == "x" then
    handlePlayableAction(function() World.playNote(state, 6) end)
  elseif button == "b" then
    handlePlayableAction(function() World.playNote(state, 7) end)
  elseif button == "a" then
    handlePlayableAction(function() World.playNote(state, 8) end)
  elseif button == "leftshoulder" then
    handlePlayableAction(function() World.playTambourine(state) end)
  elseif button == "rightshoulder" then
    handlePlayableAction(function() World.playDrumPop(state) end)
  elseif button == "lefttrigger" then
    handlePlayableAction(function() World.playGlissando(state) end)
  elseif button == "righttrigger" then
    handlePlayableAction(function() World.cycleVoice(state) end)
  elseif button == "leftstick" or button == "rightstick" then
    handlePlayableAction(function() World.playGiggle(state) end)
  elseif button == "start" then
    if state.mode == "intro" and state.introTimer >= World.INTRO_SKIP_DELAY then
      state.mode = "playing"
      state.cat.hopY = 0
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

  if leftStickCooldown > 0 then leftStickCooldown = math.max(0, leftStickCooldown - dt) end
  if rightStickCooldown > 0 then rightStickCooldown = math.max(0, rightStickCooldown - dt) end

  if love.joystick then
    local anyL2 = false
    local anyR2 = false
    for _, joy in ipairs(love.joystick.getJoysticks()) do
      if joy:isGamepad() then
        -- Left analog stick: gentle wind-chime twinkles
        local lx = joy:getGamepadAxis("leftx") or 0
        local ly = joy:getGamepadAxis("lefty") or 0
        if (lx * lx + ly * ly) > (STICK_DEADZONE * STICK_DEADZONE) and leftStickCooldown <= 0 then
          leftStickCooldown = STICK_COOLDOWN
          handlePlayableAction(function() World.playStickChime(state, lx, ly) end)
        end

        -- Right analog stick: gentle wind-chime twinkles
        local rx = joy:getGamepadAxis("rightx") or 0
        local ry = joy:getGamepadAxis("righty") or 0
        if (rx * rx + ry * ry) > (STICK_DEADZONE * STICK_DEADZONE) and rightStickCooldown <= 0 then
          rightStickCooldown = STICK_COOLDOWN
          handlePlayableAction(function() World.playStickChime(state, rx, ry) end)
        end

        -- Analog trigger support for L2 / R2
        if (joy:getGamepadAxis("triggerleft") or 0) > 0.5 then
          anyL2 = true
        end
        if (joy:getGamepadAxis("triggerright") or 0) > 0.5 then
          anyR2 = true
        end
      end
    end

    if anyL2 and not l2Held then
      handlePlayableAction(function() World.playGlissando(state) end)
    end
    if anyR2 and not r2Held then
      handlePlayableAction(function() World.cycleVoice(state) end)
    end
    l2Held = anyL2
    r2Held = anyR2
  end

  World.update(state, dt)
end

function love.draw()
  Draw.render(state)
end
