-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: the world map's names (K1444; manual/view/vga-map-names-poi.html): every zone's name in the middle of its land, its levels beneath - from vga.cartographer's table, read from warcraft.wiki.gg, as Forever's game tables hold none (K1446), else from the game (C_Map.GetMapLevels); every city's in gold capitals; every named area's - from vga.cartographer's table of hearts (Data/Places.lua), its name from the game in the player's language - in gold where services gather there, a main place, else in three quarters white, a minor place. Every sign of a place - inn, merchant, repair, trainers, barber, auction house, bank, mailbox, stable, battle master, flight master, ship - joins the nearest place within 300 yards (K1446); quest signs never join, they stand at their own places on every band (K1545). Three bands by the wheel's steps (K1445): far out, the farther half of the way, only the zones with their levels; in the middle the cities and the main places, each place's signs all in its one row on its box, LibVGA's map place, its card naming every figure, no sign of a place anywhere else (K1446); far out none is read at all; within the last three steps, the nearest and two before it, every service stands free at its own place, no box, and every place has its name. Names and places lie beneath the signs. Since K1449 the map counts its zoom in levels, one per wheel step, 1 the farthest (addon.read_map_level): from 1 the zones with their levels and the capitals in gold capitals, the other faction's in red; from 3 the villages and outposts too - a place where services gather -, without a box; from 5 the minor places and the boxes; from 12 every sign alone at its place, no box - and at the nearest view always, should a small window count fewer levels. A place whose services all belong to the other faction - its inn, its flight master - is named in red and has no box; its figures never show - since K1483 in white like every other place. Since K1447 a place's box carries no card - near, every sign stands alone with its own -; places are found by a grid of 300 yards, only what lies in view or within 24 draft pixels of it is laid, and moving the view only stands what is laid anew (addon.update_map_names_placed), the full laying left to the map's tick. Since K1453 a box holds only the services that stand together at the place itself: services gather by links of 40 yards into spots; a spot joins a place only where one of its services stands within 100 yards of the place's heart, and the place's name and box then stand in the middle of its services, never at the heart alone; a spot near no place stands at its own middle as a box without a name - so a vendor in the neighbouring valley is never drawn at the farm. Since K1472 a capital gathers every service standing inside its map's region into its one box beneath its name at its heart, however wide the city; Ironforge and Undercity, built wholly inside their buildings, are named at the middle of their map's region. Since K1470 and K1473 a capital's and a village's name stand on LibVGA's map ribbon - a capital's crimson or blue by its side, a village's yellow, engraved by its side -, a place's box hanging beneath its ribbon. Since K1476 a village is only a place of the owner's list, its side the fourth field of its place in Data/Places.lua (H, A or N); every other place keeps its label or its box. Since K1486 a spot of services near no place within 100 yards joins the nearest village of the owner's list within 300, the village's ribbon and its one box then standing at the middle of all its services; and a box that would lie over a dungeon's ring hangs beneath the ring instead, at the ring's place - a box need not stand exactly where its services do (addon.read_map_entrances). Since K1483 every ribbon lies above every sign of the map; since K1485 every name and box does, in the owner's order: the capitals' ribbons on top, the villages' yellow ones beneath, the other names and boxes beneath them, the signs and entrances beneath all; Refuge Pointe (Alliance) and Hammerfall (Horde) are villages of the owner's list. Since K1478 a capital built beneath a named place, its seventh field that place's area, hangs its ribbon centred beneath the place's name and its box beneath the ribbon. Since K1487 the place's name, the ribbon and the box stand centred across on the middle of the capital's banks; a spot of services joins the nearest village within 300 yards before any other place within 100, so a village shows one box; a box shows each sign once; a place may carry its own word for its name (Northshire, »Nordhain«). Since K1489 a box shows each faction's sign of a harbour or zeppelin tower apart. Since K1490 a village gathers within 400 yards, the grid of places as wide. Since K1491 a box shows each faction's flight master apart. Since K1493 a place of the owner's list on the side HA - Valanaar on Zephras Isle, which has no map of its own - is a capital of both factions: named as a city, on the capital's ribbon of the side Both, half crimson and half blue. Since K1494 a zone's name stands at the heart of its largest piece of land, never in the sea. Since K1495 a village the owner's list places at a spot of its own stands there, its box beneath, wherever its services gather - The Harborage above its huts, its fifth field false where the game names it. Since K1497 the signs stand alone from level 11, one step farther out than 12. Since K1544 the boxes part two wheel steps sooner: every place's sign at its own place from level 9, and on a plane too small for that - Zephras Isle - within the last three wheel steps of the nearest view, where before only the last.

