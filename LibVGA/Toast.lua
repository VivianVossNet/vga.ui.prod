-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's toast (K0794), a meta-object (K0860) since K1102: the shell of the house's way to show briefly what a player would otherwise miss (K1018) - what every toast shares and nothing of how one looks. At the top centre of the screen, at most three, the newest on top, the toasts stacked keeping room for what stands above and beneath each; each going after its stay - two, four or six seconds, four by default (the setting toast_stay, VGA.Toast.read_stays, K1041) - fading out; a toast given a key that is still shown counted on in its place, its words new and its time begun again, never a second stacked (K1038); a toast held until its user lets it go (plan.held, VGA.Toast.update_released), a new one never taking a held one's place while another is free (K1080); a toast asked to (plan.closable) goes at once when clicked, held or not, the others below moving up - every other lets the mouse through to the world beneath (T0064); each kind silenced on the settings' tab »Hinweise« (the store notices, VGA.Toast.read_notice_on, VGA.Toast.write_notice, K1035), its colour after manual/view/vga-toast-colours.html (VGA.Toast.read_rim, K1034): white for a known place (K1044), blue for the rest area, the map's features and the mail, gold for a quest, a discovery and the character's rise, copper for PvP and a duel, wine red for damaged gear and full bags, green for trade (K1040), ice blue for a rare creature (K1087), the light grey for every other (K1033); the ground's opacity »Hintergrund«, 25 to 100 per cent, 75 by default (the setting toast_ground, VGA.Toast.read_grounds, K1062). Each toast wears one of two forms, each its own object with its own maker, and the shell lays the one its plan asks: the notice (LibVGA/Toastnotice.lua), boxed, for every kind but the centred; the banner (LibVGA/Toastbanner.lua), on the brush stroke, for a plan centred - the place, the discovery, the rare (K1098). A banner fades in over one second as it comes, its stay counted after; one counted on in its place shows at once, and a notice as before (toast.rise, K1100). Changing one form changes nothing of the other (K1102, K1104). Its user names picture - a path, or one of the game's atlases (plan.atlas, K1336) -, head, line, second line, kind and form and calls VGA.Toast.render; nothing else. One task: show, stack and time the toasts.

-- {K1336} {K1198} {K1163} {K1158} {K1152} {K1151} {K1132} {K1104} {K1102} {K1100} {K1098} {K1087} {K1080} {K1062} {K1044} {K1041} {K1040} {K1038} {K1035} {K1034} {K1033} {K1018} {K0860} {K0794}

local VGA = LibVGA
VGA.Toast = {}
VGA.Toast.PLAN = {
    { "head", "string|false" },
    { "line", "string|false" },
    { "second", "string|false" },
    { "picture", "any" },
    { "atlas", "string|false" },
    { "kind", "string|false" },
    { "key", "string" },
    { "done", "boolean" },
    { "held", "boolean" },
    { "closable", "boolean" },
    { "ornate", "boolean" },
    { "centred", "boolean" },
    { "chevron", "string|false" },
    { "tinted", "any" },
}
local MOST = 3
local GAP = 6
local FROM_TOP = 96 * 13 / 11
local STAY = 4
local STAYS = { 2, 4, 6 }
local FADE = 0.6
local RISE = 1
local GROUNDS = { 0.25, 0.5, 0.75, 1 }
local GROUND_DEFAULT = 0.75
local KINDS = { rare = "sky", quest = "gold", place = "ink", discovery = "gold", rise = "gold", rest = "blue", map = "blue", mail = "blue", pvp = "copper", duel = "copper", gear = "wine", bags = "wine", trade = "green", other = "quiet" }
local toasts = {}

VGA.Settings.create({ key = "toast_ground", default = GROUND_DEFAULT })
VGA.Settings.create({ key = "toast_stay", default = STAY })

function VGA.Toast.read_grounds()
    return GROUNDS
end

function VGA.Toast.read_ground()
    return VGA.Settings.read("toast_ground")
end

function VGA.Toast.write_ground(share)
    VGA.Settings.write("toast_ground", share ~= GROUND_DEFAULT and share or nil)
end

function VGA.Toast.read_stays()
    return STAYS
end

function VGA.Toast.read_stay()
    return VGA.Settings.read("toast_stay")
end

function VGA.Toast.write_stay(seconds)
    VGA.Settings.write("toast_stay", seconds ~= STAY and seconds or nil)
end

