-- shared/controller.lua: Unified R36H gamepad + Windows PC keyboard input helper
-- Automatically ignores synthetic keyboard events from ArkOS gptokeyb on Linux (R36H)
-- while keeping keyboard controls enabled on Windows for desktop testing.

local Controller = {}

Controller.IS_WINDOWS = package.config:sub(1, 1) == "\\"

-- Returns true if any of the given keyboard keys are held (Windows PC only).
function Controller.isKeyDown(...)
  if not Controller.IS_WINDOWS then return false end
  return love.keyboard.isDown(...)
end

-- Returns true if Start + Select are held simultaneously on any gamepad.
function Controller.isQuitComboDown()
  if not love.joystick then return false end
  for _, joy in ipairs(love.joystick.getJoysticks()) do
    if joy:isGamepad() and joy:isGamepadDown("start") and joy:isGamepadDown("back") then
      return true
    end
  end
  return false
end

-- Horizontal movement in {-1, 0, 1} from D-Pad, Left/Right Stick X, and (Windows) Left/Right/A/D.
function Controller.getMoveX(deadzone, includeRightStick)
  local dz = deadzone or 0.30
  local move = 0
  if Controller.IS_WINDOWS then
    if love.keyboard.isDown("left", "a") then move = move - 1 end
    if love.keyboard.isDown("right", "d") then move = move + 1 end
  end
  if love.joystick then
    for _, joy in ipairs(love.joystick.getJoysticks()) do
      if joy:isGamepad() then
        if joy:isGamepadDown("dpleft") then move = move - 1 end
        if joy:isGamepadDown("dpright") then move = move + 1 end
        local lx = joy:getGamepadAxis("leftx") or 0
        if math.abs(lx) > dz then move = move + (lx > 0 and 1 or -1) end
        if includeRightStick then
          local rx = joy:getGamepadAxis("rightx") or 0
          if math.abs(rx) > dz then move = move + (rx > 0 and 1 or -1) end
        end
      else
        local ax = joy:getAxis(1) or 0
        if math.abs(ax) > dz then move = move + (ax > 0 and 1 or -1) end
      end
    end
  end
  if move < -1 then return -1 elseif move > 1 then return 1 end
  return move
end

-- Vertical movement in {-1, 0, 1} from D-Pad, Left/Right Stick Y, and (Windows) Up/Down/W/S.
function Controller.getMoveY(deadzone, includeRightStick)
  local dz = deadzone or 0.30
  local move = 0
  if Controller.IS_WINDOWS then
    if love.keyboard.isDown("up", "w") then move = move - 1 end
    if love.keyboard.isDown("down", "s") then move = move + 1 end
  end
  if love.joystick then
    for _, joy in ipairs(love.joystick.getJoysticks()) do
      if joy:isGamepad() then
        if joy:isGamepadDown("dpup") then move = move - 1 end
        if joy:isGamepadDown("dpdown") then move = move + 1 end
        local ly = joy:getGamepadAxis("lefty") or 0
        if math.abs(ly) > dz then move = move + (ly > 0 and 1 or -1) end
        if includeRightStick then
          local ry = joy:getGamepadAxis("righty") or 0
          if math.abs(ry) > dz then move = move + (ry > 0 and 1 or -1) end
        end
      else
        local ay = joy:getAxis(2) or 0
        if math.abs(ay) > dz then move = move + (ay > 0 and 1 or -1) end
      end
    end
  end
  if move < -1 then return -1 elseif move > 1 then return 1 end
  return move
end

-- Normalized 2D movement vector (dx, dy) from D-Pad, Left Stick, and (Windows) Arrows/WASD.
function Controller.getMove2D(deadzone, includeRightStick)
  local dx = Controller.getMoveX(deadzone, includeRightStick)
  local dy = Controller.getMoveY(deadzone, includeRightStick)
  if dx ~= 0 and dy ~= 0 then
    local inv = 1 / math.sqrt(2)
    dx, dy = dx * inv, dy * inv
  end
  return dx, dy
end

-- Returns true if any of the given gamepad buttons are currently held.
function Controller.isButtonDown(...)
  if not love.joystick then return false end
  local buttons = { ... }
  for _, joy in ipairs(love.joystick.getJoysticks()) do
    if joy:isGamepad() then
      for _, btn in ipairs(buttons) do
        if joy:isGamepadDown(btn) then
          return true
        end
      end
    end
  end
  return false
end

return Controller
