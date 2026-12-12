-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's confirm dialog, a meta-object (K0860) made once and filled with a plan wherever a step costs something and is asked first (K0897); where the plan names an input, one LibVGA field beneath the question, filled and focused, Enter in it confirming and its text handed to on_confirm, as for a bank tab's name (K1328), as the accepted draft draws it (manual/view/vga-bank.html »die Rückfrage vor dem Kauf«) after the stack split's dialog (manual/view/vga-stacksplit.html, K0757): LibVGA's dialog of a fixed width, in the middle of the screen in front of everything, its title the plan's; in its body the picture of what is bought in a cell (left out with the name and meta where the plan names neither picture nor name, the question then standing at the top, K1111), its name bold beside it and a quiet line beneath, both cut with »…« where too long; the question, wrapping; beneath a line the amount's label and the amount in our coins; in its foot »Abbrechen« - or the plan's own cancelling word (plan.cancel, K1111) - and the gold confirming word; the amount's line is left out where the plan names no copper (K1111). Enter confirms, Escape cancels; a warning's plan (plan.safe, K1221) makes Enter cancel too, so only a click on the gold button goes on; only the gold button or Enter calls the plan's on_confirm, and the dialog is closed before it. Plan: title, icon, name, meta, question, label, copper, word, cancel, ready, safe, on_confirm. Its owner is called while the dialog still stands, within the player's click, and only then it closes - unless the owner asked a next question through it (K1352).

-- {K1352} {K1328} {K1221} {K1146} {K1142} {K1136} {K1111} {K0897} {K0860} {K0757}

local VGA = LibVGA
VGA.Confirm = {}
local colours = VGA.COLOURS
local WIDTH = 300
local CELL = 40
local SIDE = 14
local GAP = 10
local dialog

local function render_cancel()
    dialog:Hide()
end

local function render_confirmed()
    local plan, words = dialog.plan, dialog.plan.input and dialog.input:GetText() or nil
    if plan.on_confirm then plan.on_confirm(words) end
    if dialog.plan == plan then dialog:Hide() end
end

local function update_key(self, key)
    local handled = key == "ENTER" or key == "NUMPADENTER" or key == "ESCAPE"
    if key == "ESCAPE" or (handled and dialog.plan.safe) then render_cancel() elseif handled then render_confirmed() end
    if self.SetPropagateKeyboardInput and not InCombatLockdown() then self:SetPropagateKeyboardInput(not handled) end
end

local function create_confirm()
    local texts = VGA.TEXTS
    dialog = VGA.Window.create({ name = "VGAConfirm", title = "", buttons = { { words = texts.cancel, kind = "plain", on_click = render_cancel }, { words = texts.buy, kind = "gold", on_click = render_confirmed } } })
    dialog.cancel, dialog.confirm = dialog.foot.buttons[1], dialog.foot.buttons[2]
    dialog.cell = VGA.Cell.create(dialog.body, { kind = "slot" })
    dialog.name = VGA.Text.create(dialog.body, { kind = "bold", colour = colours.ink })
    dialog.meta = VGA.Text.create(dialog.body, { kind = "small", colour = colours.quiet })
    dialog.question = VGA.Text.create(dialog.body, { kind = "small", colour = colours.label })
    dialog.question:SetWordWrap(true)
    dialog.question:SetJustifyH("LEFT")
    dialog.label = VGA.Text.create(dialog.body, { kind = "small", colour = colours.label })
    dialog.label:SetWordWrap(true)
    dialog.label:SetJustifyH("LEFT")
    dialog.amount = VGA.Money.create(dialog.body, { colour = colours.ink, kind = "small" })
    dialog.input = VGA.Input.create(dialog.body, { on_enter = render_confirmed })
    dialog.item_grid = VGA.Grid.create(dialog.body, { columns = { CELL, "rest" }, gap = GAP, padding = { SIDE, SIDE, 0, SIDE }, row = CELL, y = { "top", "middle" }, cut = { [2] = true } })
    dialog.question_grid = VGA.Grid.create(dialog.body, { columns = { "rest" }, padding = { SIDE + CELL + GAP, SIDE, 0, SIDE }, row = 0, row_gap = GAP, y = "top" })
    dialog.grid = VGA.Grid.create(dialog.body, { columns = { "rest", "auto" }, gap = GAP, padding = { 0, SIDE, SIDE, SIDE }, row = 0, y = "middle", x = { "left", "right" }, lines = "all" })
    dialog:SetScript("OnKeyDown", function(self, key) VGA.Safely.update("confirm key", update_key, self, key) end)
    dialog:Hide()
