-- Princess Arcade: Kid-friendly Game Selector for R36H (640x480)
-- In Selector: D-Pad / Stick / Arrows to pick, A/B/X/Y (Enter/Space) to play,
--              Start (Tab on PC) toggles Carousel / 2x2 Grid view.
--              Start + Select (R36H) or Escape (PC) quits to EmulationStation.
-- In any Game: Single press of Start OR Select (R36H) or Escape/Backspace (PC)
--              immediately returns to Princess Arcade!

-- Prevent ARM64 LuaJIT JIT-compiler segfaults on R36H (ArkOS); interpreter is plenty fast at 640x480
if jit and jit.off then
  jit.off()
end

local Loader = require("loader")
local UI = require("ui")

local IS_WINDOWS = package.config:sub(1, 1) == "\\"

local ui = nil
local moveCooldown = 0
local holdDir = 0
local returnGrace = 0
local pendingReturn = nil -- nil | "draw" | "run"
local pendingLaunch = nil -- nil | { slug = string, stage = "draw" | "run" }
local STICK_DEADZONE = 0.50
local STICK_RELEASE = 0.25
local TAP_COOLDOWN = 0.12
local HOLD_COOLDOWN = 0.72

local function moveSelection(delta, cooldown)
  if moveCooldown > 0 then return end
  UI.move(ui, delta)
  moveCooldown = cooldown or HOLD_COOLDOWN
end

local function releaseDirection()
  holdDir = 0
  if moveCooldown > TAP_COOLDOWN then
    moveCooldown = TAP_COOLDOWN
  end
end

local function sortGamesByName(list)
  table.sort(list, function(a, b)
    local ta = tostring(a.title or a.slug or ""):lower()
    local tb = tostring(b.title or b.slug or ""):lower()
    if ta ~= tb then
      return ta < tb
    end
    return tostring(a.slug or ""):lower() < tostring(b.slug or ""):lower()
  end)
  return list
end

local function loadManifest()
  if love.filesystem.getInfo("games/manifest.lua") then
    local ok, list = pcall(require, "games.manifest")
    if ok and type(list) == "table" and #list > 0 then
      return sortGamesByName(list)
    end
  end

  -- Fallback: auto-discover folders inside games/
  local discovered = {}
  if love.filesystem.getInfo("games", "directory") then
    local items = love.filesystem.getDirectoryItems("games")
    table.sort(items)
    for _, slug in ipairs(items) do
      if love.filesystem.getInfo("games/" .. slug .. "/main.lua") then
        local title = slug:gsub("-", " "):gsub("(%a)([%w_']*)", function(a, b)
          return a:upper() .. b
        end)
        table.insert(discovered, { slug = slug, title = title })
      end
    end
  end
  return sortGamesByName(discovered)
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

local function returnToSelector()
  if not Loader.isRunning() or pendingReturn then return end
  love.audio.stop()
  if ui then
    UI.playReturn(ui)
  end
  pendingReturn = "draw"
end

local function finishReturnToSelector()
  pendingReturn = nil
  Loader.unload()
  returnGrace = 0.40
  if ui then
    UI.selectRandom(ui)
  end
end

local function launchSelected()
  if not ui or #ui.games == 0 or pendingLaunch then return end
  Loader.clearError()
  local game = ui.games[ui.selected]
  UI.playLaunch(ui)
  pendingLaunch = { slug = game.slug, stage = "draw" }
end

local function finishLaunchSelected()
  local slug = pendingLaunch.slug
  pendingLaunch = nil
  local ok, err = Loader.launch(slug)
  if not ok then
    print("[Princess Arcade] " .. tostring(err))
  end
end

function love.load()
  love.math.setRandomSeed(os.time())
  local games = loadManifest()
  ui = UI.new(games)
end

