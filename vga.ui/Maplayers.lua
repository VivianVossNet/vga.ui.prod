-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: the world map's layers fed by what the game gives (K0805), drawn as LibVGA's map marks in the owner's signs (K0813, K0815), on the world map or, for the minimap, on the plane of the continent the player stands on (K0925); a figure's place kept as its zone and position there, turned into the plane's only when read (K0925); a quest giver from Questie marked only for a quest Questie still holds available and the figure did not refuse - its list by figure keeps quests it has let go -, its sign by its best quest; Questie's bankers, battle masters, stable masters - a hunter's too - and its mailboxes, objects not figures, by the player's faction, as our own signs (K0957): »QuestTake« in range, »QuestTakeLow« one the game shows grey, »QuestTakeHigh« one above the player's level (K0946): the player's sign turned by the facing; the party in their class colours; the player's corpse, where the game names its place on the zone in view, as the owner's tombstone in dark grey, its cross glowing gold (K0977, K0978); the quests of the zone in view - to hand in, in progress, to take where the game names a start -; the flight masters of the continent, learnt or not, the hostile ones left out, the faction in the card; own pins in orange, set by Ctrl and a click, taken off by a right click, the game's own waypoint beside them; townsfolk - vendors, repairers, barbers, the auction house, class and profession trainers - learnt by vga.ui itself whenever the player speaks with one, kept with the player's place in the account's saved variables (K0814). Each layer obeys its switch; the hatching covers everything outside the zone in view (K0812). Where Questie is installed and ready, its quest givers - the quests it holds available, by their figures' places in the zone in view - and its townsfolk - repairers, auctioneers, barbers, innkeepers, the player's class trainers, profession trainers and its vendors - are read at runtime, guarded, nothing copied, kept five seconds per map (K0814, K0822); every place at half the size of the quests in the quest view (VGA.MapMark.read_scale, K0822). VGA's own database comes once it is released. A quest under way from the game's quest log gets no sign at all: its point is the middle of its area, never a place to hand it in (K0967, K0968). A quest that can be done again is marked in the sky blue: to take, by Questie's repeatable, daily and weekly flags, ranked after a quest in range and before a grey one; to hand in, by the game's quest log (QuestTakeRepeat, QuestTurnRepeat; manual/view/vga-quest-blue.html A, K1385). The signs of places - Questie's figures and objects, the game's quest signs - are read for every zone of the continent in view, never for the zone in the middle alone, so they stay while the middle moves (K1431); Questie's are kept a while only once Questie is ready. Signs of one kind closer than 16 yards to each other - Questie's places and the townsfolk vga.ui learnt - are drawn once, on the plane's own yards (C_Map.GetMapWorldSize); the one sign's card names its kind and everyone standing there with what each does, Questie's subName, the same figure once (K1437). Questie's profession trainers carry their profession's sign by its profession id, its vendors their goods' - reagents, poisons, trade goods, bags - by its vendor list, and signs merge only where the picture is the same too (K1440). A townsfolk entry kept in an old form, without its full place, is passed over, never breaking the layer (K1441). On the world map the townsfolk and Questie's places are read at every depth, and every service passes the names' gathering, which keeps it from the layers while its place shows it in a row (addon.read_ungathered, K1444); since K1446 the game's quest signs pass it too, every sign of a place gathers, and far out, where the names show the zones alone, no place's layer is read at all. Since K1449 a flight master and a figure of Questie's of the other faction are read too, marked hostile: they never show, on either map, but tell the names which places belong to the other faction. Since K1459 the entrances of dungeons and raids, as Forever's own world map reads them (C_EncounterJournal.GetDungeonEntrancesForMap for every zone of the plane, a raid by EJ_GetInstanceInfo's twelfth answer), stand on both maps at every level, never gathered into a place's box, the blue ring a dungeon, the green a raid, kept per plane once read. Since K1481 the entrances come from Questie, read at runtime and nothing copied - its ZoneDB's dungeons, each entrance on its zone's map -, kept per plane once read; where Questie is not there, from the few entrances the game itself marks on its maps (Data/Entrances.lua); a raid by the game's Map table (addon.map_entrances.raids). Forever has no encounter journal in its data: C_EncounterJournal gave nothing (K1475, superseded). Since K1482 every entrance is the owner's own mark on the continents' pictures (Data/Entrances.lua, written by vga.cartographer from tables/entrances.csv), Questie's dungeons no longer read - the blue ring a dungeon, the green a raid, the red a battleground, the white a portal, Darkmoon Island's; named by its area in the game's words, else by LibVGA's text, the wing or gate after a colon; every announced instance drawn as an open one. addon.read_map_entrances gives the names the entrances shown and their signs' size, so a box moves off a ring (K1486). Since K1484 a battleground's every entrance is shown to every player, its faction named after a colon as its part. Since K1488 the entrances obey the dungeons' switch. Since K1489 the owner's harbours and zeppelin towers (Data/Transports.lua) stand under the switch for boats, each in its faction's sign, its card naming what it is and its faction, and since K1508 where it sails to, by the game's name of the area. Since K1491 every flight master shows in its faction's collar, learnt or unknown its card says; since K1507 one of the other faction is marked hostile and never shows, a neutral one does. Since K1492 the dungeons' entrances and the harbours and zeppelin towers stand on the world map alone, never on the minimap. Since K1496 a vendor of trade goods shows the crate with goods and coins (Goods), and every figure of the townsfolk one sign only: the first list naming it decides - services, class trainer, stable master, mailbox, profession trainer, then the vendors, trade goods, reagents, poisons and bags before any other. Since K1502 the moving signs - player, party, corpse - are laid alone by addon.update_map_moving; the list of the game's changes that call for a full laying is addon.MAP_CHANGES, shared with the minimap; Questie's townsfolk are kept for the session per map, its quest givers until such a change. Since K1506 a figure vga.ui learnt keeps its faction: the other side's is marked hostile and never shows, a neutral one does, one kept without its faction is passed over. Since K1538 the quest layer is read wherever the townsfolk are - on a zone's map and on our world map at every band but the farthest -, so a quest to hand in reaches its place's box as »?«. Since K1542 a plane without zones beneath it - Zephras Isle - reads the game's quest signs on itself and on the player's map, where before it read on no map at all. Since K1545 the quest signs stand outside the places' boxes, on their own layer at every band: the game's signs of the log's quests and, for a held quest not yet complete, a silver »?« at the figure Questie names to hand it in, both carrying the quest's id so its sign breathes with its area; the givers Questie knows stand at their own places from the band where places show, never gathered; a quest unticked in the bar hides its signs. Since K1595 a quest giver shows one sign per side, never one per quest stacked on the same spot, where their glows had summed to a dark disc: the quest signs of one side - to take, or to hand in - closer than 16 yards are drawn once, in the kind ranked first (gold before the repeatable blue before the faint), its card naming every quest there; a giver with both a quest to take and one to hand in shows its »!« and its »?« beside each other, half a sign to the left and to the right (the item's shift).

