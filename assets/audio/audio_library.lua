-- Shared character voice library for R36H LÖVE2D games.
-- Handles loading, categorization, anti-repeat random selection, and
-- non-overlapping playback for "girl", "fat", and "snake" voice banks.

local AudioLibrary = {}

local CATALOG = {
  girl = {
    dir = "assets/audio/girl/",
    all = {
      "abracadabra", "adorable", "amazing", "awesome", "aww",
      "aww_lovely", "beep_beep", "berry_sweet", "best_day", "best_ever",
      "boing", "bonk", "boop", "boop_giggle", "bounce",
      "bravo", "bunny_cute", "candy_time", "catch_it", "catch_me",
      "cheer_up", "chomp_yum", "chuckle", "clap_clap", "confetti",
      "crunch", "crystal_shine", "cuddly", "cupcake_yum", "cute_as_a_button",
      "cutie_patootie", "dance_party", "darling", "dash", "delicious",
      "delish", "ding_dong", "dreamy", "enchanted", "fairy_dust",
      "fairy_magic", "fantastic", "fluffy", "frosting_yum", "fun_fun",
      "funny", "funny_bunny", "fuzzy_wuzzy", "giggle", "giggle_fit",
      "giggle_pop", "giggly", "glitter", "glow_bright", "go_go_go",
      "gobble_yum", "gold_star", "good_job", "goofy", "got_it",
      "gotcha", "haha", "haha_fun", "haha_gotcha", "hahaha",
      "happy_day", "heart_eyes", "heehee", "hehe", "hehe_whee",
      "hehe_yay", "here_we_go", "high_five", "hihi", "hip_hip_hooray",
      "hoho_hehe", "hooray", "hop_hop", "hurrah", "i_love_it",
      "jump", "leap", "little_cutie", "lollipop_yum", "love_this",
      "lovely_day", "magic", "magic_wand", "marvelous", "mmm_good",
      "mmm_sweet", "mmm_tasty", "moonbeam", "more_please", "munch_munch",
      "nibble_nibble", "nom_nom", "oh_boy", "oh_yeah", "ooh",
      "oohyummy", "party_time", "pink_sparkles", "pixie_dust", "plop",
      "poof", "pop", "precious", "pretty_princess", "rainbow",
      "rainbow_magic", "ready_set_go", "royal_cheer", "scrumptious", "shimmer",
      "silly_bunny", "silly_goose", "silly_me", "snack_time", "snicker",
      "snuggly", "so_adorable", "so_cool", "so_exciting", "so_fun",
      "so_good", "so_happy", "so_magical", "so_shiny", "so_silly",
      "so_sweet", "so_yummy", "socute", "sopretty", "sparkle_shine",
      "sparkles", "spin_around", "splash", "sprinkles", "stardust",
      "starlight", "sugar_sweet", "super_duper", "super_fun", "superstar",
      "sweet_pie", "sweet_treat", "sweetie", "swish", "swoosh",
      "ta_da", "tasty", "teehee", "teeheehee", "tickle_tickle",
      "ticklish", "tiny_cutie", "treat_time", "twinkle", "twinkle_star",
      "twirl", "unicorn", "up_up_up", "wahoo", "way_to_go",
      "we_did_it", "wee_hop", "what_a_blast", "whee", "whoopsie",
      "whoosh", "wiggly", "wish_come_true", "wonderful", "woohoo",
      "woot_woot", "wow", "yay", "yay_fun", "yay_hooray",
      "yay_me", "yay_party", "yay_winner", "yay_yay", "yeehaw",
      "yippee", "yippee_yay", "you_did_it", "you_rock", "you_won",
      "yum", "yum_yum_yum", "yummy", "zip_zap", "zoom",
    },
    categories = {
      joy = {
        "yay", "yippee", "woohoo", "hooray", "awesome",
        "oh_yeah", "so_fun", "amazing", "best_ever", "super_duper",
        "yeehaw", "yay_yay", "so_happy", "fun_fun", "wahoo",
        "yippee_yay", "love_this", "so_cool", "hurrah", "yay_me",
        "oh_boy", "so_exciting", "happy_day", "woot_woot", "yay_fun",
        "super_fun", "yay_hooray", "what_a_blast", "cheer_up", "best_day",
      },
      celebration = {
        "ta_da", "yay", "yippee", "woohoo", "hooray",
        "we_did_it", "you_did_it", "good_job", "super_duper", "best_ever",
        "yay_party", "awesome", "amazing", "bravo", "way_to_go",
        "you_rock", "gold_star", "party_time", "hip_hip_hooray", "confetti",
        "you_won", "fantastic", "marvelous", "wonderful", "superstar",
        "yay_winner", "high_five", "clap_clap", "dance_party", "royal_cheer",
      },
      magic = {
        "sparkles", "magic", "so_magical", "rainbow", "pretty_princess",
        "unicorn", "so_shiny", "twinkle", "fairy_dust", "wow",
        "ooh", "amazing", "abracadabra", "poof", "shimmer",
        "glitter", "starlight", "wish_come_true", "magic_wand", "sparkle_shine",
        "moonbeam", "pixie_dust", "enchanted", "stardust", "twinkle_star",
        "glow_bright", "fairy_magic", "crystal_shine", "rainbow_magic", "dreamy",
      },
      cute = {
        "socute", "sopretty", "aww", "i_love_it", "pretty_princess",
        "unicorn", "so_shiny", "ooh", "wow", "sparkles",
        "adorable", "sweetie", "precious", "tiny_cutie", "fluffy",
        "cuddly", "darling", "little_cutie", "so_sweet", "aww_lovely",
        "cute_as_a_button", "snuggly", "fuzzy_wuzzy", "so_adorable", "sweet_pie",
        "bunny_cute", "pink_sparkles", "heart_eyes", "cutie_patootie", "lovely_day",
      },
      action = {
        "got_it", "gotcha", "whee", "boing", "pop",
        "splash", "beep_beep", "catch_it", "here_we_go", "up_up_up",
        "zoom", "whoosh", "hop_hop", "jump", "bounce",
        "zip_zap", "swoosh", "boop", "bonk", "plop",
        "ding_dong", "go_go_go", "wee_hop", "swish", "leap",
        "dash", "twirl", "spin_around", "catch_me", "ready_set_go",
      },
      food = {
        "yum", "yummy", "oohyummy", "delicious", "mmm_sweet",
        "nom_nom", "so_good", "tasty", "scrumptious", "sweet_treat",
        "cupcake_yum", "munch_munch", "crunch", "chomp_yum", "so_yummy",
        "mmm_good", "berry_sweet", "frosting_yum", "candy_time", "sprinkles",
        "delish", "more_please", "snack_time", "sugar_sweet", "lollipop_yum",
        "mmm_tasty", "gobble_yum", "nibble_nibble", "treat_time", "yum_yum_yum",
      },
      giggle = {
        "heehee", "giggle", "haha", "hehe", "teehee",
        "hahaha", "giggle_pop", "silly_me", "tickle_tickle", "hihi",
        "chuckle", "so_silly", "goofy", "funny", "hehe_yay",
        "teeheehee", "silly_goose", "giggle_fit", "boop_giggle", "snicker",
        "haha_fun", "wiggly", "ticklish", "hoho_hehe", "silly_bunny",
        "giggly", "whoopsie", "funny_bunny", "haha_gotcha", "hehe_whee",
      },
    },
  },

  fat = {
    dir = "assets/audio/fat/",
    all = {
      "amazing", "another_bite", "awesome", "belly_bounce", "belly_happy",
      "best_ever", "big_bite", "big_cheer", "big_hop", "big_munch",
      "boing", "bonk", "boop", "booyah", "bounce",
      "bravo", "catch_it", "champion", "chomp", "chomp_chomp",
      "chomp_snap", "chomp_time", "cool_beans", "crunch_crunch", "dash",
      "delish", "fantastic", "full_belly", "fun_times", "gobble_gobble",
      "gold_star", "good_job", "got_it", "gotcha", "grin_big",
      "gulp", "gulp_yum", "haha_yay", "happy_dance", "happy_hippo",
      "heeha", "here_we_go", "high_five", "hip_hip_hooray", "hippo_hooray",
      "hooray", "hungry_hippo", "hurrah", "leap", "love_it",
      "marvelous", "mmm_tasty", "mmm_yummy", "more_snacks", "munch_munch",
      "namnam", "nibble_chomp", "oh_boy", "oh_yeah", "om_nom_nom",
      "party_time", "plop", "pop", "ready_go", "roll_out",
      "rumble", "scrumptious", "slurp", "snack_attack", "snap",
      "so_delicious", "so_fun", "so_good", "so_happy", "splash",
      "squish", "stomp", "super_duper", "super_fun", "superstar",
      "sweet_snack", "ta_da", "tasty_treat", "tumble", "tummy_rub",
      "waddle", "wahoo", "way_to_go", "we_did_it", "what_a_treat",
      "whoosh", "winner_winner", "wonderful", "woohoo", "woot_woot",
      "yay", "yay_me", "yay_party", "yeehaw", "yippee",
      "you_did_it", "yum", "yum_yum_yum", "yummy", "yummy_tummy",
      "zoom",
    },
    categories = {
      food = {
        "belly_happy", "big_bite", "chomp", "gulp_yum", "mmm_tasty",
        "more_snacks", "namnam", "yum", "yummy", "munch_munch",
        "crunch_crunch", "gobble_gobble", "om_nom_nom", "so_delicious", "snack_attack",
        "yummy_tummy", "tasty_treat", "chomp_chomp", "big_munch", "full_belly",
        "mmm_yummy", "slurp", "nibble_chomp", "sweet_snack", "hungry_hippo",
        "delish", "scrumptious", "yum_yum_yum", "another_bite", "tummy_rub",
      },
      celebration = {
        "yay", "yippee", "woohoo", "belly_happy", "hooray",
        "hippo_hooray", "we_did_it", "awesome", "super_duper", "ta_da",
        "party_time", "bravo", "way_to_go", "champion", "big_cheer",
        "fantastic", "wonderful", "gold_star", "you_did_it", "high_five",
        "happy_dance", "wahoo", "best_ever", "good_job", "yay_party",
        "hip_hip_hooray", "marvelous", "superstar", "winner_winner", "belly_bounce",
      },
      joy = {
        "yay", "yippee", "woohoo", "hooray", "wahoo",
        "awesome", "super_duper", "fantastic", "wonderful", "best_ever",
        "oh_yeah", "so_fun", "love_it", "haha_yay", "so_happy",
        "fun_times", "yeehaw", "woot_woot", "booyah", "heeha",
        "happy_hippo", "what_a_treat", "so_good", "amazing", "cool_beans",
        "yay_me", "oh_boy", "super_fun", "hurrah", "grin_big",
      },
      action = {
        "chomp", "big_bite", "gulp_yum", "snap", "gulp",
        "boing", "splash", "stomp", "plop", "bonk",
        "whoosh", "zoom", "gotcha", "got_it", "catch_it",
        "chomp_snap", "big_hop", "bounce", "rumble", "tumble",
        "dash", "leap", "pop", "boop", "squish",
        "waddle", "roll_out", "here_we_go", "ready_go", "chomp_time",
      },
    },
  },

  snake = {
    dir = "assets/audio/snake/",
    all = {
      "amazing", "awesome", "berry_yum", "best_day", "best_ever",
      "big_bite", "boop_hehe", "bravo", "candy_ssss", "chomp_chomp",
      "chomp_heehee", "chuckle", "confetti", "crunch_pop", "crunch_yummy",
      "cupcake_ssss", "dance_wiggle", "delish_ssss", "fantastic", "fun_fun",
      "funny", "giggle", "giggle_pop", "giggle_slither", "gobble_ssss",
      "gold_star", "good_job", "goofy_snake", "haha", "haha_fun",
      "haha_wiggle", "haha_yum", "hahaha", "happy_snake", "happy_wiggle",
      "heehee", "hehe", "hehe_ssss", "hehe_whee", "hehe_yay",
      "hihi", "hip_hip_hooray", "hooray_snake", "hurrah", "joy_joy",
      "love_it", "marvelous", "mmm_delicious", "more_please", "more_treats",
      "munch_munch", "nibble_nibble", "nom_nom", "oh_boy", "oh_yeah",
      "ooh_sweet", "party_time", "royal_snake", "scrumptious", "silly_me",
      "silly_snake", "silly_wiggle", "slither_yay", "slurp_yum", "snack_time",
      "snicker", "so_cool", "so_exciting", "so_fun", "so_happy",
      "so_silly", "so_tasty", "sparkles_yay", "ssss_yum", "sugar_sweet",
      "super_duper", "super_fun", "superstar", "sweet_bite", "ta_da",
      "tasty_treat", "teehee", "teeheehee", "tickle_wiggle", "ticklish",
      "tummy_happy", "wahoo", "way_to_go", "we_did_it", "whee",
      "whoopsie", "wiggle_yum", "wiggly_giggly", "winner_snake", "wonderful",
      "woohoo_snake", "woot_woot", "yay_me", "yay_party", "yay_snake",
      "yeehaw", "yippee_snake", "yippee_yay", "you_did_it", "yum_ssss",
      "yum_yum_yum", "yummy_snack",
    },
    categories = {
      food = {
        "chomp_heehee", "crunch_yummy", "more_please", "munch_munch", "nom_nom",
        "ooh_sweet", "slurp_yum", "so_tasty", "wiggle_yum", "yum_ssss",
        "ssss_yum", "tasty_treat", "sweet_bite", "gobble_ssss", "crunch_pop",
        "yummy_snack", "nibble_nibble", "mmm_delicious", "sugar_sweet", "cupcake_ssss",
        "berry_yum", "candy_ssss", "snack_time", "delish_ssss", "scrumptious",
        "big_bite", "chomp_chomp", "yum_yum_yum", "more_treats", "tummy_happy",
      },
      celebration = {
        "yay_snake", "yippee_snake", "wiggle_yum", "chomp_heehee", "hooray_snake",
        "woohoo_snake", "we_did_it", "you_did_it", "ta_da", "super_duper",
        "awesome", "amazing", "party_time", "bravo", "way_to_go",
        "gold_star", "hip_hip_hooray", "fantastic", "wonderful", "marvelous",
        "superstar", "best_ever", "good_job", "yay_party", "dance_wiggle",
        "wahoo", "winner_snake", "sparkles_yay", "confetti", "royal_snake",
      },
      joy = {
        "yay_snake", "yippee_snake", "hooray_snake", "woohoo_snake", "wahoo",
        "awesome", "amazing", "super_duper", "fantastic", "wonderful",
        "oh_yeah", "so_fun", "love_it", "so_happy", "yeehaw",
        "woot_woot", "so_cool", "hurrah", "oh_boy", "super_fun",
        "happy_wiggle", "slither_yay", "whee", "so_exciting", "best_day",
        "fun_fun", "yay_me", "yippee_yay", "joy_joy", "happy_snake",
      },
      giggle = {
        "chomp_heehee", "heehee", "hehe", "haha", "teehee",
        "giggle", "hahaha", "silly_snake", "tickle_wiggle", "so_silly",
        "hehe_ssss", "haha_wiggle", "teeheehee", "giggle_slither", "funny",
        "goofy_snake", "whoopsie", "ticklish", "silly_me", "boop_hehe",
        "hihi", "chuckle", "wiggly_giggly", "hehe_yay", "haha_yum",
        "snicker", "silly_wiggle", "haha_fun", "hehe_whee", "giggle_pop",
      },
    },
  },

}

