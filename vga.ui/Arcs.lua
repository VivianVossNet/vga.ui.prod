-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: Two transparent arcs either side of the character, wide enough to clear it and centred on its middle, as manual/view/vga-hud.html draws them (D): twelve segments each, lit one by one - or, as the settings say (arc_shape), half arcs, half as high, of six segments for the same values, the beads closer together -; behind each arc, as the settings say (»Rahmen«, off by default), a broad stroke of the frames' own ground and opacity, rounded at its ends, eight draft pixels clear of the segments and beads all round, so the arc reads on a light ground (K0563) - since K0699 the frame of every vga.ui window bent round the figure, after the UX adviser's draft manual/view/vga-arcs-band.html (variant 3): one band of equal width, 119 to 181 draft units about the centre, the segments centred in it, running ten degrees past the arc's ends, its ends cut towards the centre with the frames' corners of eight units, the frames' black edge and line and ground drawn in Media/ArcBandFull and ArcBandHalf at the frames' opacity, the gold corner three and a half units inside its foot; its opacity the arcs' own, set by the slider »Hintergrund« beneath »Rahmen«, else the frames' (K0701); an arc with nothing to show fades slowly out, each on its own, and back in when it has. Each side shows what the settings choose - the range, the threat, the target's cast or its health, the player's own health - filled in green as the target's, with or without a target -, the player's own resource, named as the game names the class's power - Mana, Wut, Energie, for a druid all three -, filling the arc in the power bar's colour, with or without a target, a rogue's or cat's combo points as five of LibVGA's arc marks beside it - orange in a gold rim with an orange glow when earned, all five glowing gold, matt orange without glow when held on another target, dark in a grey rim when open (K1318) -, or nothing -, by default the range at the left and the threat at the right. The range to an attackable target filling from its foot as the target comes nearer - the distance known in steps by the game's own range checks - the player's harmful spells and a few items, each at the range the game gives its spell, and the interact distances of 10 and 28 yards -, shown as the smallest step the target stands within, »>« before the largest when beyond it -, its lit segments in one colour that tells the reach - red when the target stands near, through orange and yellow to a deep green at the edge of the best range of the player's class, by the steps' yards -; every segment grey where it stands beyond that range or beyond every step; the threat drawn from the target fills in red alone, only the number of lit segments telling how much (K0751), the health in green, each segment set by the game from the value even where it is secret; the target's cast fills as it runs, gold while it can be interrupted, grey while not, its spell's name at the head - for the moment to interrupt; while the game keeps the cast's times secret, in a fight, its share is the game's own (the cast's duration object, EvaluateElapsedPercent, or EvaluateRemainingPercent for a channel, scaled to a hundred), each segment lit by the game past its threshold, as the cast bar runs by the game's timer, the name written first so a refusal later never leaves it blank (K0709). Each arc's value stands at its head or its foot, or not at all, as the settings say. At each arc's foot a small gold corner, the only part of the arcs that takes the mouse, opens the settings on the arcs' tab, where every change shows live; there each arc is one row with a pop-up menu whose sections are »Ich« - the resource, the own health - and »Ziel« - range, threat, cast, health -, then none (K0564, K0565). Free to be placed while arranging. As the settings say (»Sichtbar«, »Im Kampf« by default), out of combat both arcs fade slowly out, over three seconds, and ask the game for nothing while they are faded - they read their values only in a fight, with »Immer« or while previewed (K0989) -, and show at once, without a fade, the moment a fight begins; with »Immer« they stand as before; an arc's preview eye shows it out of combat too (K0675). Each arc's gold corner fades with its arc and takes no mouse while the arc is gone (K0677). Its settings rows with a popup or a slider are LibVGA's (VGA.Row.create_popup, VGA.Row.create_slider, K0872).

-- {K1318} {K1159} {K1154} {K1146} {K1142} {K1129} {K0989} {K0872} {K0789} {K0782} {K0751} {K0392} {K0393} {K0395} {K0400} {K0416} {K0417} {K0418} {K0501} {K0502} {K0563} {K0564} {K0574} {K0581} {K0582} {K0583} {K0699} {K0701} {K0709} {K0675} {K0677}

