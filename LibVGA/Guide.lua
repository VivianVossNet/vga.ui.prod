-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's tester's guide, a meta-object made once (K0860, K1240, K1242) as the accepted draft draws it (manual/view/vga-tester-guide.html A): LibVGA's window titled »Testanleitung«, which raises itself in front when shown; in its body LibVGA's section (VGA.Section, K1244), headed by the guide's name in small capitals, 14 draft pixels in from the body's edges and 12 between its rows, its rows the guide's words and one of LibVGA's guide steps for every step, each with its command to copy; at its foot the quiet hint that a click marks a field and Ctrl+C copies it, »Jetzt neu laden«, which reloads the interface so that what a step measured is written to the disk (K1344, K1345), and »Fertig«, which closes it. The game lets no addon write to the clipboard (K1185). One guide is current: an addon writes it (VGA.Guide.write), the settings ask whether one is there (VGA.Guide.check_any) and open it (VGA.Guide.render), shown only in the tester's mode (K1182). One task: show the current guide.

-- {K1345} {K1244} {K1242} {K1240}

local VGA = LibVGA
VGA.Guide = {}
local colours = VGA.COLOURS
local WIDTH = 440
local SIDE = 14
local GAP = 12
local guide
local current

local function render_done()
    guide:Hide()
end

local function render_reloaded()
    ReloadUI()
end

local function create_guide()
    local texts = VGA.TEXTS
    guide = VGA.Window.create({ name = "VGATesterGuide", title = texts.guide_title, note = texts.guide_hint, buttons = { { words = texts.reload_now, kind = "plain", on_click = render_reloaded }, { words = texts.done, kind = "gold", on_click = render_done } } })
    guide.section = VGA.Section.create(guide.body, { kind = "caption", padding = { SIDE, SIDE, SIDE, SIDE }, gap = GAP })
    guide.section:SetPoint("TOPLEFT", guide.body, "TOPLEFT")
    guide.intro = VGA.Text.create(guide.section, { kind = "small", colour = colours.ink, across = "LEFT", lines = 6 })
    guide.steps = {}
    guide:Hide()
end

local function read_step(number)
    guide.steps[number] = guide.steps[number] or VGA.GuideStep.create(guide.section)
    return guide.steps[number]
end

local function update_steps(rows, steps, inner)
    for number, plan in ipairs(steps) do
        local step = read_step(number)
        step:Show()
        VGA.GuideStep.update(step, { number = number, words = plan.words, command = plan.command or false, width = inner })
        rows[#rows + 1] = { step }
    end
    for number = #steps + 1, #guide.steps do guide.steps[number]:Hide() end
end

local function update_guide()
    local width = VGA.Scale.read_draft_size(WIDTH)
    local body = VGA.Window.read_body_width(width)
    local inner = body - 2 * VGA.Scale.read_draft_size(SIDE)
    VGA.Text.update(guide.intro, { words = current.intro, width = inner })
    local rows = { { guide.intro } }
    update_steps(rows, current.steps, inner)
    VGA.Section.update(guide.section, { heading = current.section, rows = rows, width = body })
    guide:SetSize(width, VGA.Window.read_frame_height(guide) + guide.section:GetHeight())
    VGA.Window.update(guide)
end

function VGA.Guide.write(plan)
    current = plan
end

function VGA.Guide.check_any()
    return current ~= nil
end

function VGA.Guide.render()
    if not (current and VGA.Maintainer.check_on()) then return end
    if not guide then create_guide() end
    update_guide()
    VGA.Window.update(guide, { placed = true })
    guide:Show()
end
