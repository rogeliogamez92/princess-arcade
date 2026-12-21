local AudioLibrary = require("assets.audio.audio_library")
local Audio = {}

local SAMPLE_RATE = 22050

local function makeTone(duration, fn)
    local count = math.floor(SAMPLE_RATE * duration)
    local data = love.sound.newSoundData(count, SAMPLE_RATE, 16, 1)
    for i = 0, count - 1 do
        local t = i / SAMPLE_RATE
        local s = fn(t, duration)
        if s > 1 then s = 1 elseif s < -1 then s = -1 end
        data:setSample(i, s)
    end
    return love.audio.newSource(data, "static")
end

local function makeArpeggio(notes, noteDur, volume)
    local total = #notes * noteDur + 0.14
    return makeTone(total, function(t)
        local out = 0
        for idx, freq in ipairs(notes) do
            local start = (idx - 1) * noteDur
            if t >= start then
                local lt = t - start
                if lt < noteDur + 0.14 then
                    local env = math.min(1, lt / 0.01) * math.exp(-lt * 8.5)
                    out = out + (math.sin(2 * math.pi * freq * lt) * 0.7
                        + math.sin(2 * math.pi * freq * 2 * lt) * 0.25) * env
                end
            end
        end
        return out * (volume or 0.24)
    end)
end

local sfx = {}
local VOICE_CATEGORIES = {
    intro = { "joy", "action" },
    stomp = { "action", "giggle" },
    wand = "magic",
    win = "celebration",
}

function Audio.load()
    sfx.jump = makeTone(0.18, function(t, dur)
        local p = t / dur
        local freq = 340 + 380 * p
        local env = math.min(1, t / 0.012) * (1 - p) ^ 1.4
        return math.sin(2 * math.pi * freq * t) * env * 0.22
    end)

    sfx.stomp = makeTone(0.22, function(t, dur)
        local p = t / dur
        local freq = 520 - 260 * p + 220 * math.sin(p * math.pi)
        local env = math.min(1, t / 0.008) * (1 - p) ^ 1.3
        return (math.sin(2 * math.pi * freq * t) * 0.75 + math.sin(4 * math.pi * freq * t) * 0.25) * env * 0.26
    end)

    sfx.bump = makeTone(0.16, function(t, dur)
        local p = t / dur
        local freq = 230 - 90 * p
        local env = math.min(1, t / 0.008) * (1 - p) ^ 1.6
        return math.sin(2 * math.pi * freq * t) * env * 0.22
    end)

    sfx.wand = makeArpeggio({ 659.25, 880, 1046.5, 1318.5 }, 0.045, 0.22)
    sfx.clearWall = makeArpeggio({ 523.25, 659.25, 783.99, 1046.5, 1318.5 }, 0.05, 0.25)
    sfx.bridge = makeArpeggio({ 523.25, 587.33, 659.25, 783.99, 880, 1046.5 }, 0.055, 0.25)
    sfx.star = makeArpeggio({ 880, 1174.66 }, 0.045, 0.20)
    sfx.chest = makeArpeggio({ 587.33, 783.99, 987.77, 1174.66, 1567.98 }, 0.05, 0.24)
    sfx.win = makeArpeggio({ 523.25, 659.25, 783.99, 1046.5, 783.99, 1046.5, 1318.5 }, 0.085, 0.26)

    AudioLibrary.load("girl")
end

function Audio.playSfx(name, pitch)
    local src = sfx[name]
    if not src then return end
    src:stop()
    src:setPitch(pitch or 1.0)
    src:setVolume(1.0)
    src:play()
end

function Audio.playVoice(bank)
    local category = VOICE_CATEGORIES[bank] or bank
    AudioLibrary.play("girl", category)
end

return Audio
