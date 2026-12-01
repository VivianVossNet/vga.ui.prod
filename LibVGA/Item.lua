-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's knowledge of an item apart from any element that shows it (K0785, K1129): the one colour of a quality - the game's own for each, and LibVGA's brighter blue and violet for rare and epic, which the game's are too dim for on a dark ground -, each made once and kept, so every element that colours by quality takes the same table.

-- {K1129} {K0785}

local VGA = LibVGA
VGA.Item = {}
local BRIGHT = { [3] = { 0.31, 0.56, 0.91 }, [4] = { 0.69, 0.36, 0.91 } }
local kept = {}

local function create_colour(quality)
    local colour = ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[quality]
    return colour and { colour.r, colour.g, colour.b } or VGA.COLOURS.ink
end

function VGA.Item.read_quality_colour(quality)
    quality = quality or 1
    if BRIGHT[quality] then return BRIGHT[quality] end
    kept[quality] = kept[quality] or create_colour(quality)
    return kept[quality]
end
