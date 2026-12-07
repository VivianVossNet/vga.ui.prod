-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: vga.ui's current tester's guide (K1240, K1242): what a tester holding a key is asked to measure in the game, written into LibVGA's guide, which the settings open under »Allgemein«. One guide at a time, changed with each open question. Now: smelting missing on the work bar (K1271) - every profession's GetProfessionInfo, mining's spell book items (skill line 186) from its offset to one beyond its count, by slot its name, spell and whether passive, since every profession's whole items overran the chat, where the spell book keeps smelting (2656), and what the work bar's twelve keys hold; each a /dump of one line, no longer than the chat takes. Before: the minimap blank in a starting area (K1263), cured by K1264.

-- {K1271} {K1263} {K1242} {K1240}

local VGA = LibVGA
local PROFESSIONS = '/dump (function() local t={} for _,i in pairs({GetProfessions()}) do t[#t+1]={GetProfessionInfo(i)} end return t end)()'
local BOOK = "/dump (function() local t={} for _,i in next,{GetProfessions()} do local _,_,_,_,c,o,l=GetProfessionInfo(i) if l==186 then for s=o+1,o+c+1 do e=C_SpellBook.GetSpellBookItemInfo(s,0) t[s]=e and {e.name,e.spellID,e.isPassive} end end end return t end)()"
local SMELTING = '/dump C_Spell.GetSpellName(2656), C_SpellBook.FindSpellBookSlotForSpell(2656,true,true,true,true)'
local KEYS = '/dump (function() local t={} for i=1,12 do local k=_G["VGAProfessionKey"..i] t[i]=k and {k:IsShown(),k:GetAttribute("spell")} end return t end)()'

local function write_guide()
    local texts = VGA.TEXTS
    VGA.Guide.write({ section = texts.guide_work, intro = texts.guide_work_intro, steps = {
        { words = texts.guide_work_where, command = PROFESSIONS },
        { words = texts.guide_work_book, command = BOOK },
        { words = texts.guide_work_smelting, command = SMELTING },
        { words = texts.guide_work_keys, command = KEYS },
    } })
end

write_guide()
