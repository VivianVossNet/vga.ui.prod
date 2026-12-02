-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's ratio (K0789, K1146): a value against its most as two counters either side of a slash - »3 / 12« -, in one figure face. Its plan when made: kind, the face; update takes kind, value and most. Values that come secret are shown plain, unread, by the game's own formatting, and never reckoned with (chapter 16, R3.1).

-- {K1198} {K1149} {K1146} {K0789}

local VGA = LibVGA
VGA.Ratio = {}

function VGA.Ratio.create(parent, plan)
    local ratio, kind = CreateFrame("Frame", nil, parent), plan.kind
    ratio.plain = VGA.Text.create(ratio, { kind = kind })
    ratio.plain:SetPoint("CENTER")
    ratio.left = VGA.Counter.create(ratio, { kind = kind })
    ratio.slash = VGA.Text.create(ratio, { kind = kind })
    ratio.slash:SetText("/")
    ratio.right = VGA.Counter.create(ratio, { kind = kind })
    return ratio
end

local function update_kind(ratio, kind)
    if ratio.left.kind == kind then return end
    for _, counter in ipairs({ ratio.left, ratio.right }) do
        counter.kind, counter.font, counter.shown = kind, nil, nil
    end
    ratio.plain:SetFontObject(VGA.Face.read_font("figures_" .. kind))
    ratio.slash:SetFontObject(VGA.Face.read_font("figures_" .. kind))
end

function VGA.Ratio.update_value(ratio, value, most)
    local secret = issecretvalue and (issecretvalue(value) or issecretvalue(most))
    ratio.left:SetShown(not secret)
    ratio.slash:SetShown(not secret)
    ratio.right:SetShown(not secret)
    ratio.plain:SetShown(secret)
    if secret then
        ratio.plain:SetFontObject(VGA.Face.read_font("figures_" .. ratio.left.kind))
        if not pcall(ratio.plain.SetFormattedText, ratio.plain, "%s / %s", value, most) then ratio.plain:SetText("") end
        ratio:SetSize(VGA.Scale.read_size(6) * 2, VGA.Scale.read_size(1))
        return
    end
    VGA.Counter.update_value(ratio.left, value)
    VGA.Counter.update_value(ratio.right, most)
    ratio.slash:SetFontObject(VGA.Face.read_font("figures_" .. ratio.left.kind))
    ratio.left:ClearAllPoints()
    ratio.slash:ClearAllPoints()
    ratio.right:ClearAllPoints()
    local gap = VGA.Scale.read_size(-4)
    ratio.left:SetPoint("LEFT", ratio, "LEFT")
    ratio.slash:SetPoint("LEFT", ratio.left, "RIGHT", gap, 0)
    ratio.right:SetPoint("LEFT", ratio.slash, "RIGHT", gap, 0)
    ratio:SetSize(ratio.left:GetWidth() + ratio.slash:GetStringWidth() + ratio.right:GetWidth() + 2 * gap, ratio.left:GetHeight())
end

VGA.Ratio.PLAN = {
    { "kind", "string", update_kind },
}

function VGA.Ratio.read_kind(ratio)
    return ratio.left.kind
end

function VGA.Ratio.update(ratio, plan)
    VGA.Plan.update(ratio, plan, VGA.Ratio.PLAN)
end
