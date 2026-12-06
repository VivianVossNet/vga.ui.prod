-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's offer row, a meta-object (K0860) made once for every list of offers at the auction house (K1221), as the accepted draft draws the offers on Verkaufen (manual/view/vga-auctions.html »Seite Verkaufen« .offers .r) and the price steps on Kaufen (manual/view/vga-auction-guard.html »Funktion 3«): LibVGA's chip at the left, 86 draft pixels, the quantity in the small figures, a gold word beside it where the plan names one (»Deins«), and the price each in our coins at the right, in a row 30 draft pixels high with 12 at either side. Where the plan names a level (plan.level, false for none), the row is laid as the open result's offer lines are - the quantity and the item level each in a column of 60 draft pixels, ten between the columns, so the lines of one list stand aligned - and the item level stands between the quantity and the word, in the small figures in the label's grey, as Kaufen's open result draws it for equipment (manual/view/vga-auction-open.html C, K1225); without it nothing moves. Every row carries its fine gold ring, unseen at rest and gold where the plan calls it chosen (family rule 29, plan.chosen), and a line only partly taken shows its quantity in gold (plan.part, »6 von 80«, manual/view/vga-auction-open-buy.html F2). Its owner fills it by a plan; the chips of a list are made one width by their owner (VGA.Chip.update_widths on row.chip).

-- {K1225} {K1221}

local VGA = LibVGA
VGA.OfferRow = {}
local colours = VGA.COLOURS
local CHIP = 86
local ROW = 30
local FIGURE = 60
local APART = 10

function VGA.OfferRow.create(parent)
    local row = CreateFrame("Frame", nil, parent)
    row.grid = VGA.Grid.create(row, { columns = { CHIP, "auto", "auto", "rest", "auto" }, gaps = { 0, 8, 0, 0 }, padding = { 0, 12, 0, 12 }, row = ROW, x = { "left", "left", "left", "left", "right" } })
    row.ring = VGA.Ring.create(row, { layer = "OVERLAY", level = 0 })
    row.chip = VGA.Chip.create(row)
    row.quantity = VGA.Text.create(row, { kind = "figures_small", colour = colours.ink })
    row.level = VGA.Text.create(row, { kind = "figures_small", colour = colours.label })
    row.own = VGA.Text.create(row, { kind = "caption", colour = colours.gold })
    row.money = VGA.Money.create(row, { colour = colours.ink, kind = "small" })
    return row
end

VGA.OfferRow.PLAN = {
    { "chip", "table" },
    { "quantity", "any" },
    { "own", "string|false" },
    { "copper", "number" },
    { "width", "number|false" },
    { "level", "number|string|false" },
    { "chosen", "boolean" },
    { "part", "boolean" },
}

function VGA.OfferRow.update(row, plan)
    VGA.Plan.update_kept(row, plan, VGA.OfferRow.PLAN)
    local kept = row.plan
    local chip = kept.chip or {}
    VGA.Chip.update(row.chip, { kind = chip.kind or "grey", arrow = chip.arrow or false, figure = chip.figure or "" })
    local ink = kept.part and colours.gold or colours.ink
    row.quantity:SetText(kept.quantity or "")
    row.quantity:SetTextColor(ink[1], ink[2], ink[3], 1)
    local level = kept.level ~= nil and kept.level ~= false
    row.level:SetText(level and tostring(kept.level) or "")
    row.level:SetShown(level)
    row.own:SetText(kept.own or "")
    row.own:SetShown(kept.own ~= nil and kept.own ~= false)
    VGA.Money.update(row.money, { copper = kept.copper or 0 })
    VGA.Ring.update(row.ring, { thickness = 1, colour = colours.gold, alpha = kept.chosen and 1 or 0, rounding = false })
    if kept.level == nil then
        VGA.Grid.update(row.grid, { rows = { { row.chip, row.quantity, row.own, nil, row.money } }, width = kept.width or false, start = 0 })
        return
    end
    VGA.Grid.update(row.grid, { columns = { CHIP, FIGURE, FIGURE, "rest", "auto" }, gaps = { APART, APART, APART, APART }, rows = { { row.chip, row.quantity, level and row.level or nil, row.own, row.money } }, width = kept.width or false, start = 0 })
end
