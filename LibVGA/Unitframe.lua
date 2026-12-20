-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's unit frame, a meta-object (K0864, K0860): one object in three tiers, each left- or right-aligned by its side - the primary, the player and the target, the secondary, the same frame small for the pets, and the tertiary, a party member's row worn by the party and by the target of target (K0698). The portrait tiers: the level's shield - square, a seventh smaller than the crown's height or, where its figures need more, just round them, its rim as round and thick as before, its figures kept, its outer corner where it stood (K1366, K1367) -, the name and its class or kind, health and power, the portrait's rim one smooth, rounded frame in one colour over the picture, its corners and sides cut from one texture - seven outside, three thick, four inside -, clicked to target; the group's leader marked by a small filled gold crown centred on the portrait's top edge (K0614), its gold shaded in its own texture, shown untinted (K0724); the player's portrait pulsing red in a fight and blue in a resting place, the red winning until the fight is over (K0551); a dead unit's portrait grey and still until it lives (K0702); a player's class not a word but the class dot where the word stood, its name in a tooltip (K0717); the target's kind beside a chevron and its quest bag at the portrait. The tertiary row: the level in its colour against the player's, as every level shows (K1218), the class dot, the name with the leader's crown after its words on the reading side (K0614, K0755), a thin health bar and close beneath it, half as thin and parted only by their black rims, the power in its kind's colour as the portrait tiers show it - mana blue, rage red, energy yellow - (K1089), all grey with an OFFLINE beneath while the member is offline, and where a pet is given, its bar inside the row, shorter, a secure button of its own. Made by VGA.UnitFrame.create(name, unit, plan) - plan.tier primary, secondary or tertiary, plan.side left or right, plan.widget the widget its corner opens (a widget frame with its own ground), else plan.parent the frame it stands in, plan.pet a row's pet by name and unit -, laid by VGA.UnitFrame.update_layout, filled from its unit by VGA.UnitFrame.update (for a row the whole row), VGA.UnitFrame.update_values (health and power of the portrait tiers) and VGA.UnitFrame.update_glow (the player's pulse); its size read by VGA.UnitFrame.read_size, the level's colour against the player, for every unit alike, by VGA.Unit.read_level_colour and a power's bar by VGA.Unit.read_power_kind. What a frame shows beyond its tier is asked by its plan, never read from its unit's name (K0865): plan.always for a unit that is always there, never watched - the player -; plan.glow for the pulse in a fight and at rest; plan.kind for the rank's chevron, the quest bag, the name at the right and the enemy's colour of the health; plan.pvp for the marks of a unit whose PvP is on, laid anew by VGA.UnitFrame.update_pvp: on the portrait tiers a dagger - Nano Banana 3's, in the crown's style, with a red glow beneath (Media/PvpDagger) - standing upright with its point up, centred on the portrait's outer rim, on the middle of its grey band - half the band's width, read_size(-6), inside the outer edge (K1372) - and in its length, the portrait's 1 px outer line then in the dagger's red darkened to 55 per cent (pvp_line) instead of its black (K1373, K1374), five sixths of the ring high with its glow, the only PvP mark (K1366, K1536); every PvP colour - the dagger's glow (Media/PvpDaggerBlue for the Alliance), the line, the wash and the word - the unit's faction's, blue for the Alliance, red for the Horde (K1536); on every tier a wash over the whole frame, a fifth strong on the portrait's side and fading to nothing on the far side, LibVGA's surface with a fade beneath bars and words, the light behind the name gone (K1363); on a row the game's word »PvP« small and red above the level (K1361). The player's frame shows its state as signs over the pulse round its portrait (K1536): in every fight, PvP or not, the crossed golden swords (Media/PvpSwords) centred over the level's shield and reaching evenly beyond it, a red pulse (Media/FightHalo) behind them; in a resting place three golden »z« in Philosopher Bold rising from inside the portrait's top outer corner, one, two, three, then again. A frame asked for its unit's experience (plan.experience, the pet's) carries LibVGA's slim progress, two draft pixels in the experience's blue, beneath the bars as wide as they - beneath the portrait it would cross the picture -, centred between the power bar and the frame's edge, as far as GetPetExperience says it has come, gone while it gathers none - the ring round the portrait, built first (K0999), ran under the level's shield (K1340). A frame asked for its pet's mood (plan.mood) colours, for a hunter's pet alone, its portrait's rim green, yellow or red for happy, indifferent, angry, in place of the rim's own colour (K1340); the dot at the end of the name's row, built before (K1339), and the game's face at the portrait before it (K1336) are gone. Under the mouse one tooltip tells the pet: its name and level, the game's face of the mood with its word, damage, loyalty and diet in the game's own words, and its experience's share and points; VGA.UnitFrame.read_mood gives the mood and its picture, as manual/view/vga-pet-frame-mood.html draws it in A (K1340).

-- {K1536} {K1534} {K1375} {K1374} {K1373} {K1372} {K1367} {K1366} {K1363} {K1361} {K1360} {K1340} {K1339} {K1336} {K1218} {K1163} {K1154} {K1149} {K1146} {K1143} {K1142} {K1089} {K0999} {K0865} {K0864} {K0860} {K0267} {K0268} {K0275} {K0276} {K0277} {K0278} {K0279} {K0294} {K0297} {K0299} {K0300} {K0302} {K0329} {K0330} {K0334} {K0342} {K0345} {K0346} {K0354} {K0360} {K0379} {K0481} {K0551} {K0614} {K0698} {K0702} {K0717} {K0724} {K0755}

