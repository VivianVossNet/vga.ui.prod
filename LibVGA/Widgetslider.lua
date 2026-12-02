-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: the slider of a widget's background row (manual/view/vga-settings-one.html .row.w, K0733, K1134): LibVGA's slider at its own width whatever the column, with room kept at its right for the widest of its words - »wie Allgemein«, »100 %« - so they never run past the row. It says itself how it stands in a settings row, as every control does: IN_ROW "fit", its width for the column by read_width, the room kept at its right by read_room; the row and the list ask it and know nothing of widgets.

-- {K1198} {K1138} {K1136} {K1134} {K0733}

local VGA = LibVGA
VGA.WidgetSlider = {}
VGA.WidgetSlider.IN_ROW = "fit"
VGA.WidgetSlider.PLAN = VGA.Slider.PLAN
local function read_label_room()
    local font = VGA.Face.read_font("small")
    return math.ceil(math.max(VGA.Text.read_sample_width(font, VGA.TEXTS.like_all), VGA.Text.read_sample_width(font, "100 %")))
end

function VGA.WidgetSlider.create(parent, plan)
    return VGA.Slider.create(parent, plan)
end

function VGA.WidgetSlider.update(slider, plan)
    VGA.Plan.update(slider, plan, VGA.WidgetSlider.PLAN)
    VGA.Slider.update(slider, { width = VGA.Slider.read_width() })
end

function VGA.WidgetSlider.read_width()
    return VGA.Slider.read_width() - VGA.Scale.read_size(4) + read_label_room()
end

function VGA.WidgetSlider.read_room(slider)
    return read_label_room() + VGA.Scale.read_size(-2) + VGA.Slider.read_reach(slider)
end
