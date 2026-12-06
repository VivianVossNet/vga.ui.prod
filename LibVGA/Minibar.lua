-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's minibar, a meta-object (K0860, K1175): a row of keys without a gold corner and without a ground - the stance, pet, emote and work bars -, laid in one of four directions: to the right from its left end, to the left from its right end, upwards from its foot or downwards from its top, each key one gap from the last, the bar as long as its keys and one key thick. The first key may stand apart from the rest by some gaps more, as the work bar's bank key does, and the last one too, as the totem bar's recall key does (apart_last, K1254), and any key from the one before, as the totem bar side by side sets its elements apart (apart_at, K1257). VGA.Minibar.create(plan) makes the bar's frame - a name and a template where the bar is protected - and, where a key is named, its place under that key (VGA.Place), so that it can be moved and kept; VGA.Minibar.update(bar, plan) keeps what its plan names and lays the keys it was handed - all of them, though only the first count reckon for its length where a count is named, so that keys hidden for now keep their places; the keys themselves, their look, their size and what they do are their owner's. Laying a protected bar's keys is its owner's to keep out of a fight. One task: lay a row of keys in a direction.

-- {K1257} {K1254} {K1198} {K1175}

local VGA = LibVGA
VGA.Minibar = {}
VGA.Minibar.PLAN = {
    { "name", "string" },
    { "template", "string" },
    { "key", "string" },
    { "point", "string" },
    { "keys", "table" },
    { "count", "number" },
    { "size", "number" },
    { "gap", "number" },
    { "direction", "string" },
    { "apart", "number" },
    { "apart_last", "number" },
    { "apart_at", "table" },
}
local WAYS = {
    right = { "BOTTOMLEFT", 1, 0 },
    left = { "BOTTOMRIGHT", -1, 0 },
    up = { "BOTTOMLEFT", 0, 1 },
    down = { "TOPLEFT", 0, -1 },
}

function VGA.Minibar.create(plan)
    local bar = CreateFrame("Frame", plan.name, UIParent, plan.template)
    bar.keys, bar.vga_minibar = {}, {}
    if plan.key then VGA.Place.create(bar, { key = plan.key, point = plan.point or "BOTTOMLEFT", relative = UIParent, x = 0, y = 0 }) end
    return bar
end

local function read_apart(kept, index, last)
    local gaps = (kept.apart_at or {})[index] or 1
    if index == 2 then gaps = gaps + (kept.apart or 1) - 1 end
    if index == last and index > 1 then gaps = gaps + (kept.apart_last or 1) - 1 end
    return (gaps - 1) * kept.gap
end

local function read_extent(kept)
    local count = kept.count or #kept.keys
    if count == 0 then return 1 end
    local apart = 0
    for index = 2, count do apart = apart + read_apart(kept, index, count) end
    return count * kept.size + (count - 1) * kept.gap + apart
end

function VGA.Minibar.update(bar, plan)
    VGA.Plan.update_kept(bar.vga_minibar, plan, VGA.Minibar.PLAN)
    local kept = bar.vga_minibar.plan
    local way = WAYS[kept.direction] or WAYS.right
    local along, step = 0, kept.size + kept.gap
    local last = kept.count or #kept.keys
    for index, key in ipairs(kept.keys) do
        if index > 1 then along = along + step + read_apart(kept, index, last) end
        key:ClearAllPoints()
        key:SetPoint(way[1], bar, way[1], way[2] * along, way[3] * along)
    end
    local extent = read_extent(kept)
    bar.extent = extent
    if way[2] ~= 0 then bar:SetSize(extent, kept.size) else bar:SetSize(kept.size, extent) end
end

function VGA.Minibar.read_extent(bar)
    return bar.extent or 0
end
