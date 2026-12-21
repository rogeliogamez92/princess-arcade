local Levels = require("levels")

local World = {}

local assets = {
    princess = nil,
    princessQuads = {},
    monsters = nil,
    monsterQuads = {},
    props = nil,
    propQuads = {},
    bgFar = nil,
    bgMid = nil,
}

local clouds = {}
local butterflies = {}
local birds = {}
local petals = {}

local function loadImageSafe(path)
    if love.filesystem.getInfo(path) then
        local ok, img = pcall(love.graphics.newImage, path)
        if ok and img then
            img:setFilter("linear", "linear")
            return img
        end
    end
    return nil
end

function World.drawStar(cx, cy, outerR, innerR, rot)
    rot = rot or 0
    local pts = {}
    for i = 0, 7 do
        local a = rot + i * (math.pi / 4)
        local r = (i % 2 == 0) and outerR or innerR
        pts[#pts + 1] = cx + math.cos(a) * r
        pts[#pts + 1] = cy + math.sin(a) * r
    end
    for i = 1, 8 do
        local j = (i % 8) + 1
        love.graphics.polygon("fill",
            cx, cy,
            pts[i * 2 - 1], pts[i * 2],
            pts[j * 2 - 1], pts[j * 2]
        )
    end
end

function World.drawFiveStar(cx, cy, outerR, innerR, rot)
    rot = rot or -math.pi / 2
    local pts = {}
    for i = 0, 9 do
        local a = rot + i * (math.pi / 5)
        local r = (i % 2 == 0) and outerR or innerR
        pts[#pts + 1] = cx + math.cos(a) * r
        pts[#pts + 1] = cy + math.sin(a) * r
    end
    for i = 1, 10 do
        local j = (i % 10) + 1
        love.graphics.polygon("fill",
            cx, cy,
            pts[i * 2 - 1], pts[i * 2],
            pts[j * 2 - 1], pts[j * 2]
        )
    end
end

function World.load()
    assets.princess = loadImageSafe("assets/princess.png")
    if assets.princess then
        local iw, ih = assets.princess:getDimensions()
        local cw, ch = iw / 4, ih / 2
        for r = 0, 1 do
            for c = 0, 3 do
                assets.princessQuads[#assets.princessQuads + 1] =
                    love.graphics.newQuad(c * cw, r * ch, cw, ch, iw, ih)
            end
        end
    end

    assets.monsters = loadImageSafe("assets/monsters.png")
    if assets.monsters then
        local iw, ih = assets.monsters:getDimensions()
        local cw, ch = iw / 4, ih / 3
        for r = 0, 2 do
            for c = 0, 3 do
                assets.monsterQuads[#assets.monsterQuads + 1] =
                    love.graphics.newQuad(c * cw, r * ch, cw, ch, iw, ih)
            end
        end
    end

    assets.props = loadImageSafe("assets/props.png")
    if assets.props then
        local iw, ih = assets.props:getDimensions()
        local cw, ch = iw / 4, ih / 2
        for r = 0, 1 do
            for c = 0, 3 do
                assets.propQuads[#assets.propQuads + 1] =
                    love.graphics.newQuad(c * cw, r * ch, cw, ch, iw, ih)
            end
        end
    end

    assets.bgFar = loadImageSafe("assets/bg_far.png")
    assets.bgMid = loadImageSafe("assets/bg_mid.png")

    -- Animated clouds, butterflies, wildflowers
    clouds = {}
    for i = 1, 7 do
        clouds[i] = {
            x = (i - 1) * 140 + math.random(-20, 20),
            y = 42 + (i % 3) * 34 + math.random(-8, 8),
            scale = 0.72 + (i % 3) * 0.18,
            speed = 7 + (i % 4) * 3.5,
        }
    end

    butterflies = {}
    local bColors = {
        { 1.00, 0.56, 0.78 },
        { 1.00, 0.84, 0.34 },
        { 0.52, 0.80, 1.00 },
        { 1.00, 0.66, 0.52 },
        { 0.80, 0.62, 1.00 },
    }
    for i = 1, 5 do
        butterflies[i] = {
            x = (i - 1) * 230 + math.random(20, 120),
            y = 145 + (i % 3) * 52 + math.random(-12, 12),
            phase = math.random() * 6.28,
            scale = 0.85 + (i % 3) * 0.14,
            color = bColors[(i % #bColors) + 1],
        }
    end

    birds = {}
    for i = 1, 2 do
        birds[i] = {
            x = i * 340 + math.random(-40, 40),
            y = 58 + (i % 2) * 30,
            speed = 24 + i * 6,
            phase = math.random() * 6.28,
        }
    end

    petals = {}
    local pColors = {
        { 1.00, 0.76, 0.86 },
        { 1.00, 0.92, 0.64 },
        { 0.94, 0.84, 1.00 },
    }
    for i = 1, 7 do
        petals[i] = {
            x = math.random(0, 720),
            y = math.random(40, 360),
            speedX = 14 + math.random() * 14,
            speedY = 10 + math.random() * 12,
            phase = math.random() * 6.28,
            color = pColors[(i % #pColors) + 1],
        }
    end
end

function World.update(dt)
    for _, c in ipairs(clouds) do
        c.x = c.x - c.speed * dt
        if c.x < -120 then
            c.x = 760
        end
    end
    for _, b in ipairs(birds) do
        b.x = b.x + b.speed * dt
        if b.x > 760 then
            b.x = -80
            b.y = 48 + math.random(0, 68)
        end
    end
    for _, p in ipairs(petals) do
        p.x = p.x - p.speedX * dt
        p.y = p.y + p.speedY * dt
        if p.x < -20 then p.x = 680 end
        if p.y > 410 then p.y = 20 end
    end
end

local function drawTiledLayer(img, camX, parallax, yOffset, targetH, tint)
    local iw, ih = img:getDimensions()
    local scale = targetH / ih
    local tileW = iw * scale
    local scroll = camX * parallax
    local firstIdx = math.floor(scroll / tileW)
    local startX = -(scroll - firstIdx * tileW)
    if tint then
        love.graphics.setColor(tint[1], tint[2], tint[3], tint[4] or 1)
    else
        love.graphics.setColor(1, 1, 1, 1)
    end
    local idx = firstIdx
    local x = startX
    while x < 640 do
        if idx % 2 == 0 then
            love.graphics.draw(img, x, yOffset, 0, scale, scale)
        else
            love.graphics.draw(img, x + tileW, yOffset, 0, -scale, scale)
        end
        x = x + tileW - 1
        idx = idx + 1
    end
end

function World.drawBackground(camX, time)
    -- Layer 1: Far sky & distant hills (0.12x parallax, lifted so distant mountains & castles show clearly)
    if assets.bgFar then
        drawTiledLayer(assets.bgFar, camX, 0.12, -64, 420, { 0.82, 0.84, 0.96, 1 })
    else
        -- Cozy warm golden-hour pastel sky gradient
        local bands = {
            { 0.76, 0.82, 0.95 },
            { 0.87, 0.84, 0.95 },
            { 0.96, 0.86, 0.88 },
            { 0.98, 0.90, 0.82 },
        }
        local bh = 105
        for i, col in ipairs(bands) do
            love.graphics.setColor(col[1], col[2], col[3], 1)
            love.graphics.rectangle("fill", 0, (i - 1) * bh, 640, bh + 2)
        end
        -- Distant soft lavender hills
        love.graphics.setColor(0.80, 0.76, 0.88, 0.85)
        local off = -(camX * 0.12) % 320
        for i = -1, 3 do
            local hx = off + i * 320
            love.graphics.ellipse("fill", hx + 160, 390, 220, 115)
        end
    end

    -- Drifting animated fluffy clouds (LÖVE2D animated layer)
    for _, c in ipairs(clouds) do
        local cx = (c.x - camX * 0.18) % 860 - 110
        local cy = c.y + math.sin(time * 0.6 + c.x * 0.01) * 3
        local s = c.scale
        love.graphics.setColor(1, 0.98, 0.96, 0.82)
        love.graphics.ellipse("fill", cx, cy, 34 * s, 16 * s)
        love.graphics.ellipse("fill", cx - 18 * s, cy + 4 * s, 22 * s, 13 * s)
        love.graphics.ellipse("fill", cx + 20 * s, cy + 4 * s, 24 * s, 13 * s)
        love.graphics.ellipse("fill", cx + 2 * s, cy - 8 * s, 20 * s, 14 * s)
    end

    -- Gliding distant songbirds in the upper sky
    love.graphics.setLineWidth(2)
    for _, b in ipairs(birds) do
        local bx = (b.x - camX * 0.16) % 820 - 60
        local by = b.y + math.sin(time * 2.2 + b.phase) * 5
        local flap = math.sin(time * 7.5 + b.phase) * 4.5
        love.graphics.setColor(0.38, 0.30, 0.46, 0.72)
        love.graphics.line(bx - 8, by - flap, bx, by, bx + 8, by - flap)
    end

    -- Layer 2: Midground rolling hills & trees (0.35x parallax, positioned so far mountains shine above)
    if assets.bgMid then
        drawTiledLayer(assets.bgMid, camX, 0.35, 128, 310, { 0.84, 0.89, 0.88, 1 })
    else
        local off = -(camX * 0.35) % 360
        for i = -1, 3 do
            local hx = off + i * 360
            love.graphics.setColor(0.62, 0.82, 0.66, 0.95)
            love.graphics.ellipse("fill", hx + 180, 415, 240, 115)
            -- Soft storybook tree
            love.graphics.setColor(0.58, 0.44, 0.38, 1)
            love.graphics.rectangle("fill", hx + 112, 285, 16, 48, 4)
            love.graphics.setColor(0.50, 0.75, 0.56, 1)
            love.graphics.circle("fill", hx + 120, 270, 32)
            love.graphics.setColor(0.58, 0.82, 0.62, 1)
            love.graphics.circle("fill", hx + 106, 278, 22)
            love.graphics.circle("fill", hx + 136, 278, 22)
        end
    end

    -- Vivid background butterflies fluttering gently behind the foreground
    for _, b in ipairs(butterflies) do
        local bx = (b.x - camX * 0.48 + math.sin(time * 0.85 + b.phase) * 42) % 1150 - 80
        local by = b.y + math.sin(time * 2.1 + b.phase) * 16
        local flap = 0.42 + math.abs(math.sin(time * 9.5 + b.phase)) * 0.58
        local s = b.scale
        -- Upper & lower wings with soft plum outline
        love.graphics.setColor(0.32, 0.22, 0.36, 0.55)
        love.graphics.ellipse("fill", bx - 6 * flap * s, by - 3 * s, 7.2 * flap * s, 5.4 * s)
        love.graphics.ellipse("fill", bx + 6 * flap * s, by - 3 * s, 7.2 * flap * s, 5.4 * s)
        love.graphics.ellipse("fill", bx - 4.5 * flap * s, by + 3 * s, 5.2 * flap * s, 4.0 * s)
        love.graphics.ellipse("fill", bx + 4.5 * flap * s, by + 3 * s, 5.2 * flap * s, 4.0 * s)

        love.graphics.setColor(b.color[1], b.color[2], b.color[3], 0.95)
        love.graphics.ellipse("fill", bx - 6 * flap * s, by - 3 * s, 6 * flap * s, 4.4 * s)
        love.graphics.ellipse("fill", bx + 6 * flap * s, by - 3 * s, 6 * flap * s, 4.4 * s)
        love.graphics.ellipse("fill", bx - 4.5 * flap * s, by + 3 * s, 4.2 * flap * s, 3.2 * s)
        love.graphics.ellipse("fill", bx + 4.5 * flap * s, by + 3 * s, 4.2 * flap * s, 3.2 * s)

        love.graphics.setColor(0.30, 0.20, 0.34, 0.92)
        love.graphics.ellipse("fill", bx, by, 1.8 * s, 5.2 * s)
    end

    -- Drifting pastel flower petals & gentle fairy-dust sparkles in the background breeze
    for i, p in ipairs(petals) do
        local px = (p.x - camX * 0.42 + math.sin(time * 1.6 + p.phase) * 14) % 700 - 30
        local py = p.y
        if i % 3 == 0 then
            local tw = 0.45 + 0.55 * math.sin(time * 4.5 + p.phase)
            love.graphics.setColor(1.0, 0.96, 0.78, 0.75 * tw)
            World.drawStar(px, py, 5 * tw, 1.8 * tw, time + p.phase)
        else
            love.graphics.push()
            love.graphics.translate(px, py)
            love.graphics.rotate(time * 1.4 + p.phase)
            love.graphics.setColor(p.color[1], p.color[2], p.color[3], 0.85)
            love.graphics.ellipse("fill", 0, 0, 5.5, 3.2)
            love.graphics.pop()
        end
    end
end

local function isInHole(level, x)
    for _, h in ipairs(level.holes) do
        if x >= h.x - 10 and x <= h.x + h.w + 10 then
            return true
        end
    end
    return false
end

local function drawStorybookBank(sx, topY, sw, h, hasSideEdges)
    -- Layered painterly warm earth gradient (matches storybook trees/bushes)
    love.graphics.setColor(0.56, 0.43, 0.34, 1)
    love.graphics.rectangle("fill", sx, topY + 14, sw, h - 14, hasSideEdges and 8 or 0)
    love.graphics.setColor(0.64, 0.50, 0.39, 0.85)
    love.graphics.rectangle("fill", sx + 4, topY + 16, math.max(0, sw - 8), math.min(28, h - 18), 6)
    love.graphics.setColor(0.48, 0.36, 0.29, 0.6)
    love.graphics.rectangle("fill", sx, topY + h - 22, sw, 22)

    -- Organic storybook stones & earthy texture patches
    local step = 52
    local px = math.floor(sx / step) * step
    while px < sx + sw - 16 do
        if px > sx + 10 then
            local seed = (px * 17) % 13
            love.graphics.setColor(0.50, 0.38, 0.30, 0.55)
            love.graphics.ellipse("fill", px + 14, topY + 34 + (seed % 7), 12, 6.5)
            love.graphics.setColor(0.70, 0.57, 0.46, 0.42)
            love.graphics.ellipse("fill", px + 12, topY + 32 + (seed % 7), 8, 3.5)
            if h > 68 then
                love.graphics.setColor(0.46, 0.35, 0.28, 0.50)
                love.graphics.ellipse("fill", px + 34, topY + 58 + (seed % 5), 10, 5.5)
            end
        end
        px = px + step
    end

    -- Soft shadow under overhanging grass lip
    love.graphics.setColor(0.32, 0.24, 0.22, 0.32)
    love.graphics.rectangle("fill", sx, topY + 18, sw, 8, 4)

    -- Lush painterly grass cap with scalloped overhanging tufts
    local gx = hasSideEdges and (sx - 4) or sx
    local gw = hasSideEdges and (sw + 8) or sw
    love.graphics.setColor(0.38, 0.64, 0.40, 1)
    love.graphics.rectangle("fill", gx, topY, gw, 18, 8)

    -- Scalloped overhanging grass fringe
    local tuftStep = 26
    local tx = math.floor(gx / tuftStep) * tuftStep
    while tx < gx + gw - 8 do
        if tx > gx + 4 then
            love.graphics.setColor(0.38, 0.64, 0.40, 1)
            love.graphics.ellipse("fill", tx + 10, topY + 17, 13, 6.5)
        end
        tx = tx + tuftStep
    end

    -- Warm sunlit top grass highlight
    love.graphics.setColor(0.54, 0.78, 0.50, 0.9)
    love.graphics.rectangle("fill", gx + 3, topY + 2, math.max(0, gw - 6), 8, 5)

    -- Soft dark-plum storybook outline
    love.graphics.setColor(0.28, 0.22, 0.30, 0.78)
    love.graphics.setLineWidth(2.2)
    if hasSideEdges then
        love.graphics.rectangle("line", gx, topY, gw, 19, 8)
        love.graphics.line(sx, topY + 19, sx, topY + h)
        love.graphics.line(sx + sw, topY + 19, sx + sw, topY + h)
    else
        love.graphics.line(sx, topY + 1, sx + sw, topY + 1)
    end
end

function World.drawGroundAndPlatforms(level, camX, time)
    local gy = Levels.GROUND_Y

    -- Draw ground segments separated by holes
    local segStart = -200
    local segments = {}
    for _, h in ipairs(level.holes) do
        segments[#segments + 1] = { segStart, h.x }
        segStart = h.x + h.w
    end
    segments[#segments + 1] = { segStart, level.length + 400 }

    for _, seg in ipairs(segments) do
        local sx, ex = seg[1], seg[2]
        local sw = ex - sx
        if ex > camX - 40 and sx < camX + 680 then
            drawStorybookBank(sx, gy, sw, 92, false)
        end
    end

    -- Draw holes: dreamy misty chasm + sparkly star at left edge + blooming rainbow bridge
    for _, h in ipairs(level.holes) do
        if h.x + h.w > camX - 60 and h.x < camX + 700 then
            -- Soft lavender-teal mist inside hole
            love.graphics.setColor(0.54, 0.68, 0.84, 0.45)
            love.graphics.rectangle("fill", h.x, gy + 8, h.w, 85)
            love.graphics.setColor(0.86, 0.82, 0.96, 0.35)
            love.graphics.ellipse("fill", h.x + h.w * 0.5, gy + 66, h.w * 0.48, 20)

            -- Sparkly star at left edge (before bridge is conjured)
            if not h.bridged then
                local sx = h.x - 10
                local sy = gy - 26 + math.sin(time * 4.5) * 5
                local pulse = 1 + math.sin(time * 6) * 0.14
                love.graphics.setColor(1.0, 0.90, 0.36, 0.95)
                World.drawStar(sx, sy, 17 * pulse, 6.5 * pulse, time * 1.4)
                love.graphics.setColor(1, 1, 1, 0.9)
                World.drawStar(sx, sy, 8 * pulse, 3 * pulse, -time * 1.8)
            end

            -- Rainbow storybook bridge when conjured
            if h.bridged or h.bridgeAnim > 0 then
                local p = math.min(1, h.bridgeAnim)
                local bw = (h.w + 18) * p
                local bx = h.x - 9
                local rainbow = {
                    { 1.00, 0.62, 0.74 },
                    { 1.00, 0.82, 0.54 },
                    { 0.98, 0.94, 0.58 },
                    { 0.64, 0.90, 0.72 },
                    { 0.66, 0.82, 1.00 },
                }
                for i, col in ipairs(rainbow) do
                    love.graphics.setColor(col[1], col[2], col[3], 0.95)
                    love.graphics.rectangle("fill", bx, gy - 2 + (i - 1) * 4, bw, 5, 3)
                end
                love.graphics.setColor(0.35, 0.24, 0.38, 0.6)
                love.graphics.setLineWidth(2)
                love.graphics.rectangle("line", bx, gy - 2, bw, 21, 5)
            end
        end
    end

    -- Raised ground platforms (single tier, matching painterly storybook bank style)
    for _, p in ipairs(level.platforms) do
        if p.x + p.w > camX - 40 and p.x < camX + 680 then
            drawStorybookBank(p.x, p.y, p.w, p.h + 4, true)
        end
    end
end

local function drawPropQuad(idx, cx, bottomY, targetH, alpha)
    if not assets.props or not assets.propQuads[idx] then
        return false
    end
    local _, _, qw, qh = assets.propQuads[idx]:getViewport()
    local s = targetH / qh
    love.graphics.setColor(1, 1, 1, alpha or 1)
    love.graphics.draw(assets.props, assets.propQuads[idx], cx, bottomY, 0, s, s, qw * 0.5, qh)
    return true
end

function World.drawProps(level, camX, time)
    -- Castle finish gate (grand 390px tall, grounded onto the meadow, with full warm brown wooden double-door)
    local cx = level.castleX
    if cx > camX - 260 and cx < camX + 900 then
        if assets.props and assets.propQuads[7] then
            local doorCx = cx + 72
            local doorBottom = Levels.GROUND_Y + 6
            local dw, dh = 96, 150
            -- Warm storybook wooden castle double-door with gentle shading
            love.graphics.setColor(0.54, 0.37, 0.27, 1)
            love.graphics.rectangle("fill", doorCx - dw * 0.5, doorBottom - dh, dw, dh, 46)
            -- Soft sunlit wood highlight in the center
            love.graphics.setColor(0.62, 0.44, 0.33, 0.45)
            love.graphics.rectangle("fill", doorCx - dw * 0.36, doorBottom - dh + 18, dw * 0.72, dh - 24, 24)
            -- Soft shadow tucked under the stone arch
            love.graphics.setColor(0.32, 0.20, 0.16, 0.35)
            love.graphics.rectangle("fill", doorCx - dw * 0.5, doorBottom - dh, dw, 28, 46)
            -- Subtle vertical wood plank seams
            love.graphics.setColor(0.38, 0.24, 0.18, 0.75)
            love.graphics.setLineWidth(2)
            love.graphics.line(doorCx, doorBottom - dh + 6, doorCx, doorBottom)
            love.graphics.setLineWidth(1.4)
            love.graphics.line(doorCx - 20, doorBottom - dh + 16, doorCx - 20, doorBottom)
            love.graphics.line(doorCx + 20, doorBottom - dh + 16, doorCx + 20, doorBottom)
            -- Soft horizontal decorative hinge straps
            love.graphics.setColor(0.42, 0.29, 0.24, 0.55)
            love.graphics.rectangle("fill", doorCx - 42, doorBottom - 98, 22, 6, 3)
            love.graphics.rectangle("fill", doorCx + 20, doorBottom - 98, 22, 6, 3)
            love.graphics.rectangle("fill", doorCx - 42, doorBottom - 44, 22, 6, 3)
            love.graphics.rectangle("fill", doorCx + 20, doorBottom - 44, 22, 6, 3)
            -- Subtle outlined brass ring handles (waist-height)
            love.graphics.setColor(0.86, 0.68, 0.30, 0.92)
            love.graphics.setLineWidth(2.2)
            love.graphics.circle("line", doorCx - 10, doorBottom - 70, 4)
            love.graphics.circle("line", doorCx + 10, doorBottom - 70, 4)
        end
        if not drawPropQuad(7, cx + 72, Levels.GROUND_Y + 62, 390, 1) then
            -- Cozy pastel storybook castle fallback
            local gy = Levels.GROUND_Y
            love.graphics.setColor(0.98, 0.90, 0.94, 1)
            love.graphics.rectangle("fill", cx, gy - 155, 140, 155, 10)
            -- Side turrets
            love.graphics.setColor(0.96, 0.84, 0.90, 1)
            love.graphics.rectangle("fill", cx - 18, gy - 185, 38, 185, 6)
            love.graphics.rectangle("fill", cx + 120, gy - 185, 38, 185, 6)
            -- Conical roofs
            love.graphics.setColor(0.96, 0.58, 0.76, 1)
            love.graphics.polygon("fill", cx - 24, gy - 182, cx + 1, gy - 235, cx + 26, gy - 182)
            love.graphics.polygon("fill", cx + 114, gy - 182, cx + 139, gy - 235, cx + 164, gy - 182)
            love.graphics.polygon("fill", cx + 36, gy - 152, cx + 70, gy - 215, cx + 104, gy - 152)
            -- Arch doorway
            love.graphics.setColor(0.36, 0.24, 0.42, 1)
            love.graphics.rectangle("fill", cx + 44, gy - 84, 52, 84, 24)
            love.graphics.setColor(1.0, 0.88, 0.46, 1)
            love.graphics.setLineWidth(4)
            love.graphics.rectangle("line", cx + 44, gy - 84, 52, 84, 24)
            -- Golden waving banner flags
            local wave = math.sin(time * 5) * 4
            love.graphics.setColor(1.0, 0.86, 0.36, 1)
            love.graphics.polygon("fill", cx + 70, gy - 215, cx + 96, gy - 208 + wave, cx + 70, gy - 198)
        end
    end

    -- Shrubs (chunky 78px, planted firmly into the grass)
    for _, s in ipairs(level.shrubs) do
        if s.x > camX - 90 and s.x < camX + 730 then
            local qIdx = (s.kind == 2) and 4 or 3
            if not drawPropQuad(qIdx, s.x, s.y + 16, 78, 1) then
                love.graphics.setColor(0.34, 0.68, 0.42, 1)
                love.graphics.ellipse("fill", s.x, s.y - 16, 26, 20)
                love.graphics.setColor(0.46, 0.78, 0.50, 1)
                love.graphics.circle("fill", s.x - 14, s.y - 14, 15)
                love.graphics.circle("fill", s.x + 14, s.y - 14, 15)
                love.graphics.circle("fill", s.x, s.y - 24, 16)
                love.graphics.setColor(1.0, 0.70, 0.82, 1)
                love.graphics.circle("fill", s.x - 9, s.y - 22, 4)
                love.graphics.circle("fill", s.x + 10, s.y - 16, 4)
                love.graphics.circle("fill", s.x + 2, s.y - 29, 3.5)
            end
        end
    end

    -- Magic gift chests (chunky 128px storybook scale, grounded solidly on the grass)
    for _, c in ipairs(level.chests) do
        if c.x > camX - 100 and c.x < camX + 740 then
            local qIdx = c.opened and 6 or 5
            if not drawPropQuad(qIdx, c.x, c.y + 26, 128, 1) then
                love.graphics.setColor(0.96, 0.66, 0.82, 1)
                love.graphics.rectangle("fill", c.x - 24, c.y - 36, 48, 36, 7)
                love.graphics.setColor(1.0, 0.84, 0.36, 1)
                love.graphics.setLineWidth(3)
                love.graphics.rectangle("line", c.x - 24, c.y - 36, 48, 36, 7)
                love.graphics.circle("fill", c.x, c.y - 18, 6)
                if c.opened then
                    love.graphics.setColor(1.0, 0.94, 0.48, 0.95)
                    World.drawStar(c.x, c.y - 46, 12, 5, time * 2)
                end
            end
        end
    end

    -- Thorny / Crystal walls (tall 280px unpassable barrier, roots planted firmly into grass)
    for _, w in ipairs(level.walls) do
        if (not w.cleared or w.clearAnim < 1) and w.x > camX - 110 and w.x < camX + 750 then
            local alpha = w.cleared and math.max(0, 1 - w.clearAnim) or 1
            local scaleBoost = w.cleared and (1 + w.clearAnim * 0.25) or 1
            local qIdx = (w.kind == 2) and 2 or 1
            love.graphics.push()
            love.graphics.translate(w.x, w.y)
            love.graphics.scale(scaleBoost, scaleBoost)
            if not drawPropQuad(qIdx, 0, 34, 285, alpha) then
                if w.kind == 2 then
                    love.graphics.setColor(0.76, 0.64, 0.96, alpha)
                else
                    love.graphics.setColor(0.32, 0.56, 0.38, alpha)
                end
                love.graphics.rectangle("fill", -32, -260, 64, 260, 14)
            end
            love.graphics.pop()
        end
    end

    -- Floating stars (crisp 64px scale, no flat disc, tiny twinkling sparkle accents)
    for _, st in ipairs(level.stars) do
        if not st.collected and st.x > camX - 60 and st.x < camX + 700 then
            local sy = st.y + math.sin(time * 3.2 + st.bob) * 6
            local pulse = 1 + math.sin(time * 4.5 + st.bob) * 0.06
            if not drawPropQuad(8, st.x, sy + 32 * pulse, 64 * pulse, 1) then
                love.graphics.setColor(1.0, 0.88, 0.32, 1)
                World.drawFiveStar(st.x, sy, 26 * pulse, 12 * pulse, -math.pi / 2 + math.sin(time * 2 + st.bob) * 0.12)
                love.graphics.setColor(1, 0.98, 0.82, 0.9)
                World.drawFiveStar(st.x, sy, 13 * pulse, 6 * pulse, -math.pi / 2)
            end
            -- Crisp twinkling white 4-point sparkle accent
            local tw = 0.5 + 0.5 * math.sin(time * 6 + st.bob * 2)
            love.graphics.setColor(1, 1, 0.92, 0.85 * tw)
            World.drawStar(st.x + 22, sy - 20, 6 * tw, 2.2 * tw, time * 1.5)
        end
    end
end

function World.drawMonsters(level, camX, time)
    for _, m in ipairs(level.monsters) do
        if (m.alive or m.squishTimer > 0) and m.x > camX - 90 and m.x < camX + 730 then
            local sx = (m.dir > 0) and -1 or 1
            local sy = 1
            local rot = 0
            local alpha = 1
            local hop = 0
            if m.alive then
                local phase = time * 7.2 + m.wobble
                local step = math.sin(phase)
                local lift = math.abs(step)
                hop = lift * 6.5
                rot = step * 0.11
                local stretchY = 0.96 + lift * 0.09
                local squashX = 1 / stretchY
                sy = stretchY
                sx = sx * squashX
            else
                local p = 1 - (m.squishTimer / 0.38)
                sy = math.max(0.22, 1 - p * 0.78)
                sx = sx * (1 + p * 0.35)
                alpha = math.max(0, 1 - p * 0.85)
            end

            -- Soft ground shadow that shrinks slightly on each step hop
            if m.alive then
                local shScale = 1 - (hop / 28)
                love.graphics.setColor(0.20, 0.24, 0.20, 0.24 * alpha)
                love.graphics.ellipse("fill", m.x, m.y + 4, 28 * shScale, 7 * shScale)
            end

            if assets.monsters and assets.monsterQuads[m.kind] then
                local quad = assets.monsterQuads[m.kind]
                local _, _, qw, qh = quad:getViewport()
                local scale = 86 / qh
                love.graphics.setColor(1, 1, 1, alpha)
                love.graphics.draw(
                    assets.monsters, quad,
                    m.x, m.y - hop + 20,
                    rot,
                    scale * sx, scale * sy,
                    qw * 0.5, qh
                )
            else
                love.graphics.setColor(0.78, 0.52, 0.88, alpha)
                love.graphics.ellipse("fill", m.x, m.y - 24 * sy - hop, 24 * math.abs(sx), 24 * sy)
            end
        end
    end
end

function World.drawPrincess(p, time)
    -- Frame selection (1..8 from 4x2 sheet):
    -- 1: idle, 2: walk1, 3: walkMid, 4: walk2, 5: jumpUp, 6: fall, 7: wand, 8: celebrate
    local frame = 1
    if p.celebrating then
        frame = 8
    elseif p.wandTimer > 0 then
        frame = 7
    elseif not p.onGround then
        frame = (p.vy < 0) and 5 or 6
    elseif p.isMoving then
        local seq = { 2, 3, 4, 3 }
        local idx = (math.floor(p.walkTime * 8) % #seq) + 1
        frame = seq[idx]
    else
        frame = 1
    end

    local bob = 0
    if p.celebrating then
        bob = math.abs(math.sin(time * 8.5)) * 18
    elseif p.onGround and p.isMoving then
        bob = math.abs(math.sin(p.walkTime * 8 * math.pi * 0.5)) * 4
    end

    if assets.princess and assets.princessQuads[frame] then
        local quad = assets.princessQuads[frame]
        local _, _, qw, qh = quad:getViewport()
        local drawH = 158
        local scale = drawH / qh
        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.draw(
            assets.princess, quad,
            p.x, p.y - bob + 10,
            0,
            scale * p.facing, scale,
            qw * 0.5, qh
        )
    else
        love.graphics.setColor(1.0, 0.72, 0.86, 1)
        love.graphics.rectangle("fill", p.x - 24, p.y - 110 - bob, 48, 110, 12)
    end
end

return World
