-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: the minimap's signs, all our own (K0922), as the accepted draft draws them (manual/view/vga-minimap-signs.html B, K0923, K0924): the game's own signs put away by Minimap:SetIconScale(0), which takes the player's arrow too (K0921); over the visible map LibVGA's layer of map signs (VGA.MapMark.create_sign_surface, K0925) fed with the world map's layers (addon.update_map_layers) on the plane of the continent the player stands on, read twice a second, every sign placed anew at every frame so it sits fast on the map and moves with it, never jerking behind it (K0929); each sign placed by its offset from the player in yards - its plane position less the player's, times the plane's size by C_Map.GetMapWorldSize - against C_Minimap.GetViewRadius, which the minimap's half side stands for (K0926), and shown only while it lies wholly inside the visible map (K0915); the player's arrow, the orange sign, 30 draft pixels - a third smaller than the draft's 40 at the owner's word (K0927), then a little larger so it hides the game's arrow beneath it while a search shows the game's signs (K0957) -, held in the minimap's middle and turned with the facing at every frame, lying exactly over the game's own beneath it - the setting »Positionspfeil« of K0945 is gone, having no effect left (K0958, K0959, K0960); the party 19 - a quarter smaller than 22, then a little larger again (K0962, K0964) -, each member's place read anew at every frame so it never trails (K0965), the quests' »!« and »?« 22.5 - a quarter larger at the owner's word (K0931) -, every other sign 18. Our filters (vga.ui/Mapfilters.lua) govern which of our signs are shown, and whether the game's own signs are shown too - while a search or a tracking we do not draw is on (K0951, K0952). Where no continent lies above the player's map - the air elf's starting island hangs directly under the world (K1263) - the signs are reckoned on that map's own plane; and whenever ours cannot be drawn, the game's own signs stay shown, so the minimap never stands blank (K1264). Indoors is not measured yet. At the map's rim a short flat gold arrow (K0985) floats along the edge towards the navigation arrow's aim - the quest, the player's marker or, dead, the corpse (addon.read_navigation_aim) - the aim's place the one the navigation arrow follows: for a quest the game's next waypoint on its way (C_QuestLog.GetNextWaypoint), else the game's own place of the quest on the player's map, as the game's navigation leads (K0984), else the aim read on its own map where it names one - Questie's nearest place may lie in another zone (K0983) -, its bearing taken as the compass rose takes its points, with its turn where the game turns the minimap, its tip two pixels inside the edge where the compass meets it, pointing there (addon.read_compass_turn, addon.read_compass_reach, K0982), its picture set once and only turned each frame, as the player's arrow, since a picture set anew every frame did not turn in the game (K0986), gone without an aim (K0980). A sign's card stands left of the minimap, its right edge 8 pixels from it, so it never covers the map (K1442). Its signs stand free, without the box, each on its dark glow, as on the world map near (K1456). Since K1457 the party's point is 11 draft pixels and the rim arrow 16, each 4 less in radius, at the owner's word. Since K1458 the rim arrow is one painted arrow, its head and a short, broad shaft in one piece, its tip at the picture's top edge. Since K1460 the party's point is 15 draft pixels, 2 more in radius than K1457's 11. Since K1492 the layers are read anew only after the game tells of a change - a zone, a quest, the flight map, a merchant or trainer, a level, death and revival - or while Questie is not yet ready, at most each half second; every frame only places them and moves the arrow, the party and the heading.

-- {K1492} {K1460} {K1458} {K1457} {K1456} {K1442} {K1385} {K1264} {K1263} {K1155} {K1154} {K0986} {K0985} {K0984} {K0983} {K0982} {K0980} {K0965} {K0964} {K0962} {K0960} {K0959} {K0958} {K0957} {K0951} {K0949} {K0945} {K0931} {K0929} {K0927} {K0926} {K0925} {K0924} {K0923} {K0922}

local _, addon = ...
local VGA = LibVGA
local CARD_GAP = 8
local EVERY = 0.5
local CHANGES = { "PLAYER_ENTERING_WORLD", "ZONE_CHANGED_NEW_AREA", "ZONE_CHANGED", "QUEST_ACCEPTED", "QUEST_TURNED_IN", "QUEST_REMOVED", "QUEST_LOG_UPDATE", "TAXIMAP_OPENED", "MERCHANT_SHOW", "TRAINER_SHOW", "AUCTION_HOUSE_SHOW", "BARBER_SHOP_OPEN", "PLAYER_LEVEL_UP", "PLAYER_DEAD", "PLAYER_ALIVE", "PLAYER_UNGHOST" }
local SIZES = { me = 30, party = 15 }
local QUESTS = { QuestTake = true, QuestTakeRepeat = true, QuestTakeLow = true, QuestTurn = true, QuestTurnRepeat = true, QuestOpen = true }
local QUEST = 22.5
local REST = 18
local HEADING = 16
local HEADING_GAP = 2
local HEADING_TIP = 0.5
local HEADING_LEVEL = 12
local CONTINENT = Enum and Enum.UIMapType and Enum.UIMapType.Continent or 2
local surface
local atan2 = math.atan2 or math.atan

local function read_continent(map)
    local entry = map and C_Map.GetMapInfo(map)
    while entry and entry.mapType ~= CONTINENT and entry.parentMapID and entry.parentMapID > 0 do
        entry = C_Map.GetMapInfo(entry.parentMapID)
    end
    return entry and entry.mapType == CONTINENT and entry.mapID or nil
end

local function read_mark_size(layer, kind)
    if QUESTS[kind] then return VGA.Scale.read_draft_size(QUEST) end
    return VGA.Scale.read_draft_size(SIZES[layer] or REST)
end

