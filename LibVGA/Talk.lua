-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's talk, a meta-object (K0860) as the accepted draft draws the talk with a figure (manual/view/vga-npc-chat.html, K0840): LibVGA's dialog of a fixed size, its two areas objects of their own - the chat above (VGA.Conversation.create), a hairline across the whole dialog between them (K0861), the options beneath it (VGA.Options.create: the answers or a card, K0859) - and the dialog's foot with a plain and a gold button. The chat fills what the options and the foot leave, and the options come only once the chat has said everything (K0844). Its owner feeds it a plan at each laying - { options = { heading, answers | card }, foot = { plain, gold, ready, note } } -; what is said and chosen is its owner's. One task: lay the talk.

-- {K1198} {K1165} {K1163} {K1152} {K1151} {K1136} {K0861} {K0860} {K0859} {K0844} {K0840}

local VGA = LibVGA
VGA.Talk = {}
local GAP = 6
local SIDE = 14

local function update_cleared(talk, cleared)
    VGA.Conversation.update(talk.conversation, { cleared = cleared })
end

local function update_paced(talk, paced)
    VGA.Conversation.update(talk.conversation, { paced = paced })
end

VGA.Talk.PLAN = {
    { "name", "string" },
    { "width", "number" },
    { "height", "number" },
    { "buttons", "table" },
    { "on_choose", "function" },
    { "options", "table|false" },
    { "foot", "table" },
    { "cleared", "boolean", update_cleared },
    { "paced", "boolean", update_paced },
}

function VGA.Talk.create(plan)
    local talk = VGA.Window.create({ name = plan.name, title = "", buttons = plan.buttons })
    talk.size = { plan.width, plan.height }
    talk.conversation = VGA.Conversation.create(talk.body)
    talk.options = VGA.Options.create(talk.body, { on_choose = plan.on_choose })
    talk.line = VGA.Hairline.create(talk.body)
    talk.grid = VGA.Grid.create(talk.body, { columns = { "rest" }, padding = { 0, SIDE, SIDE, 0 }, row = 0, row_gap = GAP, y = "top" })
    return talk
end

local function update_foot(talk, foot)
    local plain, gold = talk.foot.buttons[1], talk.foot.buttons[2]
    VGA.Button.update(plain, { words = foot.plain })
    gold:SetShown(foot.gold ~= nil)
    if foot.gold then
        VGA.Button.update(gold, { words = foot.gold })
        VGA.Button.update(gold, { enabled = (foot.ready ~= false) or false })
    end
    VGA.Window.update(talk, { note = foot.note or "" })
end

local function update_line(talk, shown, width)
    local line = talk.line
    line:SetShown(shown)
    if not shown then return end
    line:ClearAllPoints()
    line:SetPoint("BOTTOMLEFT", talk.options, "TOPLEFT", 0, VGA.Scale.read_whole_pixels(VGA.Scale.read_draft_size(GAP) / 2, talk))
    line:SetWidth(width)
end

local function update_laid(talk)
    local plan = talk.plan
    if not plan.foot then return end
    VGA.Window.update(talk)
    update_foot(talk, plan.foot)
    VGA.Window.update(talk)
    local width, height = VGA.Scale.read_draft_size(talk.size[1]), VGA.Scale.read_draft_size(talk.size[2])
    local outer = width - 2 * VGA.Scale.read_size(-4)
    local full = height - VGA.Window.read_frame_height(talk)
    VGA.Conversation.update(talk.conversation, { width = outer, room = full })
    local done = VGA.Conversation.read_done(talk.conversation)
    local given = done and plan.options or nil
    VGA.Options.update(talk.options, { width = outer, heading = given and given.heading or false, card = given and given.card or false, answers = given and (given.answers or {}) or false })
    local options = VGA.Options.read_height(talk.options)
    local rows = { { talk.conversation.scroll } }
    update_line(talk, options > 0, outer)
    if options > 0 then
        VGA.Conversation.update(talk.conversation, { width = outer, room = full - options - VGA.Scale.read_draft_size(GAP) })
        rows[2] = { talk.options }
    end
    VGA.Grid.update(talk.grid, { rows = rows, width = outer or false, start = 0 })
    talk:SetSize(width, height)
end

function VGA.Talk.update(talk, plan)
    VGA.Plan.update_kept(talk, plan, VGA.Talk.PLAN)
    VGA.Plan.update(talk, plan, VGA.Talk.PLAN)
    if not plan then update_laid(talk) end
end
