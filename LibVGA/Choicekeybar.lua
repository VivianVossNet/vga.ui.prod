-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's choice key bar (K1255), a meta-object made once on the owner's word: LibVGA's minibar of protected keys of our own - LibVGA's cells, secure action buttons named after the bar -, any of which may offer choices by LibVGA's choice bar (K1254), opening from the bar's side: upwards while the bar lies, to the right while it stands upright. The maker owns the bar, its keys - more made on need, out of a fight (read_key) - and their choices; only the keys named offering offer choices, all where none is named, none in the totem bar side by side (K1257); its owner fills each key - what it shows, what it does -, names the keys shown, gives the choices of a key and hears a choice, and places the bar. The shaman's totem bar (vga.ui/Totembar.lua, K1252). One task: hold a bar of keys that offer choices.

-- {K1257} {K1255}

local VGA = LibVGA
VGA.ChoiceKeyBar = {}
local SIDEWAYS = { up = true, down = true }

VGA.ChoiceKeyBar.PLAN = {
    { "name", "string" },
    { "template", "string" },
    { "key", "string" },
    { "count", "number" },
    { "read_choices", "function" },
    { "on_choose", "function" },
    { "shown", "table" },
    { "size", "number" },
    { "gap", "number" },
    { "direction", "string" },
    { "apart", "number" },
    { "apart_last", "number" },
    { "apart_at", "table" },
    { "offering", "table" },
}

function VGA.ChoiceKeyBar.read_key(bar, index)
    local key = bar.keys[index]
    if key or InCombatLockdown() then return key end
    key = VGA.Cell.create(bar, { kind = "key", name = bar:GetName() .. "Key" .. index, template = "SecureActionButtonTemplate" })
    key:RegisterForClicks("AnyUp", "AnyDown")
    key:Hide()
    bar.keys[index] = key
    return key
end

function VGA.ChoiceKeyBar.create(plan)
    local bar = VGA.Minibar.create({ name = plan.name, template = plan.template, key = plan.key })
    bar.vga_choicekeybar = {}
    for index = 1, plan.count do VGA.ChoiceKeyBar.read_key(bar, index) end
    bar.choices = VGA.ChoiceBar.create({ name = plan.name .. "Choices", read_choices = plan.read_choices, on_choose = plan.on_choose })
    return bar
end

local function update_laid(bar)
    local kept = bar.vga_choicekeybar.plan
    local shown, showing = kept.shown or {}, {}
    for _, key in ipairs(shown) do showing[key] = true end
    for _, key in ipairs(bar.keys) do
        key:SetShown(showing[key] or false)
        VGA.Cell.update(key, { size = kept.size })
    end
    VGA.Minibar.update(bar, { keys = shown, count = #shown, size = kept.size, gap = kept.gap, direction = kept.direction, apart = kept.apart or 1, apart_last = kept.apart_last or 1, apart_at = kept.apart_at or {} })
    VGA.ChoiceBar.update(bar.choices, { keys = kept.offering or bar.keys, size = kept.size, gap = kept.gap, way = SIDEWAYS[kept.direction] and "right" or "up" })
end

function VGA.ChoiceKeyBar.update(bar, plan)
    VGA.Plan.update_kept(bar.vga_choicekeybar, plan, VGA.ChoiceKeyBar.PLAN)
    update_laid(bar)
end
