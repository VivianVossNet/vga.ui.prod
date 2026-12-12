-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: vga.ui's item rating, one score for the bags' green arrow and the tooltip's verdict, as the preview draws it (manual/view/vga-rating.html, K1347), rethought whole after formula B (K0723) and the verdict by main stat and stamina (K0754) had judged by two rules and on an answer of the game never measured (K1343, K1346). An item's score is every stat of C_Item.GetItemStats times its weight, added. The weights stand by role in four steps - 1 carries the role, 0.5 helps, 0.1 hardly, 0 not at all -, for six roles: ranged, melee by strength, melee by agility, caster, healer, tank; armour counts small, 0.02 a point, a tenth for the tank; the damage per second of the weapon the role fights with counts threefold - the hunter's bow, not its sword; a stat key not known here counts as helping, sockets and the resistances but armour not at all. The role comes from the class by our own table, never from C_SpecializationInfo, which answers the class itself and intellect for a hunter (manual 16, R4.7); a class with several roles keeps the player's choice in the setting rating_role, chosen on the settings' tab »Taschen«, until the talent tree can be measured. Compared with what is worn in the place the game uses: a bow with place 18; rings and trinkets with the weaker of the two; a two-hander with both hands together; a one-hander with the two-hander it would replace, else with the main hand, or the weaker of both hands where the off hand holds a weapon too; an off-hand piece with the off hand, and with nothing while a two-hander is worn; an empty place takes any item with points. Three verdicts: up from two per cent more, down from two per cent less, equal between. From level 40 a lighter kind of armour than the class's heaviest is never up (hunter and shaman mail, warrior, paladin and death knight plate), cloaks apart. Never rated: what the player cannot use, the worn item itself, and the tools of the professions - weapons of the kinds 14, miscellaneous, and 20, fishing poles, as measured on a skinning knife and a fishing pole (K1346, the owner on 11 December 2026). One task: rate an item against what is worn.

-- {K1347} {K1346} {K1343} {K0754} {K0723}

