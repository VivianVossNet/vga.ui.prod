-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: vga.ui's flight master list, as the accepted draft draws it (manual/view/vga-npc-windows.html, K0830, K0831): the game's own flight map stays as the game shows it, and beside it LibVGA's list dialog (VGA.ListWindow.create, K0871) lists every destination the player can fly to now, its name and its cost in our coins, the place where the player stands named first and quiet; hovering a destination draws its route on the game's map, white, from flight point to flight point at each one's exact place - the game's place, its centre rounded to a whole pixel, never an approximate one -, the chosen one gold; a click takes the flight (K0835). Drawn as the draft draws it (K0836): the title names the flight master, the heads Ziel and Preis stand over the list in its group, each destination in its cell with its zone beneath, no duration at all (K1316); a destination the game lists as reachable but with no route from here (GetNumRoutes 0, Booty Bay seen so) is veiled red as an unusable item and shows »NA« in red in its price's place, never a price, and cannot be chosen (K1316); a click chooses the destination into the foot, »Fliegen« takes it, »Schließen« closes, and the player's gold stands in the status line. The window is at least 300 draft pixels wide and grows with its longest destination or zone, so every name can be read whole (K0968); its destination column at least as wide as »Steinkrallengipfel« needs, at the owner's word; its price column is only as wide as its dearest flight, so the price stands close at the right and the destination takes the room (K0969).

-- {K1316} {K1198} {K1163} {K1154} {K1146} {K1138} {K1136} {K0969} {K0968} {K0909} {K0871} {K0839} {K0838} {K0836} {K0835} {K0830} {K0831}

local _, addon = ...
local VGA = LibVGA
local colours = VGA.COLOURS
local WIDTH, HEIGHT = 300, 470
local ICON = 26
local FIT_SAMPLE = "Steinkrallengipfel"
local GAP = 8
local window

local function read_map()
    return TaxiRouteMap or TaxiMap or TaxiFrame
end