function love.update(dt)
  dt = math.min(dt, 0.05)

  if pendingReturn == "run" then
    finishReturnToSelector()
    return
  elseif pendingReturn == "draw" then
    return
  end

  if pendingLaunch then
    if pendingLaunch.stage == "run" then
      finishLaunchSelected()
    end
    return
  end

  if Loader.isRunning() then
    Loader.call("update", dt)
    if Loader.shouldReturn() then
      returnToSelector()
    end
    return
  end

  if returnGrace > 0 then
    returnGrace = math.max(0, returnGrace - dt)
  elseif checkQuitCombo() then
    love.event.quit()
    return
  end

  if moveCooldown > 0 then
    moveCooldown = math.max(0, moveCooldown - dt)
  end

  local isGrid = ui and ui.viewMode == "grid"
  local dir = 0
  local stickActive = false
  if IS_WINDOWS then
    if love.keyboard.isDown("left", "a") then
      dir = -1
    elseif love.keyboard.isDown("right", "d") then
      dir = 1
    elseif love.keyboard.isDown("up", "w") then
      dir = isGrid and -2 or -1
    elseif love.keyboard.isDown("down", "s") then
      dir = isGrid and 2 or 1
    end
  end

  if dir == 0 and love.joystick then
    for _, joy in ipairs(love.joystick.getJoysticks()) do
      if joy:isGamepad() then
        if joy:isGamepadDown("dpleft") then
          dir = -1
          break
        elseif joy:isGamepadDown("dpright") then
          dir = 1
          break
        elseif joy:isGamepadDown("dpup") then
          dir = isGrid and -2 or -1
          break
        elseif joy:isGamepadDown("dpdown") then
          dir = isGrid and 2 or 1
          break
        elseif joy:isGamepadDown("leftshoulder") then
          dir = isGrid and -4 or -1
          break
        elseif joy:isGamepadDown("rightshoulder") then
          dir = isGrid and 4 or 1
          break
        end
      end
      local ax = joy:isGamepad() and joy:getGamepadAxis("leftx") or (joy:getAxis(1) or 0)
      local ay = joy:isGamepad() and joy:getGamepadAxis("lefty") or (joy:getAxis(2) or 0)
      if isGrid and math.abs(ay) > math.abs(ax) then
        if ay < -STICK_DEADZONE then
          dir = -2
          stickActive = true
          break
        elseif ay > STICK_DEADZONE then
          dir = 2
          stickActive = true
          break
        elseif math.abs(ay) >= STICK_RELEASE then
          stickActive = true
        end
      else
        if ax < -STICK_DEADZONE then
          dir = -1
          stickActive = true
          break
        elseif ax > STICK_DEADZONE then
          dir = 1
          stickActive = true
          break
        elseif math.abs(ax) >= STICK_RELEASE or (isGrid and math.abs(ay) >= STICK_RELEASE) then
          stickActive = true
        end
      end
    end
  end

  if dir == 0 then
    if not stickActive then
      releaseDirection()
    end
  elseif dir ~= holdDir then
    if moveCooldown <= 0 then
      holdDir = dir
      moveSelection(dir, HOLD_COOLDOWN)
    end
  elseif moveCooldown <= 0 then
    moveSelection(dir, HOLD_COOLDOWN)
  end

  UI.update(ui, dt)
end

function love.draw()
  if pendingReturn then
    love.graphics.reset()
    UI.drawTransition(ui)
    if pendingReturn == "draw" then
      pendingReturn = "run"
    end
    return
  end

  if pendingLaunch then
    love.graphics.reset()
    UI.drawTransition(ui)
    if pendingLaunch.stage == "draw" then
      pendingLaunch.stage = "run"
    end
    return
  end

  if Loader.isRunning() then
    Loader.call("draw")
    return
  end
  UI.draw(ui)

  local err = Loader.getLastError()
  if err then
    love.graphics.setColor(0.08, 0.04, 0.14, 0.92)
    love.graphics.rectangle("fill", 24, 24, 592, 432, 12, 12)
    love.graphics.setColor(1.0, 0.45, 0.55, 1)
    love.graphics.printf("Game Error (logged to love2d/princess-arcade-crash.log)", 40, 40, 560, "left")
    love.graphics.setColor(1, 0.95, 0.98, 1)
    love.graphics.printf(err, 40, 72, 560, "left")
    love.graphics.setColor(0.85, 0.80, 1.0, 0.9)
    love.graphics.printf("Press any button to dismiss", 40, 424, 560, "center")
  end
