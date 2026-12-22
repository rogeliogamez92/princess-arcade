function love.conf(t)
    t.identity = "crown-quest"
    t.window.title = "Crown Quest"
    t.window.width = 640
    t.window.height = 480
    t.window.resizable = false
    t.window.vsync = 1
    -- Skip slow USB/HID joystick enumeration on Windows; keep enabled on Linux (R36H)
    if package.config:sub(1, 1) == "\\" then
        t.modules.joystick = false
    end
end