local VGA = LibVGA
VGA.UnitFrame = {}
local colours = VGA.COLOURS
local SECURE = "SecureUnitButtonTemplate"
local DAGGER_SHARE = 0.85
local SWORDS_SHARE = 1.38
local HALO_SHARE = 1.4
local SLEEP = { { 0.19, -0.26, -0.25 }, { 0.24, -0.12, -0.095 }, { 0.31, 0.05, 0.08 } }
local SLEEP_GOLD = { 0.91, 0.76, 0.38 }
local SLEEP_ROUND = 3
local SLEEP_STEP = 0.5
local SLEEP_IN = 0.3
local SLEEP_OUT_AT = 2.25
local SLEEP_OUT = 0.45
local SHIELD_SHARE = 6 / 7
local PVP_WASH = 0.2
local KINDS = {
    elite = { 0.843, 0.663, 0.271 },
    worldboss = { 0.843, 0.663, 0.271 },
    rareelite = { 0.843, 0.663, 0.271 },
    rare = { 0.722, 0.745, 0.78 },
}
local BLACK = { 0, 0, 0 }
local DARK = { 0.29, 0.31, 0.34 }
local BADGE_RING = 0.667
local BADGE_TOP = { 0.173, 0.184, 0.208 }
local BADGE_BOTTOM = { 0.082, 0.09, 0.106 }
local LEVEL_TEXT = VGA.COLOURS.gold_text
local OFFLINE = { 0.5, 0.5, 0.52 }
local OFFLINE_SMALLER = 4
local FIGHT = { 0.86, 0.12, 0.1 }
local RESTING = { 0.2, 0.5, 0.95 }
local PET_XP = { 0.435, 0.706, 0.937 }
local MOODS = { "UI-PetMad", "UI-PetNeutral", "UI-PetHappiness" }
local MOOD_COLOURS = { { 0.878, 0.322, 0.247 }, { 0.906, 0.761, 0.29 }, { 0.31, 0.761, 0.353 } }
local MOOD_FACE = 16
local PET_XP_HEIGHT = 2
local create_experience
local FIGHT_LOW = 0.2
local FIGHT_HIGH = 0.75
local FIGHT_PULSE = 1.4
local FIGHT_SPREAD = 64 / 42 * 0.96
local PVP_RED = { word = colours.pvp, wash = colours.pvp_wash, line = colours.pvp_line, dagger = "PvpDagger" }
local PVP_SETS = {
    Alliance = { word = colours.pvp_blue, wash = colours.pvp_wash_blue, line = colours.pvp_line_blue, dagger = "PvpDaggerBlue" },
}
local CUT = 28 / 64
local RIM_PIECES = {
    TOPLEFT = { 0, CUT, 0, CUT }, TOPRIGHT = { 1 - CUT, 1, 0, CUT },
    BOTTOMLEFT = { 0, CUT, 1 - CUT, 1 }, BOTTOMRIGHT = { 1 - CUT, 1, 1 - CUT, 1 },
    TOP = { CUT, 1 - CUT, 0, CUT }, BOTTOM = { CUT, 1 - CUT, 1 - CUT, 1 },
    LEFT = { 0, CUT, CUT, 1 - CUT }, RIGHT = { 1 - CUT, 1, CUT, 1 - CUT },
}

local function read_sides(frame)
    if frame.side == "right" then return "RIGHT", "LEFT", -1 end
    return "LEFT", "RIGHT", 1
end

local function read_portrait_side(tier)
    return VGA.Scale.read_size(tier == "secondary" and 4 or 6)
end

local function read_ring(tier)
    return read_portrait_side(tier) + 2 * VGA.Scale.read_size(-6)
end

local function read_column(tier)
    return (tier == "secondary" and VGA.Scale.read_size(4) or VGA.Scale.read_size(6)) * 4
end

local function read_row_bar()
    return math.max(4, VGA.Scale.read_size(-4))
end

local function read_row_power()
    return math.max(2, math.floor(read_row_bar() / 2 + 0.5))
end

function VGA.UnitFrame.read_size(tier)
    local pad = VGA.Scale.read_size(-2)
    if tier == "tertiary" then return VGA.Scale.read_size(6) * 4, VGA.Scale.read_size(4) + 2 * pad + read_row_power() end
    local ring = read_ring(tier)
    return ring + read_column(tier) + VGA.Scale.read_size(0) + 2 * pad, ring + 2 * pad
end

local function update_unit_clicks(button, unit)
    button.unit = unit
    button:SetAttribute("unit", unit)
    button:SetAttribute("*type1", "target")
    button:SetAttribute("*type2", "togglemenu")
    button:RegisterForClicks("AnyUp")
end

local function create_unit_button(name, parent, unit)
    local button = CreateFrame("Button", name, parent, SECURE)
    update_unit_clicks(button, unit)
    RegisterUnitWatch(button)
    return button
end

local function create_widget_button(name, unit, plan)
    local frame = VGA.Frame.create({ name = name, parent = plan.parent, template = SECURE })
    update_unit_clicks(frame, unit)
    frame.corner:SetFrameLevel(frame:GetFrameLevel() + 3)
    frame.ground_key = plan.widget
    frame.corner:SetScript("OnClick", function() VGA.Safely.update("options", VGA.WidgetRows.render, { key = plan.widget }) end)
    if not plan.always then
        RegisterUnitWatch(frame)
        frame.unit_watched = true
    end
    return frame
end

local function create_rim(owner)
    local pieces = {}
    for key, cut in pairs(RIM_PIECES) do
        local piece = owner:CreateTexture(nil, "ARTWORK", nil, 3)
        piece:SetTexture(VGA.MEDIA .. "RimFrame")
        piece:SetTexCoord(cut[1], cut[2], cut[3], cut[4])
        if piece.SetRoundLayoutToNearestPixel then piece:SetRoundLayoutToNearestPixel(true) end
        pieces[key] = piece
    end
    return pieces
end

local function create_pulse(owner, picture, layer, level)
    local glow = owner:CreateTexture(nil, layer, nil, level)
    glow:SetTexture(VGA.MEDIA .. picture)
    glow:SetVertexColor(FIGHT[1], FIGHT[2], FIGHT[3], 1)
    glow:SetBlendMode("ADD")
    glow.pulse = glow:CreateAnimationGroup()
    glow.pulse:SetLooping("BOUNCE")
    local fade = glow.pulse:CreateAnimation("Alpha")
    fade:SetFromAlpha(FIGHT_LOW)
    fade:SetToAlpha(FIGHT_HIGH)
    fade:SetDuration(FIGHT_PULSE)
    fade:SetSmoothing("IN_OUT")
    glow:Hide()
    return glow