local function read_mark_point(view, across, down)
    local radius = C_Minimap.GetViewRadius()
    local half = view:GetWidth() / 2
    local x = half + (across - view.me[1]) * view.plane_size[1] / radius * half
    local y = view:GetHeight() / 2 + (down - view.me[2]) * view.plane_size[2] / radius * half
    return x, y
end

local function read_player()
    local map = C_Map.GetBestMapForUnit("player")
    local spot = map and C_Map.GetPlayerMapPosition(map, "player")
    if not spot then return nil end
    local plane = { id = read_continent(map) or map }
    local width, height = C_Map.GetMapWorldSize(plane.id)
    local across, down = addon.read_map_world_point(map, spot.x, spot.y, plane)
    if not (across and (width or 0) > 0) then return nil end
    return { map = map, plane = plane, me = { across, down }, size = { width, height } }
end

local function update_arrow(player)
    local arrow = ((surface.mark_layers or {}).me or {})[1]
    if not (arrow and arrow.item) then return end
    arrow.item.across, arrow.item.down = player.me[1], player.me[2]
    arrow.picture:SetRotation(GetPlayerFacing and GetPlayerFacing() or 0)
end

local function update_party(player)
    for _, mark in ipairs((surface.mark_layers or {}).party or {}) do
        local unit = mark.item and mark.item.unit
        local map = unit and C_Map.GetBestMapForUnit(unit)
        local spot = map and C_Map.GetPlayerMapPosition(map, unit)
        if spot then
            local across, down = addon.read_map_world_point(map, spot.x, spot.y, player.plane)
            if across then mark.item.across, mark.item.down = across, down end
        end
    end
end

local function read_rim_point(angle, size)
    local gap = VGA.Scale.read_draft_size(HEADING_GAP)
    local half_x, half_y = surface:GetWidth() / 2 - gap, surface:GetHeight() / 2 - gap
    local across, up = math.sin(angle), math.cos(angle)
    local reach = addon.read_compass_reach(across, up, half_x, half_y) - HEADING_TIP * size
    return surface:GetWidth() / 2 + across * reach, surface:GetHeight() / 2 - up * reach
end

local function read_game_quest_place(id, player)
    local map, x, y
    if C_QuestLog.GetNextWaypoint then map, x, y = C_QuestLog.GetNextWaypoint(id) end
    if map and x then return map, x, y end
    for _, found in ipairs(C_QuestLog.GetQuestsOnMap and C_QuestLog.GetQuestsOnMap(player.map) or {}) do
        if found.questID == id then return player.map, found.x, found.y end
    end
    return nil
end

local function read_aim_place(aim, player)
    if aim.id and not (aim.marker or aim.corpse) then
        local map, x, y = read_game_quest_place(aim.id, player)
        if map then return map, x, y end
    end
    return aim.map or player.map, aim.point[1], aim.point[2]
end

local function read_aim_offset(player)
    local aim = addon.read_navigation_aim and addon.read_navigation_aim()
    if not (aim and aim.point) then return nil end
    local map, x, y = read_aim_place(aim, player)
    local across, down = addon.read_map_world_point(map, x, y, player.plane)
    if not across then return nil end
    local right, up = read_mark_point(surface, across, down)
    local dx, dy = right - surface:GetWidth() / 2, up - surface:GetHeight() / 2
    if dx == 0 and dy == 0 then return nil end
    return dx, dy
end

local function update_heading(player)
    local heading = surface.heading
    local dx, dy = read_aim_offset(player)
    heading:SetShown(dx ~= nil)
    if not dx then return end
    local size = VGA.Scale.read_draft_size(HEADING)
    local angle = atan2(dx, -dy) + addon.read_compass_turn()
    local x, y = read_rim_point(angle, size)
    VGA.MapMark.update_turned(heading, size, -angle)
    VGA.MapMark.update_at(heading, x, y)
end

local function update_signs(read_layers)
    local player = read_player()
    if Minimap.SetIconScale then Minimap:SetIconScale((player == nil or addon.read_game_signs_shown()) and 1 or 0) end
    surface:SetShown(player ~= nil)
    if not player then return end
    surface.me, surface.plane_size = player.me, player.size
    if read_layers then addon.update_map_filters_kept() end
    if read_layers then
        surface.stale = addon.check_questie_waiting()
        return addon.update_map_layers(surface, "zone", { id = player.map, parent = player.plane.id }, player.plane)
    end
    update_arrow(player)
    update_party(player)
    update_heading(player)
    VGA.MapMarks.update_placed(surface)
end

local function write_stale()
    surface.stale = true
end

local function update_signs_safely(_, elapsed)
    surface.since = (surface.since or 0) + elapsed
    local read_layers = surface.stale and surface.since >= EVERY
    if read_layers then surface.since = 0 end
    VGA.Safely.update("minimap signs", update_signs, read_layers)
end

function addon.create_minimap_signs(view)
    surface = VGA.MapMarks.create(view, { read_point = read_mark_point, read_size = read_mark_size, read_kind_shown = addon.check_minimap_kind_shown, card_left = CARD_GAP, bare = true })
    surface:SetAllPoints(view)
    surface:SetFrameStrata(Minimap:GetFrameStrata())
    surface:SetFrameLevel(Minimap:GetFrameLevel() + 5)
    surface.heading = VGA.MapMark.create(surface, { kind = "Heading" })
    surface.heading:EnableMouse(false)
    surface.heading:SetFrameLevel(surface.marks:GetFrameLevel() + HEADING_LEVEL)
    surface.stale = true
    for _, event in ipairs(CHANGES) do surface:RegisterEvent(event) end
    surface:SetScript("OnEvent", write_stale)
    surface:SetScript("OnUpdate", update_signs_safely)
    return surface
end

function addon.read_minimap_signs()
    return surface
end
