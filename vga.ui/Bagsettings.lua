-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: The settings' tab »Taschen«: where the fixed items stand, »Rechts unten« or »Links oben«, moved here from Komfort (K1272); the bags' size - small, normal, large -, and the order the bags show their items in: as they lie - the game's own places, the default -; by value, rising or falling, a stack counted at what it sells for; or by type, the type worth most in all first, within it the dearest first; the empty slots always last when sorted. For a class with several roles, the role the item rating weighs by (Rating.lua, K1347) - »Rolle für die Bewertung«, the class's roles as a choice, the first the default. The loot's moment after a quick loot, 0, 1 or 2 seconds, one by default (K0906). Only the view is sorted; no item is moved in the bags. Whatever the order, the fixed items stand at its end, after the empty slots - or, chosen on the page Komfort, at its start (the setting bag_pins_place) -: the player's own pins first, in the order pinned (VGA.Account's store bag_pins, by item number), then the tools of the professions as Forever knows them (measured, K0898), the hearthstone the very last - mirrored at the start, the hearthstone the very first. The hearthstone and the tools are always fixed; the player adds or removes only items of their own (addon.write_bag_pin).

-- {K1347} {K1272} {K1195} {K1159} {K1132} {K1129} {K0906} {K0898} {K0414} {K0415}

local _, addon = ...
local VGA = LibVGA
VGA.Settings.create({ key = "bag_order", default = "laid" })
local ORDERS = { "laid", "value_up", "value_down", "kind" }
local FIXED = { 2901, 778, 756, 1959, 7005, 5956, 6256, 6365, 6366, 6367, 12225, 19022, 19970, 4471, 6219, 10498, 6218, 6339, 11130, 11145, 16207, 9149, 5060, 6948 }
local SIZES = { "small", "normal", "large" }

local function read_value(item)
    if not item then return 0 end
    local price = select(11, C_Item.GetItemInfo(item.itemID)) or 0
    return price * (item.stackCount or 1)
end

local function read_kind(item)
    local _, _, _, _, _, class = C_Item.GetItemInfoInstant(item.itemID)
    return class or -1
end

local function read_kind_worth(entries)
    local worth = {}
    for _, entry in ipairs(entries) do
        if entry.item then worth[entry.kind] = (worth[entry.kind] or 0) + entry.value end
    end
    return worth
end

local function check_laid_before(one, other)
    if one.bag ~= other.bag then return one.bag < other.bag end
    return one.slot < other.slot
end

local function read_sorter(order, worth)
    local function check_before(one, other)
        if (one.item == nil) ~= (other.item == nil) then return one.item ~= nil end
        if one.item and order == "kind" and one.kind ~= other.kind then
            if worth[one.kind] ~= worth[other.kind] then return worth[one.kind] > worth[other.kind] end
            return one.kind < other.kind
        end
        if one.item and one.value ~= other.value then
            if order == "value_up" then return one.value < other.value end
            return one.value > other.value
        end
        return check_laid_before(one, other)
    end
    return check_before
end

function addon.read_bag_order()
    return VGA.Settings.read("bag_order")
end

local function read_pin_ranks()
    local ranks, own = {}, VGA.Account.read_store("bag_pins")
    for index, id in ipairs(own) do ranks[id] = index end
    for index, id in ipairs(FIXED) do ranks[id] = #own + index end
    return ranks
end

function addon.check_bag_pinned(item)
    return item ~= nil and read_pin_ranks()[item.itemID] ~= nil
end

function addon.check_bag_pin_fixed(id)
    for _, fixed in ipairs(FIXED) do
        if fixed == id then return true end
    end
    return false
end

function addon.write_bag_pin(id)
    if addon.check_bag_pin_fixed(id) then return end
    local own = VGA.Account.read_store("bag_pins")
    VGA.Account.write("bag_pins", own)
    for index, pinned in ipairs(own) do
        if pinned == id then return table.remove(own, index) end
    end
    own[#own + 1] = id
end

local function read_sorted(entries)
    local order = addon.read_bag_order()
    if order == "laid" then return entries end
    for _, entry in ipairs(entries) do
        entry.value = read_value(entry.item)
        entry.kind = entry.item and read_kind(entry.item) or -1
    end
    table.sort(entries, read_sorter(order, read_kind_worth(entries)))
    return entries
end

local function check_pin_before(one, other)
    if one.rank ~= other.rank then return one.rank < other.rank end
    return check_laid_before(one, other)
end

function addon.update_bag_order(entries)
    local ranks, rest, pinned = read_pin_ranks(), {}, {}
    for _, entry in ipairs(read_sorted(entries)) do
        entry.rank = entry.item and ranks[entry.item.itemID]
        local list = entry.rank and pinned or rest
        list[#list + 1] = entry
    end
    table.sort(pinned, check_pin_before)
    local start = VGA.Settings.read("bag_pins_place") == "start"
    local ordered = start and {} or rest
    for index = start and #pinned or 1, start and 1 or #pinned, start and -1 or 1 do ordered[#ordered + 1] = pinned[index] end
    if start then for _, entry in ipairs(rest) do ordered[#ordered + 1] = entry end end
    return ordered
end

local function write_order(_, index)
    VGA.Settings.write("bag_order", ORDERS[index])
    VGA.Module.update_all()
end

local function write_size(_, index)
    VGA.Scale.write_size_step("bags", SIZES[index])
end

local function write_loot_size(_, index)
    VGA.Scale.write_size_step("loot", SIZES[index])
end

local function read_place(list, wanted)
    for index, value in ipairs(list) do
        if value == wanted then return index end
    end
    return 1
end

local function read_linger_labels()
    local labels = {}
    for index, seconds in ipairs(VGA.Settings.KEYS.loot_linger.stops) do labels[index] = string.format(VGA.TEXTS.seconds_short, seconds) end
    return labels
end

local function write_loot_linger(_, index)
    VGA.Settings.write("loot_linger", VGA.Settings.KEYS.loot_linger.stops[index])
end

local function write_pins_place(_, index)
    VGA.Settings.write("bag_pins_place", index == 2 and "start" or nil)
end

local ROLE_WORDS = { ranged = "role_ranged", melee_strength = "role_melee", melee_agility = "role_melee", caster = "role_caster", healer = "role_healer", tank = "role_tank" }

local function write_role(_, index)
    addon.write_rating_role(index)
end

local function create_role_row(page)
    local roles, labels = addon.read_rating_roles(), {}
    if #roles < 2 then return nil end
    for index, role in ipairs(roles) do labels[index] = VGA.TEXTS[ROLE_WORDS[role]] end
    return VGA.Row.create(page, { label = VGA.TEXTS.rating_role, control = VGA.Choice, plan = { labels = labels, chosen = read_place(roles, addon.read_rating_role()), on_choose = write_role } })
end

function addon.create_bags_page(page)
    local texts = VGA.TEXTS
    local _, size = VGA.Scale.read_size_step("bags")
    local _, loot_size = VGA.Scale.read_size_step("loot")
    page.rows = {
        VGA.Row.create(page, { label = texts.size, control = VGA.Choice, plan = { labels = { texts.small, texts.medium, texts.large }, chosen = read_place(SIZES, size), on_choose = write_size } }),
        VGA.Row.create(page, { label = texts.loot, control = VGA.Choice, plan = { labels = { texts.small, texts.medium, texts.large }, chosen = read_place(SIZES, loot_size), on_choose = write_loot_size } }),
        VGA.Row.create(page, { label = texts.loot_linger, control = VGA.Choice, plan = { labels = read_linger_labels(), chosen = read_place(VGA.Settings.KEYS.loot_linger.stops, VGA.Settings.read("loot_linger")), on_choose = write_loot_linger } }),
        VGA.Row.create(page, { label = texts.sorting, control = VGA.Choice, plan = { labels = { texts.as_laid, texts.value_up, texts.value_down, texts.by_kind }, chosen = read_place(ORDERS, addon.read_bag_order()), on_choose = write_order } }),
        VGA.Row.create(page, { label = texts.bag_pins_place, control = VGA.Choice, plan = { labels = { texts.bag_pins_end, texts.bag_pins_start }, chosen = VGA.Settings.read("bag_pins_place") == "start" and 2 or 1, on_choose = write_pins_place } }),
    }
    page.rows[#page.rows + 1] = create_role_row(page)
end
