-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's map mark, a sign on LibVGA's map canvas as the owner's own pictures draw them (LibVGA/Media/Map, K0813) and the cartographer's draft sizes them (manual/view/vga-map-signs.html, K0809): 18 draft pixels at the world's zoom, 24 at a continent's, 32 at a zone's, scaled by the chosen size; a hit area of at least 24 draft pixels around it; a card in LibVGA's tooltip look on hover - its first line the title in gold, the others beneath -; a click handed to its item; the player's sign turned by the facing; places - quests to take, flight masters, vendors, repair, barbers, the auction house, inns, class and profession trainers - at three quarters of that size (K0825; before half, K0822), the quests in the quest view keeping it whole (VGA.MapMark.read_scale, K0822); marks given way by their layer when they crowd - the player above the party, the party above quests, quests above the rest. A layer of marks is laid by VGA.MapMark.update_all from its owner's items - kind, place in the plane, card, facing, what a click does -, its marks pooled, the unused hidden (K0815). Every sign is drawn from the owner's vaulted Grok set (LibVGA/Media/Sign, K0923, K0924) - the gold »!« to take a quest, the silver one for a low one, the gold and silver »?«, the gryphon gold or silver, the hearthstone, the coins, the anvil, the new barber, auction, dungeon, raid, boat, zeppelin, the pin tinted VGA's orange (K0812); the party a flat white circle with a gently vaulted edge, tinted in its member's class colour, at 0.85 of the other signs' size (K0962, K0964); the quests all in gold, a quest that can be done again - to take or to hand in - in the sign's sky blue (QuestTakeRepeat, QuestTurnRepeat, K1385), the places - merchant, repair, inn, barber, auction, trainers under the book - in silver, so the quests stand out, flight masters and boats green, a flight master not yet learnt silver (K0928); a quest the game shows grey, far below the player, gold at half strength, one above the player's level grey at half strength, so it reads as not yet to be had (K0946); the merchant in a light gold and the trainers in a light blue, a little stronger than at first (K0930, K0931), the repair's anvil a light copper as a forge's fire; the bank the temple, mailbox, stable and battle master the owner's own signs, reagents and food and drink the merchant's coins (K0952); the inn always above a merchant, beneath the quests (K0955) -, the player as the orange arrow; a kind the set lacks still from LibVGA/Media/Map. It is LibVGA's layer of map signs for both maps (K0925): a surface places a sign through its own reckoning of a point (VGA.MapMark.create_sign_surface, the minimap's), the world map's canvas through its view (VGA.MapCanvas.read_mark_point), and either shows a sign only while its picture lies wholly inside (K0915); a surface may name which kinds it shows at all (read_kind_shown) - the minimap by the game's own tracking filters (K0951). The player's corpse is the owner's tombstone in dark grey with its cross glowing gold, untinted (K0978), above every sign but the party's and the player's (Corpse, K0977). The minimap's rim pointer is the flat gold triangle (Heading, K0980); VGA.MapMark.update_at sets a mark at a pixel point of its canvas, for a mark its user places itself; VGA.MapMark.update_turned sizes and turns a mark without setting its picture again, for a mark turned every frame (K0986). QuestTurnOpen, where a quest not yet done is handed in, shows the silver »?« (K1415). Since K1440 every sign is of the painted set the owner chose (manual/view/vga-map-icons-a.html), the inn the bright hearthstone as drawn; the plan field sign shows a picture of Media/Sign as drawn and untinted instead of its kind's - a profession's, a vendor's goods. Since K1441 no sign is tinted: every picture shows as drawn - places by the drawing, gold where it is golden, else the bare name -, the party's token alone in its class colour, the half strength kept; every sign stands on a dark glow (Sign/Glow) 1.6 times its size, faint as the sign is, so it lifts off any ground; VGA.MapMark.read_picture gives a kind's picture and faintness. A surface naming card_left has each sign's card stand left of it, its right edge that gap away, at the sign's height (K1442). Since K1444 every sign but the player's, the party's, the corpse's and the rim pointer's stands on a dark rounded box it owns instead of the glow - VGA.MapMark.create_box and update_box, shared with LibVGA's map place -; VGA.MapMark.render_card fills a card its caller has placed, VGA.MapMark.read_sign gives a kind's sign. A canvas or surface naming bare has its signs stand free, without the box - the world map, where they lie too close for boxes (K1445). Since K1456 a sign standing free - its canvas or surface naming bare, the world map and the minimap - stands on the dark glow of K1441 again (Sign/Glow, 1.6 times its size, faint as the sign is) where its box would be; the player's, the party's, the corpse's and the rim pointer's keep neither. VGA.MapMark.read_kind_size gives a kind's size for a layer's: the party's point 8 draft pixels less across than 0.85 of it, 4 in radius (K1457). Since K1459 a dungeon's entrance is the blue ring, a raid's the green (K1450). Since K1482 a battleground's is the red, a portal's the white (K1450's PvP zone and transfer). Since K1487 a class trainer's book is blue, a profession trainer's green, the gold book retinted. Since K1489 a harbour's and a zeppelin tower's faction shows in one part of its sign - the sails, the balloon - crimson the Horde's, blue the Alliance's, yellow a neutral one (manual/view/vga-map-faction-signs.html). Since K1491 a flight master likewise, by its collar - FlightHorde, FlightAlliance, FlightNeutral -, learnt or not; the silver gryphon is gone from the map.

