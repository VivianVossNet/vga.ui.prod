-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: vga.ui's compatibility with other addons (manual/view/vga-question-dialog.html, K1111): the settings tab »Kompatibilität« beneath »Hinweise«, its first row the switch »Andere Auktionsaddons abschalten«, on by default, its note the seven addons that harm vga.auctions' reading of the house by their defaults - AuctionDB, AuctionMin, Gathercraft and GoldWise read the whole house on opening by themselves, ForeverFlip asks for the player's auctions on opening and every minute, GoblinBooks and VendorFloor take over the game's auction window -, read in their code on 1 December 2026. At login, with the switch on, every one of them that is loaded is switched off for the character (C_AddOns.DisableAddOn), effective after the next reload, and LibVGA's confirm dialog names them, »Später« or »Jetzt neu laden«. With the switch off and one of them loaded, every opening of the auction house shows LibVGA's toast, grey as other states: »AuctionDB aktiv«, »vga.auctions kann seine Funktionen nicht sicherstellen«.

-- {K1159} {K1140} {K1129} {K1111}

local _, addon = ...
local VGA = LibVGA
VGA.Settings.create({ key = "conflicts_off", default = true })
local PICTURE = "Interface\\Icons\\INV_Misc_Coin_01"
local CONFLICTS = { { "AuctionDB", "AuctionDB" }, { "AuctionMin", "AuctionMin" }, { "Gathercraft", "Gathercraft" }, { "Goldwise", "GoldWise" }, { "ForeverFlip", "ForeverFlip" }, { "GoblinBooks", "GoblinBooks" }, { "VendorFloor", "VendorFloor" } }

local function check_loaded(name)
    local loaded = C_AddOns and C_AddOns.IsAddOnLoaded or IsAddOnLoaded
    return loaded ~= nil and loaded(name) == true
end

function addon.read_conflicts_loaded()
    local found = {}
    for _, conflict in ipairs(CONFLICTS) do
        if check_loaded(conflict[1]) then found[#found + 1] = conflict[2] end
    end
    return found
end

function addon.check_conflicts_off()
    return VGA.Settings.read("conflicts_off")
end

local function read_names(names)
    if #names == 1 then return names[1] end
    return table.concat(names, ", ", 1, #names - 1) .. " " .. VGA.TEXTS.and_word .. " " .. names[#names]
end

local function update_switched_off(found)
    local disable = C_AddOns and C_AddOns.DisableAddOn or DisableAddOn
    local own = UnitName("player")
    for _, conflict in ipairs(CONFLICTS) do
        if check_loaded(conflict[1]) then disable(conflict[1], own) end
    end
    local texts = VGA.TEXTS
    local words = #found == 1 and texts.conflicts_one or texts.conflicts_many
    VGA.Confirm.render({ title = texts.conflicts_title, question = string.format(words, read_names(found)), cancel = texts.later, word = texts.reload_now, on_confirm = ReloadUI })
end

function addon.update_conflicts_login()
    local found = addon.read_conflicts_loaded()
    if #found > 0 and addon.check_conflicts_off() then update_switched_off(found) end
end

local function update_auction_opened()
    local found = addon.read_conflicts_loaded()
    if #found == 0 or addon.check_conflicts_off() then return end
    local texts = VGA.TEXTS
    VGA.Toast.render({ head = texts.auctions, line = string.format(texts.conflicts_active, table.concat(found, ", ")), second = texts.conflicts_unsure, picture = PICTURE, kind = "other" })
end

local function write_conflicts_off(_, on)
    VGA.Settings.write("conflicts_off", on)
end

local function create_compatibility_page(page)
    local texts = VGA.TEXTS
    local names = {}
    for _, conflict in ipairs(CONFLICTS) do names[#names + 1] = conflict[2] end
    page.rows = {
        VGA.Row.create(page, { label = texts.conflicts_switch, note = table.concat(names, ", "), tip = texts.conflicts_tip, control = VGA.Switch, plan = { on = addon.check_conflicts_off(), on_change = write_conflicts_off } }),
    }
end

local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_LOGIN")
pcall(events.RegisterEvent, events, "AUCTION_HOUSE_SHOW")
events:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_LOGIN" then
        VGA.Module.create({ key = "compatibility", title = VGA.TEXTS.compatibility, icon = "TabCompatibility", tab = create_compatibility_page })
        VGA.Safely.update("conflicts login", addon.update_conflicts_login)
    else
        VGA.Safely.update("conflicts auction", update_auction_opened)
    end
end)
