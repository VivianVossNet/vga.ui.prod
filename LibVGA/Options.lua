-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's options, the area beneath the talk's line where the player acts, as the accepted draft draws .answers (manual/view/vga-npc-chat.html, K0840, K0859): LibVGA's section (VGA.Section.create, K0873) - a small heading in capitals, and beneath it either the answers - LibVGA's item rows on a group, each with its sign, a long one wrapping onto at most two lines, its row growing with it (K0866, K0867), a click choosing it - or a card its owner gives, fourteen draft pixels in from either side of the area, which spans its owner's whole width (K0861). Its owner feeds it a plan: { heading, answers } or { heading, card = { frame, lay } }; no plan hides it. One task: lay the options; what a choice does is its owner's (K0860).

-- {K1198} {K1163} {K1137} {K1136} {K0873} {K0867} {K0866} {K0861} {K0860} {K0859} {K0840}

local VGA = LibVGA
VGA.Options = {}
local ROW = 32
local PAD = 4
local GAP = 6
local SIDE = 14
local LINES = 2

VGA.Options.PLAN = {
    { "on_choose", "function" },
    { "width", "number" },
    { "heading", "string|false" },
    { "card", "table|false" },
    { "answers", "table|false" },
}

function VGA.Options.create(parent, plan)
    local options = VGA.Section.create(parent, { gap = GAP, padding = { 0, SIDE, 0, SIDE } })
    options.rows, options.on_choose = {}, plan.on_choose
    options.answers = VGA.Group.create(options)
    options.answers_grid = VGA.Grid.create(options.answers, { columns = { "rest" }, padding = { PAD, PAD, PAD, PAD }, row = 0, y = "top" })
    return options
end

local function render_chosen(row)
    local options = row:GetParent():GetParent()
    if row.answer and options.on_choose then options.on_choose(options, row.answer) end
end

local function read_row(options, index)
    options.rows[index] = options.rows[index] or VGA.ItemRow.create(options.answers, { choosable = true, on_click = render_chosen })
    return options.rows[index]
end

local function update_rows_hidden(options, from)
    for index = from, #options.rows do options.rows[index]:Hide() end
end

local function update_answers(options, answers, width)
    local pad, row_height, laid, total = VGA.Scale.read_draft_size(PAD), VGA.Scale.read_draft_size(ROW), {}, 0
    for index, answer in ipairs(answers) do
        local row = read_row(options, index)
        row.answer = answer
        row:SetSize(width - 2 * pad, row_height)
        VGA.ItemRow.update(row, { item = { icon = VGA.MEDIA .. answer.icon, name = answer.name, quality = 1, tag = answer.tag, lines = LINES }, left = VGA.Scale.read_size(-2), right = width - 2 * pad })
        row:SetHeight(VGA.ItemRow.read_height(row, row_height))
        total = total + row:GetHeight()
        VGA.ItemRow.update(row, { chosen = false })
        row:Show()
        laid[index] = { row }
    end
    update_rows_hidden(options, #answers + 1)
    if #answers == 0 then return nil end
    VGA.Grid.update(options.answers_grid, { rows = laid, width = width or false, start = 0 })
    options.answers:SetSize(width, 2 * pad + total)
    VGA.Group.update(options.answers)
    options.answers:Show()
    return options.answers
end

local function update_card(options, card, width)
    options.answers:Hide()
    update_rows_hidden(options, 1)
    card.frame:SetParent(options)
    card.lay(card.frame, width)
    card.frame:Show()
    return card.frame
end

local function update_card_gone(options, kept)
    if options.card and options.card ~= kept then options.card:Hide() end
    options.card = kept
end

function VGA.Options.read_height(options)
    return options:IsShown() and options:GetHeight() or 0
end

function VGA.Options.update(options, plan)
    VGA.Plan.update_kept(options, plan, VGA.Options.PLAN)
    local kept = options.plan
    local width = kept.width
    local inner = width - 2 * VGA.Scale.read_draft_size(SIDE)
    update_card_gone(options, kept.card and kept.card.frame)
    local part = kept.card and update_card(options, kept.card, inner) or kept.answers and update_answers(options, kept.answers, inner)
    if not part then return options:Hide() end
    VGA.Section.update(options, { heading = kept.heading or false, rows = { { part } }, width = width })
end
