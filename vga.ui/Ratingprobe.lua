-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: a probe, to come down once it is read (T0068, K1176): »/vgarating« writes into LibVGA's debug dialog what Forever tells of the player's talent tree - C_SpecializationInfo's chosen tree with its role and main stat, the talent tabs with their points where the client has them - and, for every worn item, its ID, its type and the stat keys and values of C_Item.GetItemStats with the tooltip's lines that begin an equip effect; the item rating is laid out on what it shows (manual 12). Since K1343 it also writes every equippable item in the bags the same way and keeps all its lines in the settings' store »measures« under »rating«, written to disk at the next reload, so the tester copies nothing. It reads only, out of a fight; a value that comes secret is written as »?« and never reckoned with.

-- {K1343} {K1176}

local VGA = LibVGA
local SLOTS = 19
local BAGS = 4

local function read_word(value)
    if issecretvalue and issecretvalue(value) then return "?" end
    return tostring(value)
end

local function read_tree_lines()
    local lines, specs = {}, C_SpecializationInfo
    local _, class = UnitClass("player")
    lines[1] = "class " .. read_word(class) .. " level " .. read_word(UnitLevel("player"))
    local chosen = specs and specs.GetSpecialization and specs.GetSpecialization()
    lines[2] = "GetSpecialization " .. read_word(chosen)
    if chosen and specs.GetSpecializationInfo then
        local id, name, _, _, role, primary = specs.GetSpecializationInfo(chosen)
        lines[3] = "GetSpecializationInfo id " .. read_word(id) .. " name " .. read_word(name) .. " role " .. read_word(role) .. " primaryStat " .. read_word(primary)
    end
    local count, read_tab = _G["GetNumTalentTabs"], _G["GetTalentTabInfo"]
    for tab = 1, count and read_tab and count() or 0 do
        local first, second, third, fourth, fifth = read_tab(tab)
        lines[#lines + 1] = "GetTalentTabInfo " .. tab .. ": " .. read_word(first) .. " | " .. read_word(second) .. " | " .. read_word(third) .. " | " .. read_word(fourth) .. " | " .. read_word(fifth)
    end
    return lines
end

local function read_equip_lines(slot)
    local found, data = {}, C_TooltipInfo and C_TooltipInfo.GetInventoryItem and C_TooltipInfo.GetInventoryItem("player", slot)
    local start = _G["ITEM_SPELL_TRIGGER_ONEQUIP"]
    for _, line in ipairs(data and data.lines or {}) do
        local text = line.leftText
        local plain = text and not (issecretvalue and issecretvalue(text))
        if plain and start and text:sub(1, #start) == start then found[#found + 1] = text end
    end
    return found
end

local function read_link_lines(link, where)
    if not (C_Item and C_Item.GetItemStats and C_Item.GetItemInfoInstant) then return { where .. ": C_Item.GetItemStats or GetItemInfoInstant is missing" } end
    local lines, stats = {}, C_Item.GetItemStats(link) or {}
    local _, _, _, place, _, class_id, sub_id = C_Item.GetItemInfoInstant(link)
    if (place or "") == "" or place == "INVTYPE_NON_EQUIP_IGNORE" or place == "INVTYPE_BAG" then return {} end
    lines[1] = where .. " item " .. read_word(link:match("item:(%d+)")) .. " " .. read_word((C_Item.GetItemInfo(link))) .. " " .. read_word(place) .. " class " .. read_word(class_id) .. "/" .. read_word(sub_id)
    local keys = {}
    for key in pairs(stats) do keys[#keys + 1] = key end
    table.sort(keys)
    for _, key in ipairs(keys) do lines[#lines + 1] = "  " .. key .. " = " .. read_word(stats[key]) end
    return lines
end

local function read_item_lines(slot)
    local link = GetInventoryItemLink("player", slot)
    if not link then return {} end
    local lines = read_link_lines(link, "slot " .. slot)
    for _, text in ipairs(read_equip_lines(slot)) do lines[#lines + 1] = "  equip: " .. text end
    return lines
end

local function write_bag_lines(lines)
    local bags = C_Container
    if not (bags and bags.GetContainerNumSlots and bags.GetContainerItemLink) then
        lines[#lines + 1] = "C_Container.GetContainerNumSlots or GetContainerItemLink is missing"
        return
    end
    for bag = 0, BAGS do
        for slot = 1, bags.GetContainerNumSlots(bag) or 0 do
            local link = bags.GetContainerItemLink(bag, slot)
            for _, line in ipairs(link and read_link_lines(link, "bag " .. bag .. "/" .. slot) or {}) do lines[#lines + 1] = line end
        end
    end
end

local function render_probe()
    if InCombatLockdown() then return VGA.DebugWindow.render({ message = "vgarating: not in a fight" }) end
    local lines = read_tree_lines()
    if not GetInventoryItemLink then lines[#lines + 1] = "GetInventoryItemLink is missing" end
    for slot = 1, GetInventoryItemLink and SLOTS or 0 do
        for _, line in ipairs(read_item_lines(slot)) do lines[#lines + 1] = line end
    end
    write_bag_lines(lines)
    VGA.Settings.write_store("measures", "rating", lines)
    VGA.DebugWindow.render({ message = "vgarating\n" .. table.concat(lines, "\n") })
end

_G["SLASH_VGARATING1"] = "/vgarating"
local function render_probe_safely()
    VGA.Safely.update("rating probe", render_probe)
end

SlashCmdList["VGARATING"] = render_probe_safely
