-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: vga.auctions' pulse (K1351): the house tells no change of its offers by itself, so what stands on Kaufen and Verkaufen is asked anew while it stands. Once a second, while no whole reading runs, each page is told the time and, where it shows, asks what is due - the open or chosen item's offers three seconds after their last answer, Kaufen's list ten seconds after its last (addon.update_buy_pulse, addon.update_sell_pulse); a page never asks while its last question is unanswered, so the house's throttle sets the pace where it is slower. Neither question needs a click of the player's, and the game allows a hundred a minute (manual/12). How long the house takes to answer is kept for the session in the settings' measures (addon.write_pulse_measure: answers, mean, slowest, for the item and the list), read from the disk to set the pace by what is measured. One task: beat the time.

-- {K1351}

local _, addon = ...
local VGA = LibVGA
local BEAT = 1

local measured = {}

function addon.write_pulse_measure(kind, wait)
    local kept = measured[kind] or { count = 0, sum = 0, slowest = 0 }
    kept.count, kept.sum, kept.slowest = kept.count + 1, kept.sum + wait, math.max(kept.slowest, wait)
    measured[kind] = kept
    VGA.Settings.write_store("measures", "auction_pulse_" .. kind, string.format("answers %d, mean %.2f s, slowest %.2f s", kept.count, kept.sum / kept.count, kept.slowest))
end

function addon.update_auction_pulse()
    if addon.read_auction_scan() then return end
    local now = GetTime()
    addon.update_buy_pulse(now)
    addon.update_sell_pulse(now)
end

local function render_beat()
    VGA.Safely.update("auctions pulse", addon.update_auction_pulse)
end

C_Timer.NewTicker(BEAT, render_beat)
