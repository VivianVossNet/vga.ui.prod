-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's map label (K1444; manual/view/vga-map-names-poi.html): a name on a map, one line or two, white on a soft dark halo after Apple Maps on its satellite map. Four kinds: a zone in white capitals at 17 draft pixels with its levels beneath - bare figures at 12.5 in three quarters white and the face's figures, in a pill of the map's box, rounded to half its height, 8 draft pixels of room at its sides and 1 above and below, 4 beneath the name (K1451) -; a city in gold capitals at 17; a main place in gold at 15.5; a minor place - tower, farm, mine - in three quarters white at 15.5; a city or a place of the other faction in red, the city in capitals (K1449); since K1483 in white like every other, the city in full white, the place in three quarters. Its user stands it by its foot's middle on the point it names; its size follows its words.

-- {K1483} {K1451} {K1449} {K1444}

local VGA = LibVGA
VGA.MapLabel = {}
local colours = VGA.COLOURS
local WHITE = { 1, 1, 1, 1 }
local SECONDARY = { 1, 1, 1, 0.75 }
local LOOKS = {
    zone = { face = "map_name", colour = WHITE, capitals = true },
    city = { face = "map_name", colour = colours.gold, capitals = true },
    main = { face = "map_small", colour = colours.gold },
    minor = { face = "map_small", colour = SECONDARY },
    hostile_city = { face = "map_name", colour = WHITE, capitals = true },
    hostile = { face = "map_small", colour = SECONDARY },
}
local HALO = 0.6
local HALO_REACH = 10
local PILL_SIDE = 8
local PILL_EDGE = 1
local PILL_GAP = 4

function VGA.MapLabel.create(parent, plan)
    local label = CreateFrame("Frame", nil, parent)
    label.halo = label:CreateTexture(nil, "BACKGROUND")
    label.halo:SetTexture(VGA.MEDIA .. "Sign\\Glow")
    label.halo:SetAlpha(HALO)
    label.name = VGA.Text.create(label, { across = "CENTER" })
    label.name:SetPoint("TOP")
    label.pill = CreateFrame("Frame", nil, label)
    label.pill.box = VGA.MapMark.create_box(label.pill)
    label.sub = VGA.Text.create(label.pill, { kind = "figures_map_level", colour = SECONDARY, across = "CENTER" })
    label.sub:SetPoint("CENTER")
    VGA.MapLabel.update(label, plan)
    return label
end

local function update_pill(label, shown)
    label.pill:SetShown(shown)
    if not shown then return 0, 0 end
    local width = VGA.Text.read_width(label.sub) + 2 * VGA.Scale.read_draft_size(PILL_SIDE)
    local height = VGA.Text.read_height(label.sub) + 2 * VGA.Scale.read_draft_size(PILL_EDGE)
    label.pill:SetSize(width, height)
    label.pill:ClearAllPoints()
    label.pill:SetPoint("TOP", label.name, "BOTTOM", 0, -VGA.Scale.read_draft_size(PILL_GAP))
    VGA.MapMark.update_box(label.pill.box, height, true)
    return width, height + VGA.Scale.read_draft_size(PILL_GAP)
end

local function update_size(label)
    local pill_width, pill_height = update_pill(label, label.sub:IsShown())
    label:SetSize(math.max(VGA.Text.read_width(label.name), pill_width), VGA.Text.read_height(label.name) + pill_height)
    local reach = VGA.Scale.read_draft_size(HALO_REACH)
    label.halo:ClearAllPoints()
    label.halo:SetPoint("TOPLEFT", -reach, reach)
    label.halo:SetPoint("BOTTOMRIGHT", reach, -reach)
end

local function update_words(label)
    local plan = label.plan
    local look = LOOKS[plan.kind] or LOOKS.minor
    local words = plan.name or ""
    VGA.Text.update(label.name, { kind = look.face, colour = look.colour, words = look.capitals and VGA.Text.read_capitals(words) or words })
    VGA.Text.update(label.sub, { words = plan.sub or "", shown = plan.sub ~= false and plan.sub ~= nil })
    update_size(label)
end

VGA.MapLabel.PLAN = {
    { "kind", "zone|city|main|minor|hostile_city|hostile" },
    { "name", "string" },
    { "sub", "string|false" },
}

function VGA.MapLabel.update(label, plan)
    VGA.Plan.update_kept(label, plan, VGA.MapLabel.PLAN)
    update_words(label)
end
