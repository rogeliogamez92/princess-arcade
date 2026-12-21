function love.conf(t)
  t.title = "Princess Arcade"
  t.window.title = "Princess Arcade"
  t.window.width = 640
  t.window.height = 480
  t.window.resizable = false
  t.window.vsync = 1
  t.modules.physics = false
  -- Disable joystick module on Windows to avoid slow USB/HID scanning during desktop testing
  if package.config:sub(1, 1) == "\\" then
    t.modules.joystick = false
  end
end