local _, addon = ...
local VGA = LibVGA
VGA.Settings.create({ key = "arc_left", default = "range", lays = "all" })
VGA.Settings.create({ key = "arc_right", default = "threat", lays = "all" })
VGA.Settings.create({ key = "arc_shape", default = "full", lays = "all" })
VGA.Settings.create({ key = "arc_band", default = "off", lays = "all" })
VGA.Settings.create({ key = "arc_values", default = "top", lays = "all" })
VGA.Settings.create({ key = "arc_shown", default = "combat", lays = "all" })
local SEGMENTS = 12
local SPAN = 120
local RADIUS = 150
local RANGE_MOST = 40
local STEP = 0.01
local FADE = 1.5
local FADE_CALM = 3
local TRACK = { 0, 0, 0, 0.35 }
local GREY = { 0.54, 0.55, 0.57 }
local MELEE = 10
local REACH = { { 0.9, 0.28, 0.24 }, { 0.96, 0.55, 0.2 }, { 0.95, 0.79, 0.25 }, { 0.16, 0.6, 0.27 } }
local OUT_OF_REACH = { 0.45, 0.46, 0.48 }
local HEALTH = { 0.37, 0.82, 0.42 }
local MARK_OPEN = { 0.2, 0.21, 0.24, 0.84 }
local MARK_RIM_OPEN = { 0.54, 0.55, 0.57, 0.67 }
local MARK_GLOW = { 0.976, 0.565, 0.188, 0.8 }
local MARK_GLOW_FULL = { 0.894, 0.718, 0.314, 1 }
local MARK_BEYOND = 17
local COMBO_MARKS = 5
local BAND_OUTER = 181
local BAND_BEYOND = 10
local CORNER_INSET = 3.5
local BANDS = {
    full = { file = "ArcBandFull", left = -182.857, top = 182.857, width = 182.857, height = 365.714 },
    half = { file = "ArcBandHalf", left = -182.857, top = 182.857, width = 91.429, height = 365.714 },
}
local BEST = { HUNTER = 75, MAGE = 133, WARLOCK = 686, PRIEST = 585, DRUID = 5176, SHAMAN = 403, WARRIOR = 78, ROGUE = 1752 }
local RANGE_ITEMS = { 8149, 10645, 835, 4941, 18904, 13289, 9328, 7734, 4945, 17202 }
local RANGED_YARDS = { HUNTER = 35, MAGE = 35, WARLOCK = 30, PRIEST = 30, DRUID = 30, SHAMAN = 30, WARRIOR = 30, ROGUE = 30 }
local MELEE_YARDS = 5
local NEAR = 11
local SAMPLE = 67
local SAMPLE_YARDS = 13
local previews = {}
local checks = {}
local arcs

local read_draft = VGA.Scale.read_draft_size

local function read_mix(from, to, share)
    return { from[1] + (to[1] - from[1]) * share, from[2] + (to[2] - from[2]) * share, from[3] + (to[3] - from[3]) * share }
end