local sources = {}       -- sources[character][clipName] = Source
local loadedBanks = {}   -- loadedBanks[character] = true
local lastPlayed = {}    -- lastPlayed[key] = clipName
local activeVoice = nil  -- currently playing Source

local function loadClip(character, clipName)
  local bank = CATALOG[character]
  if not bank then return nil end

  sources[character] = sources[character] or {}
  local existing = sources[character][clipName]
  if existing ~= nil then
    return existing or nil
  end

  local path = bank.dir .. clipName .. ".wav"
  if love.filesystem and love.filesystem.getInfo and love.filesystem.getInfo(path) then
    local ok, src = pcall(love.audio.newSource, path, "static")
    if ok and src then
      sources[character][clipName] = src
      return src
    end
  end

  sources[character][clipName] = false
  return nil
end

function AudioLibrary.load(character)
  local bank = CATALOG[character]
  if not bank or loadedBanks[character] then return end
  loadedBanks[character] = true
  for _, clipName in ipairs(bank.all) do
    loadClip(character, clipName)
  end
end

function AudioLibrary.stop()
  if activeVoice then
    pcall(function() activeVoice:stop() end)
    activeVoice = nil
  end
end

function AudioLibrary.getCategories(character)
  local bank = CATALOG[character]
  if not bank then return {} end
  local list = { "any" }
  for cat in pairs(bank.categories) do
    list[#list + 1] = cat
  end
  table.sort(list)
  return list
end

function AudioLibrary.getClips(character, category)
  local bank = CATALOG[character]
  if not bank then return {} end
  if not category or category == "any" then
    return bank.all
  end
  if type(category) == "table" then
    local seen = {}
    local pool = {}
    for _, cat in ipairs(category) do
      local list = (cat == "any") and bank.all or bank.categories[cat]
      if list then
        for _, name in ipairs(list) do
          if not seen[name] then
            seen[name] = true
            pool[#pool + 1] = name
          end
        end
      end
    end
    return pool
  end
  return bank.categories[category] or bank.all
end

function AudioLibrary.playClip(character, clipName, opts)
  local src = loadClip(character, clipName)
  if not src then return false end

  opts = opts or {}
  local volume = opts.volume or 1.0
  local pitch = opts.pitch
  if not pitch then
    local jitter = opts.pitchJitter
    if jitter == nil then jitter = 0.02 end
    if jitter > 0 then
      pitch = 1.0 + (love.math.random() * 2 - 1) * jitter
    else
      pitch = 1.0
    end
  end

  AudioLibrary.stop()
  pcall(function()
    src:stop()
    src:setVolume(volume)
    src:setPitch(pitch)
    src:play()
  end)
  activeVoice = src
  return true
end

function AudioLibrary.play(character, category, opts)
  local bank = CATALOG[character]
  if not bank then return false end
  if not loadedBanks[character] then
    AudioLibrary.load(character)
  end

  local pool = AudioLibrary.getClips(character, category)
  if not pool or #pool == 0 then return false end

  local available = {}
  for _, name in ipairs(pool) do
    if loadClip(character, name) then
      available[#available + 1] = name
    end
  end
  if #available == 0 then return false end

  local historyKey = character .. ":" .. (type(category) == "table" and table.concat(category, "+") or tostring(category or "any"))
  local prev = lastPlayed[historyKey]

  local chosen
  if #available == 1 then
    chosen = available[1]
  else
    local idx = love.math.random(1, #available)
    chosen = available[idx]
    if chosen == prev then
      chosen = available[(idx % #available) + 1]
    end
  end

  lastPlayed[historyKey] = chosen
  return AudioLibrary.playClip(character, chosen, opts)
end

return AudioLibrary