end

local function create_fade(group, order, from, to, duration)
    local fade = group:CreateAnimation("Alpha")
    fade:SetOrder(order)
    fade:SetFromAlpha(from)
    fade:SetToAlpha(to)
    fade:SetDuration(duration)
end

local function create_sleep_sign(owner, index)
    local sign = VGA.Text.create(owner, { kind = "bold", words = "z", colour = SLEEP_GOLD })
    sign:SetShadowColor(0, 0, 0, 1)
    sign:SetAlpha(0)
    sign:Hide()
    sign.round = sign:CreateAnimationGroup()
    sign.round:SetLooping("REPEAT")
    local start = (index - 1) * SLEEP_STEP
    if start > 0 then create_fade(sign.round, 1, 0, 0, start) end
    create_fade(sign.round, 2, 0, 1, SLEEP_IN)
    create_fade(sign.round, 3, 1, 1, SLEEP_OUT_AT - start - SLEEP_IN)
    create_fade(sign.round, 4, 1, 0, SLEEP_OUT)
    create_fade(sign.round, 5, 0, 0, SLEEP_ROUND - SLEEP_OUT_AT - SLEEP_OUT)
    return sign
end

local function create_state_signs(frame)
    frame.fight = create_pulse(frame, "SlotGlow", "ARTWORK", -3)
    frame.signs = CreateFrame("Frame", nil, frame)
    frame.signs:SetAllPoints()
    frame.signs:SetFrameLevel(frame:GetFrameLevel() + 14)
    frame.halo = create_pulse(frame.signs, "FightHalo", "ARTWORK", 0)
    frame.swords = frame.signs:CreateTexture(nil, "OVERLAY")
    frame.swords:SetTexture(VGA.MEDIA .. "PvpSwords")
    frame.swords:Hide()
    frame.sleep = {}
    for index = 1, #SLEEP do frame.sleep[index] = create_sleep_sign(frame.signs, index) end
end

local function create_mark(owner, picture)
    local mark = owner:CreateTexture(nil, "OVERLAY")
    mark:SetTexture(VGA.MEDIA .. picture)
    mark:SetVertexColor(1, 1, 1, 1)
    mark:Hide()
    return mark
end

local function create_crown(owner)
    return create_mark(owner, "Crown")
end

local function create_pvp_wash(owner)
    return VGA.Surface.create(owner, { layer = "BACKGROUND", level = 3, shown = false })
end

local function create_portrait(frame)
    frame.rim = frame:CreateTexture(nil, "ARTWORK", nil, 0)
    frame.rim:SetColorTexture(0, 0, 0, 0)
    frame.rim_line = VGA.Surface.create(frame, { layer = "ARTWORK", level = -1, around = frame.rim })
    frame.well = frame:CreateTexture(nil, "ARTWORK", nil, 1)
    frame.well:SetColorTexture(colours.ground[1], colours.ground[2], colours.ground[3], 1)
    frame.portrait = frame:CreateTexture(nil, "ARTWORK", nil, 2)
    if frame.glow then create_state_signs(frame) end
    frame.view = CreateFrame("Frame", nil, frame)
    frame.view:SetClipsChildren(true)
    frame.view:SetFrameLevel(frame:GetFrameLevel() + 1)
    frame.model = CreateFrame("PlayerModel", nil, frame.view)
    frame.rounding = CreateFrame("Frame", nil, frame)
    frame.rounding:SetAllPoints()
    frame.rounding:SetFrameLevel(frame:GetFrameLevel() + 12)
    frame.edges = create_rim(frame.rounding)
    frame.crown = create_crown(frame.rounding)
    frame.dagger = create_mark(frame.rounding, "PvpDagger")
end

local function create_badge(frame)
    local badge = CreateFrame("Frame", nil, frame)
    badge:SetFrameLevel(frame:GetFrameLevel() + 13)
    badge.outer = VGA.Surface.create(badge, { layer = "BACKGROUND", level = 0 })
    badge.line = VGA.Surface.create(badge, { layer = "BACKGROUND", level = 1 })
    badge.inner = VGA.Surface.create(badge, { layer = "BACKGROUND", level = 2 })
    return badge
end

local function create_shield(frame)
    frame.shield = create_badge(frame)
    frame.level = VGA.Text.create(frame.shield, { kind = "figures_caption", colour = LEVEL_TEXT })
    frame.level:SetPoint("CENTER")
end

local function read_mood()
    local happiness, damage, loyalty
    if C_PetInfo and C_PetInfo.GetPetHappiness then happiness, damage, loyalty = C_PetInfo.GetPetHappiness() end
    local hunter = HasPetUI and select(2, HasPetUI())
    if not (hunter and MOODS[happiness]) then return nil end
    return happiness, damage or 0, loyalty or 0
end

function VGA.UnitFrame.read_mood()
    local happiness = read_mood()
    return happiness, happiness and MOODS[happiness]
end

local function read_mood_diet()
    local foods = C_PetInfo and C_PetInfo.GetPetFoodTypes and C_PetInfo.GetPetFoodTypes() or {}
    local listed = #foods > 0 and table.concat(foods, PET_FOOD_DELIMIT or ", ") or (NONE or "-")
    return PET_DIET_TEMPLATE and PET_DIET_TEMPLATE:format(listed) or listed
end

local function create_portrait_texts(frame)
    frame.name = VGA.Text.create(frame, { kind = "bold" })
    frame.name:SetJustifyH("LEFT")
    frame.name:SetWordWrap(false)
    frame.pvp_wash = create_pvp_wash(frame)
    frame.class = VGA.Text.create(frame, { kind = "small", colour = colours.label })
    frame.class_spot = VGA.ClassDot.create(frame, { tipped = true })
    if not frame.kind then return end
    frame.name:SetJustifyH("RIGHT")
    frame.chevron = frame:CreateTexture(nil, "OVERLAY")
    frame.chevron:SetTexture(VGA.MEDIA .. "Chevron")
    frame.quest = frame.shield:CreateTexture(nil, "OVERLAY")
    frame.quest:SetTexture(VGA.MEDIA .. "QuestBag")