-- {K1545} {K1544} {K1497} {K1495} {K1494} {K1493} {K1491} {K1490} {K1489} {K1487} {K1486} {K1485} {K1483} {K1478} {K1476} {K1473} {K1470} {K1472} {K1453} {K1449} {K1447} {K1444} {K1445} {K1446}

local _, addon = ...
local VGA = LibVGA
local LEVELS = { towns = 3, middle = 5, near = 9 }
local NEAR_STEPS = 3
local CAPITALS = { [1453] = "Alliance", [1455] = "Alliance", [1457] = "Alliance", [1454] = "Horde", [1456] = "Horde", [1458] = "Horde" }
local SHOWN = {
    far = { city = true, hostile_city = true },
    towns = { city = true, hostile_city = true, main = true, hostile = true },
    middle = { city = true, hostile_city = true, main = true, hostile = true, minor = true },
    near = { city = true, hostile_city = true, main = true, hostile = true, minor = true },
}
local SIDES = { H = "Horde", A = "Alliance", N = "Neutral", HA = "Both" }
local RIBBON_RISE = { village = 13, capital = 14 }
local MARGIN = 24
local LINK_YARDS = 40
local REACH_YARDS = 100
local VILLAGE_YARDS = 400
local GATHER_YARDS = VILLAGE_YARDS
local RING_GAP = 2
local ORDER = { "Inn", "Vendor", "Repair", "ProfessionTrainer", "ClassTrainer", "Barber", "Auction", "Bank", "Mail", "Stable", "Battle", "FlightHorde", "FlightAlliance", "FlightNeutral", "Zeppelin", "ZeppelinHorde", "ZeppelinAlliance", "ZeppelinNeutral", "Boat", "BoatHorde", "BoatAlliance", "BoatNeutral", "Dungeon", "Raid" }
local hearts, gathering = {}, { places = {}, band = "far" }

local function read_cell(yards, across, down)
    return math.floor(across * yards[1] / GATHER_YARDS) .. ":" .. math.floor(down * yards[2] / GATHER_YARDS)
end

local function write_cells(found, yards)
    for _, place in ipairs(found.places) do
        local key = read_cell(yards, place.across, place.down)
        found.cells[key] = found.cells[key] or {}
        table.insert(found.cells[key], place)
    end
end

local function read_city_rect(map, continent)
    local left, right, top, bottom = C_Map.GetMapRectOnMap(map, continent.id)
    return left and { left, right, top, bottom } or nil
end