-- {K1595} {K1545} {K1542} {K1538} {K1502} {K1496} {K1492} {K1491} {K1489} {K1488} {K1486} {K1484} {K1482} {K1481} {K1475} {K1459} {K1452} {K1449} {K1446} {K1444} {K1441} {K1440} {K1438} {K1437} {K1431} {K1390} {K1385} {K1195} {K1159} {K1154} {K0977} {K0968} {K0957} {K0946} {K0925} {K0822} {K0815} {K0814} {K0813} {K0812} {K0805}

local _, addon = ...
local VGA = LibVGA
local texts = VGA.TEXTS
local TOWNSFOLK = { vendor = "Vendor", repair = "Repair", barber = "Barber", auction = "Auction", class = "ClassTrainer", profession = "ProfessionTrainer" }
local TOWNSFOLK_WORDS = { vendor = "map_vendor", repair = "map_repair", barber = "map_barber", auction = "map_auction", class = "map_class_trainer", profession = "map_profession_trainer" }
local PARTY = 4
local QUESTIE_KINDS = { Repair = "Repair", Auctioneer = "Auction", Barber = "Barber", Innkeeper = "Inn", Banker = "Bank", Battlemaster = "Battle", ["Stable Master"] = "Stable" }
local PROFESSION_SIGNS = { [129] = "FirstAid", [164] = "Blacksmithing", [165] = "Leatherworking", [171] = "Alchemy", [182] = "Herbalism", [185] = "Cooking", [186] = "Mining", [197] = "Tailoring", [202] = "Engineering", [333] = "Enchanting", [356] = "Fishing", [393] = "Skinning", [762] = "Mount" }
local VENDOR_SIGNS = { Reagents = "Reagents", Poisons = "Poisons", ["Trade Goods"] = "Goods", Bags = "Bags" }
local VENDOR_ORDER = { "Trade Goods", "Reagents", "Poisons", "Bags" }
local QUESTIE_WORDS = { Bank = "map_bank", Battle = "map_battle", Stable = "map_stable", Mail = "map_mail", Repair = "map_repair", Auction = "map_auction", Barber = "map_barber", Inn = "map_inn", Vendor = "map_vendor", ClassTrainer = "map_class_trainer", ProfessionTrainer = "map_profession_trainer", QuestTake = "map_quest_take" }
local questie_kept = {}
addon.MAP_CHANGES = { "PLAYER_ENTERING_WORLD", "ZONE_CHANGED_NEW_AREA", "ZONE_CHANGED", "QUEST_ACCEPTED", "QUEST_TURNED_IN", "QUEST_REMOVED", "QUEST_LOG_UPDATE", "TAXIMAP_OPENED", "MERCHANT_SHOW", "TRAINER_SHOW", "AUCTION_HOUSE_SHOW", "BARBER_SHOP_OPEN", "PLAYER_LEVEL_UP", "PLAYER_DEAD", "PLAYER_ALIVE", "PLAYER_UNGHOST" }
local plane, plane_id, yards
local plane_maps = {}
local GREEN = 5
local MERGE_YARDS = 16

