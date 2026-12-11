-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: vga.ui's current tester's guide (K1240, K1242): what a tester holding a key is asked to measure in the game, written into LibVGA's guide, which the settings open under »Allgemein«. One guide at a time, changed with each open question. Now two questions in one guide: first what Forever tells of the talent tree and of every worn and carried item's stats, for the item rating (»/vgarating«, kept in the settings and written at the reload, K1343); then: the game blocks vga.ui at the first visit to the bank of a character without a tab (K1338) - the game's taint log turned on, the next tab's data and the number bought dumped at the bank, the interface reloaded after the warning so the log is written, the log turned off again; the log is read from the PC's Logs folder. Before: smelting missing on the work bar (K1271), no fault (K1273); the minimap blank in a starting area (K1263), cured by K1264.

-- {K1343} {K1338} {K1271} {K1263} {K1242} {K1240}

local VGA = LibVGA
local RATING = "/vgarating"
local LOG_ON = "/console taintLog 2"
local OFFER = "/dump C_Bank.FetchNextPurchasableBankTabData(0), C_Bank.FetchNumPurchasedBankTabs(0)"
local RELOAD = "/reload"
local LOG_OFF = "/console taintLog 0"

local function write_guide()
    local texts = VGA.TEXTS
    VGA.Guide.write({ section = texts.guide_bank, intro = texts.guide_bank_intro, steps = {
        { words = texts.guide_rating, command = RATING },
        { words = texts.guide_rating_reload, command = RELOAD },
        { words = texts.guide_bank_on, command = LOG_ON },
        { words = texts.guide_bank_offer, command = OFFER },
        { words = texts.guide_bank_reload, command = RELOAD },
        { words = texts.guide_bank_off, command = LOG_OFF },
    } })
end

write_guide()
