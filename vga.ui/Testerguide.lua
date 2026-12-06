-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: vga.ui's current tester's guide (K1240, K1242): what a tester holding a key is asked to measure in the game, written into LibVGA's guide, which the settings open under »Allgemein«. One guide at a time, changed with each open question. Now: the buff row (K1239) - whether the search for minerals still stands as an aura once it is switched off, and what the game tells of the weapon's enchantment.

-- {K1242} {K1240} {K1239}

local VGA = LibVGA
local FIND_MINERALS = "/dump C_UnitAuras.GetPlayerAuraBySpellID(2580)"

local function write_guide()
    local texts = VGA.TEXTS
    VGA.Guide.write({ section = texts.guide_buffs, intro = texts.guide_buffs_intro, steps = {
        { words = texts.guide_buffs_on, command = FIND_MINERALS },
        { words = texts.guide_buffs_off, command = FIND_MINERALS },
        { words = texts.guide_buffs_weapon, command = "/dump GetWeaponEnchantInfo()" },
    } })
end

write_guide()
