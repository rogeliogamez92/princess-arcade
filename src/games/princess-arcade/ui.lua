-- ui.lua: Cozy starry twilight carousel UI and gentle chimes for Princess Arcade

local UI = {}

local W, H = 640, 480

local PALETTE = {
  { 0.96, 0.56, 0.78 }, -- pastel pink
  { 0.72, 0.58, 0.98 }, -- lavender
  { 0.52, 0.85, 0.96 }, -- sky blue
  { 0.99, 0.82, 0.42 }, -- sunny gold
  { 0.58, 0.92, 0.74 }, -- mint
  { 0.98, 0.66, 0.56 }, -- peach
  { 0.86, 0.62, 0.96 }, -- lilac
}

local function makeChime(freqs, dur, vol, decay)
  local rate = 44100
  local samples = math.floor(rate * dur)
  local fadeSamples = math.floor(rate * 0.025)
  local data = love.sound.newSoundData(samples, rate, 16, 1)
  local k = decay or 9.0
  for i = 0, samples - 1 do
    local t = i / rate
    local sample = 0
    for idx, f in ipairs(freqs) do
      local onset = (idx - 1) * 0.042
      if t >= onset then
        local lt = t - onset
        local env = math.min(1, lt / 0.006) * math.exp(-lt * k)
        sample = sample + (math.sin(2 * math.pi * f * lt) + 0.22 * math.sin(4 * math.pi * f * lt)) * env
      end
    end
    -- Smooth fade-out at end of buffer so it never clicks or cuts
    local remain = samples - 1 - i
    if remain < fadeSamples then
      sample = sample * (remain / fadeSamples)
    end
    data:setSample(i, math.max(-1, math.min(1, sample * (vol or 0.24))))
  end
  return love.audio.newSource(data, "static")
end

