-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's icon button, as the accepted catalogue draws it (manual/view/vga-catalogue.html »Bildknopf«, K0775) after the dialog's head buttons (vga-template.css .vt-x, vga-loot.html Pin): a button showing one picture, in one of two kinds - »head«, a small rounded metal face in a black ring with a light along its top, the picture centred at seven tenths of its size, its hit area four pixels larger than it on every side (K0773), as the dialog's close, pin and further head buttons wear it; »bare«, the picture alone filling the button in a quiet or given tint, as the auction search's star, the quest pin, the minimap's calendar and letter and the page switch's arrows wear it. A button the game must protect is made with the template and name its user gives. Its user names the picture, what a click does and what hovering shows, and lays it with its size (K0792). Its click area may reach beyond the picture, across and up, where its plan says so (reach, K1349).

-- {K1349} {K1198} {K1128} {K1125} {K0792} {K0773} {K0775}

local VGA = LibVGA
VGA.IconButton = {}
VGA.IconButton.PLAN = {
    { "frame", "string" },
    { "name", "string" },
    { "template", "string" },
    { "kind", "head|bare" },
    { "picture", "string" },
    { "tint", "colour" },
    { "on_click", "function" },
    { "on_enter", "function" },
    { "on_leave", "function" },
    { "size", "number" },
    { "reach", "table" },
}
local colours = VGA.COLOURS
local HIT = 4
local PICTURE_SHARE = 0.7

local function create_head(button)
    button.ring = VGA.Surface.create(button, { layer = "BACKGROUND", level = 0 })
    button.face = VGA.Surface.create(button, { layer = "BACKGROUND", level = 1 })
    button.light = button:CreateTexture(nil, "BORDER")
    button.light:SetColorTexture(1, 1, 1, 0.12)
    button:SetHitRectInsets(-HIT, -HIT, -HIT, -HIT)
end

local function create_picture(button, plan)
    button.picture = button:CreateTexture(nil, "ARTWORK")
    button.picture:SetTexture(VGA.MEDIA .. plan.picture)
    if plan.kind == "head" and not plan.tint then return end
    local tint = plan.tint or colours.quiet
    button.picture:SetVertexColor(tint[1], tint[2], tint[3], 1)
    if plan.kind ~= "head" then button.picture:SetAllPoints() end
end

function VGA.IconButton.create(parent, plan)
    local button = CreateFrame(plan.frame or "Button", plan.name, parent, plan.template)
    button.vga_icon_button, button.kind, button.vga_iconbutton = true, plan.kind or "bare", {}
    if button.kind == "head" then create_head(button) end
    if plan.picture then create_picture(button, plan) end
    if plan.on_click then button:SetScript("OnClick", plan.on_click) end
    if plan.on_enter then button:SetScript("OnEnter", plan.on_enter) end
    if plan.on_leave then button:SetScript("OnLeave", plan.on_leave) end
    return button
end

local function update_head(button, size)
    local radius = VGA.Scale.read_size(-6)
    VGA.Surface.update(button.ring, { inset = -1, radius = radius + 1, top = colours.black, bottom = colours.black, alpha = 1 })
    VGA.Surface.update(button.face, { inset = 0, radius = radius, top = colours.face_top, bottom = colours.face_bottom, alpha = 1 })
    button.light:ClearAllPoints()
    button.light:SetPoint("TOPLEFT", radius, 0)
    button.light:SetPoint("TOPRIGHT", -radius, 0)
    button.light:SetHeight(1)
    if not button.picture then return end
    local inner = math.floor(size * PICTURE_SHARE + 0.5)
    button.picture:SetSize(inner, inner)
    button.picture:ClearAllPoints()
    button.picture:SetPoint("CENTER")
end

function VGA.IconButton.update(button, plan)
    VGA.Plan.update_kept(button.vga_iconbutton, plan, VGA.IconButton.PLAN)
    local size = button.vga_iconbutton.plan.size
    if not size then return end
    button:SetSize(size, size)
    local reach = button.vga_iconbutton.plan.reach
    if reach then button:SetHitRectInsets(-reach[1], -reach[1], -reach[2], -reach[2]) end
    if button.kind == "head" then update_head(button, size) end
end
