-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's row actions, a meta-object made on the owner's word of 6 December 2026 (K1221, »Baustein in LibVGA«) as manual/view/vga-auction-sellflow.html D-F draws them: small picture buttons at a row's right edge, each turning one state of its row's item - the sell list's star making it a favourite, its eye hiding it from the list. Every button stands in its row at all times, unseen at rest, so nothing moves when it shows (rule 29); it shows while the mouse is over its row, and stays shown while its state is on - the full star, the struck eye -, in LibVGA's ink, the others in the label's ink, the one under the mouse lighter. Each button names in its tooltip what a click does, in the words its user gives for off and on, and a click on it turns its state and tells its user, never choosing the row. VGA.ItemRow makes them for a row asked for actions (plan.actions) and lays them at its right edge.

-- {K1221}

local VGA = LibVGA
VGA.RowActions = {}
local colours = VGA.COLOURS
local SIZE = 16
local GAP = 8

local function update_look(set)
    for index, button in ipairs(set.buttons) do
        local on = set.states[index] == true
        local ink = (on or button.hovered) and colours.ink or colours.label
        button.picture:SetTexture(VGA.MEDIA .. set.actions[index].pictures[on and 2 or 1])
        button.picture:SetVertexColor(ink[1], ink[2], ink[3], 1)
        button:SetAlpha((set.over or on) and 1 or 0)
    end
end

local function update_over(set)
    set.over = set.entered == true
    update_look(set)
end

local function render_tip(button)
    local set = button.set
    local tips = set.actions[button.index].tips
    GameTooltip:SetOwner(button, "ANCHOR_TOP")
    GameTooltip:SetText(set.states[button.index] == true and tips[2] or tips[1])
    GameTooltip:Show()
end

local function render_entered(button)
    button.hovered, button.set.entered = true, true
    update_over(button.set)
    render_tip(button)
end

local function render_left(button)
    button.hovered, button.set.entered = nil, false
    update_over(button.set)
    GameTooltip:Hide()
end

local function render_turned(button)
    local set, index = button.set, button.index
    set.states[index] = set.states[index] ~= true
    update_look(set)
    render_tip(button)
    local action = set.actions[index]
    if action.on_change then action.on_change(set.row, index, set.states[index]) end
end

function VGA.RowActions.update_hovered(set, over)
    set.entered = over
    update_over(set)
end

function VGA.RowActions.create(row, plan)
    local set = CreateFrame("Frame", nil, row)
    set.row, set.actions, set.states, set.buttons = row, plan.actions, {}, {}
    for index in ipairs(plan.actions) do
        local button = VGA.IconButton.create(set, { picture = plan.actions[index].pictures[1], on_click = render_turned, on_enter = render_entered, on_leave = render_left })
        button.set, button.index = set, index
        set.buttons[index] = button
    end
    update_look(set)
    return set
end

VGA.RowActions.PLAN = {
    { "actions", "table" },
    { "states", "table" },
}

function VGA.RowActions.update(set, plan)
    VGA.Plan.update_kept(set, plan, VGA.RowActions.PLAN)
    for index in ipairs(set.actions) do set.states[index] = set.plan.states and set.plan.states[index] == true end
    local size, gap = VGA.Scale.read_draft_size(SIZE), VGA.Scale.read_draft_size(GAP)
    set:SetSize(VGA.RowActions.read_width(#set.actions), size)
    for index, button in ipairs(set.buttons) do
        button:SetSize(size, size)
        VGA.IconButton.update(button, { size = size })
        button:ClearAllPoints()
        button:SetPoint("LEFT", set, "LEFT", (index - 1) * (size + gap), 0)
    end
    update_over(set)
end

function VGA.RowActions.read_width(count)
    local size, gap = VGA.Scale.read_draft_size(SIZE), VGA.Scale.read_draft_size(GAP)
    return count * size + math.max(0, count - 1) * gap
end
