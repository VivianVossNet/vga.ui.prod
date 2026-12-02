-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's list dialog, a meta-object (K0871, K0860) as the accepted draft draws the trainer and the flight master (manual/view/vga-npc-windows.html, K0836): LibVGA's dialog of a fixed size with its foot's buttons and a status line carrying the player's gold, its body one area of its own - LibVGA's list page (VGA.ListPage.create), fourteen draft pixels in from the body's edges, its tools beside one another ten apart and ten above the table. Its owner feeds it a plan once - { title, buttons, width, height in draft pixels, table = the item table's plan, tools = { create, update } where it has tools, as the list page takes them } - and at each laying the items and the foot's note; the table takes what the frame, the padding and, where there are tools, their row leave. One task: lay a list dialog. An object of its own since K1136: VGA.ListWindow.create(plan) with the name in the plan, VGA.ListWindow.update(window, plan) with items, note and badge.

-- {K1198} {K1138} {K1136} {K0871} {K0860} {K0836}

local VGA = LibVGA
VGA.ListWindow = {}
local SIDE = 14
local GAP = 10
local LEAVE_BARE = 28
local LEAVE_TOOLS = 76

VGA.ListWindow.PLAN = {
    { "name", "string" },
    { "title", "string" },
    { "buttons", "table" },
    { "width", "number" },
    { "height", "number" },
    { "table", "table" },
    { "tools", "table" },
    { "items", "table" },
    { "note", "string" },
    { "badge", "table|false" },
}

function VGA.ListWindow.create(plan)
    local dialog = VGA.Window.create({ name = plan.name, title = plan.title, status = true, buttons = plan.buttons })
    dialog.plan, dialog.vga_listwindow = plan, {}
    local grid = { columns = { "rest" }, padding = { SIDE, SIDE, SIDE, SIDE }, row = 0, row_gap = GAP, y = "top" }
    local tools = plan.tools and { grid = { columns = { "rest", "auto" }, gap = GAP, row = 0 }, create = plan.tools.create, update = plan.tools.update }
    dialog.listing = VGA.ListPage.create(dialog.body, { table = plan.table, grid = grid, leave = { tools and LEAVE_TOOLS or LEAVE_BARE }, tools = tools })
    return dialog
end

function VGA.ListWindow.read_width(dialog)
    return dialog.plan.width
end

function VGA.ListWindow.update(dialog, plan)
    VGA.Plan.update_kept(dialog.vga_listwindow, plan, VGA.ListWindow.PLAN)
    local made, kept = dialog.plan, dialog.vga_listwindow.plan
    local items, note, badge = kept.items, kept.note, kept.badge
    if not items then return end
    made.width = kept.width or made.width
    local width, height = VGA.Scale.read_draft_size(made.width), VGA.Scale.read_draft_size(made.height)
    VGA.Window.update(dialog)
    VGA.ListPage.update(dialog.listing, { items = items, width = width - 2 * VGA.Scale.read_size(-4), room = height - VGA.Window.read_frame_height(dialog) })
    VGA.Window.update(dialog, { note = note or "", badge = badge or false, status_note = VGA.TEXTS.gold_label, status_money = GetMoney and GetMoney() or 0 })
    dialog:SetSize(width, height)
end
