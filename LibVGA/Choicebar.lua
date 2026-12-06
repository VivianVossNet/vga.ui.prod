-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's choice bar (K1254), a meta-object made once: the keys to choose from that open at a key of its owner's - the totem bar's pages of the summon key and each element's totems (manual/view/vga-totembar.html A, K1253) -, laid from that key away from its bar by LibVGA's minibar, three draft pixels apart, each one of LibVGA's cells, the chosen one gold. Over the key under the pointer stands LibVGA's open-or-closed arrow (VGA.Disclosure) on an area that hears the click, as wide as the key and as high as the arrow with four draft pixels above and below, the list as far from the key, both in the scale of the key's bar (K1256); only the keys the plan names offer choices; the arrow quiet, gold under the pointer, pointing the way the keys open while they are closed and back while they are open; a click on it, or the key met with Shift held as in the game, opens them; a choice or a second click closes them. A choice naming an action and a spell sets the game's choice of that slot by the secure button's own type multispell (Blizzard_FrameXML/SecureTemplates.lua), so it holds in the protected path; its owner hears every choice and gives the choices of a key by a reader. It opens and closes only out of a fight and closes as one begins (manual/16 R2). One task: offer the choices of one key.

-- {K1256} {K1254}

local VGA = LibVGA
VGA.ChoiceBar = {}
local colours = VGA.COLOURS
local ARROW, AROUND, LEAVE = 10, 4, 0.2
local BACK = { up = "down", down = "up", right = "left", left = "right" }
local ANCHORS = {
    up = { "BOTTOMLEFT", "TOPLEFT", 0, 1, "BOTTOM", "TOP" },
    down = { "TOPLEFT", "BOTTOMLEFT", 0, -1, "TOP", "BOTTOM" },
    right = { "BOTTOMLEFT", "BOTTOMRIGHT", 1, 0, "LEFT", "RIGHT" },
    left = { "BOTTOMRIGHT", "BOTTOMLEFT", -1, 0, "RIGHT", "LEFT" },
}

VGA.ChoiceBar.PLAN = {
    { "name", "string" },
    { "read_choices", "function" },
    { "on_choose", "function" },
    { "keys", "table" },
    { "size", "number" },
    { "gap", "number" },
    { "way", "string" },
}

local function read_room()
    local arrow = VGA.Scale.read_draft_size(ARROW)
    return math.floor(arrow / 2 + 0.5) + 2 * VGA.Scale.read_draft_size(AROUND)
end

local function read_scale(at)
    return at:GetEffectiveScale() / UIParent:GetEffectiveScale()
end

local function update_opener(bar)
    local kept, at = bar.plan, bar.open_at or bar.over
    local opener = bar.opener
    opener:SetShown(at ~= nil)
    if not at then return end
    local way, anchor, room = kept.way or "up", ANCHORS[kept.way or "up"], read_room()
    local across = anchor[3] ~= 0
    opener:SetScale(read_scale(at))
    opener:ClearAllPoints()
    opener:SetPoint(anchor[5], at, anchor[6])
    opener:SetSize(across and room or at:GetWidth(), across and at:GetHeight() or room)
    opener.arrow:ClearAllPoints()
    opener.arrow:SetPoint("CENTER", opener, "CENTER")
    VGA.Disclosure.update(opener.arrow, { way = bar.open_at and BACK[way] or way, size = VGA.Scale.read_draft_size(ARROW), colour = opener:IsMouseOver() and colours.gold or colours.quiet })
end

local function render_closed(bar)
    if InCombatLockdown() then return end
    bar.list:Hide()
    bar.open_at = nil
    update_opener(bar)
end

local function render_chosen(key)
    local bar = key.vga_choicebar
    bar.on_choose(bar.open_at, key.vga_choice)
    render_closed(bar)
end

local function read_choice_key(bar, index)
    local key = bar.choice_keys[index]
    if key then return key end
    key = VGA.Cell.create(bar.list, { kind = "key", name = bar.name .. "Choice" .. index, template = "SecureActionButtonTemplate" })
    key:RegisterForClicks("AnyUp")
    key:SetScript("PostClick", render_chosen)
    key.vga_choicebar = bar
    bar.choice_keys[index] = key
    return key
end

