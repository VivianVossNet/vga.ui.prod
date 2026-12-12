-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: vga.ui's party frame as the accepted draft draws .party and .pm (manual/view/vga-probe.html): one widget with one gold corner for the whole group, a row per member divided by hairlines, each row LibVGA's unit frame in its tertiary tier, left-aligned, with its pet (VGA.UnitFrame.create, K0864) - the level in gold, the class's dot, the name with the leader's crown after it (K0614, K0724), a thin health bar with its power close beneath it, half as thin, in its kind's colour (K1089), the row grey with an OFFLINE beneath while the member is offline, the pet's shorter bar inside its owner's row, every row and pet bar a secure button that targets on click. What is the place's stays here: the rows stacked upward from the first, ours left-aligned 120 pixels above the player frame, as tall as the group, the hairlines between the rows, Blizzard's own party frame hidden, the events that fill the rows, and the secure state driver that shows and sizes the frame on how many party units exist, so a group formed in a fight appears at once, not after it (K0630). The secure driver's pad and row are set before it is registered and read as nought where missing, since the game runs its snippet at once at registration, before the layout sets them - in a group at login it had done arithmetic on nothing (K0970).

-- {K1163} {K1154} {K1146} {K1089} {K0970} {K0864} {K0789} {K0783} {K0755} {K0277} {K0278} {K0279} {K0354} {K0379} {K0614} {K0724} {K0630} {K0698} {K0717}

local VGA = LibVGA
local MEMBERS = 4
local GAP_ABOVE_PLAYER = 120
local MEMBERS_SHOWN = "[group:raid] 0; [@party4,exists] 4; [@party3,exists] 3; [@party2,exists] 2; [@party1,exists] 1; 0"
local RESIZE_PARTY = [[
    local party = self:GetFrameRef("party")
    local count = tonumber(newstate) or 0
    if count == 0 then
        party:Hide()
        return
    end
    party:SetHeight(2 * (self:GetAttribute("pad") or 0) + count * (self:GetAttribute("row") or 0))
    party:Show()
]]
local party

local function create_member(index)
    local pet = { name = "VGAPartyPet" .. index, unit = "partypet" .. index }
    local row = VGA.UnitFrame.create({ name = "VGAPartyMember" .. index, unit = "party" .. index, tier = "tertiary", side = "left", parent = party, pet = pet, pvp = true })
    row.line = VGA.Hairline.create(row, { kind = "light" })
    return row
end

local function update_member_layout(row, index)
    local _, height = VGA.UnitFrame.read_size("tertiary")
    row:ClearAllPoints()
    row:SetPoint("BOTTOMLEFT", party, "BOTTOMLEFT", 0, VGA.Scale.read_size(-2) + (index - 1) * height)
    VGA.UnitFrame.update_layout(row)
    row.line:ClearAllPoints()
    row.line:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", 0, 0)
    row.line:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", 0, 0)
    row.line:SetShown(index > 1)
end

local function update_party_layout()
    if InCombatLockdown() then return end
    VGA.Frame.update(party)
    for index, row in ipairs(party.rows) do update_member_layout(row, index) end
    local pad = VGA.Scale.read_size(-2)
    local width, row = VGA.UnitFrame.read_size("tertiary")
    party.driver:SetAttribute("pad", pad)
    party.driver:SetAttribute("row", row)
    local count = math.max(1, math.min(MEMBERS, GetNumSubgroupMembers and GetNumSubgroupMembers() or MEMBERS))
    party:SetSize(width, 2 * pad + count * row)
    party:SetShown(IsInGroup() and not IsInRaid())
end

local function update_party()
    update_party_layout()
    for _, row in ipairs(party.rows) do VGA.UnitFrame.update(row) end
end

local function delete_blizzard_party()
    for _, blizzard in ipairs({ PartyFrame, CompactPartyFrame }) do
        if blizzard then
            blizzard:UnregisterAllEvents()
            blizzard:Hide()
            blizzard:SetAlpha(0)
        end
    end
end

local function create_party_driver()
    local driver = CreateFrame("Frame", nil, UIParent, "SecureHandlerStateTemplate")
    driver:SetFrameRef("party", party)
    driver:SetAttribute("pad", 0)
    driver:SetAttribute("row", 0)
    driver:SetAttribute("_onstate-members", RESIZE_PARTY)
    RegisterStateDriver(driver, "members", MEMBERS_SHOWN)
    return driver
end

local function create_party()
    party = VGA.Frame.create({ name = "VGAPartyFrame", parent = UIParent })
    party.corner:SetScript("OnClick", function() VGA.Safely.update("options", VGA.WidgetRows.render, { key = "party" }) end)
    party.rows = {}
    for index = 1, MEMBERS do party.rows[index] = create_member(index) end
    party.driver = create_party_driver()
    VGA.Place.create(party, { key = "party", point = "BOTTOMLEFT", relative = VGAUnitFrame_player or UIParent, x = 0, y = GAP_ABOVE_PLAYER, relative_point = "TOPLEFT" })
    delete_blizzard_party()
    VGA.Module.create({ key = "party", title = PARTY or "Party", update = update_party })
end

local function update_event(event, unit)
    if event == "PLAYER_LOGIN" then
        create_party()
    elseif not party then
        return
    elseif event == "UNIT_HEALTH" or event == "UNIT_MAXHEALTH" or event == "UNIT_POWER_UPDATE" or event == "UNIT_MAXPOWER" or event == "UNIT_DISPLAYPOWER" then
        for _, row in ipairs(party.rows) do
            if row.unit == unit or row.pet.unit == unit then VGA.UnitFrame.update(row) end
        end
    else
        update_party()
    end
end

local events = CreateFrame("Frame")
for _, name in ipairs({ "PLAYER_LOGIN", "GROUP_ROSTER_UPDATE", "PLAYER_ENTERING_WORLD", "PLAYER_REGEN_ENABLED", "UNIT_HEALTH", "UNIT_MAXHEALTH", "UNIT_POWER_UPDATE", "UNIT_MAXPOWER", "UNIT_DISPLAYPOWER", "UNIT_PET", "UNIT_LEVEL", "UNIT_NAME_UPDATE", "UNIT_CONNECTION", "PARTY_MEMBER_ENABLE", "PARTY_MEMBER_DISABLE", "PARTY_LEADER_CHANGED", "UNIT_FACTION", "PLAYER_FLAGS_CHANGED" }) do
    pcall(events.RegisterEvent, events, name)
end
events:SetScript("OnEvent", function(_, event, unit)
    VGA.Safely.update("party " .. event, update_event, event, unit)
end)
