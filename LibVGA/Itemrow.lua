-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's item row, as the accepted catalogue draws it (manual/view/vga-catalogue.html »Liste mit Kopf und Gegenstandszeile«, K0775) after the auction house's rows (manual/view/vga-auctions.html .results .r; K0632): a row of LibVGA's list showing one item - its picture 26 draft pixels square at the row's left - at least four draft pixels in, alike in every list whether its rows can be chosen or not, so a gold ring never crosses it (T0064) -, veiled where the player cannot use it (VGA.Unusable.create), its name beside it in LibVGA's one quality colour - rare and epic a shade brighter so they read on the dark ground (K0700) -, held to its column and ended in »…«; a row that can be chosen is a button and, chosen, lies on a faint gold ground in a fine gold ring. The item's tooltip opens only over its picture and its name, following the pointer sixteen pixels to its right and thirty-two above it (VGA.ItemRow.update_tip_owner, K0787), never over the rest of the row, so the row's other parts stay usable (VGA.ItemRow.create_hover, K0786). A row may show its picture in a cell - the ground, the edge in the item's quality colour from uncommon up, else the slot's grey, the count at its lower right (plan.cell) - and a second, quiet line under the name (item.sub), the name then bold, as the windows of the game's figures draw them (K0836). Its user fills the columns after the name and says what hovering and clicking do (K0785). VGA.Item.read_quality_colour is every item name's colour. The comparison tooltips the game hangs beside an item row's tooltip - »Ausgerüstet«, at a merchant shown at once - end with it at its bottom, on the side the game chose, so they too stay above the pointer and the rows beneath stay readable (K0842). A row may carry a tag after its name - a chip with a picture and a word (item.tag, K0848), or LibVGA's sign (VGA.Sign.create, K0857), its word as its tooltip and a click on it the row's, as the merchant's answer in the talk carries the gold anvil for »Reparatur« (item.tag.sign, K0855) -, the name giving way to it. A row asked for more lines (item.lines) breaks its name over up to that many, ending only the last in »…«, and VGA.ItemRow.read_height gives the height that holds it, six draft pixels above and below, never less than the row's own (K0866). A row given a click is a button, and a row asked to (plan.lit) lies on a faint gold ground while the mouse is over it, its tooltip's part too; its cell rims a quest item in gold with a small gold question mark at its lower left (item.quest, VGA.Cell.create_quest), a fixed item with the two blue rounded corners of the bags (item.pinned, VGA.Cell.create_pinned, K0901), its second line may take a colour of its own (item.sub_colour), money stands in its name's place in LibVGA's money, bold (item.money, in copper), and a row taken is greyed - the cell's picture, edge, count and mark without colour and darkened, the name, its second line and the money in LibVGA's grey - in its place, as the loot's rows show it (item.taken, manual/view/vga-loot.html C, K0874). The row owns its item's tooltip (K0911): its user only names how the game fills it (plan.tip(line, tip), true where it filled it - SetMerchantItem, SetQuestItem, SetTrainerService and their kin), and the row sets its owner, shows it over picture and name and hides it on leaving, alike in every list; a row whose picture is to be veiled red though the game has no item to ask is told so (item.unusable, K0933); the veil lies on the frame that holds the picture - the cell where there is one -, never beneath it (K0934); a row of a list that is only shown, not chosen from, is told so (item.choosable = false) and then takes no click and shows no choice, its tooltip kept, as the rewards of a quest offered. A row asked for actions (plan.actions, each { pictures = { off, on }, tips = { off, on }, on_change }) carries LibVGA's row actions at its right edge, twelve draft pixels in, their states given at each laying (plan.states) - the sell list's star and eye (VGA.RowActions, K1221) -, VGA.ItemRow.read_actions_width the room they take from its right. A row's second line may break over several lines (item.sub_lines), name and second line then laid from the picture's top and VGA.ItemRow.read_height counting both - the bank's offer of a tab (K1330). A row may show in its picture's place a level - LibVGA's framed chip with the figure in a colour of its own (item.level = { figure, colour }) - and its name in a colour of its own over its quality's (item.colour), as the quest log's quests in the difficulty colour, yellow or sky blue (K1407). A row carries an item only; a heading among a list's items is LibVGA's list heading, laid by the list (VGA.ListHeading, K1250). The game keeps SetPropagateMouseClicks for its own code in a fight (a protected function); a row made in a fight passes its hover's click on to the row itself instead, as on a client without it (K0993). A place standing empty for something to be laid in (item.empty) shows its cell as a fine dashed line and its words, if any, small and greyed - the trade's free places (K1391). An item to be marked (item.shimmer) shimmers on its cell as the bags' new items do, LibVGA's shimmer laid each frame while it is so - the trade's item enchanted (K1393). Since K1541 a lit row tells its user when it lights under the mouse and goes out (plan.on_lit), and may be held lit from outside (plan.lighted), the mouse leaving then not putting it out.

