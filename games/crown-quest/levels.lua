local Levels = {}

Levels.GROUND_Y = 416
Levels.RAISED_H = 84

local function makeStarArc(stars, cx, baseY, count, spacing, arcH)
    for i = 0, count - 1 do
        local t = count > 1 and (i / (count - 1)) or 0.5
        local x = cx + (i - (count - 1) / 2) * spacing
        local y = (baseY + 24) - math.sin(t * math.pi) * (arcH * 0.78)
        stars[#stars + 1] = { x = x, y = y, collected = false, bob = i * 0.7 }
    end
end

local function makeLevel(def)
    local lv = {
        index = def.index,
        showPrompts = def.index <= 3,
        bumpBack = def.index >= 4,
        monsterSpeed = def.monsterSpeed,
        length = def.length,
        castleX = def.castleX,
        platforms = {},
        shrubs = {},
        monsters = {},
        walls = {},
        holes = {},
        chests = {},
        stars = {},
    }

    for _, p in ipairs(def.platforms or {}) do
        lv.platforms[#lv.platforms + 1] = {
            x = p[1],
            w = p[2],
            y = Levels.GROUND_Y - Levels.RAISED_H,
            h = Levels.RAISED_H,
        }
    end

    for _, s in ipairs(def.shrubs or {}) do
        local onPlat = s[3] == true
        local baseY = onPlat and (Levels.GROUND_Y - Levels.RAISED_H) or Levels.GROUND_Y
        lv.shrubs[#lv.shrubs + 1] = {
            x = s[1],
            y = baseY,
            w = 54,
            h = 44,
            kind = s[2] or 1,
            onPlat = onPlat,
        }
    end

    for _, m in ipairs(def.monsters or {}) do
        local onPlat = m[5] == true
        local baseY = onPlat and (Levels.GROUND_Y - Levels.RAISED_H) or Levels.GROUND_Y
        lv.monsters[#lv.monsters + 1] = {
            x = m[1],
            y = baseY,
            kind = m[2],
            minX = m[3],
            maxX = m[4],
            dir = -1,
            speed = def.monsterSpeed,
            onPlat = onPlat,
            alive = true,
            squishTimer = 0,
            wobble = math.random() * 6.28,
            w = 54,
            h = 52,
        }
    end

    for _, w in ipairs(def.walls or {}) do
        local onPlat = w[3] == true
        local baseY = onPlat and (Levels.GROUND_Y - Levels.RAISED_H) or Levels.GROUND_Y
        lv.walls[#lv.walls + 1] = {
            x = w[1],
            y = baseY,
            w = 56,
            h = 152,
            kind = w[2] or 1,
            cleared = false,
            clearAnim = 0,
        }
    end

    for _, h in ipairs(def.holes or {}) do
        lv.holes[#lv.holes + 1] = {
            x = h[1],
            w = h[2] or 136,
            bridged = false,
            bridgeAnim = 0,
        }
    end

    for _, c in ipairs(def.chests or {}) do
        local onPlat = c[2] == true
        local baseY = onPlat and (Levels.GROUND_Y - Levels.RAISED_H) or Levels.GROUND_Y
        lv.chests[#lv.chests + 1] = {
            x = c[1],
            y = baseY,
            opened = false,
            openAnim = 0,
        }
    end

    for _, arc in ipairs(def.starArcs or {}) do
        makeStarArc(lv.stars, arc[1], arc[2], arc[3], arc[4] or 44, arc[5] or 40)
    end

    return lv
end

local LEVEL_DEFS = {
    -- LEVEL 1: Gentle intro — wide 240px+ spacing between every event
    {
        index = 1,
        monsterSpeed = 36,
        length = 3850,
        castleX = 3560,
        platforms = {
            { 1760, 520 },
        },
        shrubs = {
            { 500, 1, false },
            { 1865, 2, true },
            { 2175, 1, true },
            { 2940, 2, false },
        },
        monsters = {
            { 860, 1, 740, 990, false },
            { 2020, 2, 1925, 2115, true },
            { 3210, 3, 3080, 3330, false },
        },
        walls = {
            { 1220, 1, false },
        },
        holes = {
            { 2540, 136 },
        },
        chests = {
            { 1490, false },
        },
        starArcs = {
            { 500, 240, 3, 46, 42 },
            { 860, 230, 3, 46, 44 },
            { 1740, 195, 3, 46, 40 },
            { 2608, 250, 3, 44, 34 },
            { 3210, 230, 3, 46, 44 },
        },
    },

    -- LEVEL 2: Two spacious raised platforms, 2 thorny walls, 1 hole, 2 chests, 5 monsters
    {
        index = 2,
        monsterSpeed = 44,
        length = 4750,
        castleX = 4460,
        platforms = {
            { 1060, 520 },
            { 2840, 540 },
        },
        shrubs = {
            { 480, 2, false },
            { 1165, 1, true },
            { 1475, 2, true },
            { 2460, 1, false },
            { 2945, 2, true },
            { 3275, 1, true },
        },
        monsters = {
            { 770, 4, 660, 880, false },
            { 1320, 5, 1225, 1415, true },
            { 2650, 2, 2560, 2740, false },
            { 3110, 6, 3005, 3215, true },
            { 4120, 1, 3990, 4240, false },
        },
        walls = {
            { 1830, 1, false },
            { 3630, 1, false },
        },
        holes = {
            { 2110, 138 },
        },
        chests = {
            { 1320, true },
            { 3860, false },
        },
        starArcs = {
            { 480, 240, 3, 46, 40 },
            { 1040, 195, 3, 46, 38 },
            { 2179, 250, 3, 44, 34 },
            { 2820, 195, 3, 46, 38 },
            { 4120, 230, 3, 46, 44 },
        },
    },

    -- LEVEL 3: Spacious 3-platform adventure, 2 holes, 2 walls, 7 monsters, last level with A/B prompts
    {
        index = 3,
        monsterSpeed = 52,
        length = 5650,
        castleX = 5360,
        platforms = {
            { 1020, 520 },
            { 2680, 540 },
            { 4040, 520 },
        },
        shrubs = {
            { 460, 1, false },
            { 1125, 2, true },
            { 1435, 1, true },
            { 2290, 2, false },
            { 2785, 1, true },
            { 3115, 2, true },
            { 4145, 1, true },
            { 4455, 2, true },
        },
        monsters = {
            { 740, 7, 630, 850, false },
            { 1280, 8, 1185, 1375, true },
            { 2480, 3, 2390, 2570, false },
            { 2950, 9, 2845, 3055, true },
            { 3740, 4, 3620, 3860, false },
            { 4300, 5, 4205, 4395, true },
            { 5080, 6, 4970, 5190, false },
        },
        walls = {
            { 1790, 1, false },
            { 3470, 1, false },
        },
        holes = {
            { 2060, 140 },
            { 4780, 136 },
        },
        chests = {
            { 2470, false },
            { 4300, true },
        },
        starArcs = {
            { 460, 240, 3, 46, 40 },
            { 1280, 165, 3, 46, 38 },
            { 2130, 250, 3, 44, 34 },
            { 2950, 165, 3, 46, 38 },
            { 4300, 165, 3, 46, 38 },
        },
    },

    -- LEVEL 4: Prompts off, playful bump-back on, crystal walls, 9 monsters, wide breathing room
    {
        index = 4,
        monsterSpeed = 60,
        length = 6100,
        castleX = 5800,
        platforms = {
            { 1020, 540 },
            { 2740, 580 },
            { 4420, 540 },
        },
        shrubs = {
            { 460, 2, false },
            { 1125, 1, true },
            { 1455, 2, true },
            { 2380, 1, false },
            { 2845, 2, true },
            { 3215, 1, true },
            { 4040, 2, false },
            { 4525, 1, true },
            { 4855, 2, true },
        },
        monsters = {
            { 740, 10, 630, 850, false },
            { 1290, 11, 1185, 1395, true },
            { 2120, 12, 2000, 2240, false },
            { 2960, 7, 2905, 3040, true },
            { 3120, 8, 3050, 3160, true },
            { 4230, 9, 4140, 4320, false },
            { 4690, 10, 4585, 4795, true },
            { 5490, 4, 5370, 5610, false },
        },
        walls = {
            { 1820, 2, false },
            { 3580, 2, false },
            { 5210, 2, false },
        },
        holes = {
            { 2460, 142 },
            { 3820, 142 },
        },
        chests = {
            { 2290, false },
            { 4690, true },
        },
        starArcs = {
            { 740, 230, 3, 46, 42 },
            { 1290, 165, 4, 46, 40 },
            { 2530, 250, 3, 44, 34 },
            { 3030, 165, 4, 46, 40 },
            { 4690, 165, 4, 46, 40 },
            { 5490, 230, 3, 46, 42 },
        },
    },

    -- LEVEL 5: Grand Finale — all 12 monsters, crystal & thorny walls, 3 magic bridges, wide spacing
    {
        index = 5,
        monsterSpeed = 68,
        length = 6850,
        castleX = 6540,
        platforms = {
            { 1020, 560 },
            { 2760, 580 },
            { 4440, 580 },
            { 5680, 520 },
        },
        shrubs = {
            { 460, 1, false },
            { 1125, 2, true },
            { 1475, 1, true },
            { 2380, 2, false },
            { 2865, 1, true },
            { 3235, 2, true },
            { 4040, 1, false },
            { 4545, 2, true },
            { 4915, 1, true },
            { 5785, 2, true },
            { 6095, 1, true },
        },
        monsters = {
            { 740, 1, 630, 850, false },
            { 1230, 2, 1185, 1310, true },
            { 1380, 3, 1320, 1420, true },
            { 2110, 4, 2000, 2220, false },
            { 2980, 5, 2925, 3060, true },
            { 3140, 6, 3070, 3180, true },
            { 3780, 7, 3670, 3890, false },
            { 4660, 8, 4605, 4740, true },
            { 4820, 9, 4750, 4860, true },
            { 5480, 10, 5370, 5580, false },
            { 5940, 11, 5845, 6035, true },
            { 6360, 12, 6280, 6440, false },
        },
        walls = {
            { 1830, 1, false },
            { 3590, 2, false },
            { 5260, 2, false },
        },
        holes = {
            { 2470, 144 },
            { 4130, 144 },
            { 5440, 144 },
        },
        chests = {
            { 1300, true },
            { 3890, false },
            { 5940, true },
        },
        starArcs = {
            { 740, 230, 3, 46, 42 },
            { 1300, 165, 4, 46, 40 },
            { 2542, 250, 3, 44, 34 },
            { 3050, 165, 4, 46, 40 },
            { 4730, 165, 4, 46, 40 },
            { 5940, 165, 4, 46, 40 },
            { 6360, 230, 3, 46, 42 },
        },
    },
}

function Levels.load(levelIndex)
    local idx = math.min(math.max(1, levelIndex), #LEVEL_DEFS)
    return makeLevel(LEVEL_DEFS[idx])
end

Levels.MAX_LEVEL = #LEVEL_DEFS

return Levels