local function write_city(found, instance, continent, city)
    local across, down = addon.read_world_point(instance, city[3], city[4])
    if not across then return end
    local place = { map = city[1], kind = "city", across = across, down = down, rect = read_city_rect(city[1], continent), under = city[7] }
    found.places[#found.places + 1] = place
    if place.rect then found.capitals[#found.capitals + 1] = place end
end

local function read_hearts(continent, instance)
    if hearts[continent.id] then return hearts[continent.id] end
    local table_of = addon.map_places and addon.map_places[instance] or {}
    local found = { zones = {}, places = {}, cells = {}, capitals = {} }
    for _, zone in ipairs(table_of.zones or {}) do
        local across, down = addon.read_world_point(instance, zone[3], zone[4])
        if across then found.zones[#found.zones + 1] = { map = zone[1], across = across, down = down, low = zone[5], high = zone[6] } end
    end
    for _, city in ipairs(table_of.cities or {}) do write_city(found, instance, continent, city) end
    for _, place in ipairs(table_of.places or {}) do
        local across, down = addon.read_world_point(instance, place[2], place[3])
        if across then found.places[#found.places + 1] = { area = place[1], kind = place[4] == "HA" and "city" or "minor", across = across, down = down, side = SIDES[place[4]], word = place[5] or nil, placed = place[5] ~= nil } end
    end
    write_cells(found, { C_Map.GetMapWorldSize(continent.id) })
    hearts[continent.id] = found
    return found
end

local function read_name(entry)
    if entry.map then
        local map = C_Map.GetMapInfo(entry.map)
        return map and map.name
    end
    if entry.word then return VGA.TEXTS[entry.word] end
    return C_Map.GetAreaInfo(entry.area)
end

local function read_game_levels(map)
    if not C_Map.GetMapLevels then return end
    return C_Map.GetMapLevels(map)
end

local function read_levels(zone)
    local low, high = zone.low, zone.high
    if not (low and low > 0) then low, high = read_game_levels(zone.map) end
    if not (low and high and low > 0 and high > 0) then return false end
    return low == high and tostring(high) or string.format("%d–%d", low, high)
end

local function read_level(canvas)
    local short, whole = VGA.MapCanvas.read_steps(canvas)
    return math.floor(whole - short + 1e-6) + 1, short
end

local function read_band(level, short)
    if level >= LEVELS.near or short < NEAR_STEPS then return "near" end
    if level >= LEVELS.middle then return "middle" end
    return level >= LEVELS.towns and "towns" or "far"
end

function addon.update_map_gathering(canvas, continent)
    local instance = addon.read_map_instance(continent)
    local level, short = read_level(canvas)
    gathering = { places = {}, items = {}, spots = {}, level = level, band = read_band(level, short), yards = { C_Map.GetMapWorldSize(continent.id) }, hearts = instance and read_hearts(continent, instance) }
end

function addon.read_map_hearts()
    return gathering.hearts
end

function addon.read_map_level()
    return gathering.level or 1
end

function addon.read_map_band()
    return gathering.hearts and gathering.band or "near"
end

local function read_distance(first, second)
    local yards = gathering.yards
    local wide, tall = (first.across - second.across) * yards[1], (first.down - second.down) * yards[2]
    return wide * wide + tall * tall
end

local function read_cell_of(item, size)
    local yards = gathering.yards
    return math.floor(item.across * yards[1] / size), math.floor(item.down * yards[2] / size)
end

local function read_nearest(item, reach, villages)
    local best, column, row = nil, read_cell_of(item, GATHER_YARDS)
    for across = column - 1, column + 1 do
        for down = row - 1, row + 1 do
            for _, place in ipairs(gathering.hearts.cells[across .. ":" .. down] or {}) do
                local distance = read_distance(place, item)
                if distance < reach and (place.side or not villages) then best, reach = place, distance end
            end
        end
    end
    return best, reach
end

local function read_root(roots, index)
    while roots[index] ~= index do
        roots[index] = roots[roots[index]]
        index = roots[index]
    end
    return index
end

local function write_linked(roots, items, index, others)
    for _, other in ipairs(others or {}) do
        if read_distance(items[index], items[other]) <= LINK_YARDS * LINK_YARDS then roots[read_root(roots, other)] = read_root(roots, index) end
    end
end

local function write_links(roots, items, cells, index)
    local column, row = read_cell_of(items[index], LINK_YARDS)
    for across = column - 1, column + 1 do
        for down = row - 1, row + 1 do write_linked(roots, items, index, cells[across .. ":" .. down]) end
    end
    local key = column .. ":" .. row
    cells[key] = cells[key] or {}
    table.insert(cells[key], index)
end

local function read_spots(items)
    local roots, cells, spots, by_root = {}, {}, {}, {}
    for index in ipairs(items) do
        roots[index] = index
        write_links(roots, items, cells, index)
    end
    for index, item in ipairs(items) do
        local root = read_root(roots, index)
        by_root[root] = by_root[root] or { members = {} }
        if #by_root[root].members == 0 then spots[#spots + 1] = by_root[root] end
        table.insert(by_root[root].members, item)
    end
    return spots
end

local function write_gathered(gathered, item)
    if item.hostile then
        gathered.hostile = true
        return
    end
    local group = item.kind
    gathered.friendly = true
    gathered.count, gathered.across, gathered.down = (gathered.count or 0) + 1, (gathered.across or 0) + item.across, (gathered.down or 0) + item.down
    gathered[group] = gathered[group] or {}
    table.insert(gathered[group], item)
end

local function read_capital(item)
    for _, city in ipairs(gathering.hearts.capitals) do
        local rect = city.rect
        if item.across >= rect[1] and item.across <= rect[2] and item.down >= rect[3] and item.down <= rect[4] then return city end
    end
end

local function read_spot_nearest(spot, yards, villages)
    local best, reach = nil, yards * yards
    for _, item in ipairs(spot.members) do
        local place, distance = read_nearest(item, reach, villages)
        if place then best, reach = place, distance end
    end
    return best
end

local function read_spot_place(spot)
    for _, item in ipairs(spot.members) do
        local capital = read_capital(item)
        if capital then return capital end
    end
    return read_spot_nearest(spot, VILLAGE_YARDS, true) or read_spot_nearest(spot, REACH_YARDS)
end

local function write_spot(spot)
    local place = read_spot_place(spot)
    local gathered = place and (gathering.places[place] or {}) or {}
    if place then gathering.places[place] = gathered end
    for _, item in ipairs(spot.members) do write_gathered(gathered, item) end
    if not place and gathered.friendly then gathering.spots[#gathering.spots + 1] = gathered end
end

local function read_middle_across(items)
    local across = 0
    for _, item in ipairs(items) do across = across + item.across end
    return across / #items
end

local function write_bank_anchor(city)
    local banks = city.under and (gathering.places[city] or {}).Bank
    city.anchor = banks and read_middle_across(banks)
    for _, place in ipairs(gathering.hearts.places) do
        if city.under and place.area == city.under then place.anchor = city.anchor end
    end
end

local function write_gathering()
    for _, spot in ipairs(read_spots(gathering.items)) do write_spot(spot) end
    gathering.items = {}
    for _, city in ipairs(gathering.hearts.capitals) do write_bank_anchor(city) end
end

local function read_standing(gathered, place)
    if place.anchor then return place.anchor, place.down end
    if place.kind == "city" or place.placed or not (gathered and gathered.friendly) then return place.across, place.down end
    return gathered.across / gathered.count, gathered.down / gathered.count
end

function addon.read_ungathered(items)
    if not gathering.hearts then return items end
    local kept = {}
    for _, item in ipairs(items) do
        if gathering.band ~= "far" then gathering.items[#gathering.items + 1] = item end
        if gathering.band == "near" and not item.hostile then kept[#kept + 1] = item end
    end
    return kept
end

local function check_listed(list, value)
    for _, listed in ipairs(list) do
        if listed == value then return true end
    end
    return false
end

local function read_row(gathered)
    local signs = {}
    for _, group in ipairs(ORDER) do
        local sign = gathered[group] and VGA.MapMark.read_sign(group)
        if sign and not check_listed(signs, sign) then signs[#signs + 1] = sign end
    end
    return signs
end

local function check_inside(canvas, across, down)
    local x, y = VGA.MapCanvas.read_mark_point(canvas, across, down)
    local margin = VGA.Scale.read_draft_size(MARGIN)
    return x >= -margin and y >= -margin and x <= canvas:GetWidth() + margin and y <= canvas:GetHeight() + margin
end

local function read_lift(frame, standing)
    if type(standing) == "number" then return standing + frame:GetHeight() / 2 end
    if standing == "below" then return frame:GetHeight() / 2 end
    return standing and -frame:GetHeight() / 2 or 0
end

local function update_spot(frame, canvas, across, down, standing)
    local x, y = VGA.MapCanvas.read_mark_point(canvas, across, down)
    frame.canvas, frame.vga_spot = canvas, { across, down, standing }
    VGA.MapMark.update_at(frame, x, y + read_lift(frame, standing))
    frame:SetShown(check_inside(canvas, across, down))
end

local function read_ring_under(canvas, frame, x, y)
    local entrances, size = addon.read_map_entrances()
    local wide, tall = (frame:GetWidth() + size) / 2, (frame:GetHeight() + size) / 2
    for _, entrance in ipairs(entrances) do
        local ring_x, ring_y = VGA.MapCanvas.read_mark_point(canvas, entrance.across, entrance.down)
        if math.abs(ring_x - x) < wide and math.abs(ring_y - y) < tall then return entrance, size end
    end
end

local function update_box_spot(frame, canvas, across, down, standing)
    local x, y = VGA.MapCanvas.read_mark_point(canvas, across, down)
    local ring, size = read_ring_under(canvas, frame, x, y + read_lift(frame, standing))
    if ring then return update_spot(frame, canvas, ring.across, ring.down, size / 2 + VGA.Scale.read_draft_size(RING_GAP)) end
    update_spot(frame, canvas, across, down, standing)
end

local function read_pooled(window, pool, index, make)
    window[pool] = window[pool] or {}
    window[pool][index] = window[pool][index] or make(window.names)
    return window[pool][index]
end

local function create_label(parent)
    return VGA.MapLabel.create(parent, { kind = "minor", name = "", sub = false })
end

local function create_ribbon(parent)
    return VGA.MapRibbon.create(parent, { kind = "village", side = "Alliance", name = "" })
end

local function create_place(parent)
    return VGA.MapPlace.create(parent, { kind = "main", name = "", signs = {}, card = false })
end

local function update_zones(window, canvas, found)
    local count = 0
    for _, zone in ipairs(found.zones) do
        if check_inside(canvas, zone.across, zone.down) then
            count = count + 1
            local label = read_pooled(window, "labels", count, create_label)
            VGA.MapLabel.update(label, { kind = "zone", name = read_name(zone) or "", sub = read_levels(zone) })
            update_spot(label, canvas, zone.across, zone.down, false)
        end
    end
    return count
end

local function read_place_kind(place, gathered)
    if place.kind == "city" then
        local side = CAPITALS[place.map]
        return side and side ~= UnitFactionGroup("player") and "hostile_city" or "city"
    end
    if not gathered then return "minor" end
    return gathered.friendly and "main" or "hostile"
end

local function read_side(place)
    return place.kind == "city" and CAPITALS[place.map] or place.side
end

local function update_box(window, canvas, gathered, spot, counts)
    counts.rows = counts.rows + 1
    local row = read_pooled(window, "rows", counts.rows, create_place)
    VGA.MapPlace.update(row, { kind = "main", name = "", signs = read_row(gathered), card = false })
    update_box_spot(row, canvas, spot[1], spot[2], spot[3] or "below")
end

local function update_ribboned(window, canvas, place, kind, spot, counts)
    counts.ribbons = counts.ribbons + 1
    local ribbon = read_pooled(window, "ribbons", counts.ribbons, create_ribbon)
    local ribbon_kind = place.kind == "city" and "capital" or "village"
    VGA.MapRibbon.update(ribbon, { kind = ribbon_kind, side = read_side(place), name = read_name(place) or "" })
    ribbon:SetFrameLevel(canvas.marks:GetFrameLevel() + RIBBON_RISE[ribbon_kind])
    update_spot(ribbon, canvas, spot[1], spot[2], place.under and "below" or true)
    spot[3] = place.under and ribbon:GetHeight() or nil
    local gathered = gathering.places[place]
    if gathered and gathered.friendly and gathering.band == "middle" and (kind == "main" or kind == "city") then update_box(window, canvas, gathered, spot, counts) end
end

local function update_place(window, canvas, place, counts)
    local gathered = gathering.places[place]
    local across, down = read_standing(gathered, place)
    if not check_inside(canvas, across, down) then return end
    local kind = read_place_kind(place, gathered)
    if not SHOWN[gathering.band][kind] then return end
    local name = read_name(place) or ""
    if read_side(place) then return update_ribboned(window, canvas, place, kind, { across, down }, counts) end
    if gathered and gathered.friendly and gathering.band == "middle" and kind == "main" then
        counts.rows = counts.rows + 1
        local row = read_pooled(window, "rows", counts.rows, create_place)
        VGA.MapPlace.update(row, { kind = kind, name = name, signs = read_row(gathered), card = false })
        update_box_spot(row, canvas, across, down, true)
        return
    end
    counts.labels = counts.labels + 1
    local label = read_pooled(window, "labels", counts.labels, create_label)
    VGA.MapLabel.update(label, { kind = kind, name = name, sub = false })
    update_spot(label, canvas, across, down, true)
end

local function update_lone(window, canvas, gathered, counts)
    local across, down = gathered.across / gathered.count, gathered.down / gathered.count
    if not check_inside(canvas, across, down) then return end
    counts.rows = counts.rows + 1
    local row = read_pooled(window, "rows", counts.rows, create_place)
    VGA.MapPlace.update(row, { kind = "main", name = "", signs = read_row(gathered), card = false })
    update_box_spot(row, canvas, across, down, false)
end

local function update_placed(pool, canvas)
    for _, frame in ipairs(pool or {}) do
        local spot = frame.vga_spot
        if spot then update_spot(frame, canvas, spot[1], spot[2], spot[3]) end
    end
end

function addon.update_map_names_placed(window, canvas)
    update_placed(window.labels, canvas)
    update_placed(window.ribbons, canvas)
    update_placed(window.rows, canvas)
end

local function update_hidden(pool, from)
    for index = from, #(pool or {}) do
        pool[index].vga_spot = nil
        pool[index]:Hide()
    end
end

function addon.update_map_names(window, canvas, continent)
    local found = gathering.hearts
    if not (found and continent) then return end
    write_gathering()
    local counts = { labels = update_zones(window, canvas, found), rows = 0, ribbons = 0 }
    for _, place in ipairs(found.places) do update_place(window, canvas, place, counts) end
    if gathering.band == "middle" then
        for _, gathered in ipairs(gathering.spots) do update_lone(window, canvas, gathered, counts) end
    end
    update_hidden(window.labels, counts.labels + 1)
    update_hidden(window.rows, counts.rows + 1)
    update_hidden(window.ribbons, counts.ribbons + 1)
end
