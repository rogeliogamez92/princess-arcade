local Audio = require("audio")
local Levels = require("levels")
local World = require("world")

local GRAVITY = 1280
local JUMP_VEL = -580
local WALK_SPEED = 205
local PRINCESS_HALF_W = 20

local state = "intro" -- "intro", "play", "celebrate"
local stateTimer = 0
local time = 0
local levelIndex = 1
local level = nil
local camX = 0
local starsCollected = 0

local princess = {
    x = 120,
    y = Levels.GROUND_Y,
    vx = 0,
    vy = 0,
    facing = 1,
    onGround = true,
    isMoving = false,
    walkTime = 0,
    coyoteTimer = 0,
    jumpBuffer = 0,
    wandTimer = 0,
    wandCooldown = 0,
    bumpTimer = 0,
    celebrating = false,
}

local particles = {}
local activePrompt = nil -- { kind = "A" or "B", x = ..., y = ... }
local promptFont = nil
local hudFont = nil

local function spawnSparkles(x, y, count, spread)
    local palette = {
        { 1.00, 0.88, 0.36 },
        { 1.00, 0.68, 0.84 },
        { 0.72, 0.90, 1.00 },
        { 0.86, 0.74, 1.00 },
        { 1.00, 1.00, 0.88 },
    }
    for _ = 1, count do
        local angle = math.random() * math.pi * 2
        local speed = 40 + math.random() * (spread or 130)
        local col = palette[math.random(1, #palette)]
        particles[#particles + 1] = {
            x = x + math.random(-8, 8),
            y = y + math.random(-8, 8),
            vx = math.cos(angle) * speed,
            vy = math.sin(angle) * speed - 40,
            life = 0.45 + math.random() * 0.45,
            maxLife = 0.9,
            size = 4 + math.random() * 6,
            rot = math.random() * 6.28,
            color = col,
            isStar = true,
        }
    end
end

local function spawnConfetti(cx, cy, count)
    local palette = {
        { 1.00, 0.62, 0.78 },
        { 1.00, 0.86, 0.38 },
        { 0.66, 0.88, 1.00 },
        { 0.74, 0.94, 0.70 },
        { 0.86, 0.70, 1.00 },
    }
    for _ = 1, count do
        local col = palette[math.random(1, #palette)]
        particles[#particles + 1] = {
            x = cx + math.random(-260, 260),
            y = cy - math.random(40, 220),
            vx = math.random(-65, 65),
            vy = -math.random(60, 180),
            life = 1.6 + math.random() * 1.4,
            maxLife = 3.0,
            size = 5 + math.random() * 5,
            rot = math.random() * 6.28,
            color = col,
            isStar = (math.random() < 0.45),
        }
    end
end

local function startLevel(idx)
    levelIndex = math.min(idx, Levels.MAX_LEVEL)
    level = Levels.load(levelIndex)
    princess.x = 120
    princess.y = Levels.GROUND_Y
    princess.vx = 0
    princess.vy = 0
    princess.facing = 1
    princess.onGround = true
    princess.isMoving = false
    princess.walkTime = 0
    princess.coyoteTimer = 0
    princess.jumpBuffer = 0
    princess.wandTimer = 0
    princess.wandCooldown = 0
    princess.bumpTimer = 0
    princess.celebrating = false
    camX = 0
    activePrompt = nil
end

local function getMoveAxis()
    local move = 0
    if love.keyboard.isDown("left", "a") then move = move - 1 end
    if love.keyboard.isDown("right", "d") then move = move + 1 end
    if love.joystick then
        for _, js in ipairs(love.joystick.getJoysticks()) do
            if js:isGamepadDown("dpleft") then move = move - 1 end
            if js:isGamepadDown("dpright") then move = move + 1 end
            local lx = js:getGamepadAxis("leftx") or 0
            local rx = js:getGamepadAxis("rightx") or 0
            if math.abs(lx) > 0.28 then move = move + (lx > 0 and 1 or -1) end
            if math.abs(rx) > 0.28 then move = move + (rx > 0 and 1 or -1) end
        end
    end
    if move < -1 then move = -1 elseif move > 1 then move = 1 end
    return move
end

local function finishIntro()
    princess.y = Levels.GROUND_Y
    princess.vy = 0
    princess.onGround = true
    princess.wandTimer = 0
    princess.celebrating = false
    princess.isMoving = false
    state = "play"
end

local function triggerJump()
    if state == "intro" and stateTimer >= 0.35 then
        finishIntro()
        return
    end
    if state == "celebrate" and stateTimer >= 0.65 then
        startLevel(levelIndex < Levels.MAX_LEVEL and (levelIndex + 1) or Levels.MAX_LEVEL)
        state = "play"
        return
    end
    if state == "play" then
        princess.jumpBuffer = 0.14
    end
end

local function triggerWand()
    if state == "intro" and stateTimer >= 0.35 then
        finishIntro()
        return
    end
    if state == "celebrate" and stateTimer >= 0.65 then
        startLevel(levelIndex < Levels.MAX_LEVEL and (levelIndex + 1) or Levels.MAX_LEVEL)
        state = "play"
        return
    end
    if state ~= "play" or princess.wandCooldown > 0 then
        return
    end

    princess.wandTimer = 0.34
    princess.wandCooldown = 0.26

    local tipX = princess.x + princess.facing * 44
    local tipY = princess.y - 68
    spawnSparkles(tipX, tipY, 14, 110)

    local didMagic = false

    -- 1. Clear nearby thorny / crystal wall
    for _, w in ipairs(level.walls) do
        if not w.cleared and math.abs(w.x - princess.x) < 165 then
            w.cleared = true
            w.clearAnim = 0
            spawnSparkles(w.x, w.y - 72, 26, 175)
            Audio.playSfx("clearWall")
            Audio.playVoice("wand")
            didMagic = true
            break
        end
    end

    -- 2. Conjure rainbow bridge over nearby ground hole
    if not didMagic then
        for _, h in ipairs(level.holes) do
            if not h.bridged and princess.x >= h.x - 165 and princess.x <= h.x + 40 then
                h.bridged = true
                h.bridgeAnim = 0.05
                spawnSparkles(h.x + h.w * 0.5, Levels.GROUND_Y - 12, 26, 165)
                Audio.playSfx("bridge")
                Audio.playVoice("wand")
                didMagic = true
                break
            end
        end
    end

    -- 3. Open nearby magic gift chest
    if not didMagic then
        for _, c in ipairs(level.chests) do
            if not c.opened and math.abs(c.x - princess.x) < 140 then
                c.opened = true
                c.openAnim = 0
                starsCollected = starsCollected + 3
                spawnSparkles(c.x, c.y - 30, 22, 160)
                Audio.playSfx("chest")
                Audio.playVoice("wand")
                didMagic = true
                break
            end
        end
    end

    -- Always play a cheerful wand sound even when waving just for fun!
    if not didMagic then
        Audio.playSfx("wand", 0.96 + math.random() * 0.08)
    end
end

function love.load()
    math.randomseed(os.time())
    promptFont = love.graphics.newFont(22)
    hudFont = love.graphics.newFont(16)
    Audio.load()
    World.load()
    startLevel(1)
    state = "intro"
    stateTimer = 0
    Audio.playVoice("intro")
end

function love.keypressed(key, _, isrepeat)
    if isrepeat then return end
    if key == "escape" then
        love.event.quit()
        return
    end
    if key == "space" or key == "z" or key == "up" or key == "w" then
        triggerJump()
    elseif key == "x" or key == "return" or key == "lshift" or key == "rshift" then
        triggerWand()
    elseif state == "intro" and stateTimer >= 0.35 and (key == "left" or key == "right" or key == "a" or key == "d") then
        finishIntro()
    end
end

function love.gamepadpressed(_, button)
    if button == "start" then
        love.event.quit()
        return
    end
    if button == "a" then
        triggerJump()
    elseif button == "b" then
        triggerWand()
    elseif state == "intro" and stateTimer >= 0.35 then
        finishIntro()
    end
end

local function updateParticles(dt)
    for i = #particles, 1, -1 do
        local pt = particles[i]
        pt.x = pt.x + pt.vx * dt
        pt.y = pt.y + pt.vy * dt
        pt.vy = pt.vy + 220 * dt
        pt.rot = pt.rot + 3.2 * dt
        pt.life = pt.life - dt
        if pt.life <= 0 then
            table.remove(particles, i)
        end
    end
end

local function updatePrompt()
    activePrompt = nil
    if not level.showPrompts or state ~= "play" then
        return
    end

    -- Priority 1: B prompt for thorny wall or unbridged hole
    for _, w in ipairs(level.walls) do
        if not w.cleared and w.x > princess.x - 10 and w.x - princess.x < 165 then
            activePrompt = { kind = "B", x = w.x - 10, y = w.y - 172 }
            return
        end
    end
    for _, h in ipairs(level.holes) do
        if not h.bridged and h.x > princess.x - 10 and h.x - princess.x < 165 then
            activePrompt = { kind = "B", x = h.x - 10, y = Levels.GROUND_Y - 76 }
            return
        end
    end
    for _, c in ipairs(level.chests) do
        if not c.opened and math.abs(c.x - princess.x) < 125 then
            activePrompt = { kind = "B", x = c.x, y = c.y - 78 }
            return
        end
    end

    -- Priority 2: A prompt for monster, shrub, or raised ground ledge
    for _, m in ipairs(level.monsters) do
        if m.alive and m.x > princess.x - 10 and m.x - princess.x < 160 then
            activePrompt = { kind = "A", x = m.x, y = m.y - 96 }
            return
        end
    end
    for _, s in ipairs(level.shrubs) do
        if s.x > princess.x - 10 and s.x - princess.x < 135 and math.abs(s.y - princess.y) < 35 then
            activePrompt = { kind = "A", x = s.x, y = s.y - 76 }
            return
        end
    end
    for _, p in ipairs(level.platforms) do
        if p.x > princess.x and p.x - princess.x < 135 and princess.y > p.y + 20 then
            activePrompt = { kind = "A", x = p.x + 12, y = p.y - 46 }
            return
        end
    end
end

function love.update(dt)
    dt = math.min(dt, 0.05)
    time = time + dt
    World.update(dt)
    updateParticles(dt)

    if state == "intro" then
        local prevT = stateTimer
        stateTimer = stateTimer + dt
        if stateTimer < 1.05 then
            -- Skip cheerfully in from the left with twinkling slipper sparkles
            princess.isMoving = true
            princess.onGround = true
            princess.wandTimer = 0
            princess.celebrating = false
            princess.walkTime = princess.walkTime + dt * 1.15
            princess.x = 30 + (stateTimer / 1.05) * 145
            princess.y = Levels.GROUND_Y
            if math.random() < dt * 14 then
                spawnSparkles(princess.x - 12, princess.y - 10, 1, 45)
            end
        elseif stateTimer < 1.85 then
            -- Joyful high hop with sparkle burst at peak
            local p = (stateTimer - 1.05) / 0.80
            princess.isMoving = false
            princess.onGround = false
            princess.vy = (p < 0.5) and -240 or 240
            princess.y = Levels.GROUND_Y - math.sin(p * math.pi) * 86
            if prevT < 1.05 then
                Audio.playSfx("jump", 1.05)
                spawnSparkles(princess.x, princess.y - 14, 12, 110)
            end
            if prevT < 1.45 and stateTimer >= 1.45 then
                spawnSparkles(princess.x, princess.y - 60, 16, 130)
            end
        elseif stateTimer < 2.75 then
            -- Wave magic wand, launching a rainbow star shower across the sky!
            princess.y = Levels.GROUND_Y
            princess.vy = 0
            princess.onGround = true
            princess.wandTimer = 0.28
            princess.celebrating = false
            if prevT < 1.85 then
                Audio.playSfx("wand", 1.02)
                spawnSparkles(princess.x + 56, princess.y - 96, 30, 190)
                spawnConfetti(princess.x + 120, princess.y - 120, 26)
            elseif math.random() < dt * 18 then
                spawnSparkles(princess.x + 56, princess.y - 96, 1, 90)
            end
        else
            -- Happy cheering pose with twinkling sparkles before play begins
            princess.y = Levels.GROUND_Y
            princess.wandTimer = 0
            princess.celebrating = true
            if math.random() < dt * 10 then
                spawnSparkles(princess.x + math.random(-55, 55), princess.y - math.random(50, 150), 1, 60)
            end
        end
        if stateTimer >= 3.8 then
            finishIntro()
        end
        return
    end

    if state == "celebrate" then
        stateTimer = stateTimer + dt
        princess.celebrating = true
        princess.isMoving = false
        if math.random() < dt * 7 then
            spawnSparkles(princess.x + math.random(-70, 70), princess.y - math.random(40, 120), 2, 70)
        end
        if stateTimer >= 3.0 then
            startLevel(levelIndex < Levels.MAX_LEVEL and (levelIndex + 1) or Levels.MAX_LEVEL)
            state = "play"
        end
        return
    end

    -- Timers
    if princess.wandTimer > 0 then princess.wandTimer = math.max(0, princess.wandTimer - dt) end
    if princess.wandCooldown > 0 then princess.wandCooldown = math.max(0, princess.wandCooldown - dt) end
    if princess.coyoteTimer > 0 then princess.coyoteTimer = math.max(0, princess.coyoteTimer - dt) end
    if princess.jumpBuffer > 0 then princess.jumpBuffer = math.max(0, princess.jumpBuffer - dt) end
    if princess.bumpTimer > 0 then princess.bumpTimer = math.max(0, princess.bumpTimer - dt) end

    -- Horizontal movement
    local move = getMoveAxis()
    if princess.bumpTimer <= 0 then
        princess.vx = move * WALK_SPEED
        if move ~= 0 then
            princess.facing = move > 0 and 1 or -1
            princess.isMoving = true
            princess.walkTime = princess.walkTime + dt
        else
            princess.isMoving = false
        end
    else
        princess.isMoving = false
    end

    -- Jump execution (with coyote time + jump buffer)
    if princess.jumpBuffer > 0 and (princess.onGround or princess.coyoteTimer > 0) then
        princess.vy = JUMP_VEL
        princess.onGround = false
        princess.coyoteTimer = 0
        princess.jumpBuffer = 0
        Audio.playSfx("jump", 0.97 + math.random() * 0.06)
    end

    -- Apply horizontal movement & clamps
    local prevX = princess.x
    local prevY = princess.y
    princess.x = princess.x + princess.vx * dt
    if princess.x < 36 then princess.x = 36 end
    if princess.x > level.castleX + 70 then princess.x = level.castleX + 70 end

    -- Solid wall barriers (uncleared thorny/crystal walls)
    for _, w in ipairs(level.walls) do
        if not w.cleared then
            local leftEdge = w.x - w.w * 0.5 - PRINCESS_HALF_W
            if prevX <= leftEdge + 6 and princess.x > leftEdge then
                princess.x = leftEdge
            end
        elseif w.clearAnim < 1 then
            w.clearAnim = math.min(1, w.clearAnim + dt * 2.6)
        end
    end

    -- Unbridged hole safety barrier (prevents walking OR jumping into holes!)
    for _, h in ipairs(level.holes) do
        if h.bridged and h.bridgeAnim < 1 then
            h.bridgeAnim = math.min(1, h.bridgeAnim + dt * 3.2)
        end
        if not h.bridged then
            local safeX = h.x - 18
            if prevX <= safeX + 6 and princess.x > safeX then
                princess.x = safeX
            end
        end
    end

    -- Raised ground side collision (forces jumping up onto it)
    for _, p in ipairs(level.platforms) do
        if princess.y > p.y + 12 then
            local leftSide = p.x - PRINCESS_HALF_W
            local rightSide = p.x + p.w + PRINCESS_HALF_W
            if prevX <= leftSide + 6 and princess.x > leftSide then
                princess.x = leftSide
            elseif prevX >= rightSide - 6 and princess.x < rightSide then
                princess.x = rightSide
            end
        end
    end

    -- Shrub gentle collision (low jump obstacle)
    for _, s in ipairs(level.shrubs) do
        if princess.y > s.y - s.h + 10 and princess.y <= s.y + 6 then
            local leftSide = s.x - s.w * 0.5 - PRINCESS_HALF_W
            local rightSide = s.x + s.w * 0.5 + PRINCESS_HALF_W
            if prevX <= leftSide + 6 and princess.x > leftSide then
                princess.x = leftSide
            elseif prevX >= rightSide - 6 and princess.x < rightSide then
                princess.x = rightSide
            end
        end
    end

    -- Gravity & vertical landing
    princess.vy = princess.vy + GRAVITY * dt
    princess.y = princess.y + princess.vy * dt

    local wasOnGround = princess.onGround
    princess.onGround = false

    -- Land on raised ground platforms
    if princess.vy >= 0 then
        for _, p in ipairs(level.platforms) do
            if princess.x > p.x - 14 and princess.x < p.x + p.w + 14 then
                if prevY <= p.y + 14 and princess.y >= p.y then
                    princess.y = p.y
                    princess.vy = 0
                    princess.onGround = true
                    break
                end
            end
        end
    end

    -- Land on ground level (or rainbow bridge)
    if not princess.onGround and princess.y >= Levels.GROUND_Y then
        princess.y = Levels.GROUND_Y
        princess.vy = 0
        princess.onGround = true
    end

    if wasOnGround and not princess.onGround and princess.vy >= 0 then
        princess.coyoteTimer = 0.12
    end

    -- Update monsters & check stomp / gentle block / bump-back
    for _, m in ipairs(level.monsters) do
        if m.alive then
            m.x = m.x + m.dir * m.speed * dt
            if m.x <= m.minX then
                m.x = m.minX
                m.dir = 1
            elseif m.x >= m.maxX then
                m.x = m.maxX
                m.dir = -1
            end

            local dx = princess.x - m.x
            if math.abs(dx) < 38 and princess.y > m.y - m.h - 6 and princess.y <= m.y + 8 then
                -- Stomp check: descending onto top of monster
                if princess.vy > 0 and prevY <= m.y - m.h * 0.45 then
                    m.alive = false
                    m.squishTimer = 0.38
                    princess.vy = -345
                    princess.onGround = false
                    spawnSparkles(m.x, m.y - 26, 18, 145)
                    Audio.playSfx("stomp", 0.96 + math.random() * 0.08)
                    Audio.playVoice("stomp")
                else
                    -- Side contact: L1-3 gentle blocker, L4-5 playful tiny bump-back
                    if level.bumpBack then
                        local pushDir = (dx <= 0) and -1 or 1
                        princess.vx = pushDir * 185
                        princess.vy = -165
                        princess.onGround = false
                        princess.bumpTimer = 0.22
                        princess.x = m.x + pushDir * 42
                        Audio.playSfx("bump")
                    else
                        if dx <= 0 then
                            princess.x = math.min(princess.x, m.x - 40)
                        else
                            princess.x = math.max(princess.x, m.x + 40)
                        end
                    end
                end
            end
        elseif m.squishTimer > 0 then
            m.squishTimer = math.max(0, m.squishTimer - dt)
        end
    end

    -- Collect floating stars
    for _, st in ipairs(level.stars) do
        if not st.collected then
            local dx = princess.x - st.x
            local dy = (princess.y - 82) - st.y
            if dx * dx + dy * dy < 52 * 52 then
                st.collected = true
                starsCollected = starsCollected + 1
                spawnSparkles(st.x, st.y, 14, 115)
                Audio.playSfx("star", 0.95 + math.random() * 0.1)
            end
        end
    end

    -- Zoomed-in camera smoothly tracks princess slightly left of center
    local targetCamX = math.max(0, math.min(level.length - 640, princess.x - 215))
    camX = camX + (targetCamX - camX) * math.min(1, dt * 7.5)

    updatePrompt()

    -- Castle finish check!
    if princess.x >= level.castleX + 44 then
        state = "celebrate"
        stateTimer = 0
        princess.celebrating = true
        spawnConfetti(princess.x, princess.y - 60, 48)
        Audio.playSfx("win")
        Audio.playVoice("win")
    end
end

local function drawPromptBadge(prompt)
    if not prompt then return end
    local pulse = 1 + math.sin(time * 6.5) * 0.08
    local bob = math.sin(time * 4.2) * 4
    local x = prompt.x
    local y = prompt.y + bob

    love.graphics.push()
    love.graphics.translate(x, y)
    love.graphics.scale(pulse, pulse)

    -- Soft button shadow
    love.graphics.setColor(0.24, 0.14, 0.28, 0.35)
    love.graphics.circle("fill", 0, 4, 21)

    -- Main 3D-style R36H black face button body
    love.graphics.setColor(0.08, 0.08, 0.10, 1)
    love.graphics.circle("fill", 0, 2, 20)
    love.graphics.setColor(0.16, 0.16, 0.19, 1)
    love.graphics.circle("fill", 0, -1, 19)

    -- Subtle glossy top highlight
    love.graphics.setColor(1, 1, 1, 0.22)
    love.graphics.ellipse("fill", 0, -9, 11, 5)

    -- Crisp light-gray rim outline
    love.graphics.setColor(0.85, 0.85, 0.90, 0.85)
    love.graphics.setLineWidth(2.2)
    love.graphics.circle("line", 0, 0, 20)

    -- Bold centered letter (Red A / Yellow B)
    local prevFont = love.graphics.getFont()
    love.graphics.setFont(promptFont)
    local tw = promptFont:getWidth(prompt.kind)
    local th = promptFont:getHeight()
    if prompt.kind == "A" then
        love.graphics.setColor(1.0, 0.26, 0.26, 1)
    else
        love.graphics.setColor(1.0, 0.88, 0.20, 1)
    end
    love.graphics.print(prompt.kind, -tw * 0.5, -th * 0.5 - 1)
    love.graphics.setFont(prevFont)
    love.graphics.pop()
end

local function drawHud()
    local prevFont = love.graphics.getFont()
    love.graphics.setFont(hudFont)

    -- Minimal, wordless top-left HUD: golden star + count
    love.graphics.setColor(0.26, 0.18, 0.34, 0.42)
    love.graphics.rectangle("fill", 14, 12, 118, 34, 17)
    love.graphics.setColor(1.0, 0.88, 0.34, 1)
    World.drawFiveStar(34, 29, 11, 5, -math.pi / 2)
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.print(tostring(starsCollected), 54, 19)

    -- Level indicator dots (top-right)
    love.graphics.setColor(0.26, 0.18, 0.34, 0.42)
    love.graphics.rectangle("fill", 506, 12, 120, 30, 15)
    for i = 1, Levels.MAX_LEVEL do
        local dx = 524 + (i - 1) * 21
        if i <= levelIndex then
            love.graphics.setColor(1.0, 0.88, 0.38, 1)
            World.drawFiveStar(dx, 27, 7, 3.2, -math.pi / 2)
        else
            love.graphics.setColor(1, 1, 1, 0.35)
            love.graphics.circle("fill", dx, 27, 4)
        end
    end

    love.graphics.setFont(prevFont)
end

function love.draw()
    World.drawBackground(camX, time)

    love.graphics.push()
    love.graphics.translate(-math.floor(camX), 0)

    World.drawGroundAndPlatforms(level, camX, time)
    World.drawProps(level, camX, time)
    World.drawMonsters(level, camX, time)
    World.drawPrincess(princess, time)

    -- Draw particles (sparkles & confetti)
    for _, pt in ipairs(particles) do
        local a = math.max(0, math.min(1, pt.life / pt.maxLife))
        love.graphics.setColor(pt.color[1], pt.color[2], pt.color[3], a)
        if pt.isStar then
            World.drawStar(pt.x, pt.y, pt.size, pt.size * 0.4, pt.rot)
        else
            love.graphics.push()
            love.graphics.translate(pt.x, pt.y)
            love.graphics.rotate(pt.rot)
            love.graphics.rectangle("fill", -pt.size * 0.6, -pt.size * 0.35, pt.size * 1.2, pt.size * 0.7, 2)
            love.graphics.pop()
        end
    end

    drawPromptBadge(activePrompt)

    love.graphics.pop()

    drawHud()

    -- Playful wordless intro flourish: shimmering golden crown emblem + soft pastel opening fade
    if state == "intro" then
        if stateTimer < 0.55 then
            local fade = 1 - (stateTimer / 0.55)
            love.graphics.setColor(0.98, 0.88, 0.94, fade * 0.85)
            love.graphics.rectangle("fill", 0, 0, 640, 480)
        end
        if stateTimer > 1.75 then
            local fadeIn = math.min(1, (stateTimer - 1.75) / 0.35)
            local fadeOut = stateTimer > 3.35 and math.max(0, 1 - (stateTimer - 3.35) / 0.45) or 1
            local alpha = fadeIn * fadeOut
            local bob = math.sin(time * 5) * 6
            local cx, cy = 320, 138 + bob
            local s = 0.9 + fadeIn * 0.15

            love.graphics.push()
            love.graphics.translate(cx, cy)
            love.graphics.scale(s, s)
            -- Shimmering golden crown emblem
            love.graphics.setColor(1.0, 0.86, 0.30, alpha)
            love.graphics.polygon("fill", -42, 18, -48, -16, -20, 2, 0, -28, 20, 2, 48, -16, 42, 18)
            love.graphics.setColor(0.32, 0.20, 0.36, alpha * 0.9)
            love.graphics.setLineWidth(3)
            love.graphics.polygon("line", -42, 18, -48, -16, -20, 2, 0, -28, 20, 2, 48, -16, 42, 18)
            -- Pastel gems on the crown
            love.graphics.setColor(1.0, 0.48, 0.72, alpha)
            love.graphics.circle("fill", 0, 2, 6.5)
            love.graphics.setColor(0.56, 0.84, 1.0, alpha)
            love.graphics.circle("fill", -22, 6, 4.5)
            love.graphics.circle("fill", 22, 6, 4.5)
            -- Twinkling sparkles around the crown
            love.graphics.setColor(1, 0.98, 0.82, alpha)
            World.drawStar(-56, -20, 9, 3.5, time * 2)
            World.drawStar(58, -18, 8, 3, -time * 2.2)
            World.drawStar(0, -40, 7, 2.8, time * 1.8)
            love.graphics.pop()
        end
    end
end