-- {K1491} {K1489} {K1487} {K1482} {K1459} {K1457} {K1456} {K1445} {K1444} {K1442} {K1441} {K1440} {K1415} {K1385} {K1198} {K1165} {K1163} {K1155} {K1154} {K0986} {K0980} {K0978} {K0977} {K0964} {K0962} {K0955} {K0952} {K0951} {K0946} {K0931} {K0930} {K0928} {K0925} {K0924} {K0923} {K0825} {K0822} {K0815} {K0813} {K0809}

local VGA = LibVGA
VGA.MapMark = {}
local colours = VGA.COLOURS
local SIZES = { world = 18, continent = 24, zone = 32 }
local HIT = 24
local PLACE = 0.75
local SIGNS = {
    QuestTake = "OfferGold", QuestTakeLow = "OfferGold", QuestTakeHigh = "OfferSilver", QuestTurn = "QuestionGold", QuestTurnOpen = "QuestionSilver", QuestOpen = "QuestionGold", QuestTakeRepeat = "OfferBlue", QuestTurnRepeat = "QuestionBlue",
    Flight = "GryphonGold", FlightHorde = "GryphonRed", FlightAlliance = "GryphonBlue", FlightNeutral = "GryphonYellow", Inn = "Hearthstone", Vendor = "CoinsGold", Repair = "Anvil",
    Barber = "BarberGold", Auction = "AuctionGold", ClassTrainer = "BookBlue", ProfessionTrainer = "BookGreen",
    Dungeon = "RingBlue", Raid = "RingGreen", Battleground = "RingRed", Portal = "RingWhite", Boat = "BoatGold", Zeppelin = "ZeppelinGold",
    BoatHorde = "BoatRed", BoatAlliance = "BoatBlue", BoatNeutral = "BoatYellow", ZeppelinHorde = "ZeppelinRed", ZeppelinAlliance = "ZeppelinBlue", ZeppelinNeutral = "ZeppelinYellow", Pin = "PinGold", Bank = "TempleGold", Mail = "MailGold", Stable = "Stable", Battle = "BattleGold", Reagents = "Reagents", Food = "Food", Me = "PlayerOrange", Party = "PartyWhite", Corpse = "TombstoneGrey", Heading = "HeadingGold",
}
local FAINT = { QuestTakeLow = 0.5, QuestTakeHigh = 0.5 }
local PLATE = 28 / 22
local GLOW = 1.6
local PLATE_RADIUS = 8 / 28
local PLATE_GROUND = { 0.055, 0.063, 0.078 }
local PLATE_ALPHA = 0.72
local PLATE_EDGE = 0.14
local BARE = { Me = true, Corpse = true, Heading = true }
local PARTY = "Party"
local PARTY_SCALE = 0.85
local PARTY_LESS = 8
local CLASSES = { Druid = "DRUID", Hunter = "HUNTER", Mage = "MAGE", Paladin = "PALADIN", Priest = "PRIEST", Rogue = "ROGUE", Shaman = "SHAMAN", Warlock = "WARLOCK", Warrior = "WARRIOR" }
local PLACES = { QuestTake = true, QuestTakeRepeat = true, QuestTakeLow = true, QuestTakeHigh = true, Flight = true, FlightHorde = true, FlightAlliance = true, FlightNeutral = true, Vendor = true, Repair = true, Barber = true, Auction = true, ClassTrainer = true, ProfessionTrainer = true, Inn = true }

