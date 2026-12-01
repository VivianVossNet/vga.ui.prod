-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's ledger page, a meta-object (K0870, K0860) as the accepted draft draws the auction's pages Verlauf, Meine Auktionen and Depot (manual/view/vga-auctions.html): on its parent, stacked fourteen draft pixels apart, its areas objects of their own - LibVGA's figure strip on top (VGA.FigureStrip.create, K0869), LibVGA's item table beneath (VGA.ItemTable.create, K0862) - and under the table a quiet note, four draft pixels in and six below it. Its owner feeds it a plan once - { strip = the figure strip's plan, table = the item table's plan, note = its words } -, fills the strip's values, and at each laying gives it the items, the width, the room it has and whatever of its own stands between the strip and the table, each laid by its owner beforehand; the table takes the room the strip, those between, the gaps and forty draft pixels for the note leave, at least its head and three rows. One task: lay a ledger page.

-- {K1163} {K1146} {K1136} {K0870} {K0869} {K0862} {K0860}

local VGA = LibVGA
VGA.LedgerPage = {}
local colours = VGA.COLOURS
local GAP = 14
local NOTE = 40
local HEAD = 28
local ROW = 40
local LEAST_ROWS = 3
local NOTE_IN = 4
local NOTE_BELOW = 6

VGA.LedgerPage.PLAN = {
    { "strip", "table" },
    { "table", "table" },
    { "note", "string" },
    { "items", "table" },
    { "width", "number" },
    { "room", "number" },
    { "between", "table" },
}

function VGA.LedgerPage.create(parent, plan)
    local ledger = { plan = plan }
    ledger.strip = VGA.FigureStrip.create(parent, plan.strip)
    ledger.table = VGA.ItemTable.create(parent, plan.table)
    ledger.stack = VGA.Grid.create(parent, { columns = { "rest" }, row = 0, row_gap = GAP, y = "top" })
    ledger.note = VGA.Text.create(parent, { kind = "small", colour = colours.quiet })
    ledger.note:SetJustifyH("LEFT")
    ledger.note:SetText(plan.note or "")
    return ledger
end

local function update_note(ledger, width)
    local note = ledger.note
    note:SetFontObject(VGA.Face.read_font("small"))
    note:ClearAllPoints()
    note:SetPoint("TOPLEFT", ledger.table, "BOTTOMLEFT", VGA.Scale.read_draft_size(NOTE_IN), -VGA.Scale.read_draft_size(NOTE_BELOW))
    note:SetWidth(width - VGA.Scale.read_draft_size(2 * NOTE_IN))
end

function VGA.LedgerPage.update(ledger, plan)
    VGA.Plan.update_kept(ledger, plan, VGA.LedgerPage.PLAN)
    local items, width, room, between = ledger.plan.items, ledger.plan.width, ledger.plan.room, ledger.plan.between
    local gap = VGA.Scale.read_draft_size(GAP)
    VGA.FigureStrip.update(ledger.strip, { width = width })
    local top, rows = VGA.FigureStrip.read_height() + gap, { { ledger.strip } }
    for _, frame in ipairs(between or {}) do
        top = top + frame:GetHeight() + gap
        rows[#rows + 1] = { frame }
    end
    local least = VGA.Scale.read_draft_size(HEAD) + LEAST_ROWS * VGA.Scale.read_draft_size(ROW)
    VGA.ItemTable.update(ledger.table, { items = items, width = width, height = math.max(room - top - VGA.Scale.read_draft_size(NOTE), least) })
    rows[#rows + 1] = { ledger.table }
    VGA.Grid.update(ledger.stack, { rows = rows, width = width or false, start = 0 })
    update_note(ledger, width)
end