local function read_destinations()
    local destinations = {}
    for index = 1, (NumTaxiNodes and NumTaxiNodes() or 0) do
        if TaxiNodeGetType(index) == "REACHABLE" then
            local name, zone = TaxiNodeName(index):match("^([^,]+),%s*(.+)$")
            local unreachable = (GetNumRoutes and GetNumRoutes(index) or 0) == 0
            destinations[#destinations + 1] = { index = index, name = name or TaxiNodeName(index), zone = zone, cost = TaxiNodeCost and TaxiNodeCost(index) or 0, unreachable = unreachable }
        end
    end
    return destinations
end

local function read_route_places(index)
    local places = {}
    for hop = 1, (GetNumRoutes and GetNumRoutes(index) or 0) do
        if hop == 1 then places[1] = { TaxiNodePosition(TaxiGetNodeSlot(index, hop, true)) } end
        places[#places + 1] = { TaxiNodePosition(TaxiGetNodeSlot(index, hop, false)) }
    end
    return places
end

local function render_route(row)
    if not (row and row.item) then return end
    VGA.RouteLine.update(window.route, { map = read_map() or false, places = read_route_places(row.item.index) })
end

local function render_route_gone()
    VGA.RouteLine.update(window.route, { map = read_map() or false, places = {} })
end

local function render_chosen(row)
    if not row.item or row.item.unreachable then return end
    window.chosen = row.item
    VGA.RouteLine.update(window.route, { map = read_map() or false, places = read_route_places(row.item.index) })
    addon.update_taxi()
end

local function render_taken()
    if window.chosen and TakeTaxiNode then TakeTaxiNode(window.chosen.index) end
end

local function render_route_kept()
    if window.chosen then VGA.RouteLine.update(window.route, { map = read_map() or false, places = read_route_places(window.chosen.index) }) else render_route_gone() end
end

local function create_row(parent)
    local row = VGA.ItemRow.create(parent, { choosable = true, cell = true, on_click = render_chosen, on_enter = render_route, on_leave = render_route_kept })
    row.missing = VGA.Text.create(row, { kind = "figures_small", colour = colours.red, words = VGA.TEXTS.no_flight_route })
    row.money = VGA.Money.create(row, { colour = colours.ink, kind = "small" })
    return row
end

local function update_row(row, item)
    local sheet = window.listing.table
    row.item = item
    VGA.ItemRow.update(row, { item = { icon = VGA.MEDIA .. "GossipFlight", name = item.name, sub = item.zone, quality = 1, unusable = item.unreachable }, left = sheet.pad, right = sheet.pad + sheet.columns.rights[1] })
    VGA.ItemRow.update(row, { chosen = (window.chosen and window.chosen.index == item.index) or false })
    VGA.Money.update(row.money, { copper = item.cost or 0 })
    row.money:SetShown(not item.unreachable)
    row.missing:SetShown(item.unreachable)
    VGA.Grid.update_columns(row, sheet.columns, sheet.pad, { { row.missing, 2, "right" }, { row.money, 2, "right" } })
end

local function read_price_room()
    local dearest = 0
    for _, item in ipairs(window.items or {}) do dearest = math.max(dearest, item.cost or 0) end
    return VGA.Money.read_widest("small", dearest)
end

local function read_wanted_width()
    local sheet = window.listing.table
    local room = (sheet.columns and sheet.columns.rights[1] or 0) - VGA.Scale.read_draft_size(ICON) - VGA.Scale.read_size(-4)
    local widest = VGA.Text.read_sample_width(VGA.Face.read_font("bold"), FIT_SAMPLE)
    for _, item in ipairs(window.items or {}) do
        widest = math.max(widest, VGA.Text.read_sample_width(VGA.Face.read_font("bold"), item.name or ""), VGA.Text.read_sample_width(VGA.Face.read_font("small"), item.zone or ""))
    end
    local short = math.ceil(widest - room)
    if short <= 0 then return VGA.ListWindow.read_width(window) end
    return VGA.ListWindow.read_width(window) + math.ceil(short / (VGA.Scale.read_draft_size(100) / 100))
end

local function update_window()
    window.items = read_destinations()
    VGA.ListWindow.update(window, { width = WIDTH, items = window.items, note = window.chosen and window.chosen.name or "" })
    local wanted = read_wanted_width()
    if wanted == VGA.ListWindow.read_width(window) then return end
    VGA.ListWindow.update(window, { width = wanted, items = window.items, note = window.chosen and window.chosen.name or "" })
end

addon.update_taxi = update_window

local function render_closing()
    window:Hide()
end

local function render_closed()
    render_route_gone()
    if CloseTaxiMap then CloseTaxiMap() end
end

local function render_window_closed()
    VGA.Safely.update("taxi closed", render_closed)
end

local function read_name_sort(item)
    return (item.name or ""):lower()
end

local function read_cost_sort(item)
    return item.cost or 0
end

local function create_window()
    local texts = VGA.TEXTS
    local columns = { { key = "head_destination_taxi", word = texts.head_destination, sort = read_name_sort }, { key = "price_taxi", word = texts.price, least = read_price_room, x = "right", sort = read_cost_sort } }
    local buttons = { { words = texts.close, kind = "plain", on_click = render_closing }, { words = texts.fly, kind = "gold", on_click = render_taken } }
    window = VGA.ListWindow.create({ name = "VGATaxiWindow", title = texts.flight_master, buttons = buttons, width = WIDTH, height = HEIGHT, table = { columns = columns, create_row = create_row, update_row = update_row } })
    window.route = VGA.RouteLine.create(read_map())
    VGA.Window.update(window, { on_close = render_window_closed })
end

local function update_opened()
    if not window then create_window() end
    window.chosen = nil
    VGA.Window.update(window, { title = VGA.Figure.read_title(VGA.TEXTS.flight_master) })
    VGA.Window.update(window, { gap = VGA.Scale.read_draft_size(GAP), beside = TaxiFrame or UIParent })
    window:Show()
    update_window()
end

local function update_closed()
    if window and window:IsShown() then window:Hide() end
end

local HEARD = { TAXIMAP_OPENED = update_opened, TAXIMAP_CLOSED = update_closed }

local events = CreateFrame("Frame")
VGA.Events.update(events, { "TAXIMAP_OPENED", "TAXIMAP_CLOSED" })
events:SetScript("OnEvent", function(_, event) VGA.Safely.update("taxi " .. event, HEARD[event]) end)
