-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's list heading (K1250), a heading standing as one row of a list among its items - the sell list's »Favoriten« and »Weitere« (K1221 function 6) -, taken out of the item row, which carries an item only: its words in small capitals in the caption face and the quiet colour, as a section heads its rows (VGA.Section), on one line, at the row's foot four draft pixels up, in from the left by what its owner names. It takes no click. LibVGA's list lays it in the place of a row whose item is a heading (VGA.List, plan field heading). One task: head the items that follow it.

-- {K1250}

local VGA = LibVGA
VGA.ListHeading = {}
local colours = VGA.COLOURS
local FOOT = 4

VGA.ListHeading.PLAN = {
    { "words", "string" },
    { "left", "number" },
    { "width", "number" },
    { "height", "number" },
}

function VGA.ListHeading.create(parent)
    local heading = CreateFrame("Frame", nil, parent)
    heading.words = VGA.Text.create(heading, { kind = "caption", colour = colours.quiet, across = "LEFT", lines = 1 })
    return heading
end

local function update_laid(heading)
    local kept = heading.plan
    if not (kept.width and kept.height) then return end
    heading:SetSize(kept.width, kept.height)
    VGA.Text.update(heading.words, { kind = "caption", words = VGA.Text.read_capitals(kept.words or ""), width = math.max(kept.width - (kept.left or 0), 1) })
    heading.words:ClearAllPoints()
    heading.words:SetPoint("BOTTOMLEFT", heading, "BOTTOMLEFT", kept.left or 0, VGA.Scale.read_draft_size(FOOT))
end

function VGA.ListHeading.update(heading, plan)
    VGA.Plan.update_kept(heading, plan, VGA.ListHeading.PLAN)
    update_laid(heading)
end
