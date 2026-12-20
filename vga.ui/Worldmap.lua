-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: vga.ui's world map, a window of its own as the accepted draft draws it (manual/view/vga-map.html, K0804-K0811): LibVGA's dialog »Weltkarte«, fixed in size - 900 by 680 draft pixels at the large size whatever size is chosen, so the owner's window on every screen, its share of the screen's height the same (K1547), one step smaller or larger as the tab »Karte« chooses, the owner's size its middle (K1548) -, with its pin and close, a head button that centres on the player, and its status line with the pointer's coordinates in the zone in the figure face and the zone's name; over LibVGA's map canvas the controls float - zoom in and out, centre and the layers at the upper right, at the lower left a switch between the continents, LibVGA's pop-up, and the zone in view beside it -; one view per continent, Kalimdor or the Eastern Kingdoms, never the world as one map, the map cut cleanly at the view's edge, the editor's map alone - the game's minimap tiles at full strength at every depth, black sea where none lies, zoomed out no farther than twelve tiles across and nine down (K1433); the drawn map, its zone overlays and cities and the choice between the two looks (K0822, K0825, K0826, K1430) are gone (K1434); the view's rim LibVGA's notches rounding its corners in the dialog's ground with a fine ring and a faint inner shade (K0821); the layers panel holds its groups, each layer kept in the settings and greyed while it has nothing to show yet; the dungeons' since K1481. The world is the game's own: each view the plane of its continent's own map, at its art's proportions, its zones placed by the game's rectangles on the continent; the game's minimap tiles, loaded from the game by their file IDs through vga.ui's table (Data/Minimap.lua) and only those in view (K0807, K0808). Its layers - the player, party, quests, flight masters, own pins and the waypoint, townsfolk - are the owner's signs as LibVGA's map marks (Maplayers.lua, K0815), laid anew five times a second while it shows; the hatching outside the zone (K0812) is off for now (K0821); a Ctrl-click sets an own pin. The game's map key M and its map button open this map instead of the game's, whose map the setting »Karte des Spiels« brings back (K0810). Parked by K0827 and taken up again by K1431: M opens it once more; it draws the area of every quest the log holds on the continent in view by LibVGA's map area, the layer »Questgebiete« (addon.read_quest_areas, Questareas.lua), and names the zones on a continent for the layers (addon.read_plane_maps). Its pictures are read for any canvas on a continent's plane by addon.read_map_pictures, and a map's continent, its rect there and the plane's aspect by addon.read_map_plane, for the Questlog's map excerpt (K1414); it gives the minimap's tiles alone (K1418, K1434). The view cannot be drawn farther than five grid cells off the shore: its bounds are the continent's land - its zones' rectangles cut by its tiles' - widened by five game cells, the view held inside and centred where it is wider (addon.read_land_rect, K1443); since K1494 that land is widened to the ground of Data/Places.lua, every chunk of its zones that is mostly land, so the view reaches every shore - the northern Eastern Kingdoms, Silithus and Ahn'Qiraj. It names zones, cities and places beneath the signs (Mapnames.lua, K1444), giving the world's point of a game position (addon.read_world_point) and a continent's instance (addon.read_map_instance). Since K1447 a view only moved - its zoom, size and continent the same - stands the signs and names laid anew without laying them; the layers are laid when one of them changes and at the map's tick. Its status line carries LibVGA's slider »Beim Laufen« at its right, the strength while moving from 10 to 60 per cent in steps of ten, the same setting as the tab »Karte«'s (addon.write_map_fade, K1448). Its quest bar is laid anew from outside by addon.update_world_map_bar (K1455). No drawn picture lies on it, a city's own drawn map neither (K1462, taking back K1461): the editor's map alone. At every zoom level (K1469) Ironforge and Undercity show the game's own building minimap tiles where the buildings stand, each turned as its city stands, higher floors above the lower they cover, over a soft dark seam of LibVGA's (Map/Seam<City>, K1468), from vga.ui/Data/Cities.lua (K1467). Since K1477 the layers panel holds two groups, Reisen and Ich und Gruppe: the switches to darken the unexplored, for zone levels and for roads are gone, a zone's levels standing under its name always. Since K1483 the place names' ribbons lie above every sign; since K1485 every name does - the names' frame eleven above the signs' (the player's sign ten), Mapnames setting the villages' ribbons two and the capitals' three above it, over the names and boxes its children stand on -, the switches, the controls and the path sixteen above the signs' frame. Since K1488 every map the world map holds minimap tiles for is a plane of its own, whatever kind the game gives it: Zephras Isle, a zone right under Azeroth, stands in the switch beside the continents with its own tiles. Since K1489 the switch for boats and zeppelins is ready. Since K1502 its tick of a fifth of a second only moves the player, the party and the corpse (addon.update_map_moving); every other layer, the gathering and the names are laid when the view moves and once after a change the game tells (addon.MAP_CHANGES) or while Questie is not yet ready. Since K1505 a view only moved names its places anew at the next tick, so a name that comes into view, or left it and comes back, shows.