function UI.new(games)
  local startIdx = #games > 0 and love.math.random(1, #games) or 1
  local ui = {
    games = games,
    selected = startIdx,
    visualPos = startIdx,
    viewMode = "carousel",
    visualPage = math.floor((startIdx - 1) / 4),
    time = 0,
    bounce = 0,
    stars = {},
    clouds = {},
    butterflies = {},
    flowers = {},
    orbs = {},
    balloon = { x = 510, y = 96, speed = 7.5 },
    sparkles = {},
    titleFont = love.graphics.newFont(26),
    cardFont = love.graphics.newFont(20),
    smallFont = love.graphics.newFont(14),
    sndMove = makeChime({ 659.25, 880.0 }, 0.16, 0.20, 18.0),
    sndLaunch = makeChime({ 523.25, 659.25, 783.99, 1046.5 }, 0.42, 0.22, 10.0),
    sndReturn = makeChime({ 783.99, 659.25, 523.25 }, 0.28, 0.18, 12.0),
  }

  for i = 1, 28 do
    ui.stars[i] = {
      x = love.math.random() * W,
      y = love.math.random() * (H * 0.72),
      r = 1.6 + love.math.random() * 2.2,
      phase = love.math.random() * math.pi * 2,
      speed = 1.4 + love.math.random() * 2.0,
      color = PALETTE[((i - 1) % #PALETTE) + 1],
    }
  end

  for i = 1, 7 do
    ui.clouds[i] = {
      x = (i - 1) * 115 + love.math.random(-20, 20),
      y = 75 + love.math.random(0, 120),
      scale = 0.70 + love.math.random() * 0.55,
      speed = 8 + love.math.random() * 9,
      alpha = 0.65 + love.math.random() * 0.25,
    }
  end

  for i = 1, 6 do
    ui.butterflies[i] = {
      x = love.math.random(40, W - 40),
      y = love.math.random(95, 390),
      vx = (i % 2 == 0 and 1 or -1) * (14 + love.math.random() * 14),
      phase = love.math.random() * math.pi * 2,
      size = 5.5 + love.math.random() * 3.0,
      color = PALETTE[((i - 1) % #PALETTE) + 1],
    }
  end

  for i = 1, 18 do
    ui.flowers[i] = {
      x = (i - 0.5) * (W / 18) + love.math.random(-10, 10),
      y = H - love.math.random(12, 34),
      r = 2.8 + love.math.random() * 1.8,
      color = PALETTE[((i - 1) % #PALETTE) + 1],
      phase = love.math.random() * math.pi * 2,
    }
  end

  for i = 1, 14 do
    ui.orbs[i] = {
      x = love.math.random(15, W - 15),
      y = love.math.random(120, H - 15),
      vy = 8 + love.math.random() * 12,
      r = 2.2 + love.math.random() * 2.8,
      phase = love.math.random() * math.pi * 2,
      color = PALETTE[((i - 1) % #PALETTE) + 1],
    }
  end

  for i, g in ipairs(games) do
    local coverPath = "games/" .. g.slug .. "/cover.png"
    if love.filesystem.getInfo(coverPath) then
      local ok, img = pcall(love.graphics.newImage, coverPath)
      if ok then
        g.cover = img
      end
    end
    g.color = PALETTE[((i - 1) % #PALETTE) + 1]
  end

  return ui
end

function UI.playMove(ui)
  local s = ui.sndMove:clone()
  s:play()
end

function UI.playLaunch(ui)
  ui.sndLaunch:stop()
  ui.sndLaunch:play()
end

function UI.playReturn(ui)
  ui.sndReturn:stop()
  ui.sndReturn:play()
end

function UI.selectRandom(ui)
  local n = #ui.games
  if n == 0 then return end
  if n == 1 then
    ui.selected = 1
    ui.visualPos = 1
    return
  end
  local nextIdx = love.math.random(1, n - 1)
  if nextIdx >= ui.selected then
    nextIdx = nextIdx + 1
  end
  ui.selected = nextIdx
  ui.visualPos = nextIdx
  ui.visualPage = math.floor((nextIdx - 1) / 4)
  ui.bounce = 0.6
end

function UI.toggleViewMode(ui)
  if ui.viewMode == "carousel" then
    ui.viewMode = "grid"
  else
    ui.viewMode = "carousel"
  end
  ui.visualPos = ui.selected
  ui.visualPage = math.floor((ui.selected - 1) / 4)
  ui.bounce = 1.0
  UI.playMove(ui)
  for _ = 1, 10 do
    local angle = love.math.random() * math.pi * 2
    local spd = 50 + love.math.random() * 80
    table.insert(ui.sparkles, {
      x = W * 0.5 + (love.math.random() - 0.5) * 260,
      y = H * 0.45 + (love.math.random() - 0.5) * 180,
      vx = math.cos(angle) * spd,
      vy = math.sin(angle) * spd - 20,
      life = 0.55 + love.math.random() * 0.35,
      maxLife = 0.9,
      size = 3 + love.math.random() * 4,
      color = PALETTE[love.math.random(1, #PALETTE)],
    })
  end
end

function UI.move(ui, delta)
  local n = #ui.games
  if n == 0 then return end
  ui.selected = ((ui.selected - 1 + delta) % n) + 1
  ui.bounce = 1.0
  UI.playMove(ui)
  for _ = 1, 8 do
    local angle = love.math.random() * math.pi * 2
    local spd = 40 + love.math.random() * 70
    table.insert(ui.sparkles, {
      x = W * 0.5 + (love.math.random() - 0.5) * 160,
      y = H * 0.5 + (love.math.random() - 0.5) * 100,
      vx = math.cos(angle) * spd,
      vy = math.sin(angle) * spd - 20,
      life = 0.55 + love.math.random() * 0.35,
      maxLife = 0.9,
      size = 3 + love.math.random() * 4,
      color = PALETTE[love.math.random(1, #PALETTE)],
    })
  end
end

function UI.update(ui, dt)
  ui.time = ui.time + dt
  ui.bounce = math.max(0, ui.bounce - dt * 4.5)

  local n = #ui.games
  if n > 0 then
    -- Shortest circular distance for smooth carousel glide
    local diff = ui.selected - ui.visualPos
    if diff > n * 0.5 then diff = diff - n end
    if diff < -n * 0.5 then diff = diff + n end
    ui.visualPos = ui.visualPos + diff * math.min(1, dt * 11)
    if ui.visualPos < 0.5 then ui.visualPos = ui.visualPos + n end
    if ui.visualPos >= n + 0.5 then ui.visualPos = ui.visualPos - n end

    -- Smooth page glide for 2x2 grid view
    local targetPage = math.floor((ui.selected - 1) / 4)
    ui.visualPage = ui.visualPage + (targetPage - ui.visualPage) * math.min(1, dt * 12)
  end

  -- Drift clouds
  for _, c in ipairs(ui.clouds) do
    c.x = c.x + c.speed * dt
    if c.x > W + 110 then
      c.x = -110
    end
  end

  -- Gently flutter butterflies
  for _, b in ipairs(ui.butterflies) do
    b.x = b.x + b.vx * dt
    if b.vx > 0 and b.x > W + 24 then b.x = -24 end
    if b.vx < 0 and b.x < -24 then b.x = W + 24 end
  end

  -- Drift pastel hot-air balloon lazily across the sky
  ui.balloon.x = ui.balloon.x - ui.balloon.speed * dt
  if ui.balloon.x < -45 then
    ui.balloon.x = W + 45
  end

  -- Float glowing fairy-dust orbs gently upward
  for _, o in ipairs(ui.orbs) do
    o.y = o.y - o.vy * dt
    if o.y < 85 then
      o.y = H - 10
      o.x = love.math.random(15, W - 15)
    end
  end

  for i = #ui.sparkles, 1, -1 do
    local s = ui.sparkles[i]
    s.x = s.x + s.vx * dt
    s.y = s.y + s.vy * dt
    s.life = s.life - dt
    if s.life <= 0 then
      table.remove(ui.sparkles, i)
    end
  end
end

local function drawStar(x, y, r)
  love.graphics.circle("fill", x, y, r)
  love.graphics.rectangle("fill", x - r * 2.1, y - r * 0.35, r * 4.2, r * 0.7)
  love.graphics.rectangle("fill", x - r * 0.35, y - r * 2.1, r * 0.7, r * 4.2)
end

local function drawCrown(cx, cy, s)
  love.graphics.setColor(1.0, 0.85, 0.32)
  love.graphics.polygon("fill",
    cx - 18 * s, cy + 8 * s,
    cx - 22 * s, cy - 10 * s,
    cx - 8 * s, cy - 1 * s,
    cx, cy - 16 * s,
    cx + 8 * s, cy - 1 * s,
    cx + 22 * s, cy - 10 * s,
    cx + 18 * s, cy + 8 * s
  )
  love.graphics.setColor(0.98, 0.45, 0.74)
  love.graphics.circle("fill", cx, cy - 16 * s, 3.2 * s)
  love.graphics.circle("fill", cx - 22 * s, cy - 10 * s, 2.5 * s)
  love.graphics.circle("fill", cx + 22 * s, cy - 10 * s, 2.5 * s)
end

local function drawCard(ui, game, cx, cy, scale, focus)
  local cardW = 432 * scale
  local cardH = 324 * scale
  local x = cx - cardW * 0.5
  local y = cy - cardH * 0.5
  local radius = math.max(7, math.floor(10 * scale + 0.5))

  -- Soft drop shadow for gentle depth
  love.graphics.setColor(0.08, 0.04, 0.16, 0.24 + 0.12 * focus)
  love.graphics.rectangle("fill", x - 2, y + 4, cardW + 4, cardH + 2, radius + 2, radius + 2)

  -- Multi-layered soft glow behind focused card (no harsh rectangular halo)
  if focus > 0.01 then
    local pulse = 0.5 + 0.5 * math.sin(ui.time * 4.0)
    local baseA = (0.14 + 0.06 * pulse) * focus
    love.graphics.setColor(1.0, 0.86, 0.74, baseA * 0.45)
    love.graphics.rectangle("fill", x - 10, y - 10, cardW + 20, cardH + 20, radius + 8, radius + 8)
    love.graphics.setColor(1.0, 0.84, 0.78, baseA * 0.70)
    love.graphics.rectangle("fill", x - 6, y - 6, cardW + 12, cardH + 12, radius + 5, radius + 5)
    love.graphics.setColor(1.0, 0.90, 0.72, baseA)
    love.graphics.rectangle("fill", x - 3, y - 3, cardW + 6, cardH + 6, radius + 3, radius + 3)
  end

  -- Card background
  local bgAlpha = 0.95 + 0.05 * focus
  love.graphics.setColor(0.20, 0.13, 0.30, bgAlpha)
  love.graphics.rectangle("fill", x, y, cardW, cardH, radius, radius)

  local imgAlpha = 0.94 + 0.06 * focus
  local pad = 2
  if game.cover then
    love.graphics.setColor(1, 1, 1, imgAlpha)
    local iw, ih = game.cover:getWidth(), game.cover:getHeight()
    local sx = (cardW - pad * 2) / iw
    local sy = (cardH - pad * 2) / ih
    love.graphics.draw(game.cover, x + pad, y + pad, 0, sx, sy)
  else
    -- Cute fallback card when a game has no cover.png yet
    local c = game.color
    love.graphics.setColor(c[1] * 0.45, c[2] * 0.45, c[3] * 0.55, bgAlpha)
    love.graphics.rectangle("fill", x + pad, y + pad, cardW - pad * 2, cardH - pad * 2, radius - 2, radius - 2)
    drawCrown(cx, cy - 28 * scale, 1.35 * scale)
    love.graphics.setFont(ui.cardFont)
    love.graphics.setColor(1, 0.96, 0.99, imgAlpha)
    love.graphics.printf(game.title, x + 16, cy + 16 * scale, cardW - 32, "center")
  end

  -- Soft, smoothly interpolated border (covers image edges cleanly without stencil)
  local lineW = 2.6 + 1.6 * focus
  local br = 0.88 + (1.0 - 0.88) * focus
  local bg = 0.80 + (0.90 - 0.80) * focus
  local bb = 0.94 + (0.56 - 0.94) * focus
  local ba = 0.65 + 0.35 * focus
  love.graphics.setLineWidth(lineW)
  love.graphics.setColor(br, bg, bb, ba)
  love.graphics.rectangle("line", x + 1, y + 1, cardW - 2, cardH - 2, radius, radius)

  if focus > 0.05 then
    love.graphics.setLineWidth(1.5)
    love.graphics.setColor(1.0, 0.72, 0.90, 0.72 * focus)
    love.graphics.rectangle("line", x - 2, y - 2, cardW + 4, cardH + 4, radius + 2, radius + 2)
  end
  love.graphics.setLineWidth(1)
end

local function drawCastle(x, baseY, s, time)
  -- Soft distant fairy-tale castle silhouette
  love.graphics.setColor(0.32, 0.22, 0.44, 0.72)
  -- Main body
  love.graphics.rectangle("fill", x - 26 * s, baseY - 46 * s, 52 * s, 46 * s, 3, 3)
  -- Side towers
  love.graphics.rectangle("fill", x - 40 * s, baseY - 62 * s, 16 * s, 62 * s, 2, 2)
  love.graphics.rectangle("fill", x + 24 * s, baseY - 62 * s, 16 * s, 62 * s, 2, 2)
  -- Center spire
  love.graphics.rectangle("fill", x - 11 * s, baseY - 78 * s, 22 * s, 36 * s, 2, 2)

  -- Pointed pastel roofs
  love.graphics.setColor(0.68, 0.40, 0.62, 0.84)
  love.graphics.polygon("fill", x - 43 * s, baseY - 62 * s, x - 32 * s, baseY - 82 * s, x - 21 * s, baseY - 62 * s)
  love.graphics.polygon("fill", x + 21 * s, baseY - 62 * s, x + 32 * s, baseY - 82 * s, x + 43 * s, baseY - 62 * s)
  love.graphics.polygon("fill", x - 14 * s, baseY - 78 * s, x, baseY - 104 * s, x + 14 * s, baseY - 78 * s)

  -- Tiny fluttering pennant flag on center spire
  local wave = math.sin(time * 4.5 + x) * 2.5 * s
  love.graphics.setColor(1.0, 0.84, 0.45, 0.92)
  love.graphics.line(x, baseY - 104 * s, x, baseY - 116 * s)
  love.graphics.setColor(0.98, 0.56, 0.78, 0.92)
  love.graphics.polygon("fill",
    x, baseY - 116 * s,
    x + 12 * s, baseY - 112 * s + wave,
    x, baseY - 108 * s
  )

  -- Warm glowing castle windows
  love.graphics.setColor(1.0, 0.88, 0.56, 0.90)
  love.graphics.circle("fill", x, baseY - 62 * s, 3.2 * s)
  love.graphics.rectangle("fill", x - 3.2 * s, baseY - 62 * s, 6.4 * s, 6 * s)
  love.graphics.circle("fill", x - 32 * s, baseY - 48 * s, 2.5 * s)
  love.graphics.circle("fill", x + 32 * s, baseY - 48 * s, 2.5 * s)
  love.graphics.circle("fill", x - 12 * s, baseY - 30 * s, 2.5 * s)
  love.graphics.circle("fill", x + 12 * s, baseY - 30 * s, 2.5 * s)
end

local function drawBalloon(b, time)
  local x = b.x
  local y = b.y + math.sin(time * 1.4) * 6
  -- Basket
  love.graphics.setColor(0.62, 0.42, 0.34, 0.88)
  love.graphics.rectangle("fill", x - 5, y + 20, 10, 8, 2, 2)
  love.graphics.setColor(0.85, 0.76, 0.82, 0.75)
  love.graphics.line(x - 4, y + 14, x - 4, y + 20)
  love.graphics.line(x + 4, y + 14, x + 4, y + 20)
  -- Pastel balloon envelope
  love.graphics.setColor(0.96, 0.62, 0.80, 0.88)
  love.graphics.ellipse("fill", x, y, 16, 19)
  love.graphics.setColor(1.0, 0.86, 0.56, 0.88)
  love.graphics.ellipse("fill", x, y, 8, 19)
  love.graphics.setColor(0.76, 0.64, 0.98, 0.82)
  love.graphics.ellipse("fill", x, y, 3, 18)
end

local function drawButterfly(b, time)
  local y = b.y + math.sin(time * 2.6 + b.phase) * 10
  local flap = 0.45 + 0.55 * math.abs(math.sin(time * 9.5 + b.phase))
  local c = b.color
  love.graphics.setColor(c[1], c[2], c[3], 0.72)
  love.graphics.ellipse("fill", b.x - b.size * 0.55 * flap, y - 2, b.size * 0.65 * flap, b.size * 0.52)
  love.graphics.ellipse("fill", b.x + b.size * 0.55 * flap, y - 2, b.size * 0.65 * flap, b.size * 0.52)
  love.graphics.ellipse("fill", b.x - b.size * 0.42 * flap, y + 3, b.size * 0.45 * flap, b.size * 0.36)
  love.graphics.ellipse("fill", b.x + b.size * 0.42 * flap, y + 3, b.size * 0.45 * flap, b.size * 0.36)
  love.graphics.setColor(0.32, 0.18, 0.40, 0.75)
  love.graphics.ellipse("fill", b.x, y, 1.4, b.size * 0.55)
end

local function drawBackground(ui)
  -- Cozy, eye-friendly golden-hour pastel gradient (soft dusky lavender -> muted rose -> warm peach)
  local bands = 24
  local bandH = H / bands
  for i = 0, bands - 1 do
    local t = i / (bands - 1)
    local r = 0.36 + 0.34 * t
    local g = 0.28 + 0.20 * t
    local b = 0.52 - 0.04 * t
    love.graphics.setColor(r, g, b, 1)
    love.graphics.rectangle("fill", 0, i * bandH, W, bandH + 1)
  end

  -- Soft muted pastel rainbow arc across the sky
  local rainbowColors = {
    { 0.94, 0.56, 0.66, 0.22 },
    { 0.96, 0.72, 0.52, 0.22 },
    { 0.94, 0.86, 0.56, 0.22 },
    { 0.58, 0.84, 0.70, 0.22 },
    { 0.56, 0.74, 0.92, 0.22 },
    { 0.74, 0.60, 0.92, 0.22 },
  }
  love.graphics.setLineWidth(14)
  for i, col in ipairs(rainbowColors) do
    love.graphics.setColor(col[1], col[2], col[3], col[4])
    love.graphics.arc("line", "open", W * 0.5, H + 65, 395 - (i - 1) * 14, math.pi * 1.05, math.pi * 1.95)
  end
  love.graphics.setLineWidth(1)

  -- Soft warm golden-hour sun glow + gentle sunbeams in upper-left
  local sx, sy = 76, 62
  local pulse = 0.5 + 0.5 * math.sin(ui.time * 2.2)
  love.graphics.setColor(1.0, 0.88, 0.64, 0.08)
  for i = 0, 7 do
    local a = (i / 8) * math.pi * 2 + ui.time * 0.08
    love.graphics.polygon("fill",
      sx, sy,
      sx + math.cos(a - 0.09) * 110, sy + math.sin(a - 0.09) * 110,
      sx + math.cos(a + 0.09) * 110, sy + math.sin(a + 0.09) * 110
    )
  end
  love.graphics.setColor(0.98, 0.82, 0.58, 0.18 + 0.06 * pulse)
  love.graphics.circle("fill", sx, sy, 46)
  love.graphics.setColor(0.98, 0.84, 0.58, 0.34)
  love.graphics.circle("fill", sx, sy, 31)
  love.graphics.setColor(0.98, 0.86, 0.62, 0.88)
  love.graphics.circle("fill", sx, sy, 20)

  -- Drifting pastel hot-air balloon
  drawBalloon(ui.balloon, ui.time)

  -- Soft rosy-cream drifting clouds
  for _, c in ipairs(ui.clouds) do
    love.graphics.setColor(0.95, 0.84, 0.90, c.alpha * 0.55)
    local s = c.scale
    love.graphics.circle("fill", c.x, c.y, 26 * s)
    love.graphics.circle("fill", c.x - 22 * s, c.y + 7 * s, 19 * s)
    love.graphics.circle("fill", c.x + 24 * s, c.y + 6 * s, 21 * s)
    love.graphics.circle("fill", c.x + 3 * s, c.y - 9 * s, 20 * s)
  end

  -- Gently twinkling warm fairy sparkles
  for _, s in ipairs(ui.stars) do
    local tw = 0.5 + 0.5 * math.sin(ui.time * s.speed + s.phase)
    local a = 0.22 + 0.55 * tw
    love.graphics.setColor(1.0, 0.94, 0.84, a)
    drawStar(s.x, s.y, s.r * (0.65 + 0.5 * tw))
  end

  -- Soft distant lavender mountain peaks for storybook depth
  love.graphics.setColor(0.42, 0.30, 0.54, 0.45)
  love.graphics.polygon("fill", -20, H - 30, 95, H - 145, 225, H - 30)
  love.graphics.polygon("fill", 190, H - 30, 340, H - 130, 480, H - 30)
  love.graphics.polygon("fill", 415, H - 30, 560, H - 150, W + 30, H - 30)

  -- Distant fairy-tale castles perched on the horizon hills
  drawCastle(104, H - 46, 0.82, ui.time)
  drawCastle(542, H - 50, 0.74, ui.time)

  -- Floating glowing fairy-dust orbs
  for _, o in ipairs(ui.orbs) do
    local ox = o.x + math.sin(ui.time * 1.4 + o.phase) * 10
    local glow = 0.5 + 0.5 * math.sin(ui.time * 3.0 + o.phase)
    local c = o.color
    love.graphics.setColor(c[1], c[2], c[3], 0.22 + 0.22 * glow)
    love.graphics.circle("fill", ox, o.y, o.r * 2.4)
    love.graphics.setColor(1.0, 0.96, 0.90, 0.55 + 0.35 * glow)
    love.graphics.circle("fill", ox, o.y, o.r * 0.9)
  end

  -- Fluttering pastel butterflies
  for _, b in ipairs(ui.butterflies) do
    drawButterfly(b, ui.time)
  end

  -- Muted sage & plum fairy-tale hills along the bottom
  love.graphics.setColor(0.36, 0.48, 0.46, 0.90)
  love.graphics.ellipse("fill", 130, H + 12, 250, 76)
  love.graphics.setColor(0.32, 0.44, 0.44, 0.93)
  love.graphics.ellipse("fill", 510, H + 8, 270, 82)
  love.graphics.setColor(0.28, 0.38, 0.40, 0.97)
  love.graphics.ellipse("fill", 320, H + 26, 370, 64)

  -- Tiny pastel meadow flowers along the bottom hills
  for _, f in ipairs(ui.flowers) do
    local sway = math.sin(ui.time * 1.8 + f.phase) * 1.5
    local c = f.color
    love.graphics.setColor(c[1], c[2], c[3], 0.85)
    love.graphics.circle("fill", f.x + sway, f.y, f.r)
    love.graphics.setColor(1.0, 0.94, 0.62, 0.95)
    love.graphics.circle("fill", f.x + sway, f.y, f.r * 0.42)
  end
end

local function drawDots(count, activeIdx, centerY)
  if count <= 0 then return end
  local cy = centerY or 442
  local dotSpacing = 22
  local pillW = (count - 1) * dotSpacing + 38
  local pillH = 22
  local pillX = W * 0.5 - pillW * 0.5
  local pillY = cy - pillH * 0.5
  love.graphics.setColor(0.16, 0.10, 0.26, 0.72)
  love.graphics.rectangle("fill", pillX, pillY, pillW, pillH, 11, 11)
  love.graphics.setLineWidth(1.5)
  love.graphics.setColor(0.95, 0.78, 0.92, 0.65)
  love.graphics.rectangle("line", pillX, pillY, pillW, pillH, 11, 11)
  love.graphics.setLineWidth(1)

  local startX = W * 0.5 - ((count - 1) * dotSpacing) * 0.5
  for i = 1, count do
    local dx = startX + (i - 1) * dotSpacing
    if i == activeIdx then
      love.graphics.setColor(1.0, 0.86, 0.45, 0.35)
      love.graphics.circle("fill", dx, cy, 9)
      love.graphics.setColor(1.0, 0.88, 0.42)
      love.graphics.circle("fill", dx, cy, 6)
      love.graphics.setColor(1.0, 0.98, 0.85)
      love.graphics.circle("fill", dx - 1.5, cy - 1.5, 1.8)
    else
      love.graphics.setColor(0.84, 0.72, 0.98, 0.75)
      love.graphics.circle("fill", dx, cy, 3.8)
    end
  end
end

local function drawGridView(ui)
  local n = #ui.games
  local totalPages = math.ceil(n / 4)
  local currentPage = math.floor((ui.selected - 1) / 4)
  local colX = { 166, 474 }
  local rowY = { 114, 336 }
  local idleBob = math.sin(ui.time * 3.2)

  -- Draw visible pages (current and any adjacent page gliding in/out)
  local selectedDraw = nil
  for page = 0, totalPages - 1 do
    local pageOffset = (page - ui.visualPage) * W
    if math.abs(pageOffset) < W - 2 then
      local firstIdx = page * 4 + 1
      local lastIdx = math.min(n, firstIdx + 3)
      for idx = firstIdx, lastIdx do
        local slot = idx - firstIdx
        local col = (slot % 2) + 1
        local row = math.floor(slot / 2) + 1
        local cx = colX[col] + pageOffset
        local cy = rowY[row]
        if idx == ui.selected then
          selectedDraw = { game = ui.games[idx], cx = cx, cy = cy }
        else
          drawCard(ui, ui.games[idx], cx, cy, 0.65, 0)
        end
      end
    end
  end

  if selectedDraw then
    local scale = 0.675 + 0.012 * idleBob + 0.020 * ui.bounce
    drawCard(ui, selectedDraw.game, selectedDraw.cx, selectedDraw.cy - 2 * idleBob, scale, 1.0)
  end

  drawDots(totalPages, currentPage + 1, 461)
end

function UI.draw(ui)
  drawBackground(ui)

  local n = #ui.games
  if n == 0 then
    love.graphics.setFont(ui.cardFont)
    love.graphics.setColor(1, 0.8, 0.9)
    love.graphics.printf("No games bundled yet!", 0, H * 0.48, W, "center")
    return
  end

  if ui.viewMode == "grid" then
    drawGridView(ui)
  else
    -- Draw neighbor cards first, then focused card on top
    local order = {}
    for i = 1, n do
      local rel = i - ui.visualPos
      if rel > n * 0.5 then rel = rel - n end
      if rel < -n * 0.5 then rel = rel + n end
      if math.abs(rel) <= 1.7 then
        table.insert(order, { idx = i, rel = rel, dist = math.abs(rel) })
      end
    end
    table.sort(order, function(a, b) return a.dist > b.dist end)

    for _, item in ipairs(order) do
      local t = math.max(0, 1 - item.dist)
      local focus = t * t * (3 - 2 * t) -- smoothstep: zero flicker!
      local idleBob = math.sin(ui.time * 3.2)
      local scale = 0.70 + (0.30 + 0.025 * idleBob + 0.035 * ui.bounce) * focus
      local cx = W * 0.5 + item.rel * 278
      local cy = 224 - (10 + 3.0 * idleBob) * focus
      drawCard(ui, ui.games[item.idx], cx, cy, scale, focus)
    end

    drawDots(n, ui.selected)
  end

  -- Sparkles
  for _, s in ipairs(ui.sparkles) do
    local a = math.max(0, s.life / s.maxLife)
    love.graphics.setColor(s.color[1], s.color[2], s.color[3], a)
    drawStar(s.x, s.y, s.size * a)
  end
end

function UI.drawTransition(ui)
  -- Cozy golden-hour pastel backdrop
  local bands = 24
  local bandH = H / bands
  for i = 0, bands - 1 do
    local t = i / (bands - 1)
    love.graphics.setColor(0.36 + 0.34 * t, 0.28 + 0.20 * t, 0.52 - 0.04 * t, 1)
    love.graphics.rectangle("fill", 0, i * bandH, W, bandH + 1)
  end

  -- Twinkling pastel sparkles around the center
  local cx, cy = W * 0.5, H * 0.48
  for i = 1, 12 do
    local a = (i / 12) * math.pi * 2
    local dist = (i % 2 == 0) and 86 or 62
    local c = PALETTE[((i - 1) % #PALETTE) + 1]
    love.graphics.setColor(c[1], c[2], c[3], 0.92)
    drawStar(cx + math.cos(a) * dist, cy + math.sin(a) * dist, (i % 2 == 0) and 4.5 or 3.2)
  end

  -- Centered golden crown
  drawCrown(cx, cy, 2.2)
end

return UI
