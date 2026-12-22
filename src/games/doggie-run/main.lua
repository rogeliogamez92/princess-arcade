-- Doggie Run: No-Fail Pastel Backyard Maze Adventure for R36H (640x480)
-- Controls: D-Pad / Left Stick / Arrows / WASD (walk), A/B/X/Y or Space (happy bark hop)
-- Quit: Escape (PC) or Start + Select (R36H)

local Audio = require("audio")
local World = require("world")
local Draw = require("draw")

local STICK_DEADZONE = 0.25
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

local function isActionKey(key)
  return key == "space" or key == "return" or key == "z" or key == "x"
end

local function readMoveInput()
  local ix, iy = 0, 0

  -- Keyboard
  if package.config:sub(1, 1) == "\\" then
    if love.keyboard.isDown("left", "a") then ix = ix - 1 end
    if love.keyboard.isDown("right", "d") then ix = ix + 1 end
    if love.keyboard.isDown("up", "w") then iy = iy - 1 end
    if love.keyboard.isDown("down", "s") then iy = iy + 1 end
  end

  -- Gamepad D-Pad & Left Stick
  if love.joystick then
    for _, joy in ipairs(love.joystick.getJoysticks()) do
      if joy:isGamepad() then
        if joy:isGamepadDown("dpleft") then ix = -1 end
        if joy:isGamepadDown("dpright") then ix = 1 end
        if joy:isGamepadDown("dpup") then iy = -1 end
        if joy:isGamepadDown("dpdown") then iy = 1 end

        local ax = joy:getGamepadAxis("leftx")
        local ay = joy:getGamepadAxis("lefty")
        if math.abs(ax) > STICK_DEADZONE and math.abs(ax) > math.abs(ix) then
          ix = ax
        end
        if math.abs(ay) > STICK_DEADZONE and math.abs(ay) > math.abs(iy) then
          iy = ay
        end
      end
    end
  end

  return ix, iy
end

function love.load()
  love.math.setRandomSeed(os.time())
  Audio.load()
  state = World.newState()
  Audio.play(Audio.start)
  Audio.playDoubleYip()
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

  if isActionKey(key) then
    World.triggerBark(state, Audio)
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
    World.triggerBark(state, Audio)
  end
end

function love.update(dt)
  dt = math.min(dt, 0.05)

  if checkQuitCombo() then
    love.event.quit()
    return
  end

  local ix, iy = readMoveInput()

  -- Allow left-stick tilt to skip intro after 0.35s
  if state.mode == "intro" and state.introTimer > 0.35 then
    if math.abs(ix) > 0.5 or math.abs(iy) > 0.5 then
      state.mode = "playing"
    end
  end

  World.update(state, dt, Audio, ix, iy)
end

function love.draw()
  Draw.render(state)
end