end

local function create_portrait_bars(frame)
    frame.health = VGA.Bar.create(frame, { kind = frame.kind and "enemy" or "health" })
    frame.power = VGA.Bar.create(frame, { kind = "power" })
    for _, bar in ipairs({ frame.health, frame.power }) do
        bar.ratio = VGA.Ratio.create(bar, { kind = "figure" })
        bar.ratio:SetPoint("CENTER")
        bar.ratio:SetFrameLevel(bar:GetFrameLevel() + 3)
        bar.figures = frame.tier == "primary"
        bar.percent = VGA.Text.create(bar, { kind = "figures_figure" })
        bar.percent:SetPoint("CENTER")
        bar.percent:SetDrawLayer("OVERLAY", 7)
    end
end

local function create_row(row, pet)
    row.level = VGA.Text.create(row, { kind = "figures_caption", colour = LEVEL_TEXT })
    row.level:SetJustifyH("RIGHT")
    row.spot = VGA.ClassDot.create(row)
    row.name = VGA.Text.create(row, { kind = "bold" })
    row.name:SetJustifyH("LEFT")
    row.name:SetWordWrap(false)
    row.pvp_wash = create_pvp_wash(row)
    row.pvp_word = VGA.Text.create(row, { kind = "small", colour = colours.pvp })
    row.pvp_word:SetText(VGA.TEXTS.pvp_short)
    row.pvp_word:Hide()
    row.crown = create_crown(row)
    row.health = VGA.Bar.create(row, { kind = "health" })
    row.power = VGA.Bar.create(row, { kind = "power" })
    row.offline = VGA.Text.create(row, { kind = "small", colour = OFFLINE })
    row.offline:SetText(string.upper(PLAYER_OFFLINE or "Offline"))
    if not pet then return end
    row.pet = create_unit_button(pet.name, row, pet.unit)
    row.pet.health = VGA.Bar.create(row.pet, { kind = "health" })
    row.pet.health:SetAllPoints()
    row.pet.health:SetAlpha(0.85)
end

local function read_experience()
    if not GetPetExperience then return nil end
    local have, need = GetPetExperience()
    if not (have and need and need > 0) then return nil end
    return have, need
end

local function render_mood_lines(frame)
    local happiness, damage, loyalty = read_mood()
    if not (frame.moody and happiness) then return end
    local face = string.format("|A:%s:%d:%d|a ", MOODS[happiness], MOOD_FACE, MOOD_FACE)
    GameTooltip:AddLine(face .. (_G["PET_HAPPINESS" .. happiness] or ""), 1, 1, 1)
    if PET_DAMAGE_PERCENTAGE then GameTooltip:AddLine(PET_DAMAGE_PERCENTAGE:format(damage), 1, 1, 1) end
    local trend = (loyalty < 0 and LOSING_LOYALTY) or (loyalty > 0 and GAINING_LOYALTY)
    if trend then GameTooltip:AddLine(trend, 1, 1, 1) end
    GameTooltip:AddLine(read_mood_diet(), colours.quiet[1], colours.quiet[2], colours.quiet[3])
end

local function render_experience_lines(frame)
    local have, need = read_experience()
    if not (frame.experience and have) then return end
    local texts = VGA.TEXTS
    GameTooltip:AddLine(string.format(texts.pet_xp_share, math.floor(have / need * 100)), 1, 1, 1)
    GameTooltip:AddLine(string.format(texts.pet_xp_points, BreakUpLargeNumbers and BreakUpLargeNumbers(have) or have, BreakUpLargeNumbers and BreakUpLargeNumbers(need) or need), colours.quiet[1], colours.quiet[2], colours.quiet[3])
end

local function render_pet_tip(frame)
    GameTooltip:SetOwner(frame, "ANCHOR_RIGHT")
    GameTooltip:AddLine(VGA.Unit.read_name(frame.unit) .. " · " .. VGA.TEXTS.level .. " " .. (UnitLevel(frame.unit) or ""), colours.gold[1], colours.gold[2], colours.gold[3])
    render_mood_lines(frame)
    render_experience_lines(frame)
    GameTooltip:Show()
end

local function render_pet_tip_hidden(frame)
    if GameTooltip:GetOwner() == frame then GameTooltip:Hide() end
end

local function create_pet_tip(frame)
    frame:HookScript("OnEnter", function(self) VGA.Safely.update("pet tip", render_pet_tip, self) end)
    frame:HookScript("OnLeave", render_pet_tip_hidden)
end

function create_experience(frame)
    frame.experience = VGA.Progress.create(frame)
    frame.experience:SetFrameLevel(frame:GetFrameLevel() + 11)
end

local function update_experience(frame)
    if not frame.experience then return end
    local have, need = read_experience()
    frame.experience:SetShown(have ~= nil)
    VGA.Progress.update(frame.experience, { share = have and have / need or 0, colour = PET_XP, height = PET_XP_HEIGHT })
end

function VGA.UnitFrame.read_cast_height()
    return math.max(4, VGA.Scale.read_size(-4)) + VGA.Scale.read_size(-6) + VGA.Scale.read_size(-1) + 2
end

function VGA.UnitFrame.read_cast_room()
    return VGA.Scale.read_size(-4) + VGA.UnitFrame.read_cast_height()
end

VGA.UnitFrame.PLAN = {
    { "name", "string" },
    { "unit", "string" },
    { "tier", "string" },
    { "side", "string" },
    { "kind", "any" },
    { "parent", "frame" },
    { "pet", "any" },
    { "widget", "string" },
    { "glow", "any" },
    { "experience", "any" },
    { "mood", "any" },
    { "always", "any" },
    { "pvp", "any" },
}

