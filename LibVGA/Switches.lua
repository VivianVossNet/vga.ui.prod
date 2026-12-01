-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: The game's settings an element switches while it runs: each player's own value kept once under the element's key before it is changed, a setting this game does not know left alone, and every one restored when the game logs out.

-- {K1159} {K1158} {K1154} {K0350} {K0373}

local VGA = LibVGA
VGA.GameSettings = {}
VGA.GameSettings.PLAN = {
    { "key", "string" },
    { "values", "table" },
}

function VGA.GameSettings.read_kept(key)
    return VGA.Settings.read_store(key)
end

function VGA.GameSettings.update(plan)
    local key, values = plan.key, plan.values
    local kept = VGA.Settings.read_store(key)
    for name, value in pairs(values) do
        local own = GetCVar(name)
        if own ~= nil then
            if kept[name] == nil then VGA.Settings.write_store(key, name, own) end
            SetCVar(name, value)
        end
    end
end

function VGA.GameSettings.update_back(plan)
    local key = plan.key
    for name, own in pairs(VGA.Settings.read_store(key)) do
        SetCVar(name, own)
    end
    VGA.Settings.delete_store(key)
end
