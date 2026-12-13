-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's money field as the accepted draft draws .input.money (manual/view/vga-auctions.html, K0632): one dark rounded field with a fine line, inside it gold, silver and copper to type, each figure followed by its coin as LibVGA's money shows them, each part as wide as its digits need; read back as copper. Its three parts are its stops in LibVGA's tab order, gold, silver, copper, named when it is made (K1381, K1382).

-- {K1382} {K1381} {K1198} {K1146} {K0789} {K0632}

local VGA = LibVGA
VGA.MoneyField = {}
local colours = VGA.COLOURS
local FIELD = { 0.031, 0.035, 0.043 }
local COINS = { "CoinGold", "CoinSilver", "CoinCopper" }
local DIGITS = { 5, 2, 2 }

function VGA.MoneyField.create(parent, plan)
    local field = CreateFrame("Frame", nil, parent)
    field.on_change = plan.on_change
    local function render_changed(_, by_player)
        if by_player and field.on_change then field.on_change(field) end
    end
    field.edge = VGA.Surface.create(field, { layer = "BACKGROUND", level = 0 })
    field.ground = VGA.Surface.create(field, { layer = "BACKGROUND", level = 1 })
    field.measure = VGA.Text.create(field, { kind = "small" })
    field.measure:Hide()
    field.parts = {}
    for index, coin in ipairs(COINS) do
        local part = CreateFrame("EditBox", nil, field)
        part:SetAutoFocus(false)
        part:SetNumeric(true)
        part:SetMaxLetters(DIGITS[index])
        part:SetJustifyH("RIGHT")
        part:SetTextColor(colours.ink[1], colours.ink[2], colours.ink[3], 1)
        part.coin = field:CreateTexture(nil, "ARTWORK")
        part.coin:SetTexture(VGA.MEDIA .. coin)
        part:SetScript("OnEscapePressed", part.ClearFocus)
        part:SetScript("OnEnterPressed", part.ClearFocus)
        part:SetScript("OnTextChanged", render_changed)
        field.parts[index] = part
    end
    VGA.TabOrder.update(field, { stops = field.parts })
    return field
end

local function update_laid(field)
    local height, pad, coin, near = VGA.Scale.read_size(2), VGA.Scale.read_draft_size(10), VGA.Scale.read_draft_size(10), VGA.Scale.read_draft_size(2)
    local radius = VGA.Scale.read_draft_size(7)
    field.measure:SetFontObject(VGA.Face.read_font("figures_small"))
    local x = pad
    for index, part in ipairs(field.parts) do
        field.measure:SetText(string.rep("0", index == 1 and 3 or DIGITS[index]))
        local width = math.ceil(field.measure:GetStringWidth()) + 2
        part:SetFontObject(VGA.Face.read_font("figures_small"))
        part:SetSize(width, height)
        part:ClearAllPoints()
        part:SetPoint("LEFT", field, "LEFT", x, 0)
        part.coin:SetSize(coin * 0.7, coin * 0.7)
        part.coin:ClearAllPoints()
        part.coin:SetPoint("LEFT", part, "RIGHT", near, 0)
        x = x + width + near + coin * 0.7 + VGA.Scale.read_draft_size(6)
    end
    field:SetSize(x - VGA.Scale.read_draft_size(6) + pad, height)
    VGA.Surface.update(field.edge, { inset = 0, radius = radius, top = colours.edge, bottom = colours.edge, alpha = 1 })
    VGA.Surface.update(field.ground, { inset = 1, radius = radius - 1, top = FIELD, bottom = FIELD, alpha = 1 })
end

local function update_copper(field, copper)
    local parts = { math.floor(copper / 10000), math.floor(copper / 100) % 100, copper % 100 }
    for index, part in ipairs(field.parts) do part:SetText(parts[index]) end
end

VGA.MoneyField.PLAN = {
    { "on_change", "function" },
    { "copper", "number", update_copper },
}

function VGA.MoneyField.update(field, plan)
    if not plan then return update_laid(field) end
    VGA.Plan.update(field, plan, VGA.MoneyField.PLAN)
end

function VGA.MoneyField.read_value(field)
    local values = {}
    for index, part in ipairs(field.parts) do values[index] = tonumber(part:GetText()) or 0 end
    return values[1] * 10000 + values[2] * 100 + values[3]
end
