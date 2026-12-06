-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's guide step, one step of the tester's guide as the accepted draft draws it (manual/view/vga-tester-guide.html A, K1242): its number in gold at the left, its words beside it, broken over up to four lines, and beneath the words, where the step names one, its command in LibVGA's copy field (VGA.CopyField, K1244) in the input skin, in the body face, 6 draft pixels above and below its words and 10 at its sides, at least 34 high - a click marks the whole command, Ctrl+C copies it, typing changes nothing. One task: show one step and its command. VGA.GuideStep.read_height gives the height it took, so its guide lays the next beneath it.

-- {K1244} {K1242}

local VGA = LibVGA
VGA.GuideStep = {}
local colours = VGA.COLOURS
local NUMBER = 18
local GAP = 8
local BELOW = 6
local LINES = 4
local PAD = { 6, 10 }
local LEAST = 34

function VGA.GuideStep.create(parent)
    local step = CreateFrame("Frame", nil, parent)
    step.number = VGA.Text.create(step, { kind = "small", colour = colours.gold, across = "LEFT" })
    step.words = VGA.Text.create(step, { kind = "small", colour = colours.ink, across = "LEFT", lines = LINES })
    step.command = VGA.CopyField.create(step, { kind = "body", skin = true, pad = PAD, whole = true })
    step.grid = VGA.Grid.create(step, { columns = { NUMBER, "rest" }, gap = GAP, row = 0, row_gap = BELOW, y = "top" })
    return step
end

VGA.GuideStep.PLAN = {
    { "number", "number" },
    { "words", "string" },
    { "command", "string|false" },
    { "width", "number" },
}

local function update_laid(step)
    local kept = step.plan
    local inner = math.max(kept.width - VGA.Scale.read_draft_size(NUMBER + GAP), 1)
    local command = kept.command or false
    VGA.Text.update(step.number, { words = tostring(kept.number or "") })
    VGA.Text.update(step.words, { words = kept.words or "", width = inner })
    step.command:SetShown(command ~= false)
    local rows = { { step.number, step.words } }
    if command then
        VGA.CopyField.update(step.command, { words = command, width = inner, least = VGA.Scale.read_draft_size(LEAST) })
        rows[2] = { [2] = step.command }
    end
    VGA.Grid.update(step.grid, { rows = rows, width = kept.width, start = 0 })
    local _, height = VGA.Grid.read_size(step.grid)
    step.height = height
    step:SetSize(kept.width, height)
end

function VGA.GuideStep.update(step, plan)
    VGA.Plan.update_kept(step, plan, VGA.GuideStep.PLAN)
    if step.plan.width then update_laid(step) end
end

function VGA.GuideStep.read_height(step)
    return step.height or 0
end