local _, addon = ...
local VGA = LibVGA
local DAMAGE = "ITEM_MOD_DAMAGE_PER_SECOND_SHORT"
local BAND = 2
local OTHER = 0.5
local HEAVY_FROM = 40
local ARMOUR, WEAPON = 4, 2
local TOOLS = { [14] = true, [20] = true }
local HEAVIEST = { HUNTER = 3, SHAMAN = 3, WARRIOR = 4, PALADIN = 4, DEATHKNIGHT = 4 }
local GROUPS = {
    ITEM_MOD_STRENGTH_SHORT = "strength", ITEM_MOD_AGILITY_SHORT = "agility", ITEM_MOD_STAMINA_SHORT = "stamina",
    ITEM_MOD_INTELLECT_SHORT = "intellect", ITEM_MOD_SPIRIT_SHORT = "spirit",
    ITEM_MOD_ATTACK_POWER_SHORT = "attack", ITEM_MOD_RANGED_ATTACK_POWER_SHORT = "attack",
    ITEM_MOD_SPELL_POWER_SHORT = "spell", ITEM_MOD_SPELL_DAMAGE_DONE_SHORT = "spell", ITEM_MOD_SPELL_HEALING_DONE_SHORT = "spell",
    ITEM_MOD_CRIT_RATING_SHORT = "rating", ITEM_MOD_HIT_RATING_SHORT = "rating", ITEM_MOD_HASTE_RATING_SHORT = "rating",
    ITEM_MOD_EXPERTISE_RATING_SHORT = "rating", ITEM_MOD_ARMOR_PENETRATION_RATING_SHORT = "rating",
    ITEM_MOD_DEFENSE_SKILL_RATING_SHORT = "defence", ITEM_MOD_DODGE_RATING_SHORT = "defence", ITEM_MOD_PARRY_RATING_SHORT = "defence",
    ITEM_MOD_BLOCK_RATING_SHORT = "defence", ITEM_MOD_BLOCK_VALUE_SHORT = "defence",
    RESISTANCE0_NAME = "armour",
}
local WEIGHTS = {
    ranged = { strength = 0.1, agility = 1, stamina = 0.5, intellect = 0.1, spirit = 0.1, attack = 0.5, spell = 0, rating = 0.5, defence = 0, armour = 0.02, melee = 0.1, bow = 3 },
    melee_strength = { strength = 1, agility = 0.5, stamina = 0.5, intellect = 0, spirit = 0, attack = 0.5, spell = 0, rating = 0.5, defence = 0.1, armour = 0.02, melee = 3, bow = 0 },
    melee_agility = { strength = 0.5, agility = 1, stamina = 0.5, intellect = 0, spirit = 0, attack = 0.5, spell = 0, rating = 0.5, defence = 0.1, armour = 0.02, melee = 3, bow = 0 },
    caster = { strength = 0, agility = 0, stamina = 0.5, intellect = 1, spirit = 0.5, attack = 0, spell = 1, rating = 0.5, defence = 0, armour = 0.02, melee = 0, bow = 0 },
    healer = { strength = 0, agility = 0, stamina = 0.5, intellect = 1, spirit = 1, attack = 0, spell = 1, rating = 0.5, defence = 0, armour = 0.02, melee = 0, bow = 0 },
    tank = { strength = 0.5, agility = 0.5, stamina = 1, intellect = 0, spirit = 0, attack = 0.1, spell = 0, rating = 0.1, defence = 1, armour = 0.1, melee = 1, bow = 0 },
}
local ROLES = {
    WARRIOR = { "melee_strength", "tank" }, PALADIN = { "melee_strength", "tank", "healer" }, DEATHKNIGHT = { "melee_strength", "tank" },
    HUNTER = { "ranged" }, ROGUE = { "melee_agility" }, DRUID = { "melee_agility", "tank", "caster", "healer" },
    SHAMAN = { "melee_agility", "caster", "healer" }, MAGE = { "caster" }, WARLOCK = { "caster" }, PRIEST = { "caster", "healer" },
    MONK = { "melee_agility", "tank", "healer" }, DEMONHUNTER = { "melee_agility", "tank" }, EVOKER = { "caster", "healer" },
}
local SINGLE = {
    INVTYPE_HEAD = 1, INVTYPE_NECK = 2, INVTYPE_SHOULDER = 3, INVTYPE_CHEST = 5, INVTYPE_ROBE = 5, INVTYPE_WAIST = 6, INVTYPE_LEGS = 7,
    INVTYPE_FEET = 8, INVTYPE_WRIST = 9, INVTYPE_HAND = 10, INVTYPE_CLOAK = 15, INVTYPE_WEAPONMAINHAND = 16,
    INVTYPE_RANGED = 18, INVTYPE_RANGEDRIGHT = 18, INVTYPE_THROWN = 18, INVTYPE_RELIC = 18,
}
local PAIRS = { INVTYPE_FINGER = { 11, 12 }, INVTYPE_TRINKET = { 13, 14 } }
local OFF_HAND = { INVTYPE_WEAPONOFFHAND = true, INVTYPE_SHIELD = true, INVTYPE_HOLDABLE = true }
local BOWS = { INVTYPE_RANGED = true, INVTYPE_RANGEDRIGHT = true, INVTYPE_THROWN = true }
local MAIN_HAND, OTHER_HAND = 16, 17
local TWO_HANDER = "INVTYPE_2HWEAPON"
VGA.Settings.create({ key = "rating_role", default = false })

function addon.read_rating_roles()
    local _, class = UnitClass("player")
    return ROLES[class] or ROLES.MAGE
end

function addon.read_rating_role()
    local roles, chosen = addon.read_rating_roles(), VGA.Settings.read("rating_role")
    for _, role in ipairs(roles) do
        if role == chosen then return role end
    end
    return roles[1]
end

function addon.write_rating_role(index)
    VGA.Settings.write("rating_role", addon.read_rating_roles()[index] or false)
    VGA.Module.update_all()
end