function VGA.MapMark.read_scale(kind)
    if kind:sub(1, #PARTY) == PARTY then return PARTY_SCALE end
    if PLACES[kind] then return PLACE end
    return 1
end

function VGA.MapMark.read_kind_size(size, kind)
    local sized = size * VGA.MapMark.read_scale(kind)
    if kind:sub(1, #PARTY) ~= PARTY then return sized end
    return sized - VGA.Scale.read_draft_size(PARTY_LESS)
end

function VGA.MapMark.read_size(tier)
    return VGA.Scale.read_draft_size(SIZES[tier] or SIZES.zone)
end

local function update_card_place(mark)
    local gap = mark.canvas.card_left
    if not gap then
        GameTooltip:SetOwner(mark, "ANCHOR_RIGHT")
        return
    end
    GameTooltip:SetOwner(mark, "ANCHOR_NONE")
    GameTooltip:ClearAllPoints()
    GameTooltip:SetPoint("BOTTOMRIGHT", mark, "TOP", mark.canvas:GetLeft() - mark:GetCenter() - VGA.Scale.read_draft_size(gap), 0)
end

function VGA.MapMark.render_card(card)
    GameTooltip:AddLine(card[1], colours.gold[1], colours.gold[2], colours.gold[3])
    for index = 2, #card do GameTooltip:AddLine(card[index], colours.ink[1], colours.ink[2], colours.ink[3], true) end
    GameTooltip:Show()
end

local function render_mark_entered(mark)
    local card = mark.item and mark.item.card
    if not card then return end
    update_card_place(mark)
    VGA.MapMark.render_card(card)
end

function VGA.MapMark.create_box(frame)
    local box = { surface = VGA.Surface.create(frame, { layer = "BACKGROUND", level = 0 }), ring = VGA.Ring.create(frame, { layer = "BORDER", level = 0 }) }
    VGA.Surface.update(box.surface, { top = PLATE_GROUND, bottom = PLATE_GROUND, alpha = PLATE_ALPHA, radius = 1 })
    VGA.Ring.update(box.ring, { thickness = 1, colour = { 1, 1, 1 }, alpha = PLATE_EDGE })
    return box
end

function VGA.MapMark.update_box(box, side, round)
    local radius = math.max(1, math.floor(side * (round and 0.5 or PLATE_RADIUS) + 0.5))
    VGA.Surface.update(box.surface, { radius = radius })
    VGA.Ring.update(box.ring, { rounding = radius })
end

local function render_mark_left()
    GameTooltip:Hide()
end

local function render_mark_clicked(mark, button)
    local item = mark.item
    if item and item.on_click then item.on_click(item, button) end
end

local update_look

function VGA.MapMark.create(canvas, plan)
    local mark = CreateFrame("Button", nil, canvas.marks)
    mark.canvas = canvas
    mark:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    mark.plate = CreateFrame("Frame", nil, mark)
    mark.plate:SetPoint("CENTER")
    mark.plate:SetFrameLevel(mark:GetFrameLevel())
    mark.box = VGA.MapMark.create_box(mark.plate)
    mark.glow = mark:CreateTexture(nil, "BACKGROUND")
    mark.glow:SetPoint("CENTER")
    mark.glow:SetTexture(VGA.MEDIA .. "Sign\\Glow")
    mark.picture = mark:CreateTexture(nil, "ARTWORK")
    mark.picture:SetPoint("CENTER")
    mark:SetScript("OnEnter", render_mark_entered)
    mark:SetScript("OnLeave", render_mark_left)
    mark:SetScript("OnClick", function(self, button) VGA.Safely.update("map mark click", render_mark_clicked, self, button) end)
    update_look(mark, plan.kind, VGA.MapMark.read_size("zone"))
    return mark
end

function VGA.MapMark.read_sign(kind)
    return SIGNS[kind]
end

function VGA.MapMark.read_picture(kind)
    local sign = SIGNS[kind]
    return VGA.MEDIA .. (sign and "Sign\\" .. sign or "Map\\" .. kind), FAINT[kind]
end

local function read_class_colour(kind)
    local class = CLASSES[kind:sub(#PARTY + 1)]
    local colour = class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
    if not colour then return nil end
    return { colour.r, colour.g, colour.b }
end

local function update_mark_picture(mark)
    local picture, kind, own = mark.picture, mark.kind, mark.sign
    local party = kind:sub(1, #PARTY) == PARTY
    local sign = own or SIGNS[party and PARTY or kind]
    picture:SetTexture(VGA.MEDIA .. (sign and "Sign\\" .. sign or "Map\\" .. kind))
    local colour = party and read_class_colour(kind) or nil
    picture:SetDesaturated(colour ~= nil)
    if colour then picture:SetVertexColor(colour[1], colour[2], colour[3], 1) else picture:SetVertexColor(1, 1, 1, 1) end
    picture:SetAlpha(FAINT[kind] or 1)
    mark.plate:SetAlpha(FAINT[kind] or 1)
    local framed = not (BARE[kind] or party)
    mark.plate:SetShown(framed and not mark.canvas.bare)
    mark.glow:SetShown(framed and mark.canvas.bare == true)
    mark.glow:SetAlpha(FAINT[kind] or 1)
end

function VGA.MapMark.update_turned(mark, size, facing)
    mark.size, mark.facing = size, facing
    mark.picture:SetSize(size, size)
    local plate = size * PLATE
    mark.plate:SetSize(plate, plate)
    mark.glow:SetSize(size * GLOW, size * GLOW)
    VGA.MapMark.update_box(mark.box, plate)
    mark.picture:SetRotation(facing or 0)
    local hit = math.max(plate, VGA.Scale.read_draft_size(HIT))
    mark:SetSize(hit, hit)
end

local function update_kind(mark, kind)
    mark.kind = kind
    update_mark_picture(mark)
end

local function update_sign(mark, sign)
    mark.sign = sign or nil
    if mark.kind then update_mark_picture(mark) end
end

function update_look(mark, kind, size, facing)
    update_kind(mark, kind)
    VGA.MapMark.update_turned(mark, size, facing)
end

function VGA.MapMark.update_at(mark, x, y)
    mark.x, mark.y = x, y
    mark:ClearAllPoints()
    mark:SetPoint("CENTER", mark.canvas, "TOPLEFT", x, -y)
end

local function update_size(mark, size)
    VGA.MapMark.update_turned(mark, size, mark.facing)
end

local function update_facing(mark, facing)
    VGA.MapMark.update_turned(mark, mark.size, facing or nil)
end

local function update_x(mark, x)
    mark.x = x
    if mark.y then VGA.MapMark.update_at(mark, x, mark.y) end
end

local function update_y(mark, y)
    mark.y = y
    if mark.x then VGA.MapMark.update_at(mark, mark.x, y) end
end

VGA.MapMark.PLAN = {
    { "kind", "string", update_kind },
    { "sign", "string|false", update_sign },
    { "size", "number", update_size },
    { "facing", "number|false", update_facing },
    { "x", "number", update_x },
    { "y", "number", update_y },
}

function VGA.MapMark.update(mark, plan)
    VGA.Plan.update(mark, plan, VGA.MapMark.PLAN)
end