local function update_choice_key(bar, index, choice)
    local key = read_choice_key(bar, index)
    local sets = choice.action ~= nil and choice.spell ~= nil
    key:SetAttribute("type", sets and "multispell" or nil)
    key:SetAttribute("action", sets and choice.action or nil)
    key:SetAttribute("spell", sets and choice.spell or nil)
    key.vga_choice = choice
    VGA.Cell.update(key, { size = bar.plan.size, shows = { picture = choice.picture, active = choice.chosen or false } })
    key:Show()
    return key
end

local function render_open(bar, at)
    if InCombatLockdown() or not at then return end
    local choices = bar.read_choices(at) or {}
    if #choices == 0 then return end
    local kept, shown = bar.plan, {}
    for index, choice in ipairs(choices) do shown[index] = update_choice_key(bar, index, choice) end
    for index = #choices + 1, #bar.choice_keys do bar.choice_keys[index]:Hide() end
    local anchor = ANCHORS[kept.way or "up"]
    local room = read_room()
    bar.list:SetScale(read_scale(at))
    VGA.Minibar.update(bar.list, { keys = shown, count = #shown, size = kept.size, gap = kept.gap, direction = kept.way or "up" })
    bar.list:ClearAllPoints()
    bar.list:SetPoint(anchor[1], at, anchor[2], anchor[3] * room, anchor[4] * room)
    bar.list:Show()
    bar.open_at = at
    update_opener(bar)
end

local function render_toggled(opener)
    local bar = opener.vga_choicebar
    if bar.open_at then return render_closed(bar) end
    render_open(bar, bar.over)
end

local function check_left(bar)
    local held = bar.over and (bar.over:IsMouseOver() or bar.opener:IsMouseOver())
    if held or bar.open_at then return end
    bar.over = nil
    update_opener(bar)
end

local function render_over(key)
    local bar = key.vga_choicebar_owner
    if InCombatLockdown() or not bar.offered[key] then return end
    bar.over = key
    if IsShiftKeyDown() and not bar.open_at then return render_open(bar, key) end
    update_opener(bar)
end

local function render_left(key)
    local bar = key.vga_choicebar_owner
    C_Timer.After(LEAVE, function() check_left(bar) end)
end

local function render_opener_left(opener)
    local bar = opener.vga_choicebar
    update_opener(bar)
    C_Timer.After(LEAVE, function() check_left(bar) end)
end

local function create_opener(bar)
    local opener = CreateFrame("Button", nil, UIParent)
    opener:SetFrameStrata("DIALOG")
    opener.arrow = VGA.Disclosure.create(opener)
    opener.vga_choicebar = bar
    opener:SetScript("OnClick", render_toggled)
    opener:SetScript("OnEnter", function() update_opener(bar) end)
    opener:SetScript("OnLeave", render_opener_left)
    opener:Hide()
    return opener
end

function VGA.ChoiceBar.create(plan)
    local bar = CreateFrame("Frame")
    bar.name, bar.read_choices, bar.on_choose = plan.name, plan.read_choices, plan.on_choose
    bar.choice_keys, bar.hooked, bar.offered = {}, {}, {}
    bar.list = VGA.Minibar.create({ name = plan.name .. "List" })
    bar.list:SetFrameStrata("DIALOG")
    bar.list:Hide()
    bar.opener = create_opener(bar)
    bar:RegisterEvent("PLAYER_REGEN_DISABLED")
    bar:SetScript("OnEvent", render_closed)
    return bar
end

local function update_hooks(bar)
    bar.offered = {}
    for _, key in ipairs(bar.plan.keys or {}) do
        bar.offered[key] = true
        if not bar.hooked[key] then
            bar.hooked[key] = true
            key.vga_choicebar_owner = bar
            key:HookScript("OnEnter", render_over)
            key:HookScript("OnLeave", render_left)
        end
    end
    if bar.over and not bar.offered[bar.over] then bar.over = nil end
    if bar.open_at and not bar.offered[bar.open_at] then render_closed(bar) end
end

function VGA.ChoiceBar.update(bar, plan)
    VGA.Plan.update_kept(bar, plan, VGA.ChoiceBar.PLAN)
    update_hooks(bar)
    update_opener(bar)
end
