-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's modules (K0294, K1129): every part of the interface that lays itself - a bar, the tracker, the map, a window - makes itself known as a module, by a plan: its key, its update, and, where it has a page in the settings, its title, icon and tab. update lays one module, update_all makes the faces anew and lays every module, each guarded, so a fault in one never stops the others; a module made after the first laying of all is laid at once. read hands a module's plan to the settings, which build its page. A module has no parent, so create takes its plan alone.

-- {K1129} {K0294}

local VGA = LibVGA
VGA.Module = {}
VGA.Module.PLAN = {
    { "key", "string" },
    { "title", "string" },
    { "icon", "string" },
    { "update", "function" },
    { "tab", "function" },
}
local modules, ready = {}, false

function VGA.Module.create(plan)
    modules[plan.key] = plan
    if ready and plan.update then plan.update() end
end

function VGA.Module.read(key)
    return modules[key]
end

function VGA.Module.update(key)
    local module = modules[key]
    if module and module.update then VGA.Safely.update("update " .. key, module.update) end
end

function VGA.Module.update_all()
    ready = true
    VGA.Face.update()
    for key, module in pairs(modules) do
        if module.update then VGA.Safely.update("update " .. key, module.update) end
    end
end
