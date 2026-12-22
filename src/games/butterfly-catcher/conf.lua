function love.conf(t)
  t.window.title = "Butterfly Catcher (R36H)"
  t.window.width = 640
  t.window.height = 480
  t.window.resizable = false
  t.window.vsync = 1

  -- Skip slow Windows USB/HID joystick scan for instant PC testing;
  -- stays enabled automatically on Linux (R36H).
  local isWindows = package.config:sub(1, 1) == "\\"
  if isWindows then
    t.modules.joystick = false
  end
end
