-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's key bar, a meta-object (K0860, K1175): the area a bar of keys stands in where the bars are free - LibVGA's frame with its gold corner and its ground, eight draft pixels wider than what it carries all round, placed under its own key so it is moved and kept (VGA.Place), its corner opening its widget's rows in the settings. It carries one inner frame - an action bar, the experience block, the game's menu or bag row -, centred, and takes its size from it. VGA.KeyBar.create(plan) makes it, hidden; VGA.KeyBar.update(bar, plan) centres the inner frame, sizes the area round it and lays the frame. The minibar is its sibling without corner and ground (LibVGA/Minibar.lua). One task: frame and place a bar of keys.

-- {K1198} {K1175}

local VGA = LibVGA
VGA.KeyBar = {}
VGA.KeyBar.PLAN = {
    { "name", "string" },
    { "key", "string" },
    { "point", "string" },
    { "relative", "frame" },
    { "relative_point", "string" },
    { "x", "number" },
    { "y", "number" },
    { "inner", "frame" },
    { "inner_width", "number" },
    { "inner_height", "number" },
}
local PAD = 8

function VGA.KeyBar.create(plan)
    local key = plan.key
    local bar = VGA.Frame.create({ name = plan.name, parent = UIParent })
    bar:SetFrameStrata("BACKGROUND")
    bar.corner:SetScript("OnClick", function() VGA.Safely.update("options", VGA.WidgetRows.render, { key = key }) end)
    VGA.Place.create(bar, { key = key, point = plan.point, relative = plan.relative or UIParent, x = plan.x, y = plan.y, relative_point = plan.relative_point })
    bar:Hide()
    return bar
end

function VGA.KeyBar.update(bar, plan)
    VGA.Plan.update_kept(bar, plan, VGA.KeyBar.PLAN)
    local inner, pad = bar.plan.inner, VGA.Scale.read_draft_size(PAD)
    if not inner then return end
    local scale = inner:GetEffectiveScale() / bar:GetEffectiveScale()
    inner:ClearAllPoints()
    inner:SetPoint("CENTER", bar, "CENTER")
    bar:SetSize(math.floor(bar.plan.inner_width * scale + 2 * pad + 0.5), math.floor(bar.plan.inner_height * scale + 2 * pad + 0.5))
    VGA.Frame.update(bar)
end

function VGA.KeyBar.read_padding()
    return VGA.Scale.read_draft_size(PAD)
end