end

local function update_shown(plan)
    local item, amount = plan.icon ~= nil or plan.name ~= nil, plan.copper ~= nil
    for _, region in ipairs({ dialog.cell, dialog.name, dialog.meta }) do region:SetShown(item) end
    for _, region in ipairs({ dialog.label, dialog.amount }) do region:SetShown(amount) end
    dialog.input:SetShown(plan.input ~= nil)
    return item, amount
end

local function update_texts(plan, inner)
    VGA.Window.update(dialog, { title = plan.title or "" })
    VGA.Cell.update(dialog.cell, { size = VGA.Scale.read_draft_size(CELL), shows = { picture = plan.icon } })
    dialog.name:SetText(plan.name or "")
    dialog.meta:SetText(plan.meta or "")
    dialog.question:SetText(plan.question or "")
    dialog.question:SetWidth(inner)
    dialog.label:SetText(plan.label or "")
    VGA.Money.update(dialog.amount, { copper = plan.copper or 0 })
    VGA.Button.update(dialog.confirm, { words = plan.word or VGA.TEXTS.buy, enabled = plan.ready ~= false })
    VGA.Button.update(dialog.cancel, { words = plan.cancel or VGA.TEXTS.cancel })
    VGA.Input.update(dialog.input, { words = plan.input and plan.input.words or "", width = inner })
end

local function update_layout(plan)
    local width = VGA.Scale.read_draft_size(WIDTH)
    local side = VGA.Scale.read_draft_size(SIDE)
    local inner = width - 2 * side
    VGA.Window.update(dialog)
    update_texts(plan, inner)
    local item, amount = update_shown(plan)
    VGA.Grid.update(dialog.item_grid, { rows = item and { { dialog.cell, { stack = { dialog.name, dialog.meta }, gap = { pixels = 2 } } } } or {}, width = width or false, start = 0 })
    VGA.Grid.update(dialog.question_grid, { padding = { item and SIDE + CELL + GAP or SIDE, SIDE, 0, SIDE }, rows = plan.input and { { dialog.question }, { dialog.input } } or { { dialog.question } }, width = width or false, start = 0 })
    local _, asked = VGA.Grid.read_size(dialog.question_grid)
    local top = (asked or 0) + VGA.Scale.read_draft_size(GAP)
    dialog.label:SetWidth(inner - VGA.Scale.read_draft_size(GAP) - dialog.amount:GetWidth())
    VGA.Grid.update(dialog.grid, { padding = { { pixels = top }, SIDE, SIDE, SIDE }, lines = amount and "all" or false, rows = amount and { { dialog.label, dialog.amount } } or {}, width = width or false, start = 0 })
    local _, height = VGA.Grid.read_size(dialog.grid)
    VGA.Window.update(dialog)
    dialog:SetSize(width, VGA.Window.read_frame_height(dialog) + (height or 0))
end

function VGA.Confirm.render(plan)
    if not dialog then create_confirm() end
    dialog.plan = plan
    update_layout(plan)
    dialog:ClearAllPoints()
    dialog:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    dialog:EnableKeyboard(not InCombatLockdown())
    dialog:Show()
    dialog:Raise()
    if plan.input then dialog.input:SetFocus() end
end

function VGA.Confirm.read_window()
    return dialog
end
