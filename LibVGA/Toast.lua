-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's toast (K0794), a meta-object (K0860) since K1102: the shell of the house's way to show briefly what a player would otherwise miss (K1018) - what every toast shares and nothing of how one looks. At the top centre of the screen, at most three, the newest on top, the toasts stacked keeping room for what stands above and beneath each; each going after its stay - two, four or six seconds, four by default (LibVGASettings.toast_stay, library.read_toast_stays, K1041) - fading out; a toast given a key that is still shown counted on in its place, its words new and its time begun again, never a second stacked (K1038); a toast held until its user lets it go (plan.held, library.update_toast_released), a new one never taking a held one's place while another is free (K1080); each kind silenced on the settings' tab »Hinweise« (LibVGASettings.notices, library.read_notice_on, library.write_notice, K1035), its colour after manual/view/vga-toast-colours.html (library.read_toast_rim, K1034): white for a known place (K1044), blue for the rest area, the map's features and the mail, gold for a quest, a discovery and the character's rise, copper for PvP and a duel, wine red for damaged gear and full bags, green for trade (K1040), ice blue for a rare creature (K1087), the light grey for every other (K1033); the ground's opacity »Hintergrund«, 25 to 100 per cent, 75 by default (LibVGASettings.toast_ground, library.read_toast_grounds, K1062). Each toast wears one of two forms, each its own object with its own maker, and the shell lays the one its plan asks: the notice (LibVGA/Toastnotice.lua), boxed, for every kind but the centred; the banner (LibVGA/Toastbanner.lua), on the brush stroke, for a plan centred - the place, the discovery, the rare (K1098). A banner fades in over one second as it comes, its stay counted after; one counted on in its place shows at once, and a notice as before (toast.rise, K1100). Changing one form changes nothing of the other (K1102, K1104). Its user names picture, head, line, second line, kind and form and calls library.render_toast; nothing else. One task: show, stack and time the toasts.

-- {K1104} {K1102} {K1100} {K1098} {K1087} {K1080} {K1062} {K1044} {K1041} {K1040} {K1038} {K1035} {K1034} {K1033} {K1018} {K0860} {K0794}

local library = LibVGA
local MOST = 3
local GAP = 6
local FROM_TOP = 96
local STAY = 4
local STAYS = { 2, 4, 6 }
local FADE = 0.6
local RISE = 1
local GROUNDS = { 0.25, 0.5, 0.75, 1 }
local GROUND_DEFAULT = 0.75
local KINDS = { rare = "sky", quest = "gold", place = "ink", discovery = "gold", rise = "gold", rest = "blue", map = "blue", mail = "blue", pvp = "copper", duel = "copper", gear = "wine", bags = "wine", trade = "green", other = "quiet" }
local toasts = {}

function library.read_toast_grounds()
    return GROUNDS
end

function library.read_toast_ground()
    return LibVGASettings and LibVGASettings.toast_ground or GROUND_DEFAULT
end

function library.read_toast_stays()
    return STAYS
end

function library.read_toast_stay()
    return LibVGASettings and LibVGASettings.toast_stay or STAY
end

local function update_faded(toast, elapsed)
    toast.time = toast.time + elapsed
    local risen = toast.rise > 0 and math.min(1, toast.time / toast.rise) or 1
    if toast.held then
        toast:SetAlpha(risen)
        return
    end
    local left = toast.rise + library.read_toast_stay() + FADE - toast.time
    toast:SetAlpha(math.max(0, math.min(risen, left / FADE)))
    if left <= 0 then toast:Hide() end
end

local function create_one()
    local toast = CreateFrame("Frame", nil, UIParent)
    toast:SetFrameStrata("HIGH")
    toast:EnableMouse(false)
    toast.notice = library.create_toast_notice(toast)
    toast.banner = library.create_toast_banner(toast)
    toast.rise, toast.above, toast.below = 0, 0, 0
    toast:SetScript("OnUpdate", update_faded)
    toast:Hide()
    return toast
end

function library.create_toast()
    for index = #toasts + 1, MOST do toasts[index] = create_one() end
    return toasts
end

function library.read_toasts()
    return toasts
end

function library.read_toast_form(toast)
    return toast.centred and toast.banner or toast.notice
end

function library.read_toast_rim(kind)
    return library.colours[KINDS[kind] or KINDS.other]
end

function library.read_notice_on(kind)
    return not (LibVGASettings and LibVGASettings.notices and LibVGASettings.notices[kind] == false)
end

function library.write_notice(kind, on)
    LibVGASettings.notices = LibVGASettings.notices or {}
    if on then LibVGASettings.notices[kind] = nil else LibVGASettings.notices[kind] = false end
end

local function update_form(toast, plan)
    toast.rim = library.read_toast_rim(plan.kind)
    toast.notice.frame:SetShown(not toast.centred)
    toast.banner.frame:SetShown(toast.centred)
    if toast.centred then
        toast.above, toast.below = library.update_toast_banner(toast.banner, toast, plan)
    else
        toast.above, toast.below = library.update_toast_notice(toast.notice, toast, plan)
    end
end

local function update_stack()
    local top = FROM_TOP
    for _, toast in ipairs(toasts) do
        if toast:IsShown() then
            toast:ClearAllPoints()
            toast:SetPoint("TOP", UIParent, "TOP", 0, -(top + toast.above))
            top = top + toast:GetHeight() + toast.above + toast.below + library.read_draft_size(GAP)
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

function library.update_toast_released(key)
    for _, toast in ipairs(toasts) do
        if toast.key == key and toast.held then toast.held, toast.time = false, toast.rise + library.read_toast_stay() end
    end
end

function library.render_toast(plan)
    if not library.read_notice_on(plan.kind or "other") then return end
    library.create_toast()
    local kept = read_toast_kept(plan.key)
    local toast = kept or read_toast_free()
    toast.key, toast.kind, toast.held, toast.centred = plan.key, plan.kind, plan.held == true, plan.centred == true
    table.insert(toasts, 1, toast)
    update_form(toast, plan)
    toast.time, toast.rise = 0, (toast.centred and not kept) and RISE or 0
    toast:SetAlpha(toast.rise > 0 and 0 or 1)
    toast:Show()
    update_stack()
end
