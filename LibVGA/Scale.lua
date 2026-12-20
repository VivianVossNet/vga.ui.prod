-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's scale (K0294, K0295, K1121): every size on one curve with one dial. The base is the chosen size - small 9, medium 11, large 14 - times the screen's height over 1200 interface units, so a size grows and shrinks with the screen like a rem; a step up the curve multiplies by 1.272 (read_size); a length a draft gives in its pixels is brought to the screen by the base over the draft's 13 (read_draft_size), at the chosen size or at one named, for a window fixed in size whatever is chosen (K1547); a length is put on whole screen pixels in a region's own scale (read_whole_pixels); an element's own size step - small, normal, large - is read by its key (read_size_step). A region is told to keep its layout on whole pixels (update_pixel_round), so the pieces of a surface meet without a seam (K0562).

-- {K1547} {K1160} {K1158} {K1132} {K1121} {K0829} {K0562} {K0800} {K0448} {K0295} {K0294}

local VGA = LibVGA
VGA.Scale = {}
local STEP = 1.272
local SIZES = { small = 9, medium = 11, large = 14 }
local REFERENCE_HEIGHT = 1200
local DRAFT_BASE = 13
local SIZE_STEPS = { small = 0.8, normal = 1, large = 1.25 }
VGA.Scale.SIZES = SIZES
VGA.Scale.PLAN = { { "key", "string" }, { "default", "string" } }
local DEFAULTS = {}

function VGA.Scale.create(plan)
    DEFAULTS[plan.key] = plan.default
end

function VGA.Scale.read_screen_share()
    local height = UIParent and UIParent:GetHeight()
    if not height or height <= 0 then return 1 end
    return height / REFERENCE_HEIGHT
end

function VGA.Scale.read_base(size)
    return (SIZES[size or VGA.Settings.read("size")] or SIZES.medium) * VGA.Scale.read_screen_share()
end

function VGA.Scale.read_size(step)
    return math.floor(VGA.Scale.read_base() * STEP ^ step + 0.5)
end

function VGA.Scale.read_draft_size(pixels, size)
    return math.floor(pixels * VGA.Scale.read_base(size) / DRAFT_BASE + 0.5)
end

function VGA.Scale.read_whole_pixels(units, region)
    if not (PixelUtil and PixelUtil.GetNearestPixelSize and region and region.GetEffectiveScale) then return units end
    local sign = units < 0 and -1 or 1
    return sign * PixelUtil.GetNearestPixelSize(math.abs(units), region:GetEffectiveScale(), units ~= 0 and 1 or 0)
end

function VGA.Scale.read_size_step(key)
    local chosen = key and VGA.Settings.read_store("sizes")[key] or DEFAULTS[key]
    return SIZE_STEPS[chosen] or 1, SIZE_STEPS[chosen] and chosen or "normal"
end

function VGA.Scale.write_size_step(key, step)
    VGA.Settings.write_store("sizes", key, step)
    VGA.Module.update_all()
end

function VGA.Scale.update_pixel_round(region)
    if region.SetRoundLayoutToNearestPixel then region:SetRoundLayoutToNearestPixel(true) end
end