-- {K1541} {K1421} {K1407} {K1393} {K1391} {K1330} {K1250} {K1198} {K1166} {K1164} {K1147} {K1146} {K1142} {K1129} {K0993} {K0934} {K0933} {K0911} {K0901} {K0874} {K0866} {K0857} {K0855} {K0848} {K0842} {K0836} {K0787} {K0786} {K0785} {K0700} {K0632} {K0775}

local VGA = LibVGA
VGA.ItemRow = {}
local WRAP_ROOM = 6
local colours = VGA.COLOURS
local ICON = 26
local CELL_EDGE = 2
local SLOT_EDGE = { 0.18, 0.192, 0.22 }
local UNCOMMON = 2
local CHOSEN_ALPHA = 0.08
local LIT_ALPHA = 0.08
local DIMMED = 0.6
local LUMA = { 0.2126, 0.7152, 0.0722 }
local RADIUS = 8
local ACTIONS_PAD = 12
local EDGE_INSET = 4
local function update_line_lit(line)
    line.light:Show()
    if line.on_lit then line.on_lit(line, true) end
end

local function update_line_unlit(line)
    if line.IsMouseOver and line:IsMouseOver() then return end
    if not (line.plan and line.plan.lighted) then line.light:Hide() end
    if line.on_lit then line.on_lit(line, false) end
end

local function render_hover_entered(hover)
    if hover.line.light then update_line_lit(hover.line) end
    if hover.on_enter then hover.on_enter(hover.line) end
end

local function render_hover_left(hover)
    if hover.line.light then update_line_unlit(hover.line) end
    if hover.on_leave then hover.on_leave(hover.line) end
end

local function render_hover_clicked(hover, button)
    if hover.line.Click then hover.line:Click(button) end
end

local function create_hover(line, on_enter, on_leave)
    local hover = CreateFrame("Frame", nil, line)
    hover.line, hover.on_enter, hover.on_leave = line, on_enter, on_leave
    hover:EnableMouse(true)
    if hover.SetPropagateMouseClicks and not InCombatLockdown() then hover:SetPropagateMouseClicks(true) else hover:SetScript("OnMouseUp", render_hover_clicked) end
    hover:SetScript("OnEnter", render_hover_entered)
    hover:SetScript("OnLeave", render_hover_left)
    line.hover = hover
    return hover
end

local function update_hover(line, picture, name, size)
    local gap, words, room = VGA.Scale.read_size(-4), VGA.Text.read_width(name), name:GetWidth()
    if room and room > 1 then words = math.min(words, room) end
    line.hover:ClearAllPoints()
    line.hover:SetPoint("LEFT", picture, "LEFT")
    line.hover:SetSize(size + gap + words, size)
end

local function create_chosen_look(line)
    line.fill = VGA.Surface.create(line, { layer = "BACKGROUND", level = 0 })
    line.ring = VGA.Ring.create(line, { layer = "OVERLAY", level = 0 })
end

local function create_lit_look(line)
    line.light = line:CreateTexture(nil, "BACKGROUND")
    line.light:SetAllPoints()
    line.light:SetColorTexture(colours.gold[1], colours.gold[2], colours.gold[3], LIT_ALPHA)
    line.light:Hide()
    line:SetScript("OnEnter", update_line_lit)
    line:SetScript("OnLeave", update_line_unlit)
end

local function render_tip_shown(line)
    VGA.PointerTip.update(GameTooltip, line)
    if line.tip(line, GameTooltip) then return GameTooltip:Show() end
    GameTooltip:Hide()
