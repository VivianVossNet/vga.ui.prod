-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: the notice of a watched item below its buy threshold (K1221, manual/view/vga-auctions.html »Seite Beobachtet und der Hinweis«, the toast house rule K1018): when a whole reading of the auction house has been read, and once at login from the last reading, every watched item whose lowest price lies below its threshold is told in LibVGA's toast - its own picture of the game (K1139), the head »Beobachtet«, the line »Leinenstoff für 24 Kupfer«, beneath it how far below the threshold and how many are offered, at login with »Stand der letzten Lesung« -, the three furthest below at most, each once a reading; and when a fresh answer of the house between two readings finds one below (vga.ui/Auctionanswers.lua), it is told too, each item once a visit to the auction house (K1262).

-- {K1262} {K1221}

local _, addon = ...
local VGA = LibVGA
local MOST = 3
local LOGIN_DELAY = 8
local told = {}

local function check_further(one, other)
    return one.share > other.share
end

local function read_below(items)
    local found = {}
    for _, item in ipairs(items) do
        local _, lowest, quantity = addon.read_market(item)
        local threshold = addon.read_threshold(item)
        if lowest and threshold and threshold > 0 and lowest < threshold then
            found[#found + 1] = { item = item, lowest = lowest, quantity = quantity or 0, share = (threshold - lowest) / threshold }
        end
    end
    table.sort(found, check_further)
    return found
end

local function render_watch_toast(entry, login)
    local texts = VGA.TEXTS
    local name, _, _, _, _, _, _, _, _, icon = C_Item.GetItemInfo(entry.item)
    local second = string.format(texts.watch_below_second, math.floor(entry.share * 100 + 0.5), entry.quantity)
    if login then second = second .. " · " .. texts.watch_last_reading end
    VGA.Toast.render({ head = texts.watched, line = string.format(texts.watch_below_line, name or tostring(entry.item), VGA.Money.read_text(math.floor(entry.lowest + 0.5))), second = second, picture = icon or 134400, kind = "other" })
end

local function render_below(items, login)
    for index, entry in ipairs(read_below(items)) do
        if index > MOST then return end
        told[entry.item] = true
        render_watch_toast(entry, login)
    end
end

function addon.render_watch_toasts(login)
    render_below(addon.read_watched(), login)
end

function addon.render_watch_heard(items)
    local untold = {}
    for _, item in ipairs(items) do
        if addon.check_watched(item) and not told[item] then untold[#untold + 1] = item end
    end
    render_below(untold, false)
end

local function render_login_toasts()
    VGA.Safely.update("auctions watch login", addon.render_watch_toasts, true)
end

local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_ENTERING_WORLD")
events:RegisterEvent("AUCTION_HOUSE_SHOW")
events:SetScript("OnEvent", function(_, event, initial)
    if event == "AUCTION_HOUSE_SHOW" then
        told = {}
    elseif initial then
        C_Timer.After(LOGIN_DELAY, render_login_toasts)
    end
end)
