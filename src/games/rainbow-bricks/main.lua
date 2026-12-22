-- main.lua: Rainbow Bricks (R36H) entry point, input handling, and state machine

local Audio = require("audio")
local World = require("world")
local Draw = require("draw")

local state = "intro" -- "intro", "playing", "win"
local stateTimer = 0
local currentLevel = 1

local INTRO_DURATION = 3.8
local INTRO_SKIP_AFTER = 0.35
local WIN_DURATION = 3.2
local WIN_SKIP_AFTER = 1.5

local function isQuitComboPressed()
  if not love.joystick then return false end
  for _, joy in ipairs(love.joystick.getJoysticks()) do
    local startDown = joy:isGamepadDown("start") or joy:isDown(8) or joy:isDown(10)
    local selectDown = joy:isGamepadDown("back") or joy:isDown(7) or joy:isDown(9)
    if startDown and selectDown then
      return true
    end
  end
  return false
end

local function getMoveDirection()
  local dir = 0

  if package.config:sub(1, 1) == "\\" and love.keyboard.isDown("left", "a") then
    dir = dir - 1
  end
  if package.config:sub(1, 1) == "\\" and love.keyboard.isDown("right", "d") then
    dir = dir + 1
  end

  if dir == 0 and love.joystick then
    for _, joy in ipairs(love.joystick.getJoysticks()) do
      if joy:isGamepadDown("dpleft") then
        dir = -1
        break
      elseif joy:isGamepadDown("dpright") then
        dir = 1
        break
      end
      local ax = joy:getGamepadAxis("leftx")
      if math.abs(ax) > 0.25 then
        dir = ax
        break
      end
      if joy:getHatCount() > 0 then
        local hat = joy:getHat(1)
        if hat:find("l") then
          dir = -1
          break
        elseif hat:find("r") then
          dir = 1
          break
        end
      end
    end
  end

  return math.max(-1, math.min(1, dir))
end

local function startPlaying()
  state = "playing"
  stateTimer = 0
  Audio.playStart()
end

local function startNextLevel()
  currentLevel = currentLevel + 1
  World.init(currentLevel)
  state = "playing"
  stateTimer = 0
  Audio.playStart()
end

local function handleActionPress()
  if state == "intro" then
    if stateTimer >= INTRO_SKIP_AFTER then
      startPlaying()
    end
  elseif state == "playing" then
    World.triggerHop()
  elseif state == "win" then
    if stateTimer >= WIN_SKIP_AFTER then
      startNextLevel()
    end
  end
end

function love.load()
  math.randomseed(os.time())
  Audio.load()
  World.init(currentLevel)
  state = "intro"
  stateTimer = 0
  Audio.playStart()
end

function love.update(dt)
  dt = math.min(dt, 0.05)
  Audio.update(dt)

  if isQuitComboPressed() then
    love.event.quit()
    return
  end

  stateTimer = stateTimer + dt

  if state == "intro" then
    World.time = World.time + dt
    if stateTimer >= INTRO_DURATION then
      startPlaying()
    end
  elseif state == "playing" then
    local moveDir = getMoveDirection()
    World.update(dt, moveDir)
    if World.levelComplete then
      state = "win"
      stateTimer = 0
      Audio.playWin()
    end
  elseif state == "win" then
    World.updateConfetti(dt)
    if stateTimer >= WIN_DURATION then
      startNextLevel()
    end
  end
end

function love.draw()
  if state == "intro" then
    Draw.intro(stateTimer)
  elseif state == "playing" then
    Draw.playing()
  elseif state == "win" then
    Draw.win(stateTimer)
  end
end

function love.keypressed(key, _, isrepeat)
  if package.config:sub(1, 1) ~= "\\" or isrepeat then return end

  if key == "escape" then
    love.event.quit()
    return
  end

  if state == "intro" and stateTimer >= INTRO_SKIP_AFTER then
    if key == "left" or key == "right" or key == "up" or key == "down"
      or key == "a" or key == "d" or key == "w" or key == "s"
      or key == "space" or key == "return" or key == "z" or key == "x" then
      startPlaying()
    end
    return
  end

  if key == "space" or key == "return" or key == "z" or key == "x" or key == "up" or key == "w" then
    handleActionPress()
  end
end

function love.gamepadpressed(_, button)
  if state == "intro" and stateTimer >= INTRO_SKIP_AFTER then
    if button == "a" or button == "b" or button == "x" or button == "y"
      or button == "dpleft" or button == "dpright" or button == "dpup" or button == "dpdown" then
      startPlaying()
    end
    return
  end

  if button == "a" or button == "b" or button == "x" or button == "y" then
    handleActionPress()
  end
end
