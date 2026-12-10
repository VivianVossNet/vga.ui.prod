-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's slot page, a meta-object (K0860, K1017): the slots of one container laid as the game's bank lays a tab - so many to a row, rows beneath, all the same size and gap - in a frame of its own on a page; its owner makes the slots, whatever they are - the game's own item buttons for the bank at the bank (VGA.ContainerSlot.create), LibVGA's cells for the bank kept from the last visit (VGA.Cell.create) - and hands them over, the page lays them and gives back its size. Made by VGA.SlotPage.create(page, plan) - plan.columns, plan.cell and plan.gap in draft pixels -, laid by VGA.SlotPage.update(page, { cells = cells }), its width read by VGA.SlotPage.read_width(plan), the height of so many slots by VGA.SlotPage.read_height(plan, count) - for a page whose container is not yet there, the bank before its first tab (K1342). One task: lay a container's slots.

-- {K1342} {K1198} {K1143} {K1142} {K1017} {K0894}

local VGA = LibVGA
VGA.SlotPage = {}

local function read_columns(plan)
    local columns = {}
    for index = 1, plan.columns do columns[index] = plan.cell end
    return columns
end

local function read_rows(cells, columns)
    local rows = {}
    for index = 1, #cells do
        local row = math.floor((index - 1) / columns) + 1
        rows[row] = rows[row] or {}
        rows[row][#rows[row] + 1] = cells[index]
    end
    return rows
end

function VGA.SlotPage.read_width(plan)
    return plan.columns * VGA.Scale.read_draft_size(plan.cell + plan.gap) - VGA.Scale.read_draft_size(plan.gap)
end

function VGA.SlotPage.read_height(plan, count)
    local rows = math.ceil(count / plan.columns)
    if rows < 1 then return 0 end
    return rows * VGA.Scale.read_draft_size(plan.cell + plan.gap) - VGA.Scale.read_draft_size(plan.gap)
end

VGA.SlotPage.PLAN = {
    { "columns", "number" },
    { "cell", "number" },
    { "gap", "number" },
    { "cells", "table" },
}

function VGA.SlotPage.create(page, plan)
    page.slot_plan, page.vga_slotpage = plan, {}
    page.slots = CreateFrame("Frame", nil, page)
    page.slots_grid = VGA.Grid.create(page.slots, { columns = read_columns(plan), gap = plan.gap, row = plan.cell, row_gap = plan.gap, y = "top" })
    return page.slots
end

function VGA.SlotPage.update(page, plan)
    VGA.Plan.update_kept(page.vga_slotpage, plan, VGA.SlotPage.PLAN)
    local cells = page.vga_slotpage.plan.cells
    if not cells then return end
    local size = VGA.Scale.read_draft_size(page.slot_plan.cell)
    for _, cell in ipairs(cells) do
        cell:SetSize(size, size)
        cell:Show()
    end
    page.cells = cells
    VGA.Grid.update(page.slots_grid, { rows = read_rows(cells, page.slot_plan.columns), width = false, start = 0 })
    local _, height = VGA.Grid.read_size(page.slots_grid)
    page.slots:SetSize(VGA.SlotPage.read_width(page.slot_plan), height or 0)
end

