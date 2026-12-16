-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's map place (K1444; manual/view/vga-map-names-poi.html), a meta-object: a place on a map - its name, LibVGA's map label, gold, or a city's in gold capitals -, beneath it its services in one row without a break, each a sign of LibVGA's set at 22 draft pixels, all on one dark box, the map mark's own; each sign stands for every figure of its kind there. Hovering the box, its card - where its user gives one - stands right beside it, above everything, and names exactly what is there; without a card the box takes no mouse, so the map beneath it drags (K1447). Its user stands it by its foot's middle on the place. Given no name, it shows its box alone, the box at its top (K1453).

-- {K1453} {K1447} {K1444}

local VGA = LibVGA
VGA.MapPlace = {}
local SIGN = 22
local GAP = 3
local PAD = 3
local SPACE = 4
local CARD_GAP = 6

local function render_entered(row)
    local card = row.place.plan.card
    if not card then return end
    GameTooltip:SetOwner(row, "ANCHOR_NONE")
    GameTooltip:ClearAllPoints()
    GameTooltip:SetPoint("TOPLEFT", row, "TOPRIGHT", VGA.Scale.read_draft_size(CARD_GAP), 0)
    VGA.MapMark.render_card(card)
end

local function render_left()
    GameTooltip:Hide()
end

function VGA.MapPlace.create(parent, plan)
    local place = CreateFrame("Frame", nil, parent)
    place.label = VGA.MapLabel.create(place, { kind = "main", name = "", sub = false })
    place.label:SetPoint("TOP")
    place.row = CreateFrame("Frame", nil, place)
    place.row.place = place
    place.row:SetScript("OnEnter", render_entered)
    place.row:SetScript("OnLeave", render_left)
    place.box = VGA.MapMark.create_box(place.row)
    place.pictures = {}
    VGA.MapPlace.update(place, plan)
    return place
end

local function update_pictures(place)
    local signs, side, gap, pad = place.plan.signs or {}, VGA.Scale.read_draft_size(SIGN), VGA.Scale.read_draft_size(GAP), VGA.Scale.read_draft_size(PAD)
    for index, sign in ipairs(signs) do
        local picture = place.pictures[index] or place.row:CreateTexture(nil, "ARTWORK")
        place.pictures[index] = picture
        picture:SetTexture(VGA.MEDIA .. "Sign\\" .. sign)
        picture:SetSize(side, side)
        picture:ClearAllPoints()
        picture:SetPoint("LEFT", place.row, "LEFT", pad + (index - 1) * (side + gap), 0)
        picture:Show()
    end
    for index = #signs + 1, #place.pictures do place.pictures[index]:Hide() end
    local height = side + 2 * pad
    place.row:SetSize(math.max(height, #signs * side + math.max(0, #signs - 1) * gap + 2 * pad), height)
    VGA.MapMark.update_box(place.box, height)
end

local function update_size(place)
    local named = (place.plan.name or "") ~= ""
    place.label:SetShown(named)
    place.row:ClearAllPoints()
    if not named then
        place.row:SetPoint("TOP")
        return place:SetSize(place.row:GetWidth(), place.row:GetHeight())
    end
    place.row:SetPoint("TOP", place.label, "BOTTOM", 0, -VGA.Scale.read_draft_size(SPACE))
    place:SetSize(math.max(place.label:GetWidth(), place.row:GetWidth()), place.label:GetHeight() + VGA.Scale.read_draft_size(SPACE) + place.row:GetHeight())
end

VGA.MapPlace.PLAN = {
    { "kind", "main|city" },
    { "name", "string" },
    { "signs", "table" },
    { "card", "table|false" },
}

function VGA.MapPlace.update(place, plan)
    VGA.Plan.update_kept(place, plan, VGA.MapPlace.PLAN)
    VGA.MapLabel.update(place.label, { kind = place.plan.kind or "main", name = place.plan.name or "" })
    place.row:EnableMouse(place.plan.card and true or false)
    update_pictures(place)
    update_size(place)
end