end

function love.keypressed(key, scancode, isrepeat)
  if not IS_WINDOWS then return end
  if pendingReturn or pendingLaunch then return end
  if Loader.getLastError() then
    Loader.clearError()
    return
  end
  if Loader.isRunning() then
    if key == "escape" or key == "backspace" then
      returnToSelector()
      return
    end
    Loader.call("keypressed", key, scancode, isrepeat)
    if Loader.shouldReturn() then
      returnToSelector()
    end
    return
  end

  if key == "escape" then
    if returnGrace <= 0 then
      love.event.quit()
    end
    return
  end

  if isrepeat then return end

  local isGrid = ui and ui.viewMode == "grid"
  if key == "left" or key == "a" then
    holdDir = -1
    moveSelection(-1, HOLD_COOLDOWN)
  elseif key == "right" or key == "d" then
    holdDir = 1
    moveSelection(1, HOLD_COOLDOWN)
  elseif key == "up" or key == "w" then
    local delta = isGrid and -2 or -1
    holdDir = delta
    moveSelection(delta, HOLD_COOLDOWN)
  elseif key == "down" or key == "s" then
    local delta = isGrid and 2 or 1
    holdDir = delta
    moveSelection(delta, HOLD_COOLDOWN)
  elseif key == "tab" or key == "g" then
    if ui and returnGrace <= 0 then
      UI.toggleViewMode(ui)
    end
  elseif IS_WINDOWS and (key == "return" or key == "space") then
    launchSelected()
  end
end

function love.keyreleased(key, scancode)
  if not IS_WINDOWS then return end
  if Loader.isRunning() then
    Loader.call("keyreleased", key, scancode)
    return
  end
  if key == "left" or key == "a" or key == "up" or key == "w"
      or key == "right" or key == "d" or key == "down" or key == "s" then
    releaseDirection()
  end
end

function love.gamepadpressed(joy, button)
  if pendingReturn or pendingLaunch then return end
  if Loader.getLastError() then
    Loader.clearError()
    return
  end
  if Loader.isRunning() then
    -- Single click of Start OR Select immediately returns to Princess Arcade!
    if button == "start" or button == "back" then
      returnToSelector()
      return
    end
    Loader.call("gamepadpressed", joy, button)
    if Loader.shouldReturn() then
      returnToSelector()
    end
    return
  end

  local isGrid = ui and ui.viewMode == "grid"
  if button == "dpleft" then
    holdDir = -1
    moveSelection(-1, HOLD_COOLDOWN)
  elseif button == "dpright" then
    holdDir = 1
    moveSelection(1, HOLD_COOLDOWN)
  elseif button == "dpup" then
    local delta = isGrid and -2 or -1
    holdDir = delta
    moveSelection(delta, HOLD_COOLDOWN)
  elseif button == "dpdown" then
    local delta = isGrid and 2 or 1
    holdDir = delta
    moveSelection(delta, HOLD_COOLDOWN)
  elseif button == "leftshoulder" then
    local delta = isGrid and -4 or -1
    holdDir = delta
    moveSelection(delta, HOLD_COOLDOWN)
  elseif button == "rightshoulder" then
    local delta = isGrid and 4 or 1
    holdDir = delta
    moveSelection(delta, HOLD_COOLDOWN)
  elseif button == "start" then
    if ui and returnGrace <= 0 and not joy:isGamepadDown("back") then
      UI.toggleViewMode(ui)
    end
  elseif button == "back" then
    if ui and returnGrace <= 0 and not joy:isGamepadDown("start") then
      UI.toggleViewMode(ui)
    end
  elseif button == "a" or button == "b" or button == "x" or button == "y" then
    launchSelected()
  end
end

function love.gamepadreleased(joy, button)
  if Loader.isRunning() then
    Loader.call("gamepadreleased", joy, button)
    return
  end
  if button == "dpleft" or button == "dpup" or button == "leftshoulder"
      or button == "dpright" or button == "dpdown" or button == "rightshoulder" then
    releaseDirection()
  end
end