local function read_range_colour(yards, best_yards, best)
    if not yards or (yards > best_yards and not best) then return OUT_OF_REACH end
    local place = math.max(0, math.min(1, yards / best_yards)) * (#REACH - 1)
    local from = math.min(math.floor(place) + 1, #REACH - 1)
    return read_mix(REACH[from], REACH[from + 1], place - (from - 1))
end

local function create_segment(side)
    local segment = VGA.Fill.create(side, { picture = VGA.MEDIA .. "ArcSegment" })
    segment:SetMinMaxValues(0, STEP)
    segment:SetValue(0)
    segment.track = segment:CreateTexture(nil, "BACKGROUND")
    segment.track:SetTexture(VGA.MEDIA .. "ArcSegment")
    segment.track:SetAllPoints()
    segment.track:SetVertexColor(TRACK[1], TRACK[2], TRACK[3], TRACK[4])
    return segment
end

local function update_corner_faded(side)
    local corner = side.corner
    if not corner then return end
    local alpha = side:IsShown() and side:GetAlpha() or 0
    if corner:GetAlpha() == alpha then return end
    corner:SetAlpha(alpha)
    corner:EnableMouse(alpha > 0)
end

local function update_fade(side, elapsed)
    local alpha = side:GetAlpha()
    update_corner_faded(side)
    if alpha == side.wanted then return end
    local step = elapsed / (side.fade or FADE)
    side:SetAlpha(side.wanted > alpha and math.min(side.wanted, alpha + step) or math.max(side.wanted, alpha - step))
    update_corner_faded(side)
end

local function read_count()
    return VGA.Settings.read("arc_shape") == "half" and SEGMENTS / 2 or SEGMENTS
end

local function read_span()
    return VGA.Settings.read("arc_shape") == "half" and SPAN / 2 or SPAN
end

local function create_side(mirror)
    local side = CreateFrame("Frame", nil, arcs)
    side:SetAllPoints(arcs)
    side.mirror = mirror
    side.segments = {}
    side.band = side:CreateTexture(nil, "BACKGROUND")
    side.band:Hide()
    for index = 1, SEGMENTS do side.segments[index] = create_segment(side) end
    side.value = VGA.Text.create(side, { kind = "figures_small", colour = VGA.COLOURS.ink })
    side.wanted = 0
    side:SetAlpha(0)
    side:SetScript("OnUpdate", update_fade)
    return side
end

local function update_band(side)
    local band, shape = side.band, VGA.Settings.read("arc_shape") == "half" and BANDS.half or BANDS.full
    band:SetShown(VGA.Settings.read("arc_band") == "on")
    if not band:IsShown() then return end
    local ground = VGA.Settings.read_ground("arcs")
    band:SetTexture(VGA.MEDIA .. shape.file)
    band:SetVertexColor(1, 1, 1, ground)
    band:SetSize(read_draft(shape.width), read_draft(shape.height))
    band:ClearAllPoints()
    if side.mirror < 0 then
        band:SetTexCoord(0, 1, 0, 1)
        band:SetPoint("TOPLEFT", arcs, "CENTER", read_draft(shape.left), read_draft(shape.top))
    else
        band:SetTexCoord(1, 0, 0, 1)
        band:SetPoint("TOPRIGHT", arcs, "CENTER", -read_draft(shape.left), read_draft(shape.top))
    end
end

local function update_arc_corner(side)
    local corner = side.corner
    if not corner then return end
    local size = VGA.Scale.read_size(-2)
    local reach = read_draft(BAND_OUTER - CORNER_INSET) - size / 2
    local angle = math.rad(-read_span() / 2 - BAND_BEYOND) + math.asin((read_draft(CORNER_INSET) + size / 2) / reach)
    corner:SetSize(size, size)
    corner:ClearAllPoints()
    corner:SetPoint("CENTER", arcs, "CENTER", side.mirror * reach * math.cos(angle), reach * math.sin(angle))
    if side.mirror < 0 then corner.art:SetTexCoord(1, 0, 1, 0) else corner.art:SetTexCoord(0, 1, 1, 0) end
end

local function update_side_layout(side)
    local radius, size = read_draft(RADIUS), read_draft(16)
    local count, span = read_count(), read_span()
    for index, segment in ipairs(side.segments) do
        local share = (index - 0.5) / count
        local angle = math.rad(-span / 2 + share * span)
        segment:SetShown(index <= count)
        segment:SetSize(size, size)
        segment:ClearAllPoints()
        segment:SetPoint("CENTER", arcs, "CENTER", side.mirror * radius * math.cos(angle), radius * math.sin(angle))
        local turn = math.pi / 2 + side.mirror * angle
        segment:GetStatusBarTexture():SetRotation(turn)
        segment.track:SetRotation(turn)
    end
    update_band(side)
    update_arc_corner(side)
    local foot = VGA.Settings.read("arc_values") == "bottom"
    local head = math.rad((foot and -1 or 1) * read_span() / 2)
    side.value:SetFontObject(VGA.Face.read_font("figures_small"))
    side.value:ClearAllPoints()
    side.value:SetPoint(foot and "TOP" or "BOTTOM", arcs, "CENTER", side.mirror * radius * math.cos(head), radius * math.sin(head) + (foot and -1 or 1) * read_draft(10))
end

local function read_spell_range(spell)
    local known = spell and C_Spell.GetSpellInfo(spell)
    if not known or (known.minRange or 0) > 0 or (known.maxRange or 0) <= 0 then return nil end
    return known.maxRange
end

local function write_check(yards, check)
    for _, kept in ipairs(checks) do
        if kept[1] == yards then return end
    end
    checks[#checks + 1] = { yards, check }
end

local function write_spell_checks()
    local lines = C_SpellBook and C_SpellBook.GetNumSpellBookSkillLines and C_SpellBook.GetNumSpellBookSkillLines() or 0
    for line = 1, lines do
        local skill = C_SpellBook.GetSpellBookSkillLineInfo(line)
        for slot = skill.itemIndexOffset + 1, skill.itemIndexOffset + skill.numSpellBookItems do
            local item = C_SpellBook.GetSpellBookItemInfo(slot, Enum.SpellBookSpellBank.Player)
            local spell = item and item.spellID
            local yards = spell and C_Spell.IsSpellHarmful(spell) and read_spell_range(spell)
            if yards then write_check(yards, function() return C_Spell.IsSpellInRange(spell, "target") end) end
        end
    end
end

local function write_item_checks()
    for _, item in ipairs(RANGE_ITEMS) do
        if C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(item) end
        local _, spell = C_Item.GetItemSpell(item)
        local yards = read_spell_range(spell)
        if yards then write_check(yards, function() return C_Item.IsItemInRange(item, "target") end) end
    end
end

local function write_steps_measure()
    local steps = {}
    for _, step in ipairs(checks) do steps[#steps + 1] = step[1] end
    VGA.Settings.write_store("measures", "range_steps", table.concat(steps, " "))
end

local function write_checks()
    checks = {}
    write_check(10, function() return CheckInteractDistance("target", 3) end)
    write_check(28, function() return CheckInteractDistance("target", 1) end)
    pcall(write_spell_checks)
    pcall(write_item_checks)
    table.sort(checks, function(one, other) return one[1] < other[1] end)
    write_steps_measure()
end

local function read_range()
    for _, step in ipairs(checks) do
        local ran, near = pcall(step[2])
        if ran and near then return step[1] end
    end
    return nil
end

local function read_best_yards()
    local _, class = UnitClass("player")
    local known = BEST[class or ""] and C_Spell and C_Spell.GetSpellInfo(BEST[class])
    return known and (known.maxRange or 0) > 0 and known.maxRange or MELEE
end

local function check_best_range()
    local _, class = UnitClass("player")
    local spell = BEST[class or ""]
    if not spell then return CheckInteractDistance("target", 3) and true or false end
    return C_Spell and C_Spell.IsSpellInRange and C_Spell.IsSpellInRange(spell, "target") == true
end

local function read_reach_colour(yards)
    local _, class = UnitClass("player")
    local ranged = RANGED_YARDS[class or ""]
    if not ranged then return read_range_colour(yards, read_best_yards(), yards and check_best_range()) end
    if not yards or yards > ranged then return OUT_OF_REACH end
    if yards <= MELEE_YARDS then return REACH[1] end
    return yards <= NEAR and REACH[3] or REACH[4]
end

local function update_range(side)
    local yards, foe = read_range(), UnitCanAttack("player", "target")
    side.wanted = (yards or foe) and 1 or 0
    local share = yards and (RANGE_MOST - yards) / RANGE_MOST or 0
    local lit = math.max(foe and 1 or 0, math.ceil(share * read_count()))
    local colour = read_reach_colour(yards)
    if colour == OUT_OF_REACH then lit = read_count() end
    for index, segment in ipairs(side.segments) do
        segment:SetStatusBarColor(colour[1], colour[2], colour[3], 0.9)
        segment:SetMinMaxValues(0, STEP)
        segment:SetValue(index <= lit and STEP or 0)
    end
    local farthest = checks[#checks] and checks[#checks][1] or 35
    side.value:SetText(yards and addon.render_distance(yards) or ("> " .. addon.render_distance(farthest)))
end

local function update_by_game(side, share, colour_of)
    for index, segment in ipairs(side.segments) do
        local colour = colour_of(index)
        segment:SetStatusBarColor(colour[1], colour[2], colour[3], 0.9)
        segment:SetMinMaxValues((index - 1) * 100 / read_count(), (index - 1) * 100 / read_count() + STEP)
        segment:SetValue(share or 0)
    end
    pcall(side.value.SetFormattedText, side.value, "%d %%", share or 0)
end

local function read_threat_colour()
    return VGA.COLOURS.threat
end

local function update_threat(side)
    local status = UnitThreatSituation("player", "target")
    side.wanted = ((issecretvalue and issecretvalue(status)) or status ~= nil) and 1 or 0
    local _, _, share = UnitDetailedThreatSituation("player", "target")
    update_by_game(side, share, read_threat_colour)
end

local function read_health_colour()
    return HEALTH
end

local function update_health(side)
    side.wanted = 1
    local share = UnitHealthPercent and CurveConstants and UnitHealthPercent("target", true, CurveConstants.ScaleTo100)
    update_by_game(side, share, read_health_colour)
end

local function update_own_health(side)
    side.wanted = 1
    local share = UnitHealthPercent and CurveConstants and UnitHealthPercent("player", true, CurveConstants.ScaleTo100)
    update_by_game(side, share, read_health_colour)
end

local function read_cast_share(start, finish, channel)
    local now = GetTime() * 1000
    local share = (now - start) / math.max(finish - start, 1)
    return math.max(0, math.min(1, channel and 1 - share or share)) * 100
end

local function read_secret(value)
    return issecretvalue ~= nil and issecretvalue(value)
end

local function read_game_share(channel)
    local duration = channel and UnitChannelDuration and UnitChannelDuration("target") or (not channel and UnitCastingDuration and UnitCastingDuration("target"))
    local scale = CurveConstants and CurveConstants.ScaleTo100
    if not (duration and scale) then return nil end
    if channel then return duration:EvaluateRemainingPercent(scale) end
    return duration:EvaluateElapsedPercent(scale)
end

local function update_cast(side)
    local name, _, _, start, finish, _, _, locked = UnitCastingInfo("target")
    local channel = false
    if not name then
        name, _, _, start, finish, _, locked = UnitChannelInfo("target")
        channel = name ~= nil
    end
    side.wanted = name and 1 or 0
    if not name then return end
    side.value:SetText(addon.read_cast_label(name))
    local secret = read_secret(start) or read_secret(finish)
    local share = secret and read_game_share(channel) or (not secret and read_cast_share(start, finish, channel))
    local colour = not read_secret(locked) and locked and GREY or VGA.COLOURS.gold
    for index, segment in ipairs(side.segments) do
        local least = (index - 1) * 100 / read_count()
        segment:SetStatusBarColor(colour[1], colour[2], colour[3], 0.9)
        segment:SetMinMaxValues(least, least + STEP)
        segment:SetValue(share or 0)
    end
end

local function read_mark_look(index, points, held)
    if points and index <= points then
        return { fill = VGA.COLOURS.orange, rim = VGA.COLOURS.gold, glow = points >= COMBO_MARKS and MARK_GLOW_FULL or MARK_GLOW }
    end
    if held and index <= held then return { fill = VGA.COLOURS.orange_low, rim = VGA.COLOURS.gold, glow = false } end
    return { fill = MARK_OPEN, rim = MARK_RIM_OPEN, glow = false }
end

local function update_marks(side, shown)
    local points, held
    if shown then points, held = addon.read_combo_points() end
    local radius, size = read_draft(RADIUS + MARK_BEYOND), read_draft(VGA.ArcMark.SIDE)
    local span = VGA.Settings.read("arc_shape") == "half" and "Half" or "Full"
    side.marks = side.marks or {}
    for index = 1, COMBO_MARKS do
        side.marks[index] = side.marks[index] or VGA.ArcMark.create(side, { layer = "OVERLAY", level = 3 })
        local mark, angle = side.marks[index], math.rad(-read_span() / 2 + (index - 0.5) / COMBO_MARKS * read_span())
        local look = read_mark_look(index, points, held)
        mark:SetSize(size, size)
        mark:ClearAllPoints()
        mark:SetPoint("CENTER", arcs, "CENTER", side.mirror * radius * math.cos(angle), radius * math.sin(angle))
        VGA.ArcMark.update(mark, { span = span, turn = side.mirror * (angle - math.pi / 2), fill = look.fill, rim = look.rim, glow = look.glow, shown = points ~= nil })
    end
end

local function read_resource_wanted(points)
    local power = UnitPower("player")
    if issecretvalue and issecretvalue(power) then return 1 end
    if power == 0 and (points or 0) == 0 then return 0 end
    return 1
end

local function update_resource(side)
    local kind = UnitPowerType("player")
    local colour = VGA.Bar.read_colour(VGA.Unit.read_power_kind(kind))
    local share = UnitPowerPercent and CurveConstants and UnitPowerPercent("player", kind, false, CurveConstants.ScaleTo100)
    side.wanted = read_resource_wanted(addon.read_combo_points())
    update_by_game(side, share, function() return colour end)
    update_marks(side, true)
end

local SHOWS = { range = update_range, threat = update_threat, cast = update_cast, health = update_health, resource = update_resource, own_health = update_own_health }

local function check_target()
    return UnitExists("target") and UnitCanAttack("player", "target") and not UnitIsDead("target")
end

local function read_show(side)
    local chosen = VGA.Settings.read(side.key)
    return SHOWS[chosen] and chosen or nil
end

local function read_sample_colour(show)
    if show == "threat" then return read_threat_colour() end
    if show == "range" then return REACH[4] end
    return show == "cast" and VGA.COLOURS.gold or HEALTH
end

local function update_preview(side, show, target)
    side.wanted = 1
    if target or show == "resource" or show == "own_health" then return end
    update_by_game(side, SAMPLE, function() return read_sample_colour(show) end)
    if show == "range" then side.value:SetText(addon.render_distance(SAMPLE_YARDS)) end
    if show == "cast" then side.value:SetText(VGA.TEXTS.cast_arc) end
end

local function update_calm(side)
    local calm = VGA.Settings.read("arc_shown") ~= "always" and not UnitAffectingCombat("player") and not previews[side.key]
    side.fade = calm and FADE_CALM or FADE
    if calm then side.wanted = 0 end
end

local function update_side_read(side, show, target)
    if show == "resource" or show == "own_health" then
        SHOWS[show](side)
    elseif not target then
        side.wanted = 0
    elseif show then
        SHOWS[show](side)
    end
    if previews[side.key] and show then update_preview(side, show, target) end
end

local function update_values()
    if not arcs then return end
    local target = check_target()
    for _, side in ipairs({ arcs.left, arcs.right }) do
        local show = read_show(side)
        side:SetShown(show ~= nil)
        side.value:SetShown(VGA.Settings.read("arc_values") ~= "off")
        if side.marks and show ~= "resource" then update_marks(side, false) end
        update_calm(side)
        if side.fade ~= FADE_CALM then update_side_read(side, show, target) end
        update_corner_faded(side)
    end
end

local function update_fight_begun()
    update_values()
    for _, side in ipairs({ arcs.left, arcs.right }) do
        if side.wanted > 0 then side:SetAlpha(side.wanted) end
        update_corner_faded(side)
    end
end

local function update_arcs()
    if not arcs then return end
    local radius = read_draft(RADIUS)
    arcs:SetSize(2 * radius + read_draft(40), 2 * radius)
    update_side_layout(arcs.left)
    update_side_layout(arcs.right)
    update_values()
end

local function read_resource_name()
    local _, class = UnitClass("player")
    if class == "DRUID" then return (MANA or "Mana") .. "/" .. (RAGE or "Rage") .. "/" .. (ENERGY or "Energy") end
    local _, token = UnitPowerType("player")
    return token and _G[token] or VGA.TEXTS.resource_arc
end

local PLACES = { "top", "bottom", "off" }

local function read_place(list, wanted, fallback)
    for index, value in ipairs(list) do
        if value == (wanted or fallback) then return index end
    end
    return 1
end

local function create_side_row(page, side, key)
    local texts = VGA.TEXTS
    local sections = {
        { title = texts.arc_own, items = { { "resource", read_resource_name() }, { "own_health", texts.own_health_arc } } },
        { title = texts.arc_target, items = { { "range", texts.range_arc }, { "threat", texts.threat_arc }, { "cast", texts.cast_arc }, { "health", texts.health_arc } } },
        { items = { { "off", texts.off } } },
    }
    local function write_arc(_, value)
        VGA.Settings.write(key, value)
    end
    local function render_preview(_, on)
        previews[key] = on or nil
        update_values()
    end
    return VGA.Row.create(page, { label = side, control = VGA.Popup, plan = { sections = sections, value = VGA.Settings.read(key), on_choose = write_arc }, on_preview = render_preview })
end

local function write_band_ground(_, value)
    VGA.Settings.write_ground("arcs", value)
    update_arcs()
end

local function create_band_ground_row(page)
    local row = VGA.Row.create(page, { label = VGA.TEXTS.background, control = VGA.Slider, plan = { stops = VGA.Settings.KEYS.ground.stops, value = VGA.Settings.read_ground("arcs"), on_change = write_band_ground, on_settle = VGA.Module.update_all } })
    return row
end

local function write_arc_band(_, on)
    VGA.Settings.write("arc_band", on and "on" or "off")
end

local function write_arc_shown(_, index)
    VGA.Settings.write("arc_shown", index == 1 and "always" or "combat")
end

local function write_arc_shape(_, index)
    VGA.Settings.write("arc_shape", index == 2 and "half" or "full")
end

local function create_arcs_page(page)
    local texts = VGA.TEXTS
    local function write_values_shown(_, index)
        VGA.Settings.write("arc_values", PLACES[index])
    end
    page.rows = {
        create_side_row(page, texts.left_arc, "arc_left"),
        create_side_row(page, texts.right_arc, "arc_right"),
        VGA.Row.create(page, { label = texts.values_shown, control = VGA.Choice, plan = { labels = { texts.top, texts.bottom, texts.off }, chosen = read_place(PLACES, VGA.Settings.read("arc_values"), "top"), on_choose = write_values_shown } }),
        VGA.Row.create(page, { label = texts.arc_shape, control = VGA.Choice, plan = { labels = { texts.full_arc, texts.half_arc }, chosen = VGA.Settings.read("arc_shape") == "half" and 2 or 1, on_choose = write_arc_shape } }),
        VGA.Row.create(page, { label = texts.frame, control = VGA.Switch, plan = { on = VGA.Settings.read("arc_band") == "on", on_change = write_arc_band } }),
        create_band_ground_row(page),
        VGA.Row.create(page, { label = texts.arcs_shown, control = VGA.Choice, plan = { labels = { texts.always, texts.in_fight }, chosen = VGA.Settings.read("arc_shown") == "always" and 1 or 2, on_choose = write_arc_shown } }),
    }
end

local function render_arcs_settings()
    VGA.Safely.update("arcs settings", VGA.SettingsWindow.render, { key = "arcs" })
end

local function create_arcs()
    arcs = CreateFrame("Frame", "VGAArcs", UIParent)
    arcs:SetFrameStrata("BACKGROUND")
    arcs.left = create_side(-1)
    arcs.left.key = "arc_left"
    arcs.right = create_side(1)
    arcs.right.key = "arc_right"
    VGA.Place.create(arcs, { key = "arcs", point = "CENTER", relative = UIParent, x = 0, y = -read_draft(165) })
    for _, side in ipairs({ arcs.left, arcs.right }) do
        side.corner = VGA.Corner.create(arcs, { large = false, on_click = render_arcs_settings })
    end
    VGA.Module.create({ key = "arcs", title = VGA.TEXTS.arcs, icon = "TabArcs", update = update_arcs, tab = create_arcs_page })
    write_checks()
    C_Timer.After(5, function() VGA.Safely.update("arcs checks", write_checks) end)
    C_Timer.NewTicker(0.2, function() VGA.Safely.update("arcs", update_values) end)
end

local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_LOGIN")
events:RegisterEvent("PLAYER_TARGET_CHANGED")
events:RegisterEvent("SPELLS_CHANGED")
events:RegisterEvent("PLAYER_REGEN_DISABLED")
events:RegisterEvent("PLAYER_REGEN_ENABLED")
events:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_LOGIN" then VGA.Safely.update("arcs login", create_arcs) end
    if event == "SPELLS_CHANGED" and arcs then VGA.Safely.update("arcs checks", write_checks) end
    if event == "PLAYER_REGEN_DISABLED" and arcs then return VGA.Safely.update("arcs fight", update_fight_begun) end
    VGA.Safely.update("arcs", update_values)
end)

addon.read_range_colour = read_range_colour
addon.read_reach_colour = read_reach_colour
