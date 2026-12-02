-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's mark of the active row, as the accepted draft draws it (manual/view/vga-profile-active.html, K0779): the whole row on a quiet gold ground, its name gold and bold, every control in it as it is; nothing before the name, nothing that moves it. Any row of any list or dialog may carry it - the dialog's rows through VGA.Row.create_mark, the profiles' active one so -, and it is LibVGA's one look of an active row, as VGA.Window.update_sidebar_chosen is the one look of a chosen entry.

-- {K1198} {K1163} {K1129} {K0779}

local VGA = LibVGA
VGA.ActiveMark = {}
local colours = VGA.COLOURS
local QUIET = 0.10
local GOLD_TEXT = VGA.COLOURS.gold_text

VGA.ActiveMark.PLAN = {
    { "label", "frame" },
    { "on", "boolean" },
}

function VGA.ActiveMark.create(row, plan)
    local mark = { label = plan.label, on = false }
    mark.ground = row:CreateTexture(nil, "BACKGROUND", nil, 2)
    mark.ground:SetAllPoints(row)
    mark.ground:SetColorTexture(colours.gold[1], colours.gold[2], colours.gold[3], QUIET)
    mark.ground:Hide()
    return mark
end

function VGA.ActiveMark.update(mark, plan)
    VGA.Plan.update_kept(mark, plan, VGA.ActiveMark.PLAN)
    mark.on = mark.plan.on or false
    mark.ground:SetShown(mark.on)
    local ink = mark.on and GOLD_TEXT or colours.label
    mark.label:SetFontObject(VGA.Face.read_font(mark.on and "bold" or "body"))
    mark.label:SetTextColor(ink[1], ink[2], ink[3], 1)
end
