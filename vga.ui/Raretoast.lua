-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: the toast of a rare creature that SilverDragon announces, as manual/view/vga-rare-toast.html draws it (K1080), where SilverDragon is installed: LibVGA's toast of the kind »rare«, in the form of the place toast - bare and centred, no head word, no picture -, the creature's name alone, the whole in ice blue (»sky«, #b4dcf2: rim, tint and name, K1087), LibVGA's chevron of its kind before the name at the font's size - silver for a rare, gold for a rare elite, as the nameplates, silver where the game does not tell; held at the top until the player stands more than 100 yards from the creature, read twice a second while one is held, or until SilverDragon reports it dead; a creature already dead is not told; a click on the toast sends it away at once (T0064). Its place is SilverDragon's, turned into the world's yards by C_Map.GetWorldPosFromMapPos, the player's alike; where SilverDragon gives no place, the player's own when it was announced. SilverDragon is read, never copied (manual/16 R6.4): its callbacks »Announce« - fired after its own filters - and »Seen_Raw« for the dead, its NameForMob for the name; while the kind »rare« is on, on the tab »Hinweise«, its own popup (its module »ClickTarget«) is passed over, wrapped in memory and nothing of its saved settings written, so it comes back as soon as ours is switched off. Since K1098 as manual/view/vga-toast-brush.html draws it: on LibVGA's brush stroke, its name on one row, the horned helm with dragon heads above and two spears with a heraldic ribbon beneath (the toast's crest of the kind »rare«), its chevron ice blue for a rare and gold for a rare elite, an elite and a world boss. Since K1207 only a rare within 100 yards when announced is held so; one further away is not held: its toast stays the usual time of a notice and carries a second line with the distance, rounded to ten in the unit the quests use (addon.render_distance), and the compass direction from the player in eight points (VGA.TEXTS.compass_points) - »290 m · Nordwesten« -, north and east reckoned from the map itself, by the world's places of a point a little above and a little right of the player on the player's map, so nothing rests on how the world's axes run; where no place can be reckoned - none from SilverDragon and the player's own unreadable, or another instance - the toast stays the usual time without a second line.

-- {K1207} {K1098} {K1087} {K1080}

local _, addon = ...
local VGA = LibVGA
local AWAY = 100
local TEN = 10
local BESIDE = 0.01
local atan2 = math.atan2 or math.atan
local EVERY = 0.5
local OWNER = "vga.ui rare toast"
local POPUP = "ClickTarget"
local rares = {}
local since = 0
local joined
local announce_kept

local function read_world(map, x, y)
    if not (map and x and C_Map.GetWorldPosFromMapPos and CreateVector2D) then return nil end
    local instance, point = C_Map.GetWorldPosFromMapPos(map, CreateVector2D(x, y))
    if not point then return nil end
    return { instance, point.x, point.y }
end

local function read_player_spot()
    local map = C_Map.GetBestMapForUnit("player")
    local spot = map and C_Map.GetPlayerMapPosition(map, "player")
    if not spot or (issecretvalue and issecretvalue(spot.x)) then return nil end
    return map, spot.x, spot.y
end

local function read_player_world()
    local map, x, y = read_player_spot()
    if not map then return nil end
    return read_world(map, x, y)
end

local function check_far(place, player)
    if not (place and player) then return false end
    if place[1] ~= player[1] then return true end
    local across, down = place[2] - player[2], place[3] - player[3]
    return across * across + down * down > AWAY * AWAY
end

local function update_released(id)
    rares[id] = nil
    VGA.Toast.update_released("rare:" .. id)
end

function addon.update_rares_near()
    local player = read_player_world()
    for id, place in pairs(rares) do
        if check_far(place, player) then update_released(id) end
    end
end

local function read_place(map, x, y, player)
    if x and y and (x > 0 or y > 0) then return read_world(map, x, y) end
    return player
end

local function read_share(place, player, toward)
    local across, down = toward[2] - player[2], toward[3] - player[3]
    local length = math.sqrt(across * across + down * down)
    if length == 0 then return 0 end
    return ((place[2] - player[2]) * across + (place[3] - player[3]) * down) / length
end

local function read_offset(place)
    local map, x, y = read_player_spot()
    local player = map and read_world(map, x, y)
    if not (place and player) or place[1] ~= player[1] then return nil end
    local north, east = read_world(map, x, y - BESIDE), read_world(map, x + BESIDE, y)
    if not (north and east) then return nil end
    return read_share(place, player, north), read_share(place, player, east)
end

local function read_far_words(yards, north, east)
    local points = VGA.TEXTS.compass_points
    local point = math.floor(atan2(east, north) / (math.pi / 4) + 0.5) % #points + 1
    return addon.render_distance(yards, TEN) .. " · " .. points[point]
end

local function read_kind(unit)
    local kind = unit and UnitClassification and UnitClassification(unit)
    return VGA.Chevron.read_colour(kind) and kind ~= "rare" and kind or "ice"
end

local function render_rare(_, id, map, x, y, dead, _, unit)
    if dead or not id then return end
    local name = SilverDragon:NameForMob(id)
    if not name then return end
    local place = read_place(map, x, y, read_player_world())
    local north, east = read_offset(place)
    local yards = north and math.sqrt(north * north + east * east)
    local near = yards ~= nil and yards <= AWAY
    rares[id] = near and place or nil
    local second = yards and not near and read_far_words(yards, north, east) or false
    VGA.Toast.render({ key = "rare:" .. id, kind = "rare", line = name, second = second, centred = true, held = near, closable = true, tinted = true, chevron = read_kind(unit) })
end

local function update_dead(_, id, _, _, _, dead)
    if dead and rares[id] then update_released(id) end
end

local function update_announce(popup, ...)
    if VGA.Toast.read_notice_on("rare") then return end
    return announce_kept(popup, ...)
end

local function update_popup_passed()
    local popup = SilverDragon.GetModule and SilverDragon:GetModule(POPUP, true)
    if not (popup and popup.Announce) then return end
    announce_kept = popup.Announce
    popup.Announce = update_announce
end

function addon.update_silver_dragon_joined()
    if not (SilverDragon and SilverDragon.RegisterCallback) or joined == SilverDragon then return end
    joined = SilverDragon
    SilverDragon.RegisterCallback(OWNER, "Announce", render_rare)
    SilverDragon.RegisterCallback(OWNER, "Seen_Raw", update_dead)
    update_popup_passed()
end

local function update_watch(_, elapsed)
    since = since + elapsed
    if since < EVERY then return end
    since = 0
    if next(rares) then VGA.Safely.update("rare toast", addon.update_rares_near) end
end

local events = CreateFrame("Frame")
VGA.Events.update(events, { "PLAYER_LOGIN" })
events:SetScript("OnEvent", function() VGA.Safely.update("rare toast join", addon.update_silver_dragon_joined) end)
events:SetScript("OnUpdate", update_watch)