-- {K1548} {K1547} {K1502} {K1494} {K1489} {K1488} {K1485} {K1483} {K1481} {K1477} {K1469} {K1468} {K1467} {K1462} {K1455} {K1452} {K1448} {K1447} {K1444} {K1443} {K1439} {K1438} {K1436} {K1435} {K1434} {K1433} {K1431} {K1430} {K1418} {K1414} {K1405} {K1163} {K1159} {K1155} {K1154} {K1136} {K1130} {K0826} {K0825} {K0824} {K0823} {K0822} {K0821} {K0819} {K0816} {K0815} {K0811} {K0804} {K0805} {K0806} {K0807} {K0808} {K0809} {K0810}

local _, addon = ...
local VGA = LibVGA
local colours = VGA.COLOURS
VGA.Settings.create({ key = "map_fade", default = 0.3 })
addon.map_fades = { 0.1, 0.2, 0.3, 0.4, 0.5, 0.6 }
local WIDTH, HEIGHT = 900, 680
local FIXED = "large"
local WORLD = 947
local TILE = 1600 / 3
local DEPTHS = { path = 0.2, zone = 1.6 }
local CHUNKS = 16
local NAMES_LEVEL = 11
local CONTROLS_LEVEL = 16
local MOST_ZOOM = 96
local TILES_AT_ONCE = 160
local TILES_ACROSS = 12
local TILES_DOWN = 9
local SHORE_CELLS = 5
local CONTROL = 26
local INSTANCES = { [0] = 1415, [1] = 1414, [2991] = 2521 }
local INSTANCES_BY_MAP = { [1415] = 0, [1414] = 1, [2521] = 2991 }
local PATH_INSET = 10
local SEAM_LEVEL = 4
local CITY_LOW_ORDERS = 3
local LAYERS = {
    { heading = "map_group_travel", keys = { "flight", "routes", "boats" } },
    { heading = "map_group_me", keys = { "party", "quests", "areas", "pins", "townsfolk", "dungeons" } },
}
local READY = { flight = true, boats = true, party = true, quests = true, areas = true, pins = true, townsfolk = true, dungeons = true }
local TICK = 0.2
local window, world, plane_now
local tile_rects = {}
local city_rects = {}
local lands = {}

local function read_rect(id)
    local left, right, top, bottom = C_Map.GetMapRectOnMap(id, WORLD)
    if left then return { left, right, top, bottom } end
end

