-- loader.lua: Sandboxed runner for encapsulated LÖVE2D games inside games/<slug>/

local Loader = {}

local origRequirePath = love.filesystem.getRequirePath()
local origFsGetInfo = love.filesystem.getInfo
local origFsRead = love.filesystem.read
local origFsLoad = love.filesystem.load
local origNewSource = love.audio.newSource
local origNewImage = love.graphics.newImage
local origEventQuit = love.event.quit

local activeGame = nil
local loadedSnapshot = nil
local returnRequested = false
local lastError = nil

local function logCrash(context, err)
  local timestamp = os.date("%Y-%m-%d %H:%M:%S")
  local entry = string.format("[%s] %s\n%s\n\n", timestamp, tostring(context), tostring(err))
  print("[Princess Arcade CRASH] " .. entry)
  pcall(love.filesystem.append, "crash.log", entry)
  -- Also write to the SD card's EASYROMS love2d folder on ArkOS so it's readable on PC
  for _, path in ipairs({ "/roms/love2d/princess-arcade-crash.log", "/roms2/love2d/princess-arcade-crash.log" }) do
    local ok, f = pcall(io.open, path, "a")
    if ok and f then
      f:write(entry)
      f:close()
      break
    end
  end
  lastError = context .. "\n" .. tostring(err)
end

function Loader.getLastError()
  return lastError
end

function Loader.clearError()
  lastError = nil
end

local CALLBACK_NAMES = {
  "load", "update", "draw",
  "keypressed", "keyreleased",
  "gamepadpressed", "gamepadreleased", "gamepadaxis",
  "joystickpressed", "joystickreleased", "joystickaxis", "joystickhat",
  "mousepressed", "mousereleased", "mousemoved",
}

local function resolvePath(slug, path)
  if type(path) ~= "string" then return path end
  local prefix = "games/" .. slug .. "/"
  if path:sub(1, #prefix) == prefix then
    return path
  end
  local candidate = prefix .. path
  if origFsGetInfo(candidate) then
    return candidate
  end
  return path
end

local function installHooks(slug)
  love.filesystem.setRequirePath(
    "games/" .. slug .. "/?.lua;games/" .. slug .. "/?/init.lua;" .. origRequirePath
  )

  love.filesystem.getInfo = function(path, ...)
    return origFsGetInfo(resolvePath(slug, path), ...)
  end

  love.filesystem.read = function(name, ...)
    return origFsRead(resolvePath(slug, name), ...)
  end

  love.filesystem.load = function(name)
    return origFsLoad(resolvePath(slug, name))
  end

  love.audio.newSource = function(source, ...)
    if type(source) == "string" then
      source = resolvePath(slug, source)
    end
    return origNewSource(source, ...)
  end

  love.graphics.newImage = function(filename, ...)
    if type(filename) == "string" then
      filename = resolvePath(slug, filename)
    end
    return origNewImage(filename, ...)
  end

  love.event.quit = function()
    returnRequested = true
  end
end

local function restoreHooks()
  love.filesystem.setRequirePath(origRequirePath)
  love.filesystem.getInfo = origFsGetInfo
  love.filesystem.read = origFsRead
  love.filesystem.load = origFsLoad
  love.audio.newSource = origNewSource
  love.graphics.newImage = origNewImage
  love.event.quit = origEventQuit
end

function Loader.isRunning()
  return activeGame ~= nil
end

function Loader.shouldReturn()
  return returnRequested
end

function Loader.launch(slug)
  if activeGame then
    Loader.unload()
  end

  returnRequested = false
  loadedSnapshot = {}
  for k in pairs(package.loaded) do
    loadedSnapshot[k] = true
  end

  -- Save current launcher callbacks so the child game's main.lua can define love.* freely
  local savedCallbacks = {}
  for _, name in ipairs(CALLBACK_NAMES) do
    savedCallbacks[name] = love[name]
    love[name] = nil
  end

  installHooks(slug)
  love.audio.stop()
  love.graphics.reset()

  local mainPath = "games/" .. slug .. "/main.lua"
  local chunk, err = origFsLoad(mainPath)
  if not chunk then
    restoreHooks()
    for _, name in ipairs(CALLBACK_NAMES) do
      love[name] = savedCallbacks[name]
    end
    local msg = "Failed to load " .. mainPath .. ": " .. tostring(err)
    logCrash("launch(" .. slug .. ")", msg)
    return false, msg
  end

  local ok, runErr = xpcall(chunk, debug.traceback)
  if not ok then
    restoreHooks()
    for _, name in ipairs(CALLBACK_NAMES) do
      love[name] = savedCallbacks[name]
    end
    logCrash("run(" .. slug .. "/main.lua)", runErr)
    return false, tostring(runErr)
  end

  -- Capture the child game's callbacks and restore the launcher's callbacks
  local childCallbacks = {}
  for _, name in ipairs(CALLBACK_NAMES) do
    childCallbacks[name] = love[name]
    love[name] = savedCallbacks[name]
  end

  activeGame = {
    slug = slug,
    callbacks = childCallbacks,
  }

  if childCallbacks.load then
    local loadOk, loadErr = xpcall(function() childCallbacks.load({}) end, debug.traceback)
    if not loadOk then
      Loader.unload()
      logCrash("load(" .. slug .. ")", loadErr)
      return false, tostring(loadErr)
    end
  end

  return true
end

function Loader.unload()
  if not activeGame then return end

  love.audio.stop()
  restoreHooks()

  if loadedSnapshot then
    for k in pairs(package.loaded) do
      if not loadedSnapshot[k] then
        package.loaded[k] = nil
      end
    end
    loadedSnapshot = nil
  end

  activeGame = nil
  returnRequested = false

  love.graphics.reset()
  love.graphics.setBackgroundColor(0.09, 0.06, 0.18)
  collectgarbage("collect")
end

function Loader.call(name, ...)
  if not activeGame then return end
  local fn = activeGame.callbacks[name]
  if fn then
    local args = { ... }
    local ok, err = xpcall(function() fn(unpack(args)) end, debug.traceback)
    if not ok then
      local slug = activeGame and activeGame.slug or "unknown"
      Loader.unload()
      logCrash(slug .. ":" .. name .. "()", err)
    end
  end
end

return Loader
