-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's sort head (K0655, K1136): the head of one column of a list - its word in the caption face, quiet, and a small arrow -, a click sorting the list by its key, ascending, a second click descending; the chosen head in the label ink with its arrow, up or down. After a second under the mouse it tells what its column means in the game's tooltip (plan.tip, else the text head_tip_ and its key). Its plan when made: list, words, key, tip; update lays it, its word at the left or, told right, at the right. The list keeps what it is sorted by; the head sets it and tells the list (list.on_sort).

-- {K1136} {K0943} {K0655}

local VGA = LibVGA
VGA.SortHead = {}
local TIP_SECONDS = 1

local function update_head_looks(list)
    for _, head in ipairs(list.heads or {}) do
        local chosen = list.sort_key == head.key
        head.arrow:SetShown(chosen)
        head.arrow:SetTexture(VGA.MEDIA .. (list.sort_falling and "ChipDown" or "ChipUp"))
        local ink = chosen and VGA.COLOURS.label or VGA.COLOURS.quiet
        head.word:SetTextColor(ink[1], ink[2], ink[3], 1)
    end
end

local function render_sorted(head)
    local list = head.list
    if list.sort_key == head.key then
        list.sort_falling = not list.sort_falling
    else
        list.sort_key, list.sort_falling = head.key, false
    end
    update_head_looks(list)
    if list.on_sort then list.on_sort(list) end
end

local function render_head_tip(head)
    head.waiting = nil
    GameTooltip:SetOwner(head, "ANCHOR_BOTTOM")
    GameTooltip:SetText(head.word:GetText(), 1, 1, 1)
    GameTooltip:AddLine(head.tip, nil, nil, nil, true)
    GameTooltip:Show()
end

local function update_head_entered(head)
    if not head.tip then return end
    head.waiting = C_Timer.NewTimer(TIP_SECONDS, function() render_head_tip(head) end)
end

local function update_head_left(head)
    if head.waiting then head.waiting:Cancel() end
    head.waiting = nil
    if GameTooltip:GetOwner() == head then GameTooltip:Hide() end
end

local function update_laid(head)
    local right = head.right
    local mark, gap = math.ceil(VGA.Scale.read_size(-3)), VGA.Scale.read_size(-6)
    head.word:SetFontObject(VGA.Face.read_font("caption"))
    head.word:ClearAllPoints()
    head.arrow:ClearAllPoints()
    head.arrow:SetSize(mark, mark)
    if right then
        head.word:SetPoint("RIGHT")
        head.arrow:SetPoint("RIGHT", head.word, "LEFT", -gap, 0)
    else
        head.word:SetPoint("LEFT")
        head.arrow:SetPoint("LEFT", head.word, "RIGHT", gap, 0)
    end
    head:SetSize(math.ceil(head.word:GetStringWidth()) + gap + mark, math.ceil(head.word:GetStringHeight()) + 2)
    update_head_looks(head.list)
end

local function update_right(head, right)
    head.right = right
end

VGA.SortHead.PLAN = {
    { "list", "table" },
    { "words", "string" },
    { "key", "string" },
    { "tip", "string" },
    { "right", "boolean", update_right },
}


function VGA.SortHead.create(parent, plan)
    local head, list = CreateFrame("Button", nil, parent), plan.list
    head.list, head.key = list, plan.key
    head.tip = plan.tip or VGA.TEXTS["head_tip_" .. plan.key]
    head:SetScript("OnEnter", update_head_entered)
    head:SetScript("OnLeave", update_head_left)
    head.word = VGA.Text.create(head, { kind = "caption", colour = VGA.COLOURS.quiet, words = plan.words })
    head.arrow = head:CreateTexture(nil, "ARTWORK")
    head:SetScript("OnClick", render_sorted)
    list.heads = list.heads or {}
    list.heads[#list.heads + 1] = head
    return head
end

function VGA.SortHead.update(head, plan)
    VGA.Plan.update(head, plan, VGA.SortHead.PLAN)
    update_laid(head)
end