function VGA.UnitFrame.create(plan)
    local name, unit = plan.name, plan.unit
    local frame = plan.widget and create_widget_button(name, unit, plan) or create_unit_button(name, plan.parent, unit)
    frame.tier, frame.side = plan.tier, plan.side
    frame.glow, frame.kind, frame.gathers, frame.pvp = plan.glow, plan.kind, plan.experience, plan.pvp
    if plan.tier == "tertiary" then
        create_row(frame, plan.pet)
        return frame
    end
    create_portrait(frame)
    create_shield(frame)
    create_portrait_texts(frame)
    create_portrait_bars(frame)
    frame.moody = plan.mood
    if plan.experience then create_experience(frame) end
    if plan.experience or plan.mood then create_pet_tip(frame) end
    return frame
end

local function update_badge(badge, width, side)
    badge:SetSize(math.max(side, width), side)
    local radius = VGA.Scale.read_size(-4)
    VGA.Surface.update(badge.outer, { inset = -2, radius = radius + 2, top = colours.gold, bottom = colours.gold, alpha = BADGE_RING })
    VGA.Surface.update(badge.line, { inset = -1, radius = radius + 1, top = BLACK, bottom = BLACK, alpha = 1 })
    VGA.Surface.update(badge.inner, { inset = 0, radius = radius, top = BADGE_TOP, bottom = BADGE_BOTTOM, alpha = 1 })
end

local function update_shield_size(frame)
    frame.level:SetFontObject(VGA.Face.read_font("figures_caption"))
    frame.level:SetTextColor(unpack(frame.level_colour or LEVEL_TEXT))
    local figures = math.ceil(frame.level:GetStringWidth()) + 2 * VGA.Scale.read_size(-8)
    local side = math.max(math.floor(VGA.Scale.read_size(2) * SHIELD_SHARE + 0.5), figures)
    update_badge(frame.shield, side, side)
end

local function update_rim(pieces, around, corner)
    for key, piece in pairs(pieces) do
        piece:ClearAllPoints()
        if #key > 6 then
            piece:SetSize(corner, corner)
            piece:SetPoint(key, around, key)
        elseif key == "TOP" or key == "BOTTOM" then
            piece:SetPoint(key .. "LEFT", around, key .. "LEFT", corner, 0)
            piece:SetPoint(key .. "RIGHT", around, key .. "RIGHT", -corner, 0)
            piece:SetHeight(corner)
        else
            piece:SetPoint("TOP" .. key, around, "TOP" .. key, 0, -corner)
            piece:SetPoint("BOTTOM" .. key, around, "BOTTOM" .. key, 0, corner)
            piece:SetWidth(corner)
        end
    end
end

local function update_rim_colour(frame, colour)
    for _, piece in pairs(frame.edges) do
        piece:SetVertexColor(colour[1], colour[2], colour[3], 1)
    end
end

local function update_experience_layout(frame, room, width)
    if not frame.experience then return end
    local _, away, sign = read_sides(frame)
    VGA.Progress.update(frame.experience, { width = width, height = PET_XP_HEIGHT })
    frame.experience:ClearAllPoints()
    frame.experience:SetPoint("BOTTOM" .. away, frame, "BOTTOM" .. away, -sign * VGA.Scale.read_size(-2), math.floor((room - frame.experience:GetHeight()) / 2 + 0.5))
end

local function update_bars_layout(frame)
    local small = frame.tier == "secondary"
    local side, away, sign = read_sides(frame)
    local pad, gap, between = VGA.Scale.read_size(-2), VGA.Scale.read_size(-4), VGA.Scale.read_size(-6)
    local column = read_column(frame.tier)
    local bar = VGA.Scale.read_size(small and -4 or 0)
    local line = VGA.Scale.read_size(small and -1 or 1)
    local height = frame.rim:GetHeight()
    local rise = math.floor((height - (line + gap + 2 * bar + between + (frame.extra_height or 0))) / 2 + 0.5)
    for index, each in ipairs({ frame.health, frame.power }) do
        each:ClearAllPoints()
        each:SetSize(column, bar)
        if index == 1 then
            each:SetPoint("TOP" .. side, frame.rim, "TOP" .. away, sign * pad, -(rise + line + gap))
        else
            each:SetPoint("TOP", frame.health, "BOTTOM", 0, -between)
        end
        VGA.Bar.update(each, { radius = between })
    end
    update_experience_layout(frame, pad + height - (rise + line + gap + 2 * bar + between), column)
end

local function update_texts_layout(frame)
    local gap = VGA.Scale.read_size(-4)
    frame.name:SetFontObject(VGA.Face.read_frame_font(frame.tier == "secondary" and "caption" or "bold"))
    frame.name:ClearAllPoints()
    frame.class:SetFontObject(VGA.Face.read_frame_font("small"))
    if frame.chevron then
        local size = VGA.Scale.read_size(0)
        frame.chevron:SetSize(size, math.floor(size * 0.75 + 0.5))
        frame.name:SetPoint("BOTTOMRIGHT", frame.health, "TOPRIGHT", 0, gap)
        frame.name:SetPoint("LEFT", frame.class, "RIGHT", gap, 0)
    else
        frame.class:ClearAllPoints()
        frame.class:SetPoint("BOTTOMRIGHT", frame.health, "TOPRIGHT", 0, gap)
        frame.name:SetPoint("BOTTOMLEFT", frame.health, "TOPLEFT", 0, gap)
        frame.name:SetPoint("RIGHT", frame.class, "LEFT", -gap, 0)
    end
end

