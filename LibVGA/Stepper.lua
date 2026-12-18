-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's stepper as the accepted draft draws .step (manual/view/vga-auctions.html, K0632): one dark rounded field with a fine line, minus at the left, the number in the middle, plus at the right, the signs quiet, the number in the ink; a click on a sign asks the owner for the next number. The number is a small field that looks as before but takes a click and digits: Enter or leaving it asks the owner for the step to the typed number, Escape gives back the number shown (K0884); VGA.Stepper.update_settled takes a number still being typed before its owner acts on it, as a press of the buy button does (K1501); the owner says what number a step leads to, as for the signs. It stands in a settings row as any control, measured and laid by the dialog (K0721). Where its plan names on_end it carries a jump at each end - left of the minus to the least, right of the plus to the most -, LibVGA's icon button with the flat picture of an arrow against a wall, clicked on its whole column, parted from the signs by LibVGA's upright hairline, as the preview draws B (manual/view/vga-stepper-ends.html, K1349); a click asks the owner for that end, and the stepper is two signs wider. Its number is its stop in LibVGA's tab order, named when it is made (K1381, K1382).

-- {K1501} {K1382} {K1381} {K1349} {K1163} {K1134} {K1129} {K1128} {K1125} {K0884} {K0789} {K0632} {K0721}

local VGA = LibVGA
VGA.Stepper = {}
VGA.Stepper.IN_ROW = "fit"
local colours = VGA.COLOURS
local SIGN, MIDDLE = 24, 40
local END = 12

local function render_step(sign)
    local stepper = sign:GetParent()
    if stepper.on_step then stepper.on_step(stepper, sign.step) end
end

local function create_sign(stepper, word, step)
    local sign = CreateFrame("Button", nil, stepper)
    sign.step = step
    sign.word = VGA.Text.create(sign, { kind = "small", colour = colours.quiet })
    sign.word:SetPoint("CENTER")
    sign.word:SetText(word)
    sign:SetScript("OnClick", render_step)
    return sign
end

local function render_end(jump)
    local stepper = jump:GetParent()
    stepper.on_end(stepper, jump.step)
end

local function create_end(stepper, picture, step)
    local jump = VGA.IconButton.create(stepper, { picture = picture, on_click = render_end })
    jump.step = step
    return jump
end

local function create_ends(stepper)
    stepper.least, stepper.most = create_end(stepper, "StepLeast", -1), create_end(stepper, "StepMost", 1)
    stepper.least_line, stepper.most_line = VGA.Hairline.create(stepper, { upright = true }), VGA.Hairline.create(stepper, { upright = true })
end

local function render_typed(field)
    local stepper = field:GetParent()
    local typed, shown = tonumber(field:GetText()), stepper.value
    if typed and shown and typed ~= shown and stepper.on_step then stepper.on_step(stepper, typed - shown) end
    field:SetText(stepper.shown or "")
end

local function render_kept(field)
    field:SetText(field:GetParent().shown or "")
    field:ClearFocus()
end

local function create_number(stepper)
    local field = CreateFrame("EditBox", nil, stepper)
    field:SetAutoFocus(false)
    field:SetNumeric(true)
    field:SetJustifyH("CENTER")
    field:SetTextColor(colours.ink[1], colours.ink[2], colours.ink[3], 1)
    field:SetScript("OnEnterPressed", field.ClearFocus)
    field:SetScript("OnEditFocusLost", render_typed)
    field:SetScript("OnEscapePressed", render_kept)
    return field
end

local function update_number(stepper, number)
    stepper.value, stepper.shown = tonumber(number), number
    stepper.number:SetText(number)
end

VGA.Stepper.PLAN = {
    { "on_step", "function" },
    { "on_end", "function" },
    { "number", "any", update_number },
}

function VGA.Stepper.create(parent, plan)
    local stepper = CreateFrame("Frame", nil, parent)
    stepper.stepper, stepper.on_step, stepper.on_end = true, plan.on_step, plan.on_end
    if plan.on_end then create_ends(stepper) end
    stepper.edge = VGA.Surface.create(stepper, { layer = "BACKGROUND", level = 0 })
    stepper.ground = VGA.Surface.create(stepper, { layer = "BACKGROUND", level = 1 })
    stepper.minus = create_sign(stepper, "−", -1)
    stepper.plus = create_sign(stepper, "+", 1)
    stepper.number = create_number(stepper)
    VGA.TabOrder.update(stepper, { stops = { stepper.number } })
    stepper.number:SetPoint("CENTER")
    VGA.Plan.update(stepper, plan, VGA.Stepper.PLAN)
    return stepper
end

local function update_end(stepper, jump, line, side, sign, height)
    local size = VGA.Scale.read_draft_size(END)
    VGA.IconButton.update(jump, { size = size, reach = { (sign - size) / 2, (height - size) / 2 } })
    jump:ClearAllPoints()
    jump:SetPoint("CENTER", stepper, side, (side == "LEFT" and 1 or -1) * sign / 2, 0)
    line:ClearAllPoints()
    line:SetPoint(side, stepper, side, (side == "LEFT" and 1 or -1) * sign, 0)
    line:SetHeight(height - 2)
end

local function update_laid(stepper)
    local sign, middle, height = VGA.Scale.read_draft_size(SIGN), VGA.Scale.read_draft_size(MIDDLE), VGA.Scale.read_size(2)
    local radius, ends = VGA.Scale.read_draft_size(7), stepper.least and sign or 0
    stepper:SetSize(VGA.Stepper.read_width(stepper), height)
    VGA.Surface.update(stepper.edge, { inset = 0, radius = radius, top = colours.edge, bottom = colours.edge, alpha = 1 })
    VGA.Surface.update(stepper.ground, { inset = 1, radius = radius - 1, top = colours.field, bottom = colours.field, alpha = 1 })
    for _, part in ipairs({ stepper.minus, stepper.plus }) do
        part:SetSize(sign, height)
        part.word:SetFontObject(VGA.Face.read_font("small"))
    end
    stepper.minus:SetPoint("LEFT", ends, 0)
    stepper.plus:SetPoint("RIGHT", -ends, 0)
    stepper.number:SetFontObject(VGA.Face.read_font("figures_small"))
    stepper.number:SetSize(middle, height)
    if not stepper.least then return end
    update_end(stepper, stepper.least, stepper.least_line, "LEFT", sign, height)
    update_end(stepper, stepper.most, stepper.most_line, "RIGHT", sign, height)
end

function VGA.Stepper.update_settled(stepper)
    if stepper.number:HasFocus() then stepper.number:ClearFocus() end
end

function VGA.Stepper.read_width(stepper)
    local signs = stepper and stepper.least and 4 or 2
    return signs * VGA.Scale.read_draft_size(SIGN) + VGA.Scale.read_draft_size(MIDDLE)
end

function VGA.Stepper.update(stepper, plan)
    VGA.Plan.update(stepper, plan, VGA.Stepper.PLAN)
    update_laid(stepper)
end