end

local function render_tip_hidden()
    GameTooltip:Hide()
end

local function render_actions_entered(frame)
    VGA.RowActions.update_hovered(frame.vga_actions, true)
end

local function render_actions_left(frame)
    VGA.RowActions.update_hovered(frame.vga_actions, false)
end

local function create_actions(line, actions)
    line.actions = VGA.RowActions.create(line, { actions = actions })
    for _, frame in ipairs({ line, line.hover }) do
        frame.vga_actions = line.actions
        frame:HookScript("OnEnter", render_actions_entered)
        frame:HookScript("OnLeave", render_actions_left)
    end
end

local function update_states(line, states)
    if not line.actions then return end
    VGA.RowActions.update(line.actions, { states = states })
    line.actions:ClearAllPoints()
    line.actions:SetPoint("RIGHT", line, "RIGHT", -VGA.Scale.read_draft_size(ACTIONS_PAD), 0)
end

function VGA.ItemRow.read_actions_width(line)
    if not line.actions then return 0 end
    return VGA.RowActions.read_width(#line.actions.actions) + VGA.Scale.read_draft_size(ACTIONS_PAD)
end

function VGA.ItemRow.create(parent, plan)
    local line = CreateFrame((plan.choosable or plan.on_click) and "Button" or "Frame", nil, parent)
    line:EnableMouse(true)
    if plan.choosable then create_chosen_look(line) end
    if plan.lit then create_lit_look(line) end
    if plan.cell then
        line.cell = VGA.CellDress.create(CreateFrame("Frame", nil, line), { ground = 0 })
        line.count = VGA.Text.create(line.cell, { kind = "figures_small", colour = colours.ink })
    end
    line.icon = (line.cell or line):CreateTexture(nil, "ARTWORK")
    line.unusable = VGA.Unusable.create(line.cell or line, { picture = line.icon })
    line.name = VGA.Text.create(line, { kind = "body", colour = colours.ink })
    line.name:SetJustifyH("LEFT")
    line.name:SetWordWrap(false)
    if plan.on_click then line:SetScript("OnClick", plan.on_click) end
    line.tip, line.on_lit = plan.tip, plan.on_lit
    if plan.tip then create_hover(line, render_tip_shown, render_tip_hidden) else create_hover(line, plan.on_enter, plan.on_leave) end
    if plan.actions then create_actions(line, plan.actions) end
    return line
end

local function create_sub(line)
    local text = VGA.Text.create(line, { kind = "small", colour = colours.quiet })
    text:SetJustifyH("LEFT")
    text:SetWordWrap(false)
    return text
end

local function read_cell_ink(colour, taken)
    if not taken then return colour end
    local grey = (colour[1] * LUMA[1] + colour[2] * LUMA[2] + colour[3] * LUMA[3]) * DIMMED
    return { grey, grey, grey }
end

local function read_rim(item)
    if item.quest then return colours.gold end
    if (item.quality or 1) >= UNCOMMON then return VGA.Item.read_quality_colour(item.quality) end
    return SLOT_EDGE
end

local function update_quest_mark(line, item)
    VGA.CellDress.update(line.cell, { quest = item.quest == true and read_cell_ink(colours.gold, item.taken) or false })
end

local function update_cell_look(line, item, size)
    local cell, edge = line.cell, VGA.Scale.read_draft_size(CELL_EDGE)
    cell:SetSize(size, size)
    VGA.CellDress.update(cell, { radius = VGA.Scale.read_draft_size(6), ground_colour = colours.ground, thickness = edge, colour = read_cell_ink(read_rim(item), item.taken), picture = line.icon, count = line.count, inset = edge + 1 })
    local ink = read_cell_ink(colours.ink, item.taken)
    line.count:SetFontObject(VGA.Face.read_font("figures_small"))
    line.count:SetTextColor(ink[1], ink[2], ink[3], 1)
    line.count:SetText(item.count and item.count > 1 and item.count or "")
    update_quest_mark(line, item)
    VGA.CellDress.update(line.cell, { pinned = item.pinned == true, empty = item.empty == true })
end

local function update_picture_taken(picture, taken)
    local light = taken and DIMMED or 1
    picture:SetDesaturated(taken == true)
    picture:SetVertexColor(light, light, light)
end

local function update_words(line, item, holder, gap, width)
    local colour = (item.taken or item.empty) and colours.greyed or item.colour or VGA.Item.read_quality_colour(item.quality)
    VGA.Text.update(line.name, { lines = item.lines or 1 })
    line.name:SetText(item.money and "" or item.name)
    line.name:SetTextColor(colour[1], colour[2], colour[3], 1)
    line.name:ClearAllPoints()
    line.name:SetWidth(width)
    if line.sub then line.sub:SetShown(item.sub ~= nil) end
    if not item.sub then return line.name:SetPoint("LEFT", holder, "RIGHT", gap, 0) end
    local ink = item.taken and colours.greyed or item.sub_colour or colours.quiet
    line.sub:SetText(item.sub)
    line.sub:SetTextColor(ink[1], ink[2], ink[3], 1)
    line.sub:SetWidth(width)
    line.sub:ClearAllPoints()
    VGA.Text.update(line.sub, { lines = item.sub_lines or 1 })
    if item.sub_lines then
        line.name:SetPoint("TOPLEFT", holder, "TOPRIGHT", gap, 0)
        return line.sub:SetPoint("TOPLEFT", line.name, "BOTTOMLEFT", 0, -1)
    end
    line.name:SetPoint("BOTTOMLEFT", holder, "RIGHT", gap, 0)
    line.sub:SetPoint("TOPLEFT", holder, "RIGHT", gap, -1)
end

local function render_sign_clicked(sign)
    local line = sign:GetParent()
    local click = line:GetScript("OnClick")
    if click then click(line, "LeftButton") end
end

local function read_tag(line, tag)
    if tag.sign then
        line.sign = line.sign or VGA.Sign.create(line, { on_click = render_sign_clicked })
        VGA.Sign.update(line.sign, { name = tag.sign, colour = tag.colour or false, word = tag.word or false })
        return line.sign
    end
    line.tag = line.tag or VGA.Chip.create(line)
    VGA.Chip.update(line.tag, { kind = tag.kind or "grey", arrow = tag.picture or false, figure = tag.word or "" })
    return line.tag
end

local function update_tag(line, item, gap, width)
    if line.tag then line.tag:Hide() end
    if line.sign then line.sign:Hide() end
    if not item.tag then return end
    local tag = read_tag(line, item.tag)
    tag:Show()
    local room = math.max(1, width - tag:GetWidth() - gap)
    line.name:SetWidth(room)
    local said = math.min(math.ceil(VGA.Text.read_width(line.name)), room)
    tag:ClearAllPoints()
    tag:SetPoint("LEFT", line.name, "LEFT", said + gap, 0)
end

local function update_money_name(line, item, holder, gap)
    if item.money and not line.money_name then
        line.money_name = VGA.Money.create(line, { colour = colours.ink, kind = "bold" })
    end
    if line.money_name then line.money_name:SetShown(item.money ~= nil) end
    if not item.money then return end
    VGA.Money.update(line.money_name, { copper = item.money or 0 })
    VGA.Money.update(line.money_name, { greyed = item.taken == true })
    line.money_name:ClearAllPoints()
    line.money_name:SetPoint(item.sub and "BOTTOMLEFT" or "LEFT", holder, "RIGHT", gap, 0)
    line.hover:SetWidth(holder:GetWidth() + gap + line.money_name.vga_width)
end

local function render_shimmer_frame(cell)
    VGA.Shimmer.update_phase(cell, VGA.Shimmer.read_phase(), cell:GetWidth())
end

local function update_shimmer(line, shimmer)
    if not line.cell then return end
    if shimmer and not line.cell.vga_star then VGA.Shimmer.create(line.cell) end
    if not line.cell.vga_star then return end
    line.cell:SetScript("OnUpdate", shimmer and render_shimmer_frame or nil)
    if not shimmer then VGA.Shimmer.delete(line.cell) end
end

local function update_done(line, level, holder)
    if line.done then line.done:SetShown(level ~= nil and level.done == true) end
    if not (level and level.done) then return end
    line.done = line.done or VGA.Tick.create(line)
    VGA.Tick.update(line.done, { kept = true })
    line.done:ClearAllPoints()
    line.done:SetPoint("CENTER", holder, "CENTER", 0, 0)
end

local function update_level(line, item, holder)
    local level = item.level
    update_done(line, level, holder)
    if line.level then line.level:SetShown(level ~= nil and not level.done) end
    if not level or level.done then return end
    line.level = line.level or VGA.Chip.create(line)
    VGA.Chip.update(line.level, { kind = "grey", arrow = false, framed = not level.bare, bare = level.bare == true, font = level.bare and VGA.Face.read_font("bold") or false, figure = level.figure, colour = level.colour })
    line.level:ClearAllPoints()
    line.level:SetPoint("CENTER", holder, "CENTER", 0, 0)
end

local function update_laid(line)
    local item, left, right = line.plan.item, line.plan.left, line.plan.right
    local size, gap = VGA.Scale.read_draft_size(ICON), VGA.Scale.read_size(-4)
    line.icon:SetTexture(item.icon)
    update_picture_taken(line.icon, item.taken)
    VGA.Unusable.update(line.unusable, { item = item.id or false, unusable = item.unusable })
    if line.SetEnabled then line:SetEnabled(item.choosable ~= false) end
    local holder = line.cell or line.icon
    left = math.max(left, VGA.Scale.read_draft_size(EDGE_INSET))
    holder:SetSize(size, size)
    holder:ClearAllPoints()
    if item.sub_lines then holder:SetPoint("TOPLEFT", line, "TOPLEFT", left, -VGA.Scale.read_draft_size(WRAP_ROOM)) else holder:SetPoint("LEFT", line, "LEFT", left, 0) end
    if line.cell then update_cell_look(line, item, size) end
    update_level(line, item, holder)
    update_shimmer(line, item.shimmer == true)
    line.name:SetFontObject(VGA.Face.read_font(item.empty and "small" or item.sub and "bold" or "body"))
    if item.sub and not line.sub then line.sub = create_sub(line) end
    if line.sub then line.sub:SetFontObject(VGA.Face.read_font("small")) end
    update_words(line, item, holder, gap, math.max(1, right - left - size - gap))
    update_tag(line, item, gap, math.max(1, right - left - size - gap))
    update_hover(line, holder, line.name, size)
    update_money_name(line, item, holder, gap)
end

function VGA.ItemRow.read_height(line, least)
    local words = line.plan.item.sub_lines and line.sub and VGA.Text.read_height(line.name) + VGA.Text.read_height(line.sub) + 1 or VGA.Text.read_height(line.name)
    local said = math.ceil(words) + 2 * VGA.Scale.read_draft_size(WRAP_ROOM)
    return math.max(least, said)
end

local function update_chosen(line, chosen)
    if not line.fill then create_chosen_look(line) end
    VGA.Surface.update(line.fill, { inset = 0, radius = VGA.Scale.read_draft_size(RADIUS), top = colours.gold, bottom = colours.gold, alpha = chosen and CHOSEN_ALPHA or 0 })
    VGA.Ring.update(line.ring, { thickness = 1, colour = colours.gold, alpha = chosen and 1 or 0, rounding = false })
end

local function update_lighted(line, lighted)
    if not line.light then return end
    line.light:SetShown(lighted or (line.IsMouseOver and line:IsMouseOver()) == true)
end

VGA.ItemRow.PLAN = {
    { "choosable", "boolean" },
    { "lit", "boolean" },
    { "cell", "boolean" },
    { "tip", "any" },
    { "on_click", "function" },
    { "on_enter", "function" },
    { "on_leave", "function" },
    { "on_lit", "function" },
    { "left", "number" },
    { "right", "number" },
    { "actions", "table" },
    { "chosen", "boolean", update_chosen },
    { "lighted", "boolean", update_lighted },
    { "item", "table", update_laid },
    { "states", "table", update_states },
}

function VGA.ItemRow.update(line, plan)
    VGA.Plan.update_kept(line, plan, VGA.ItemRow.PLAN)
    VGA.Plan.update(line, plan, VGA.ItemRow.PLAN)
end