local function update_state_signs_layout(frame, ring, away, sign)
    local side = frame.shield:GetWidth()
    frame.swords:SetSize(side * SWORDS_SHARE, side * SWORDS_SHARE)
    frame.swords:ClearAllPoints()
    frame.swords:SetPoint("CENTER", frame.shield, "CENTER")
    frame.halo:SetSize(side * HALO_SHARE, side * HALO_SHARE)
    frame.halo:ClearAllPoints()
    frame.halo:SetPoint("CENTER", frame.shield, "CENTER")
    local _, _, bold = VGA.Face.read_face("philosopher")
    for index, place in ipairs(SLEEP) do
        local zed = frame.sleep[index]
        zed:SetFont(bold, math.floor(ring * place[1] + 0.5), "")
        zed:SetShadowOffset(0, -1)
        zed:ClearAllPoints()
        zed:SetPoint("BOTTOM" .. (sign > 0 and "LEFT" or "RIGHT"), frame.rim, "TOP" .. away, sign * ring * place[2], ring * place[3])
    end
end

local function update_marks_layout(frame, side, away, sign)
    local inset = VGA.Scale.read_size(-4)
    local crown = VGA.Scale.read_size(2)
    frame.crown:SetSize(crown, crown)
    frame.crown:ClearAllPoints()
    frame.crown:SetPoint("CENTER", frame.rim, "TOP", 0, math.floor(crown * 0.2 + 0.5))
    local ring = read_ring(frame.tier)
    local dagger, band = math.floor(ring * DAGGER_SHARE / 2 + 0.5), sign * VGA.Scale.read_size(-6) / 2
    frame.dagger:SetSize(dagger, 2 * dagger)
    frame.dagger:ClearAllPoints()
    frame.dagger:SetPoint("CENTER", frame.rim, side, band, 0)
    frame.shield:ClearAllPoints()
    update_shield_size(frame)
    frame.shield:SetPoint("BOTTOM" .. away, frame.rim, "BOTTOM" .. away, sign * inset, -inset)
    if frame.signs then update_state_signs_layout(frame, ring, away, sign) end
    if not frame.quest then return end
    local bag, offset = VGA.Scale.read_size(3), VGA.Scale.read_size(2) / 2 - inset
    frame.quest:ClearAllPoints()
    frame.quest:SetSize(bag, bag)
    frame.quest:SetPoint("CENTER", frame.rim, "BOTTOM" .. side, sign * offset, offset)
end

local function update_portrait_layout(frame)
    local portrait, ring, radius = read_portrait_side(frame.tier), read_ring(frame.tier), VGA.Scale.read_size(-2)
    local side, away, sign = read_sides(frame)
    frame.rim:ClearAllPoints()
    frame.rim:SetSize(ring, ring)
    frame.rim:SetPoint(side, frame, side, sign * VGA.Scale.read_size(0), 0)
    frame.portrait:ClearAllPoints()
    frame.portrait:SetSize(portrait, portrait)
    frame.portrait:SetPoint("CENTER", frame.rim, "CENTER")
    frame.well:ClearAllPoints()
    frame.well:SetAllPoints(frame.portrait)
    if frame.fight then
        frame.fight:SetSize(ring * FIGHT_SPREAD, ring * FIGHT_SPREAD)
        frame.fight:ClearAllPoints()
        frame.fight:SetPoint("CENTER", frame.rim, "CENTER")
    end
    update_rim(frame.edges, frame.rim, radius)
    local line = frame.flagged and frame.pvp_set.line or BLACK
    VGA.Surface.update(frame.rim_line, { inset = -1, radius = radius + 1, top = line, bottom = line, alpha = 1 })
    update_rim_colour(frame, frame.rim_colour or DARK)
    frame.view:ClearAllPoints()
    frame.view:SetAllPoints(frame.portrait)
    frame.model:SetAllPoints(frame.view)
    update_marks_layout(frame, side, away, sign)
end

local function update_row_power_layout(row, near, far, sign)
    row.power:ClearAllPoints()
    row.power:SetPoint("TOP" .. near, row.health, "BOTTOM" .. near, 0, 0)
    row.power:SetPoint(far, row, far, -sign * VGA.Scale.read_size(1), 0)
    row.power:SetHeight(read_row_power())
    VGA.Bar.update(row.power, { radius = VGA.Scale.read_size(-6) })
end

local function update_pvp_word_place(row)
    local _, far, sign = read_sides(row)
    row.pvp_word:ClearAllPoints()
    row.pvp_word:SetPoint("BOTTOM", row.level, "TOP" .. far, -sign * row.level:GetStringWidth() / 2, 0)
end

local function update_row_layout(row)
    local base, pad = VGA.Scale.read_base(), VGA.Scale.read_size(-2)
    local bar, dot = read_row_bar(), VGA.ClassDot.read_size()
    local level = math.floor(base * 1.3 + 0.5)
    local near, far, sign = read_sides(row)
    row.level:SetFontObject(VGA.Face.read_font("figures_caption"))
    row.level:SetJustifyH(far)
    row.level:ClearAllPoints()
    row.level:SetPoint(near, row, near, sign * pad, 0)
    row.level:SetWidth(level)
    row.pvp_word:SetFontObject(VGA.Face.read_font("small"))
    update_pvp_word_place(row)
    row.spot:ClearAllPoints()
    row.spot:SetPoint(near, row, near, sign * (2 * pad + level), 0)
    row.spot:SetSize(dot, dot)
    row.name:SetFontObject(VGA.Face.read_frame_font("bold"))
    row.name:SetJustifyH(near)
    row.name:ClearAllPoints()
    row.name:SetPoint("TOP" .. near, row, "TOP" .. near, sign * (2 * pad + level + dot + pad), -pad)
    row.name:SetPoint(far, row, far, -sign * VGA.Scale.read_size(1), 0)
    row.health:ClearAllPoints()
    row.health:SetPoint("TOP" .. near, row.name, "BOTTOM" .. near, 0, -VGA.Scale.read_size(-6))
    row.health:SetPoint(far, row, far, -sign * VGA.Scale.read_size(1), 0)
    row.health:SetHeight(bar)
    VGA.Bar.update(row.health, { radius = VGA.Scale.read_size(-6) })
    update_row_power_layout(row, near, far, sign)
    return bar, 2 * pad + level + dot + pad
end