local function read_world()
    if world then return world end
    world = { continents = {}, zones = {}, by_id = { [WORLD] = { id = WORLD, rect = { 0, 1, 0, 1 } } } }
    for _, map in ipairs(C_Map.GetMapChildrenInfo(WORLD, nil, true) or {}) do
        local rect, plane = read_rect(map.mapID), INSTANCES_BY_MAP[map.mapID]
        local entry = (rect or plane) and { id = map.mapID, name = map.name, kind = map.mapType, rect = rect, parent = map.parentMapID, plane = plane ~= nil }
        if entry and (map.mapType == 2 or plane) then world.continents[#world.continents + 1] = entry end
        if entry and map.mapType == 3 and not plane then world.zones[#world.zones + 1] = entry end
        if entry then world.by_id[map.mapID] = entry end
    end
    return world
end

local function read_plane_rect(map, given)
    local plane = given or plane_now or (window and window.continent)
    if not plane or map.id == plane.id then return { 0, 1, 0, 1 } end
    map.plane_rects = map.plane_rects or {}
    if map.plane_rects[plane.id] == nil then
        local left, right, top, bottom = C_Map.GetMapRectOnMap(map.id, plane.id)
        map.plane_rects[plane.id] = left and { left, right, top, bottom } or false
    end
    return map.plane_rects[plane.id] or nil
end

local function check_meets(rect, left, top, right, bottom)
    return rect[1] < right and rect[2] > left and rect[3] < bottom and rect[4] > top
end

local function read_art_layer(id)
    local layers = C_Map.GetMapArtLayers and C_Map.GetMapArtLayers(id)
    return layers and layers[1]
end

local function read_world_point(instance, north, west)
    local continent = read_world().by_id[INSTANCES[instance]]
    if not continent then return end
    local _, spot = C_Map.GetMapPosFromWorldPos(instance, CreateVector2D(north, west), continent.id)
    if not spot then return end
    return spot.x, spot.y
end

addon.read_world_point = read_world_point

function addon.read_map_instance(continent)
    return INSTANCES_BY_MAP[continent.id]
end

local function read_tile_rect(instance, key)
    tile_rects[instance] = tile_rects[instance] or {}
    local kept = tile_rects[instance][key]
    if kept ~= nil then return kept end
    local x, y = math.floor(key / 64), key % 64
    local u0, v0 = read_world_point(instance, (32 - y) * TILE, (32 - x) * TILE)
    local u1, v1 = read_world_point(instance, (31 - y) * TILE, (31 - x) * TILE)
    tile_rects[instance][key] = u0 and u1 and { math.min(u0, u1), math.max(u0, u1), math.min(v0, v1), math.max(v0, v1) } or false
    return tile_rects[instance][key]
end

local function write_tiles(instance, pictures, view)
    for key, file in pairs(addon.minimap_tiles[instance] or {}) do
        local rect = read_tile_rect(instance, key)
        if rect and check_meets(rect, view[1], view[2], view[3], view[4]) and #pictures < TILES_AT_ONCE then
            pictures[#pictures + 1] = { file = file, u0 = rect[1], v0 = rect[3], u1 = rect[2], v1 = rect[4], level = 3, alpha = 1, kind = "tile" }
        end
    end
end

local function read_city_layer(order)
    if order < CITY_LOW_ORDERS then return "BACKGROUND", SEAM_LEVEL + 1 + order end
    return "BORDER", order - CITY_LOW_ORDERS - 8
end

local function read_city_rect(instance, north, west, across, down)
    local middle_across, middle_down = read_world_point(instance, north, west)
    local side = read_world_point(instance, north, west - across / 2)
    local _, foot = read_world_point(instance, north - down / 2, west)
    if not (middle_across and side and foot) then return end
    local wide, tall = math.abs(side - middle_across), math.abs(foot - middle_down)
    return { middle_across - wide, middle_across + wide, middle_down - tall, middle_down + tall }
end

local function read_city_place(instance, item, north, west, across, down)
    city_rects[item] = city_rects[item] or read_city_rect(instance, north, west, across, down) or false
    return city_rects[item]
end

local function read_city_picture(rect, file, layer, level, turn, kind)
    return rect and { file = file, u0 = rect[1], v0 = rect[3], u1 = rect[2], v1 = rect[4], turn = turn, layer = layer, level = level, alpha = 1, kind = kind }
end

local function read_seam_picture(instance, city)
    local seam = city.seam
    local rect = read_city_place(instance, seam, seam[1], seam[2], seam[3], seam[4])
    return read_city_picture(rect, VGA.MEDIA .. "Map\\Seam" .. city.name, "BACKGROUND", SEAM_LEVEL, city.turn, "seam")
end

local function read_building_picture(instance, city, tile)
    local rect = read_city_place(instance, tile, tile[2], tile[3], tile[4], tile[5])
    local layer, level = read_city_layer(tile[6])
    return read_city_picture(rect, tile[1], layer, level, city.turn, "building")
end

local function write_city_picture(pictures, picture, view)
    if not picture then return end
    local grown = math.max(picture.u1 - picture.u0, picture.v1 - picture.v0) / 2
    if check_meets({ picture.u0 - grown, picture.u1 + grown, picture.v0 - grown, picture.v1 + grown }, view[1], view[2], view[3], view[4]) then pictures[#pictures + 1] = picture end
end

local function write_cities(instance, pictures, view)
    for _, city in ipairs(addon.city_maps[instance] or {}) do
        write_city_picture(pictures, read_seam_picture(instance, city), view)
        for _, tile in ipairs(city.tiles) do write_city_picture(pictures, read_building_picture(instance, city, tile), view) end
    end
end

local function read_one_tile(continent)
    for instance, id in pairs(INSTANCES) do
        local key = id == continent.id and next(addon.minimap_tiles[instance] or {})
        local rect = key and read_tile_rect(instance, key)
        if rect then return rect end
    end
end

function addon.read_map_grid(continent)
    local tile = read_one_tile(continent)
    if not tile then return false end
    return { tile[1], tile[3], (tile[2] - tile[1]) / CHUNKS, (tile[4] - tile[3]) / CHUNKS }
end

local function read_union(rect, other)
    if not rect then return { other[1], other[2], other[3], other[4] } end
    return { math.min(rect[1], other[1]), math.max(rect[2], other[2]), math.min(rect[3], other[3]), math.max(rect[4], other[4]) }
end

local function read_tiles_rect(continent)
    local rect
    for instance, id in pairs(INSTANCES) do
        for key in pairs(id == continent.id and addon.minimap_tiles[instance] or {}) do
            local tile = read_tile_rect(instance, key)
            if tile then rect = read_union(rect, tile) end
        end
    end
    return rect
end

local function read_zones_rect(continent)
    local rect
    for _, map in ipairs(addon.read_plane_maps(continent)) do
        local zone = read_plane_rect(read_world().by_id[map], continent)
        if zone then rect = read_union(rect, zone) end
    end
    return rect
end

local function read_cut_rect(continent)
    local tiles, zones = read_tiles_rect(continent), read_zones_rect(continent)
    if not (tiles and zones) then return tiles or zones end
    return { math.max(tiles[1], zones[1]), math.min(tiles[2], zones[2]), math.max(tiles[3], zones[3]), math.min(tiles[4], zones[4]) }
end

local function read_ground_rect(continent)
    local instance = addon.read_map_instance(continent)
    local ground = instance and addon.map_places and addon.map_places[instance] and addon.map_places[instance].ground
    if not ground then return nil end
    local left, top = read_world_point(instance, ground[1], ground[2])
    local right, bottom = read_world_point(instance, ground[3], ground[4])
    if not (left and right) then return nil end
    return { math.min(left, right), math.max(left, right), math.min(top, bottom), math.max(top, bottom) }
end

function addon.read_land_rect(continent)
    if lands[continent.id] ~= nil then return lands[continent.id] or nil end
    local cut, ground = read_cut_rect(continent), read_ground_rect(continent)
    local land = ground and read_union(cut, ground) or cut
    lands[continent.id] = land or false
    return land
end

local function read_shore_bounds(continent)
    local land, grid = addon.read_land_rect(continent), addon.read_map_grid(continent)
    if not (land and grid) then return { 0, 1, 0, 1 } end
    local across, down = SHORE_CELLS * grid[3], SHORE_CELLS * grid[4]
    return { math.max(0, land[1] - across), math.min(1, land[2] + across), math.max(0, land[3] - down), math.min(1, land[4] + down) }
end

local function read_least(canvas)
    local tile = read_one_tile(window.continent)
    if not tile then return 0 end
    return math.max(canvas:GetWidth() / (TILES_ACROSS * (tile[2] - tile[1]) * canvas.aspect), canvas:GetHeight() / (TILES_DOWN * (tile[4] - tile[3])))
end

local function update_least()
    if window.continent then VGA.MapCanvas.update(window.canvas, { least = read_least(window.canvas) }) end
end

local function read_plane_pictures(canvas)
    local pictures, view = {}, { VGA.MapCanvas.read_view(canvas) }
    for instance, continent in pairs(INSTANCES) do
        if continent == plane_now.id then
            write_tiles(instance, pictures, view)
            write_cities(instance, pictures, view)
        end
    end
    return pictures
end

function addon.read_map_pictures(canvas, continent)
    read_world()
    plane_now = continent
    local done, pictures = pcall(read_plane_pictures, canvas)
    plane_now = nil
    if not done then error(pictures, 0) end
    return pictures
end

local function read_pictures(canvas)
    return addon.read_map_pictures(canvas, window.continent)
end

local function read_place_at(across, down)
    local found, smallest
    for _, map in ipairs(read_world().zones) do
        local rect = map.parent == (window and window.continent and window.continent.id) and read_plane_rect(map)
        local size = rect and (rect[2] - rect[1]) * (rect[4] - rect[3])
        if rect and across >= rect[1] and across <= rect[2] and down >= rect[3] and down <= rect[4] and (not smallest or size < smallest) then found, smallest = map, size end
    end
    return found
end

local function read_figure(value)
    return (string.format("%.1f", value):gsub("%.", VGA.TEXTS.decimal_mark))
end

local function render_pointer(_, across, down)
    addon.update_map_areas_under(VGA.MapArea.read_at(window.areas, across, down))
    local zone = read_place_at(across, down)
    local rect = zone and read_plane_rect(zone)
    if not rect then return VGA.Window.update(window, { note = "" }) end
    local x, y = (across - rect[1]) / (rect[2] - rect[1]) * 100, (down - rect[3]) / (rect[4] - rect[3]) * 100
    VGA.Window.update(window, { note = read_figure(x) .. " · " .. read_figure(y) .. "   " .. zone.name })
end

local function read_path(canvas)
    local words, maps = {}, {}
    local zone = read_place_at(canvas.u, canvas.v)
    if zone and VGA.MapCanvas.read_depth(canvas) >= DEPTHS.path then words[1], maps[1] = zone.name, zone end
    return words, maps
end

function addon.read_map_world_point(map, across, down, plane)
    local entry = map and across and (read_world().by_id[map] or { id = map })
    local rect = entry and read_plane_rect(entry, plane)
    if not rect then return end
    return rect[1] + across * (rect[2] - rect[1]), rect[3] + down * (rect[4] - rect[3])
end

local function read_player_point()
    local map = C_Map.GetBestMapForUnit("player")
    local spot = map and C_Map.GetPlayerMapPosition(map, "player")
    if not spot then return end
    return addon.read_map_world_point(map, spot.x, spot.y)
end

local function read_tier(canvas)
    return VGA.MapCanvas.read_depth(canvas) >= DEPTHS.zone and "zone" or "continent"
end

local function update_path(canvas)
    local words, maps = read_path(canvas)
    window.path_maps = maps
    local size, gap = VGA.Scale.read_draft_size(CONTROL), VGA.Scale.read_draft_size(6)
    VGA.Popup.update(window.switch)
    local switch_width = VGA.Popup.read_width(window.switch)
    VGA.Grid.update(window.path.grid, { rows = { { window.switch } }, width = (switch_width + 2 * VGA.Scale.read_draft_size(PATH_INSET)) or false, start = 0 })
    local _, height = VGA.Grid.read_size(window.path.grid)
    VGA.Crumbs.update(window.crumbs, { inset = VGA.Scale.read_draft_size(PATH_INSET) + switch_width + gap, words = words, top = (size - VGA.Scale.read_size(1) - VGA.Scale.read_size(-4)) / 2 })
    window.path:SetSize(math.max(size, #words > 0 and VGA.Crumbs.read_size(window.crumbs) or switch_width + 2 * VGA.Scale.read_draft_size(PATH_INSET)), math.max(size, height))
end

local function read_laid(canvas)
    return table.concat({ canvas.zoom, canvas:GetWidth(), canvas:GetHeight(), tostring(window.continent and window.continent.id) }, ":")
end

local function update_layers(canvas)
    window.laid, window.stale = read_laid(canvas), addon.check_questie_waiting()
    local tier = read_tier(canvas)
    local zone = read_place_at(canvas.u, canvas.v)
    VGA.MapFog.update(window.fog, { rect = false })
    addon.update_map_gathering(canvas, window.continent)
    addon.update_map_layers(canvas, tier, tier == "zone" and zone or nil, window.continent)
    addon.update_map_names(window, canvas, window.continent)
end

local function read_areas()
    if VGA.Settings.read_store("map_layers").areas == false then return {} end
    return addon.read_quest_areas(window.continent)
end

local function render_view(canvas)
    VGA.MapCanvas.update_pictures(canvas, read_pictures(canvas))
    VGA.MapArea.update(window.areas, { areas = read_areas(), grid = addon.read_map_grid(window.continent) })
    if window.laid == read_laid(canvas) then
        VGA.MapMarks.update_placed(canvas)
        addon.update_map_names_placed(window, canvas)
        window.moved = true
    else
        update_layers(canvas)
    end
    update_path(canvas)
end

function addon.render_map_layers()
    if not (window and window:IsShown()) then return end
    VGA.MapArea.update(window.areas, { areas = read_areas(), grid = addon.read_map_grid(window.continent) })
    update_layers(window.canvas)
end

local function render_canvas_click(_, button, across, down)
    if button ~= "LeftButton" or not IsControlKeyDown() then return end
    local zone = read_place_at(across, down)
    addon.write_map_pin(across, down, zone and zone.name or "")
end

local function update_moving(canvas)
    local tier = read_tier(canvas)
    addon.update_map_moving(canvas, tier, tier == "zone" and read_place_at(canvas.u, canvas.v) or nil, window.continent)
end

local function update_tick(_, elapsed)
    window.tick = (window.tick or 0) + elapsed
    if window.tick < TICK then return end
    window.tick = 0
    if window.stale then return addon.render_map_layers() end
    if not window.canvas:IsMouseOver() then addon.update_map_areas_under({}) end
    if window.moved then
        window.moved = nil
        addon.update_map_names(window, window.canvas, window.continent)
    end
    update_moving(window.canvas)
end

local function write_stale()
    window.stale = true
end

local function render_continent(continent)
    window.continent = continent
    window.switch.value = continent.id
    local layer = read_art_layer(continent.id)
    VGA.MapCanvas.update(window.canvas, { aspect = layer and layer.layerWidth / layer.layerHeight or 1 })
    VGA.MapCanvas.update(window.canvas, { bounds = read_shore_bounds(continent) })
    update_least()
end

local function render_fit(map)
    if map.kind == 2 or map.plane then render_continent(map) end
    local canvas, rect = window.canvas, read_plane_rect(map)
    if not rect then return end
    local zoom = math.min(canvas:GetWidth() / ((rect[2] - rect[1]) * canvas.aspect), canvas:GetHeight() / (rect[4] - rect[3])) * 0.95
    VGA.MapCanvas.update(canvas, { across = (rect[1] + rect[2]) / 2, down = (rect[3] + rect[4]) / 2, zoom = zoom })
end

local function render_path_chosen(_, index)
    local map = window.path_maps and window.path_maps[index]
    if map then render_fit(map) end
end

local function render_point(across, down)
    local zone = read_place_at(across, down)
    if zone then render_fit(zone) end
    VGA.MapCanvas.update(window.canvas, { across = across, down = down })
end

local function render_centre()
    local across, down = read_player_point()
    if across then render_point(across, down) end
end

local function render_zoom_in()
    VGA.MapCanvas.update(window.canvas, { zoom = window.canvas.zoom * 1.5 })
end

local function render_zoom_out()
    VGA.MapCanvas.update(window.canvas, { zoom = window.canvas.zoom / 1.5 })
end

local function render_layers_shown()
    window.layers:SetShown(not window.layers:IsShown())
end

local function write_layer(_, key, on)
    VGA.Settings.write_store("map_layers", key, false)
    if on then VGA.Settings.write_store("map_layers", key, nil) end
    addon.render_map_layers()
end

local function read_layer_groups()
    local texts, kept, groups = VGA.TEXTS, VGA.Settings.read_store("map_layers"), {}
    for _, group in ipairs(LAYERS) do
        local rows = {}
        for _, key in ipairs(group.keys) do rows[#rows + 1] = { key = key, word = texts["layer_" .. key], on = kept[key] ~= false, enabled = READY[key] or false } end
        groups[#groups + 1] = { heading = texts[group.heading], rows = rows }
    end
    return groups
end

local function create_controls()
    local controls = CreateFrame("Frame", nil, window.canvas)
    controls:SetFrameLevel(window.canvas.marks:GetFrameLevel() + CONTROLS_LEVEL)
    controls.buttons = {}
    for _, made in ipairs({ { "Plus", render_zoom_in }, { "Minus", render_zoom_out }, { "Centre", render_centre }, { "Layers", render_layers_shown } }) do
        controls.buttons[#controls.buttons + 1] = { VGA.IconButton.create(controls, { picture = made[1], on_click = made[2], kind = "head" }) }
    end
    controls.grid = VGA.Grid.create(controls, { columns = { CONTROL }, row = CONTROL, row_gap = 6 })
    return controls
end

local function read_continent_sections()
    local items = {}
    for _, continent in ipairs(read_world().continents) do
        if addon.minimap_tiles and INSTANCES_BY_MAP[continent.id] then items[#items + 1] = { continent.id, continent.name } end
    end
    return { { items = items } }
end

local function render_continent_chosen(_, id)
    local continent = read_world().by_id[id]
    if continent then render_fit(continent) end
end

local function create_path()
    local area = CreateFrame("Frame", nil, window.canvas)
    area:SetFrameLevel(window.canvas.marks:GetFrameLevel() + CONTROLS_LEVEL)
    area.ground = VGA.Surface.create(area, { layer = "BACKGROUND", level = 0 })
    window.switch = VGA.Popup.create(area, { sections = read_continent_sections(), on_choose = render_continent_chosen })
    area.grid = VGA.Grid.create(area, { columns = { "auto" }, padding = { 0, PATH_INSET, 0, PATH_INSET }, row = CONTROL })
    window.crumbs = VGA.Crumbs.create(area, { area = area, count = 3, on_choose = render_path_chosen })
    return area
end

local function create_rim()
    local rim = CreateFrame("Frame", nil, window.canvas)
    rim:SetAllPoints()
    rim:SetFrameLevel(window.canvas:GetFrameLevel() + 3)
    rim.corners = VGA.Notches.create(rim, { layer = "OVERLAY", level = 0 })
    rim.line = VGA.Ring.create(rim, { layer = "OVERLAY", level = 1 })
    rim.shade = VGA.Ring.create(rim, { layer = "ARTWORK", level = 0 })
    return rim
end

local function update_rim()
    local rim, round = window.rim, VGA.Scale.read_size(-4)
    VGA.Notches.update(rim.corners, { around = rim, radius = round, colour = colours.ground })
    VGA.Ring.update(rim.line, { thickness = 1, colour = colours.metal_bottom, alpha = 1, rounding = false })
    VGA.Ring.update(rim.shade, { thickness = VGA.Scale.read_draft_size(4), colour = { 0, 0, 0 }, alpha = 0.25, rounding = false })
end

local render_bar_turned

local function create_window()
    local texts = VGA.TEXTS
    window = VGA.Window.create({ name = "VGAWorldMap", title = texts.world_map, foot = true, head_buttons = { { key = "centre", picture = "Centre", on_click = render_centre } }, slider = { stops = addon.map_fades, value = VGA.Settings.read("map_fade"), on_change = addon.write_map_fade }, slider_word = texts.map_fade_moving, side = { width = addon.map_bar_width, out = VGA.Settings.read("map_quest_bar"), on_turn = render_bar_turned } })
    window.centre = VGA.Window.read_head_button(window, "centre")
    window.canvas = VGA.MapCanvas.create(window.body, { on_view = render_view, on_pointer = render_pointer, on_click = render_canvas_click })
    window.canvas.vga_names, window.canvas.bare = true, true
    window.names = CreateFrame("Frame", nil, window.canvas)
    window.names:SetAllPoints()
    window.names:SetFrameLevel(window.canvas.marks:GetFrameLevel() + NAMES_LEVEL)
    VGA.MapCanvas.update(window.canvas, { sea = colours.map_sea })
    window.areas = VGA.MapArea.create(window.canvas)
    window.canvas:SetAllPoints(window.body)
    window.fog = VGA.MapFog.create(window.canvas)
    window.rim = create_rim()
    window:SetScript("OnUpdate", function(self, elapsed) VGA.Safely.update("world map tick", update_tick, self, elapsed) end)
    for _, event in ipairs(addon.MAP_CHANGES) do pcall(window.RegisterEvent, window, event) end
    window:SetScript("OnEvent", write_stale)
    window.controls = create_controls()
    window.path = create_path()
    window.layers = VGA.SwitchList.create(window.canvas, { groups = read_layer_groups(), on_change = write_layer })
    window.layers:SetFrameLevel(window.canvas.marks:GetFrameLevel() + CONTROLS_LEVEL)
    window.layers:Hide()
    addon.create_map_quest_bar(window)
    window:Hide()
end

local function update_floating()
    local pad, size = VGA.Scale.read_draft_size(12), VGA.Scale.read_draft_size(CONTROL)
    for _, cell in ipairs(window.controls.buttons) do VGA.IconButton.update(cell[1], { size = size }) end
    VGA.Grid.update(window.controls.grid, { rows = window.controls.buttons, width = false, start = 0 })
    local width, height = VGA.Grid.read_size(window.controls.grid)
    window.controls:SetSize(width, height)
    window.controls:ClearAllPoints()
    window.controls:SetPoint("TOPRIGHT", window.canvas, "TOPRIGHT", -pad, -pad)
    VGA.SwitchList.update(window.layers)
    window.layers:ClearAllPoints()
    window.layers:SetPoint("TOPRIGHT", window.controls, "TOPLEFT", -pad, 0)
    update_rim()
    VGA.Surface.update(window.path.ground, { inset = 0, radius = VGA.Scale.read_size(-4), top = colours.metal_bottom, bottom = colours.metal_bottom, alpha = 0.9 })
    window.path:ClearAllPoints()
    window.path:SetPoint("BOTTOMLEFT", window.canvas, "BOTTOMLEFT", pad, pad)
end

local function update_window()
    VGA.Window.update(window)
    local step = VGA.Scale.read_size_step("world_map")
    window:SetSize(VGA.Scale.read_draft_size(WIDTH * step, FIXED) + VGA.Window.read_side_width(window), VGA.Scale.read_draft_size(HEIGHT * step, FIXED))
    VGA.Window.update(window)
    addon.update_map_quest_bar(window)
    update_floating()
    VGA.MapCanvas.update(window.canvas, { most = math.min(window.canvas:GetWidth(), window.canvas:GetHeight()) * MOST_ZOOM })
    update_least()
end

function render_bar_turned(_, out)
    addon.write_map_quest_bar(out)
    update_window()
    update_layers(window.canvas)
end

local function read_map_continent(map)
    local entry = map and C_Map.GetMapInfo(map)
    while entry and entry.mapType and entry.mapType > 2 and not INSTANCES_BY_MAP[entry.mapID] do entry = C_Map.GetMapInfo(entry.parentMapID) end
    return entry and read_world().by_id[entry.mapID]
end

local function read_player_continent()
    return read_map_continent(C_Map.GetBestMapForUnit("player"))
end

function addon.read_plane_maps(continent)
    local maps = {}
    for _, zone in ipairs(read_world().zones) do
        if zone.parent == continent.id then maps[#maps + 1] = zone.id end
    end
    return maps
end

function addon.read_map_plane(map)
    local continent = read_map_continent(map)
    local rect = continent and read_plane_rect(read_world().by_id[map] or { id = map }, continent)
    if not rect then return nil end
    local layer = read_art_layer(continent.id)
    return { continent = continent, rect = rect, aspect = layer and layer.layerWidth / layer.layerHeight or 1 }
end

local function read_minimap_zoom(continent)
    local _, tall = C_Map.GetMapWorldSize(continent.id)
    local radius = C_Minimap.GetViewRadius()
    if (tall or 0) <= 0 or (radius or 0) <= 0 then return end
    return window.canvas:GetHeight() * tall / (2 * radius)
end

local function render_opened()
    addon.update_map_quest_zone(window)
    update_window()
    local continent = read_player_continent() or read_world().by_id[INSTANCES[0]] or read_world().continents[1]
    if not continent then return end
    render_continent(continent)
    local across, down = read_player_point()
    local zoom = across and read_minimap_zoom(continent)
    if not zoom then return render_fit(continent) end
    VGA.MapCanvas.update(window.canvas, { across = across, down = down, zoom = zoom })
end

local function render_place(continent, across, down)
    update_window()
    render_continent(continent)
    render_point(across, down)
end

function addon.render_world_map_at(continent, across, down)
    if not window then create_window() end
    VGA.Window.update(window, { placed = true, fade = VGA.Settings.read("map_fade") })
    window:Show()
    VGA.Safely.update("world map at a place", render_place, continent, across, down)
end

function addon.update_world_map_fade()
    local strength = VGA.Settings.read("map_fade")
    if window then VGA.Window.update(window, { fade = strength, slider_value = strength }) end
end

function addon.update_world_map_size()
    if window and window:IsShown() then update_window() end
end

function addon.update_world_map_bar()
    if window and window:IsShown() then addon.update_map_quest_bar(window) end
end

function addon.write_map_fade(_, strength)
    VGA.Settings.write("map_fade", strength)
    addon.update_world_map_fade()
end

function addon.render_world_map()
    if not window then create_window() end
    if window:IsShown() then return window:Hide() end
    VGA.Window.update(window, { placed = true, fade = VGA.Settings.read("map_fade") })
    window:Show()
    VGA.Safely.update("world map opened", render_opened)
end

local function render_game_toggle()
    if VGA.Settings.read("game_map") then return end
    if WorldMapFrame and WorldMapFrame:IsShown() then WorldMapFrame:Hide() end
    addon.render_world_map()
end

local function create_on_login()
    if addon.world_map_parked then return end
    if ToggleWorldMap then hooksecurefunc("ToggleWorldMap", function() VGA.Safely.update("world map key", render_game_toggle) end) end
end

local HEARD = { PLAYER_LOGIN = create_on_login }

local events = CreateFrame("Frame")
VGA.Events.update(events, { "PLAYER_LOGIN" })
events:SetScript("OnEvent", function(_, event) VGA.Safely.update("world map " .. event, HEARD[event]) end)