local function update_faded(toast, elapsed)
    toast.time = toast.time + elapsed
    local risen = toast.rise > 0 and math.min(1, toast.time / toast.rise) or 1
    if toast.held then
        toast:SetAlpha(risen)
        return
    end
    local left = toast.rise + VGA.Toast.read_stay() + FADE - toast.time
    toast:SetAlpha(math.max(0, math.min(risen, left / FADE)))
    if left <= 0 then toast:Hide() end
end

local function create_one()
    local toast = CreateFrame("Frame", nil, UIParent)
    toast:SetFrameStrata("HIGH")
    toast:EnableMouse(false)
    toast.notice = VGA.ToastNotice.create(toast)
    toast.banner = VGA.ToastBanner.create(toast)
    toast.rise, toast.above, toast.below = 0, 0, 0
    toast:SetScript("OnUpdate", update_faded)
    toast:Hide()
    return toast
end

function VGA.Toast.create()
    for index = #toasts + 1, MOST do toasts[index] = create_one() end
    return toasts
end

function VGA.Toast.read_all()
    return toasts
end

function VGA.Toast.read_form(toast)
    return toast.centred and toast.banner or toast.notice
end

function VGA.Toast.read_rim(kind)
    return VGA.COLOURS[KINDS[kind] or KINDS.other]
end

function VGA.Toast.read_notice_on(kind)
    return VGA.Settings.read_store("notices")[kind] ~= false
end

function VGA.Toast.write_notice(kind, on)
    VGA.Settings.write_store("notices", kind, false)
    if on then VGA.Settings.write_store("notices", kind, nil) end
end

local function read_form_plan(plan)
    return {
        head = plan.head or false, line = plan.line or false, second = plan.second or false, picture = plan.picture or false, atlas = plan.atlas or false, kind = plan.kind or false,
        done = plan.done or false, ornate = plan.ornate or false, chevron = plan.chevron or false, tinted = plan.tinted or false,
    }
end

local function update_form(toast, told)
    local plan = read_form_plan(told)
    toast.rim = VGA.Toast.read_rim(plan.kind)
    toast.notice.frame:SetShown(not toast.centred)
    toast.banner.frame:SetShown(toast.centred)
    if toast.centred then
        VGA.ToastBanner.update(toast.banner, plan)
        toast.above, toast.below = VGA.ToastBanner.read_room(toast.banner)
    else
        VGA.ToastNotice.update(toast.notice, plan)
        toast.above, toast.below = VGA.ToastNotice.read_room(toast.notice)
    end
end

local function update_stack()
    local top = VGA.Scale.read_draft_size(FROM_TOP)
    for _, toast in ipairs(toasts) do
        if toast:IsShown() then
            toast:ClearAllPoints()
            toast:SetPoint("TOP", UIParent, "TOP", 0, -(top + toast.above))
            top = top + toast:GetHeight() + toast.above + toast.below + VGA.Scale.read_draft_size(GAP)
        end
    end
end

local function read_toast_kept(key)
    if not key then return nil end
    for index, toast in ipairs(toasts) do
        if toast.key == key and toast:IsShown() then return table.remove(toasts, index) end
    end
end

local function read_toast_free()
    for index = #toasts, 1, -1 do
        if not (toasts[index].held and toasts[index]:IsShown()) then return table.remove(toasts, index) end
    end
    return table.remove(toasts)
end

function VGA.Toast.update_released(key)
    for _, toast in ipairs(toasts) do
        if toast.key == key and toast.held then toast.held, toast.time = false, toast.rise + VGA.Toast.read_stay() end
    end
end

local function render_closed(toast)
    toast.held = false
    toast:Hide()
    update_stack()
end

function VGA.Toast.render(plan)
    if not VGA.Toast.read_notice_on(plan.kind or "other") then return end
    VGA.Toast.create()
    local kept = read_toast_kept(plan.key)
    local toast = kept or read_toast_free()
    toast.key, toast.kind, toast.held, toast.centred = plan.key, plan.kind, plan.held == true, plan.centred == true
    toast:EnableMouse(plan.closable == true)
    toast:SetScript("OnMouseUp", render_closed)
    table.insert(toasts, 1, toast)
    update_form(toast, plan)
    toast.time, toast.rise = 0, (toast.centred and not kept) and RISE or 0
    toast:SetAlpha(toast.rise > 0 and 0 or 1)
    toast:Show()
    update_stack()
end