local function update_offline_layout(row)
    local near = read_sides(row)
    local face, size, flags = VGA.Face.read_font("small"):GetFont()
    row.offline:SetFont(face, math.max(size - OFFLINE_SMALLER, 6), flags or "")
    row.offline:SetTextColor(unpack(OFFLINE))
    row.offline:ClearAllPoints()
    row.offline:SetPoint("TOP" .. near, row.power, "BOTTOM" .. near, 0, -VGA.Scale.read_size(-6))
end

local function update_pet_layout(row, bar, left)
    local near, _, sign = read_sides(row)
    local width = VGA.UnitFrame.read_size("tertiary")
    local below = VGA.Scale.read_size(-2) + VGA.Scale.read_size(1) + VGA.Scale.read_size(-6) + bar + read_row_power() + VGA.Scale.read_size(-4)
    row.pet:ClearAllPoints()
    row.pet:SetPoint("TOP" .. near, row, "TOP" .. near, sign * left, -below)
    row.pet:SetSize(math.floor((width - left - VGA.Scale.read_size(1)) * 0.6 + 0.5), bar + 1)
    VGA.Bar.update(row.pet.health, { radius = VGA.Scale.read_size(-6) })
end

local function update_portrait_frame_layout(frame)
    update_portrait_layout(frame)
    update_bars_layout(frame)
    update_texts_layout(frame)
    frame:SetSize(VGA.UnitFrame.read_size(frame.tier))
end

local function update_row_frame_layout(row)
    row:SetSize(VGA.UnitFrame.read_size(row.tier))
    local bar, left = update_row_layout(row)
    update_offline_layout(row)
    if not row.pet then return end
    update_pet_layout(row, bar, left)
end

function VGA.UnitFrame.update_layout(frame)
    if frame.ground_key then VGA.Frame.update(frame) end
    if frame.tier == "tertiary" then return update_row_frame_layout(frame) end
    update_portrait_frame_layout(frame)
end

local function read_percent_shown()
    return VGA.Settings.read_values_percent() and CurveConstants ~= nil and UnitHealthPercent ~= nil
end

local function update_bar_text(bar, value, most, share)
    local plain = bar.figures and not read_percent_shown()
    bar.ratio:SetShown(plain and true or false)
    bar.percent:SetShown(bar.figures and not plain)
    if plain then
        VGA.Ratio.update_value(bar.ratio, value, most)
    elseif bar.figures then
        bar.percent:SetFontObject(VGA.Face.read_font(VGA.Ratio.read_kind(bar.ratio)))
        if not pcall(bar.percent.SetFormattedText, bar.percent, "%.0f %%", share()) then bar.percent:SetText("") end
    end
end

function VGA.UnitFrame.update_values(frame)
    local unit = frame.unit
    if not UnitExists(unit) then return end
    local health, most = UnitHealth(unit), UnitHealthMax(unit)
    VGA.Bar.update_value(frame.health, health, most)
    update_bar_text(frame.health, health, most, function() return UnitHealthPercent(unit, true, CurveConstants.ScaleTo100) end)
    local kind = UnitPowerType(unit)
    VGA.Bar.update(frame.power, { kind = VGA.Unit.read_power_kind(kind) })
    local power, top = UnitPower(unit), UnitPowerMax(unit)
    VGA.Bar.update_value(frame.power, power, top)
    update_bar_text(frame.power, power, top, function() return UnitPowerPercent(unit, kind, false, CurveConstants.ScaleTo100) end)
end

local function read_rim_colour(unit)
    if UnitIsPlayer(unit) then
        local _, class = UnitClass(unit)
        local colour = class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
        if colour then return { colour.r, colour.g, colour.b } end
        return DARK
    end
    return KINDS[UnitClassification(unit)] or DARK
end

local function update_class_spot(frame)
    local size = VGA.ClassDot.read_size()
    frame.class:SetText(" ")
    frame.class:SetWidth(size)
    VGA.ClassDot.update(frame.class_spot, { colour = VGA.Unit.read_class_colour(frame.unit), word = (UnitClass(frame.unit)) or "" })
    frame.class_spot:ClearAllPoints()
    frame.class_spot:SetPoint("CENTER", frame.class, "CENTER")
    frame.class_spot:Show()
end

local function update_target_kind(frame, kind)
    local unit = frame.unit
    frame.class:SetFontObject(VGA.Face.read_frame_font(kind and "bold" or "small"))
    if UnitIsPlayer(unit) then
        update_class_spot(frame)
    else
        frame.class_spot:Hide()
        frame.class:SetWidth(0)
        frame.class:SetText(kind and VGA.TEXTS[UnitClassification(unit)] or "")
        frame.class:SetTextColor(unpack(kind and colours.ink or colours.label))
    end
    if kind then frame.chevron:SetVertexColor(kind[1], kind[2], kind[3], 1) end
    local gap = VGA.Scale.read_size(-4)
    frame.class:ClearAllPoints()
    frame.class:SetPoint("BOTTOMLEFT", frame.health, "TOPLEFT", kind and (frame.chevron:GetWidth() + gap) or 0, gap)
    frame.chevron:ClearAllPoints()
    frame.chevron:SetPoint("RIGHT", frame.class, "LEFT", -gap, 0)
end

local function update_target_parts(frame)
    local unit = frame.unit
    local kind = KINDS[UnitClassification(unit)]
    frame.health.fraction = nil
    frame.power.fraction = nil
    frame.chevron:SetShown(kind ~= nil)
    local related = C_QuestLog and C_QuestLog.UnitIsRelatedToActiveQuest and C_QuestLog.UnitIsRelatedToActiveQuest(unit)
    frame.quest:SetShown(not (issecretvalue and issecretvalue(related)) and related == true)
    update_target_kind(frame, kind)
    VGA.Bar.update(frame.health, { kind = UnitIsFriend("player", unit) and "health" or "enemy" })
end

