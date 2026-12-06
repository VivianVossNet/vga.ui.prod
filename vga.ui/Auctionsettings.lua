-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: vga.auctions' page in the settings (K1221, manual/view/vga-auction-guard.html »Einstellungen · neue Seite Auktionen«): the tab »Auktionen« under »Welt« after »Taschen«, its sign the auctioneer's gavel in the flat line style (Media/TabAuctions, tools/questmark/tabauctions.py); its one row so far chooses after how many days a price counts as old - 3, 5 or 7, 7 by default -, which the auction line in the item tooltip shows in gold (Auctiontip.lua). The settings read through VGA.Settings alone.

-- {K1221}

local _, addon = ...
local VGA = LibVGA
local OLD_DAYS = { 3, 5, 7 }

VGA.Settings.create({ key = "auction_old_days", default = 7, stops = OLD_DAYS })

function addon.read_old_days()
    return VGA.Settings.read("auction_old_days")
end

local function write_old_days(_, index)
    VGA.Settings.write("auction_old_days", OLD_DAYS[index])
end

local function read_chosen_days()
    for index, days in ipairs(OLD_DAYS) do
        if days == addon.read_old_days() then return index end
    end
    return #OLD_DAYS
end

local function create_auctions_page(page)
    local texts = VGA.TEXTS
    local labels = {}
    for index, days in ipairs(OLD_DAYS) do labels[index] = string.format(texts.days_count, days) end
    page.rows = {
        VGA.Row.create(page, { label = texts.old_after, note = texts.old_note, tip = texts.old_tip, control = VGA.Choice, plan = { labels = labels, chosen = read_chosen_days(), on_choose = write_old_days } }),
    }
end

VGA.Module.create({ key = "auctionhouse", title = VGA.TEXTS.auctions, icon = "TabAuctions", tab = create_auctions_page })
