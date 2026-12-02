-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's search bar, an object fed by parameters (K0873, K0860), as the accepted draft draws the tools above the lists of the trainer and the merchant (manual/view/vga-npc-windows.html, K0836): LibVGA's search field, its magnifier at its left and its clearing cross at its right (VGA.Input.create), at the bar's left, LibVGA's segmented choice flush right (VGA.Choice.create), laid side by side on one row by a grid of their own. Its owner feeds it a plan once - { hint, labels, chosen, on_search = what a typed word does, on_choose = what a choice does, gap = the draft pixels between the field and the choice, share = the part of the width the field takes where it is not the rest, y = how the two stand on their row, »middle« unless named } -; at each laying it gets its width and takes the height of its taller part. Its owner reads the word typed in bar.input and the choice in bar.choice. One task: lay a search field beside its choice.

-- {K1198} {K1125} {K0873} {K0860} {K0836}

local VGA = LibVGA
VGA.SearchBar = {}
local MOST = 40

function VGA.SearchBar.create(parent, plan)
    local bar = CreateFrame("Frame", nil, parent)
    bar.plan = plan
    bar.input = VGA.Input.create(bar, { hint = plan.hint, picture = "Search", clear = true, most = MOST, on_change = plan.on_search })
    bar.choice = VGA.Choice.create(bar, { labels = plan.labels, chosen = plan.chosen or 1, on_choose = plan.on_choose })
    bar.grid = VGA.Grid.create(bar, { columns = { "rest", "auto" }, gap = plan.gap, row = 0, y = plan.y })
    return bar
end

local function read_field_width(bar, width)
    local plan = bar.plan
    if plan.share then return math.floor(width * plan.share) end
    return width - VGA.Choice.read_width(bar.choice) - VGA.Grid.read_length(plan.gap)
end

local function update_width(bar, width)
    VGA.Choice.update(bar.choice)
    VGA.Input.update(bar.input, { width = read_field_width(bar, width) })
    VGA.Grid.update(bar.grid, { rows = { { bar.input, bar.choice } }, width = width or false, start = 0 })
    local _, height = VGA.Grid.read_size(bar.grid)
    bar:SetSize(width, height)
end

VGA.SearchBar.PLAN = {
    { "hint", "string" },
    { "labels", "table" },
    { "chosen", "number" },
    { "on_search", "function" },
    { "on_choose", "function" },
    { "gap", "any" },
    { "share", "number" },
    { "y", "string" },
    { "width", "number", update_width },
}

function VGA.SearchBar.update(bar, plan)
    VGA.Plan.update(bar, plan, VGA.SearchBar.PLAN)
end