local function update_face(frame)
    local unit = frame.unit
    SetPortraitTexture(frame.portrait, unit, true)
    frame.dead = UnitIsDeadOrGhost(unit) == true
    frame.portrait:SetDesaturated(frame.dead)
    local moving = VGA.Settings.read_faces_moving() and UnitIsVisible(unit) and not frame.dead
    frame.model:SetShown(moving)
    frame.portrait:SetShown(not moving)
    if moving then
        frame.model:SetUnit(unit)
        frame.model:SetPortraitZoom(1)
        frame.model:SetCamDistanceScale(1)
    end
end

local function update_pvp_wash(frame, shown)
    local _, away = read_sides(frame)
    local radius = frame.tier == "tertiary" and 1 or VGA.Scale.read_size(-2)
    local wash = frame.pvp_set.wash
    VGA.Surface.update(frame.pvp_wash, { inset = 0, radius = radius, top = wash, bottom = wash, alpha = PVP_WASH, fade = away, shown = shown })
end

local function read_pvp_set(unit)
    local faction = UnitFactionGroup(unit)
    if issecretvalue and issecretvalue(faction) then return PVP_RED end
    return PVP_SETS[faction] or PVP_RED
end

local function update_pvp(frame)
    local flagged = frame.pvp and UnitIsPVP(frame.unit)
    if issecretvalue and issecretvalue(flagged) then return end
    flagged = flagged == true
    local set = read_pvp_set(frame.unit)
    frame.pvp_set = set
    if frame.dagger then
        frame.dagger:SetTexture(VGA.MEDIA .. set.dagger)
        frame.dagger:SetShown(flagged)
    end
    if frame.pvp_word then
        frame.pvp_word:SetTextColor(set.word[1], set.word[2], set.word[3])
        frame.pvp_word:SetShown(flagged)
    end
    frame.flagged = flagged
    if frame.rim_line and frame.rim_line.plan.radius then
        local line = flagged and set.line or BLACK
        VGA.Surface.update_colours(frame.rim_line, line, line)
    end
    update_pvp_wash(frame, flagged)
end

function VGA.UnitFrame.update_pvp(frame)
    if frame and frame.pvp_wash then update_pvp(frame) end
end

local function update_portrait_frame(frame)
    local unit = frame.unit
    if not UnitExists(unit) then return false end
    frame.name:SetText(VGA.Unit.read_name(unit))
    frame.crown:SetShown(frame.tier == "primary" and UnitIsGroupLeader(unit) == true)
    update_pvp(frame)
    local level = UnitLevel(unit)
    frame.level:SetText(level and level > 0 and level or "??")
    frame.level_colour = VGA.Unit.read_level_colour(unit)
    update_shield_size(frame)
    update_face(frame)
    frame.happiness = frame.moody and read_mood() or nil
    frame.rim_colour = MOOD_COLOURS[frame.happiness] or read_rim_colour(unit)
    update_rim_colour(frame, frame.rim_colour)
    update_experience(frame)
    if frame.chevron then
        update_target_parts(frame)
    elseif frame.tier == "primary" then
        update_class_spot(frame)
    else
        frame.class_spot:Hide()
        frame.class:SetText("")
    end
    return true
end

local function update_crown_placed(row)
    local crown = VGA.Scale.read_size(0)
    local box = row.name:GetWidth()
    local written = math.ceil(row.name:GetStringWidth())
    local after = (box and box > 0 and math.min(written, box) or written) + VGA.Scale.read_size(-4)
    row.crown:SetSize(crown, crown)
    row.crown:ClearAllPoints()
    if row.side == "right" then
        row.crown:SetPoint("RIGHT", row.name, "RIGHT", -after, 0)
    else
        row.crown:SetPoint("LEFT", row.name, "LEFT", after, 0)
    end
end

local function update_row(row)
    local unit = row.unit
    if not UnitExists(unit) then return false end
    local level = UnitLevel(unit)
    local online = UnitIsConnected(unit)
    row.level:SetText(level and level > 0 and level or "??")
    update_pvp_word_place(row)
    row.level:SetTextColor(unpack(online and VGA.Unit.read_level_colour(unit) or OFFLINE))
    row.name:SetText(VGA.Unit.read_name(unit))
    update_crown_placed(row)
    row.crown:SetShown(UnitIsGroupLeader(unit) == true)
    update_pvp(row)
    row.name:SetTextColor(unpack(online and colours.ink or OFFLINE))
    VGA.ClassDot.update(row.spot, { colour = online and VGA.Unit.read_class_colour(unit) or OFFLINE })
    VGA.Bar.update(row.health, { kind = online and "health" or "tapped" })
    row.offline:SetShown(not online)
    VGA.Bar.update_value(row.health, UnitHealth(unit), UnitHealthMax(unit))
    VGA.Bar.update(row.power, { kind = online and VGA.Unit.read_power_kind(UnitPowerType(unit)) or "tapped" })
    VGA.Bar.update_value(row.power, UnitPower(unit), UnitPowerMax(unit))
    local pet = row.pet and row.pet.unit
    if pet and UnitExists(pet) then VGA.Bar.update_value(row.pet.health, UnitHealth(pet), UnitHealthMax(pet)) end
    return true
end

function VGA.UnitFrame.update(frame)
    if frame.tier == "tertiary" then return update_row(frame) end
    return update_portrait_frame(frame)
end

local function update_pulse(glow, shown)
    glow:SetShown(shown)
    if shown and not glow.pulse:IsPlaying() then glow.pulse:Play() end
    if not shown then glow.pulse:Stop() end
end

function VGA.UnitFrame.update_glow(frame)
    local glow = frame and frame.fight
    if not glow then return end
    local fighting = UnitAffectingCombat("player") and true or false
    local resting = not fighting and IsResting and IsResting() and true or false
    local colour = fighting and FIGHT or RESTING
    glow:SetVertexColor(colour[1], colour[2], colour[3], 1)
    update_pulse(glow, fighting or resting)
    update_pulse(frame.halo, fighting)
    frame.swords:SetShown(fighting)
    for _, zed in ipairs(frame.sleep) do
        zed:SetShown(resting)
        if resting and not zed.round:IsPlaying() then zed.round:Play() end
        if not resting then zed.round:Stop() end
    end
end