local function check_layer(key)
    return VGA.Settings.read_store("map_layers")[key] ~= false
end

local function read_class_sign(unit)
    local _, class = UnitClass(unit)
    if not class then return "Party" end
    return "Party" .. class:sub(1, 1) .. class:sub(2):lower()
end

local function read_unit_item(unit, kind, facing)
    local map = C_Map.GetBestMapForUnit(unit)
    local spot = map and C_Map.GetPlayerMapPosition(map, unit)
    if not spot then return nil end
    local across, down = addon.read_map_world_point(map, spot.x, spot.y, plane)
    return across and { kind = kind, unit = unit, across = across, down = down, facing = facing, card = { UnitName(unit) } }
end

local function read_me()
    local item = read_unit_item("player", "Me", GetPlayerFacing and GetPlayerFacing() or 0)
    return { item }
end

local function read_party()
    local items = {}
    if not check_layer("party") then return items end
    for index = 1, PARTY do
        local unit = "party" .. index
        local item = UnitExists(unit) and read_unit_item(unit, read_class_sign(unit))
        if item then items[#items + 1] = item end
    end
    return items
end

local function read_corpse(map)
    local spot = map and C_DeathInfo and C_DeathInfo.GetCorpseMapPosition and C_DeathInfo.GetCorpseMapPosition(map)
    if not spot then return {} end
    local across, down = addon.read_map_world_point(map, spot.x, spot.y, plane)
    if not across then return {} end
    return { { kind = "Corpse", across = across, down = down, card = { texts.map_corpse } } }
end

local function read_quest_kind(found)
    local again = addon.read_quest_colour(found.questID) and "Repeat" or ""
    if found.isQuestStart then return "QuestTake" .. again, texts.map_quest_take end
    if C_QuestLog.IsComplete and C_QuestLog.IsComplete(found.questID) then return "QuestTurn" .. again, texts.map_quest_turn end
    return "QuestOpen", texts.map_quest_open
end

local function write_quests(items, map)
    for _, found in ipairs(C_QuestLog.GetQuestsOnMap(map) or {}) do
        local across, down = addon.read_map_world_point(map, found.x, found.y, plane)
        local kind, word = read_quest_kind(found)
        local title = C_QuestLog.GetTitleForQuestID and C_QuestLog.GetTitleForQuestID(found.questID)
        if across and kind ~= "QuestOpen" then items[#items + 1] = { kind = kind, id = found.questID, across = across, down = down, card = { title or word, word } } end
    end
end

local function read_quest_maps(map)
    local maps = plane and addon.read_plane_maps(plane) or {}
    if #maps > 0 then return maps end
    if plane and plane.id ~= map then return { plane.id, map } end
    return { map }
end

local function read_quests(map)
    local items = {}
    if not (map and C_QuestLog.GetQuestsOnMap) then return items end
    for _, each in ipairs(read_quest_maps(map)) do write_quests(items, each) end
    return items
end

local FLIGHT_SIDES = { [0] = "Neutral", [1] = "Horde", [2] = "Alliance" }

local function read_flight(continent)
    local items = {}
    if not (continent and check_layer("flight") and C_TaxiMap and C_TaxiMap.GetTaxiNodesForMap) then return items end
    local own = UnitFactionGroup("player")
    for _, node in ipairs(C_TaxiMap.GetTaxiNodesForMap(continent) or {}) do
        local spot, side = node.position, FLIGHT_SIDES[node.faction or 0]
        local across, down
        if spot then across, down = addon.read_map_world_point(continent, spot.x, spot.y, plane) end
        if across then
            items[#items + 1] = { kind = "Flight" .. side, across = across, down = down, hostile = side ~= "Neutral" and side ~= own, card = { node.name, node.isUndiscovered and texts.map_unknown or texts.map_learnt } }
        end
    end
    return items
end

local SIDES = { H = "Horde", A = "Alliance", N = "Neutral" }
local SIDE_WORDS = { H = "entrance_horde", A = "entrance_alliance", N = "faction_neutral" }
local TRANSPORT_WORDS = { Boat = "map_harbour", Zeppelin = "map_zeppelin" }

local function read_destination(area)
    local name = area and C_Map.GetAreaInfo(area)
    return name and string.format(texts.map_sails_to, name) or nil
end

local function read_boats()
    local items, instance = {}, addon.read_map_instance(plane)
    if not (instance and check_layer("boats")) then return items end
    for _, transport in ipairs(addon.map_transports[instance] or {}) do
        local across, down = addon.read_world_point(instance, transport[3], transport[4])
        if across then items[#items + 1] = { kind = transport[1] .. SIDES[transport[2]], across = across, down = down, card = { texts[TRANSPORT_WORDS[transport[1]]], texts[SIDE_WORDS[transport[2]]], read_destination(transport[5]) } } end
    end
    return items
end

local function render_pin_clicked(item, button)
    if button ~= "RightButton" or not item.index then return end
    table.remove(VGA.Account.read_store("map_pins"), item.index)
    addon.render_map_layers()
end

local function read_waypoint()
    local point = C_Map.GetUserWaypoint and C_Map.GetUserWaypoint()
    local spot = point and point.position
    local across, down
    if spot then across, down = addon.read_map_world_point(point.uiMapID, spot.x, spot.y, plane) end
    return across and { kind = "Pin", across = across, down = down, card = { texts.map_waypoint } }
end

local function read_pins()
    local items = {}
    if not check_layer("pins") then return items end
    for index, pin in ipairs(VGA.Account.read_store("map_pins")) do
        items[#items + 1] = { kind = "Pin", across = pin.across, down = pin.down, index = index, on_click = render_pin_clicked, card = { texts.map_pin, pin.note, texts.map_pin_hint } }
    end
    items[#items + 1] = read_waypoint()
    return items
end

function addon.write_map_pin(across, down, note)
    local pins = VGA.Account.read_store("map_pins")
    table.insert(pins, { across = across, down = down, note = note })
    VGA.Account.write("map_pins", pins)
    addon.render_map_layers()
end

local function read_questie_modules()
    local loader = QuestieLoader
    if not (loader and Questie and Questie.API and Questie.API.isReady) then return nil end
    return { db = loader:ImportModule("QuestieDB"), zones = loader:ImportModule("ZoneDB"), available = loader:ImportModule("AvailableQuests"), folk = loader:ImportModule("Townsfolk"), lib = loader:ImportModule("QuestieLib") }
end

function addon.check_questie_waiting()
    return QuestieLoader ~= nil and read_questie_modules() == nil
end

local function read_plane_set(id)
    if plane_maps[id] then return plane_maps[id] end
    local set = { [id] = true }
    for _, map in ipairs(addon.read_plane_maps({ id = id })) do set[map] = true end
    plane_maps[id] = set
    return set
end

local entrances = {}
local mark_size = 0

local function read_entrance_name(entrance)
    local name = type(entrance[2]) == "number" and C_Map.GetAreaInfo(entrance[2]) or texts[entrance[2]]
    if not (name and entrance[3]) then return name end
    return name .. ": " .. texts[entrance[3]]
end

local function write_entrance(items, instance, entrance)
    local across, down = addon.read_world_point(instance, entrance[4], entrance[5])
    if across then items[#items + 1] = { kind = entrance[1], across = across, down = down, card = { read_entrance_name(entrance) } } end
end

local function read_dungeons()
    if not plane then return {} end
    if entrances[plane.id] then return entrances[plane.id] end
    local items, instance = {}, addon.read_map_instance(plane)
    for _, entrance in ipairs(addon.map_entrances[instance] or {}) do write_entrance(items, instance, entrance) end
    entrances[plane.id] = items
    return items
end

function addon.read_map_entrances()
    return check_layer("dungeons") and read_dungeons() or {}, mark_size
end

local function write_questie_npc(found, modules, npc_id, kind, object, sign)
    local key, written = (object and "object" or "npc") .. npc_id, found.written or {}
    if written[key] then return end
    local npc = object and modules.db:GetObject(npc_id) or modules.db:GetNPC(npc_id)
    if not (npc and npc.spawns) then return end
    written[key] = true
    for area, spots in pairs(npc.spawns) do
        local map = modules.zones:GetUiMapIdByAreaId(area)
        if map and found.maps[map] then
            for _, spot in ipairs(spots) do
                local across, down = addon.read_map_world_point(map, spot[1] / 100, spot[2] / 100, plane)
                if across then found.items[#found.items + 1] = { kind = kind, sign = sign, across = across, down = down, hostile = npc.friendly == false, word = texts[QUESTIE_WORDS[kind]], folk = { { name = npc.name, task = npc.subName } } } end
            end
        end
    end
end

local function write_questie_list(found, modules, list, kind, object, sign)
    for _, npc_id in pairs(list or {}) do write_questie_npc(found, modules, npc_id, kind, object, sign) end
end

local function write_questie_folk(found, modules)
    local folk = modules.folk
    if not folk then return end
    found.written = {}
    for key, kind in pairs(QUESTIE_KINDS) do write_questie_list(found, modules, folk.townsfolk and folk.townsfolk[key], kind) end
    local _, class = UnitClass("player")
    local trainers = folk.classSpecificTownsfolk and folk.classSpecificTownsfolk[class]
    write_questie_list(found, modules, trainers and trainers["Class Trainer"], "ClassTrainer")
    write_questie_list(found, modules, trainers and trainers["Stable Master"], "Stable")
    local faction = folk.factionSpecificTownsfolk and folk.factionSpecificTownsfolk[UnitFactionGroup("player") or ""]
    write_questie_list(found, modules, faction and faction.Mailbox, "Mail", true)
    for profession, list in pairs(folk.professionTrainers or {}) do write_questie_list(found, modules, list, "ProfessionTrainer", nil, PROFESSION_SIGNS[profession]) end
    local vendors = Questie.db and Questie.db.char and Questie.db.char.vendorList or {}
    for _, goods in ipairs(VENDOR_ORDER) do write_questie_list(found, modules, vendors[goods], "Vendor", nil, VENDOR_SIGNS[goods]) end
    for goods, list in pairs(vendors) do
        if not VENDOR_SIGNS[goods] then write_questie_list(found, modules, list, "Vendor") end
    end
    found.written = nil
end

local function read_quest_rank(modules, quest_id, player)
    local level, needed = modules.lib.GetEffectiveQuestLevel(quest_id, player)
    if needed and needed > player then return 4, "QuestTakeHigh" end
    local green = GetQuestGreenRange and GetQuestGreenRange("player") or GREEN
    if level and level > 0 and level < player - green then return 3, "QuestTakeLow" end
    if addon.read_quest_colour(quest_id) then return 2, "QuestTakeRepeat" end
    return 1, "QuestTake"
end

local function read_npc_quest_kind(modules, quests)
    local available, refused = modules.available.__availableQuests or {}, modules.available.__unavailableQuestsDeterminedByTalking or {}
    local player, best, kind = UnitLevel("player") or 1, nil, nil
    for quest_id in pairs(quests) do
        if available[quest_id] and not refused[quest_id] then
            local rank, named = read_quest_rank(modules, quest_id, player)
            if not best or rank < best then best, kind = rank, named end
        end
    end
    return kind
end

local function check_giver_friendly(modules, npc_id)
    local npc = modules.db:GetNPC(npc_id)
    return npc and npc.friendly ~= false
end

local function write_questie_quests(found, modules)
    local available = modules.available
    for npc_id, quests in pairs(available and available.__availableQuestsByNpc or {}) do
        local kind = read_npc_quest_kind(modules, quests)
        if kind and check_giver_friendly(modules, npc_id) then write_questie_npc(found, modules, npc_id, kind) end
    end
end

local function read_line(who)
    return who.task and who.task ~= "" and (who.name .. " · " .. who.task) or who.name
end

local function write_card(item)
    local first = item.folk[1]
    if #item.folk == 1 then
        item.card = { first.name, first.task or item.word }
        return
    end
    item.card = { item.word }
    for _, who in ipairs(item.folk) do item.card[#item.card + 1] = read_line(who) end
end

local function read_bucket(item, size)
    return math.floor(item.across * size[1] / MERGE_YARDS), math.floor(item.down * size[2] / MERGE_YARDS)
end

local function check_near(other, item, size)
    local wide, tall = (other.across - item.across) * size[1], (other.down - item.down) * size[2]
    return other.kind == item.kind and other.sign == item.sign and other.hostile == item.hostile and wide * wide + tall * tall < MERGE_YARDS * MERGE_YARDS
end

local function read_near(buckets, item, size)
    local column, row = read_bucket(item, size)
    for across = column - 1, column + 1 do
        for down = row - 1, row + 1 do
            for _, other in ipairs(buckets[across .. ":" .. down] or {}) do
                if check_near(other, item, size) then return other end
            end
        end
    end
end

local function write_joined(near, item)
    for _, who in ipairs(near.folk) do
        if who.name == item.folk[1].name and who.task == item.folk[1].task then return end
    end
    near.folk[#near.folk + 1] = item.folk[1]
end

local function write_kept(buckets, merged, item, size)
    merged[#merged + 1] = item
    if not (size and item.folk) then return end
    local column, row = read_bucket(item, size)
    local key = column .. ":" .. row
    buckets[key] = buckets[key] or {}
    buckets[key][#buckets[key] + 1] = item
end

local function read_merged(items)
    local size, merged, buckets = yards, {}, {}
    for _, item in ipairs(items) do
        local near = size and item.folk and read_near(buckets, item, size)
        if near then write_joined(near, item) else write_kept(buckets, merged, item, size) end
    end
    for _, item in ipairs(merged) do
        if item.folk then write_card(item) end
    end
    return merged
end

local function read_questie_kept(kind, write)
    local modules = read_questie_modules()
    if not (modules and plane_id) then return {} end
    local key = kind .. ":" .. plane_id .. ":" .. tostring(QuestieLoader)
    if questie_kept[key] then return questie_kept[key] end
    local found = { items = {}, maps = read_plane_set(plane_id) }
    local ok = VGA.Safely.update("map questie " .. kind, write, found, modules)
    questie_kept[key] = ok and found.items or {}
    return questie_kept[key]
end

local function read_questie_folk()
    if not check_layer("townsfolk") then return {} end
    return read_merged(read_questie_kept("folk", write_questie_folk))
end

local function write_hand_in(found, id, entry)
    local taker = (addon.read_questie_quest(id) or {}).taker
    if not (taker and taker.map and found.maps[taker.map]) then return end
    local across, down = addon.read_map_world_point(taker.map, taker.x, taker.y, plane)
    if across then found.items[#found.items + 1] = { kind = "QuestTurnOpen", id = id, across = across, down = down, card = { entry.title or texts.map_quest_turn, taker.name or texts.map_quest_turn } } end
end

local function write_questie_hand_ins(found)
    for id, entry in pairs(addon.read_quest_book()) do
        if entry.held and not (C_QuestLog.IsComplete and C_QuestLog.IsComplete(id)) then write_hand_in(found, id, entry) end
    end
end

local function write_shown(signs, items)
    for _, item in ipairs(items) do
        if not item.hostile and (not item.id or addon.check_map_quest_shown(item.id)) then signs[#signs + 1] = item end
    end
end

local QUEST_SIDES = { QuestTake = "take", QuestTakeRepeat = "take", QuestTakeLow = "take", QuestTakeHigh = "take", QuestTurn = "turn", QuestTurnRepeat = "turn", QuestTurnOpen = "turn" }
local QUEST_RANKS = { QuestTake = 1, QuestTakeRepeat = 2, QuestTakeLow = 3, QuestTakeHigh = 4, QuestTurn = 1, QuestTurnRepeat = 2, QuestTurnOpen = 3 }
local QUEST_SHIFTS = { take = -0.5, turn = 0.5 }
local QUEST_WORDS = { take = "map_quest_take", turn = "map_quest_turn" }

local function check_same_giver(other, item, size)
    local wide, tall = (other.across - item.across) * size[1], (other.down - item.down) * size[2]
    return wide * wide + tall * tall < MERGE_YARDS * MERGE_YARDS
end

local function read_giver_found(found, item, side)
    for _, giver in ipairs(found) do
        if giver.side == side and check_same_giver(giver, item, yards) then return giver end
    end
end

local function write_giver_joined(giver, item)
    giver.lines[#giver.lines + 1] = item.card and item.card[1]
    if QUEST_RANKS[item.kind] < QUEST_RANKS[giver.kind] then giver.kind, giver.id = item.kind, item.id end
    giver.card = { texts[QUEST_WORDS[giver.side]] }
    for _, line in ipairs(giver.lines) do giver.card[#giver.card + 1] = line end
end

local function write_giver_kept(found, item, side)
    local giver = { side = side, lines = { item.card and item.card[1] } }
    for key, value in pairs(item) do giver[key] = value end
    found[#found + 1] = giver
end

local function write_givers_beside(found)
    for _, giver in ipairs(found) do
        if giver.side then
            local other = read_giver_found(found, giver, giver.side == "take" and "turn" or "take")
            if other then giver.shift = QUEST_SHIFTS[giver.side] end
        end
    end
end

local function read_quest_givers(signs)
    if not yards then return signs end
    local found = {}
    for _, item in ipairs(signs) do
        local side = QUEST_SIDES[item.kind]
        local giver = side and read_giver_found(found, item, side)
        if giver then write_giver_joined(giver, item) elseif side then write_giver_kept(found, item, side) else found[#found + 1] = item end
    end
    write_givers_beside(found)
    return found
end

local function read_quest_signs(map, givers)
    local signs = {}
    if check_layer("quests") then
        write_shown(signs, read_quests(map))
        write_shown(signs, read_questie_kept("quests_turn", write_questie_hand_ins))
    end
    if givers then write_shown(signs, read_merged(read_questie_kept("quests", write_questie_quests))) end
    return read_quest_givers(signs)
end

function addon.update_questie_quests_stale()
    for key in pairs(questie_kept) do
        if key:find("^quests") then questie_kept[key] = nil end
    end
end

local function read_learnt_point(figure)
    if not (figure.x and figure.side) then return nil end
    return addon.read_map_world_point(figure.map, figure.x, figure.y, plane)
end

local function read_townsfolk()
    local items = {}
    if not check_layer("townsfolk") then return items end
    local own = UnitFactionGroup("player")
    for _, figure in pairs(VGA.Account.read_store("townsfolk")) do
        local across, down = read_learnt_point(figure)
        if across and down then items[#items + 1] = { kind = TOWNSFOLK[figure.kind], across = across, down = down, hostile = figure.side ~= "Neutral" and figure.side ~= own, word = texts[TOWNSFOLK_WORDS[figure.kind]], folk = { { name = figure.name } } } end
    end
    return read_merged(items)
end

local function write_townsfolk(kind)
    local map = C_Map.GetBestMapForUnit("player")
    local spot = map and C_Map.GetPlayerMapPosition(map, "player")
    local name = UnitName("npc")
    if not (spot and name) then return end
    VGA.Account.write_store("townsfolk", name .. ":" .. map, { kind = kind, name = name, map = map, x = spot.x, y = spot.y, side = UnitFactionGroup("npc") or "Neutral" })
end

local function read_merchant_kind()
    return CanMerchantRepair and CanMerchantRepair() and "repair" or "vendor"
end

local function read_trainer_kind()
    return IsTradeskillTrainer and IsTradeskillTrainer() and "profession" or "class"
end

local function read_barber_kind()
    return "barber"
end

local function read_auction_kind()
    return "auction"
end

local HEARD = { MERCHANT_SHOW = read_merchant_kind, BARBER_SHOP_OPEN = read_barber_kind, AUCTION_HOUSE_SHOW = read_auction_kind, TRAINER_SHOW = read_trainer_kind }

local function read_yards(id)
    local wide, tall = C_Map.GetMapWorldSize(id)
    if (wide or 0) > 0 and (tall or 0) > 0 then return { wide, tall } end
end

local function read_friendly(items)
    local kept = {}
    for _, item in ipairs(items) do
        if not item.hostile then kept[#kept + 1] = item end
    end
    return kept
end

local function read_kept(canvas, items)
    if not canvas.vga_names then return read_friendly(items) end
    return addon.read_ungathered(items)
end

local function write_plane(zone, given)
    plane = given
    plane_id = given and given.id or (zone and zone.parent)
    yards = plane_id and read_yards(plane_id)
end

function addon.update_map_moving(canvas, tier, zone, given)
    write_plane(zone, given)
    local size = VGA.MapMark.read_size(tier)
    local map = zone and zone.id or C_Map.GetBestMapForUnit("player")
    VGA.MapMarks.update(canvas, { layer = "me", items = read_me(), size = size })
    VGA.MapMarks.update(canvas, { layer = "party", items = read_party(), size = size })
    VGA.MapMarks.update(canvas, { layer = "corpse", items = tier == "zone" and read_corpse(map) or {}, size = size })
end

function addon.update_map_layers(canvas, tier, zone, given)
    addon.update_map_moving(canvas, tier, zone, given)
    local size = VGA.MapMark.read_size(tier)
    local map = zone and zone.id or C_Map.GetBestMapForUnit("player")
    local continent = zone and zone.parent
    local band = canvas.vga_names and addon.read_map_band() or "near"
    local named = tier == "zone" or canvas.vga_names and band ~= "far"
    VGA.MapMarks.update(canvas, { layer = "quests", items = read_quest_signs(map, named), size = size })
    VGA.MapMarks.update(canvas, { layer = "flight", items = read_kept(canvas, tier ~= "world" and band ~= "far" and read_flight(continent) or {}), size = size })
    VGA.MapMarks.update(canvas, { layer = "boats", items = read_kept(canvas, tier ~= "world" and band ~= "far" and canvas.vga_names and read_boats() or {}), size = size })
    VGA.MapMarks.update(canvas, { layer = "pins", items = read_pins(), size = size })
    mark_size = size
    VGA.MapMarks.update(canvas, { layer = "dungeons", items = canvas.vga_names and check_layer("dungeons") and read_dungeons() or {}, size = size })
    VGA.MapMarks.update(canvas, { layer = "townsfolk", items = read_kept(canvas, named and read_townsfolk() or {}), size = size })
    VGA.MapMarks.update(canvas, { layer = "questie", items = read_kept(canvas, named and read_questie_folk() or {}), size = size })
end

local changes = CreateFrame("Frame")
for _, event in ipairs(addon.MAP_CHANGES) do changes:RegisterEvent(event) end
changes:SetScript("OnEvent", function() addon.update_questie_quests_stale() end)

local events = CreateFrame("Frame")
for event in pairs(HEARD) do events:RegisterEvent(event) end
events:SetScript("OnEvent", function(_, event) VGA.Safely.update("map townsfolk", write_townsfolk, HEARD[event]()) end)
