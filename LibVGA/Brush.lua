-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's brush stroke (K1098), as manual/view/vga-toast-brush.html draws it: Media/ToastBrush, made by tools/questmark/toastbrush.py, laid in three pieces behind a frame - its torn ends, 300 of the picture's 1024 pixels each, as wide as the height asks and never stretched, its dense middle stretched between them -, as opaque as its user says; it tells its user how wide each end is. Worn by the toast's banner (LibVGA/Toastbanner.lua). One task: the brush stroke. (K1104)

-- {K1104} {K1098}

local library = LibVGA
local PICTURE = { wide = 1024, high = 160, file = 256, ends = 300 }

function library.create_brush(frame)
    local brush = {}
    for index, part in ipairs({ { 0, PICTURE.ends }, { PICTURE.ends, PICTURE.wide - PICTURE.ends }, { PICTURE.wide - PICTURE.ends, PICTURE.wide } }) do
        brush[index] = frame:CreateTexture(nil, "BACKGROUND")
        brush[index]:SetTexture(library.media .. "ToastBrush")
        brush[index]:SetTexCoord(part[1] / PICTURE.wide, part[2] / PICTURE.wide, 0, PICTURE.high / PICTURE.file)
    end
    return brush
end

function library.update_brush(brush, frame, height, alpha)
    local ends = height * PICTURE.ends / PICTURE.high
    for index, part in ipairs(brush) do
        part:ClearAllPoints()
        part:SetAlpha(alpha)
        part:SetHeight(height)
        if index ~= 2 then part:SetWidth(ends) end
    end
    brush[1]:SetPoint("TOPLEFT", frame, "TOPLEFT")
    brush[3]:SetPoint("TOPRIGHT", frame, "TOPRIGHT")
    brush[2]:SetPoint("TOPLEFT", brush[1], "TOPRIGHT")
    brush[2]:SetPoint("BOTTOMRIGHT", brush[3], "BOTTOMLEFT")
    return ends
end