local function read_place(link)
    local _, _, _, place, _, class, kind = C_Item.GetItemInfoInstant(link)
    return place or "", class, kind
end

local function read_weight(key, weights, place)
    if key == DAMAGE then return BOWS[place] and weights.bow or weights.melee end
    if GROUPS[key] then return weights[GROUPS[key]] end
    if key:find("^EMPTY_SOCKET") or key:find("^RESISTANCE") then return 0 end
    return OTHER
end

function addon.read_item_score(link)
    local stats = link and C_Item.GetItemStats(link)
    if not stats then return 0 end
    local weights, place, score = WEIGHTS[addon.read_rating_role()], read_place(link), 0
    for key, value in pairs(stats) do score = score + value * read_weight(key, weights, place) end
    return score
end

local function read_worn_link(place)
    return GetInventoryItemLink("player", place)
end

local function read_weaker(places)
    local weaker, least
    for _, place in ipairs(places) do
        local link = read_worn_link(place)
        local score = addon.read_item_score(link)
        if not least or score < least then weaker, least = link, score end
    end
    return { weaker }
end

local function check_two_hander(link)
    return link ~= nil and read_place(link) == TWO_HANDER
end

local function read_one_hand_worn()
    local main, other = read_worn_link(MAIN_HAND), read_worn_link(OTHER_HAND)
    if check_two_hander(main) or not (other and read_place(other):find("WEAPON", 1, true)) then return { main } end
    return read_weaker({ MAIN_HAND, OTHER_HAND })
end

local function read_off_hand_worn()
    if check_two_hander(read_worn_link(MAIN_HAND)) then return nil end
    return { read_worn_link(OTHER_HAND) }
end

function addon.read_worn_links(link)
    local place = read_place(link)
    if SINGLE[place] then return { read_worn_link(SINGLE[place]) } end
    if PAIRS[place] then return read_weaker(PAIRS[place]) end
    if place == TWO_HANDER then return { read_worn_link(MAIN_HAND), read_worn_link(OTHER_HAND) } end
    if place == "INVTYPE_WEAPON" then return read_one_hand_worn() end
    if OFF_HAND[place] then return read_off_hand_worn() end
    return nil
end

local function check_rated(link)
    local item, _, _, _, _, class, kind = C_Item.GetItemInfoInstant(link)
    if class == WEAPON and TOOLS[kind] then return false end
    return not (C_PlayerInfo and C_PlayerInfo.CanUseItem and type(item) == "number" and not C_PlayerInfo.CanUseItem(item))
end

local function check_too_light(link)
    local place, class, kind = read_place(link)
    local _, own = UnitClass("player")
    local heaviest = HEAVIEST[own]
    return heaviest ~= nil and (UnitLevel("player") or 0) >= HEAVY_FROM and class == ARMOUR and place ~= "INVTYPE_CLOAK" and (kind or 0) >= 1 and kind < heaviest
end

local function read_verdict(link, fresh, worn)
    if fresh <= 0 and worn <= 0 then return nil end
    if worn <= 0 then return "up" end
    local percent = (fresh - worn) / worn * 100
    if percent > BAND and check_too_light(link) then return "equal" end
    if percent > BAND then return "up", percent end
    return percent < -BAND and "down" or "equal", percent
end

local function read_worn_score(worn)
    local score = 0
    for _, link in pairs(worn) do score = score + addon.read_item_score(link) end
    return score
end

function addon.read_rating(link)
    if not (type(link) == "string" and link ~= "" and check_rated(link)) then return nil end
    local worn = addon.read_worn_links(link)
    if not worn then return nil end
    for _, other in pairs(worn) do
        if other == link then return nil end
    end
    local verdict, percent = read_verdict(link, addon.read_item_score(link), read_worn_score(worn))
    if not verdict then return nil end
    return { verdict = verdict, percent = percent or false, worn = worn, bare = next(worn) == nil }
end

function addon.check_item_upgrade(link)
    local rating = addon.read_rating(link)
    return rating ~= nil and rating.verdict == "up"
end
