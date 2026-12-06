-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's offer fold, a meta-object (K0860) made once for a result that opens in place, as the game's own auction house opens its rows (K1225; manual/view/vga-auction-open.html A-D, manual/view/vga-auction-open-buy.html E0-K2): LibVGA's item row, public as fold.row so its owner lays the columns after the name, with a thin chevron at its left - the navigation's, sized to the face, pointing right in the quiet grey while closed and down in gold while open, the row then on its faint gold ground -; open, beneath it in a box of LibVGA's group the column heads, one of LibVGA's offer rows for every offer line, each with its gold ring unseen at rest and gold when chosen (family rule 29), or the one line »Angebote werden geladen …« while the game answers; then the buying line - a text at the left, LibVGA's stepper, its place kept empty where the plan names none, and the gold button at the right, as wide as its wider word so »Kaufen« turns into »Bestätigen« in place, taking no click for the first 0.4 seconds after it turned, so a double click never buys -; and at most one message line beneath it, red for an alarm, else quiet, which never moves the button. Its owner fills every area by a plan and hears only what the player did: opened or closed the row, chose a line, stepped the quantity, pressed the button. VGA.OfferFold.read_height gives the height it took, for the list's open place (VGA.List, plan.open).

-- {K1225}

local VGA = LibVGA
VGA.OfferFold = {}
local colours = VGA.COLOURS
local CHEVRON = 9
local CHEVRON_ROOM = 22
local INDENT = 38
local SIDE = 14
local PAD = 12
local CHIP = 86
local FIGURE = 60
local APART = 10
local HEAD = 24
local LINE = 30
local LINE_GAP = 2
local BOX_AFTER = 8
local BUY = 28
local AFTER = 10
local MESSAGE_GAP = 6
local LOCK = 0.4

local function render_row_clicked(row)
    local fold = row.fold
    if fold.on_open then fold.on_open(fold) end
end

local function render_line_clicked(line)
    local fold = line.fold
    if fold.on_line then fold.on_line(fold, line.number) end
end

local function render_step(stepper, step)
    local fold = stepper.fold
    if fold.on_step then fold.on_step(fold, step) end
end

local function render_buy(button)
    local fold = button.fold
    if fold.locked_until and GetTime() < fold.locked_until then return end
    if fold.on_buy then fold.on_buy(fold) end
end

local function create_head(fold, x)
    local head = VGA.Text.create(fold.offers, { kind = "caption", colour = colours.quiet })
    head:SetJustifyH(x)
    return head
end

function VGA.OfferFold.create(parent, plan)
    local fold = CreateFrame("Frame", nil, parent)
    fold.on_open, fold.on_line, fold.on_step, fold.on_buy = plan.on_open, plan.on_line, plan.on_step, plan.on_buy
    local row_plan = {}
    for key, value in pairs(plan.row or {}) do row_plan[key] = value end
    row_plan.choosable, row_plan.on_click = true, render_row_clicked
    fold.row = VGA.ItemRow.create(fold, row_plan)
    fold.row.fold = fold
    fold.row:SetPoint("TOPLEFT", fold, "TOPLEFT")
    fold.chevron = fold.row:CreateTexture(nil, "ARTWORK")
    fold.chevron:SetTexture(VGA.MEDIA .. "NaviChevron")
    fold.chevron:SetTexCoord(0, 1, 0.25, 0.75)
    fold.offers = VGA.Group.create(fold)
    fold.heads = { create_head(fold, "LEFT"), create_head(fold, "LEFT"), create_head(fold, "LEFT"), create_head(fold, "RIGHT") }
    fold.lines = {}
    fold.loading = VGA.Text.create(fold.offers, { kind = "small", colour = colours.quiet })
    fold.words = VGA.Text.create(fold, { kind = "small", colour = colours.quiet })
    fold.tick = VGA.Tick.create(fold)
    fold.words:SetJustifyH("LEFT")
    fold.words:SetWordWrap(false)
    fold.stepper = VGA.Stepper.create(fold, { on_step = render_step })
    fold.stepper.fold = fold
    fold.button = VGA.Button.create(fold, { kind = "gold", words = VGA.TEXTS.buy_now, room = VGA.TEXTS.confirm, on_click = render_buy })
    fold.button.fold = fold
    fold.message = VGA.Text.create(fold, { kind = "small", colour = colours.quiet })
    fold.message:SetJustifyH("LEFT")
    fold.message:SetWordWrap(true)
    return fold
end

VGA.OfferFold.PLAN = {
    { "row", "table" },
    { "on_open", "function" },
    { "on_line", "function" },
    { "on_step", "function" },
    { "on_buy", "function" },
    { "open", "boolean" },
    { "width", "number" },
    { "row_height", "number" },
    { "heads", "table|false" },
    { "lines", "table" },
    { "loading", "boolean" },
    { "words", "string|false" },
    { "done", "boolean" },
    { "stepper", "number|false" },
    { "button", "table" },
    { "message", "string|false" },
    { "alarm", "boolean" },
}

local function update_chevron(fold, open)
    local size = VGA.Scale.read_draft_size(CHEVRON)
    local tint = open and colours.gold or colours.quiet
    fold.chevron:SetSize(size, math.floor(size / 2 + 0.5))
    fold.chevron:ClearAllPoints()
    fold.chevron:SetPoint("LEFT", fold.row, "LEFT", VGA.Scale.read_draft_size(PAD), 0)
    fold.chevron:SetRotation(open and math.pi or -math.pi / 2)
    fold.chevron:SetVertexColor(tint[1], tint[2], tint[3], 1)
end

local function read_line(fold, number)
    local line = fold.lines[number]
    if line then return line end
    line = VGA.OfferRow.create(fold.offers)
    line.fold, line.number = fold, number
    line:EnableMouse(true)
    line:SetScript("OnMouseUp", render_line_clicked)
    fold.lines[number] = line
    return line
end

local function update_heads(fold, heads, width)
    local shown = heads and true or false
    local pad, middle = VGA.Scale.read_draft_size(PAD), -VGA.Scale.read_draft_size(HEAD) / 2
    local lefts = { pad, pad + VGA.Scale.read_draft_size(CHIP + APART), pad + VGA.Scale.read_draft_size(CHIP + FIGURE + 2 * APART) }
    for index, head in ipairs(fold.heads) do
        local word = shown and heads[index] or false
        head:SetShown(word and true or false)
        head:SetText(word and VGA.Text.read_capitals(word) or "")
        head:ClearAllPoints()
        if index <= #lefts then
            head:SetPoint("LEFT", fold.offers, "TOPLEFT", lefts[index], middle)
        else
            head:SetPoint("RIGHT", fold.offers, "TOPLEFT", width - pad, middle)
        end
    end
end

local function update_lines(fold, kept, width)
    local top = kept.heads and VGA.Scale.read_draft_size(HEAD) or 0
    local step = VGA.Scale.read_draft_size(LINE) + LINE_GAP
    local lines = kept.loading and {} or kept.lines or {}
    for number, line_plan in ipairs(lines) do
        local line = read_line(fold, number)
        local plan = { width = width }
        for key, value in pairs(line_plan) do plan[key] = value end
        line:Show()
        line:ClearAllPoints()
        line:SetPoint("TOPLEFT", fold.offers, "TOPLEFT", 0, -(top + (number - 1) * step))
        line:SetSize(width, VGA.Scale.read_draft_size(LINE))
        VGA.OfferRow.update(line, plan)
    end
    for number = #lines + 1, #fold.lines do fold.lines[number]:Hide() end
    fold.loading:SetShown(kept.loading or false)
    fold.loading:SetText(VGA.TEXTS.offers_loading)
    fold.loading:ClearAllPoints()
    fold.loading:SetPoint("CENTER", fold.offers, "TOP", 0, -(top + VGA.Scale.read_draft_size(LINE) / 2))
    local count = kept.loading and 1 or #lines
    return top + math.max(count, 1) * step - LINE_GAP
end

local function update_buying(fold, kept, width, top)
    local indent, side, gap = VGA.Scale.read_draft_size(INDENT), VGA.Scale.read_draft_size(SIDE), VGA.Scale.read_draft_size(PAD)
    local middle = -(top + VGA.Scale.read_draft_size(BUY) / 2)
    local button = kept.button or {}
    local confirm = button.confirm and true or false
    if confirm and not fold.confirming then fold.locked_until = GetTime() + LOCK end
    if not confirm then fold.locked_until = nil end
    fold.confirming = confirm
    VGA.Button.update(fold.button, { words = button.words or VGA.TEXTS.buy_now, enabled = button.enabled or false })
    fold.button:ClearAllPoints()
    fold.button:SetPoint("RIGHT", fold, "TOPLEFT", width - side, middle)
    VGA.Stepper.update(fold.stepper, { number = kept.stepper or 1 })
    fold.stepper:SetShown(kept.stepper ~= nil and kept.stepper ~= false)
    fold.stepper:ClearAllPoints()
    fold.stepper:SetPoint("RIGHT", fold.button, "LEFT", -gap, 0)
    local ink = kept.done and colours.green or colours.quiet
    local room = kept.done and VGA.Tick.read_room() or 0
    fold.tick:SetSize(VGA.Tick.read_room(), VGA.Tick.read_room())
    fold.tick:ClearAllPoints()
    fold.tick:SetPoint("LEFT", fold, "TOPLEFT", indent, middle)
    VGA.Tick.update(fold.tick, { kept = kept.done and true or false })
    fold.words:SetText(kept.words or "")
    fold.words:SetTextColor(ink[1], ink[2], ink[3], 1)
    fold.words:ClearAllPoints()
    fold.words:SetPoint("LEFT", fold, "TOPLEFT", indent + room, middle)
    fold.words:SetWidth(math.max(width - indent - room - side - fold.button:GetWidth() - VGA.Stepper.read_width() - 2 * gap, 1))
end

local function update_message(fold, kept, width, top)
    local indent, side = VGA.Scale.read_draft_size(INDENT), VGA.Scale.read_draft_size(SIDE)
    local shown = kept.message ~= nil and kept.message ~= false
    local ink = kept.alarm and colours.red or colours.quiet
    fold.message:SetShown(shown)
    fold.message:SetText(shown and kept.message or "")
    fold.message:SetTextColor(ink[1], ink[2], ink[3], 1)
    fold.message:SetWidth(math.max(width - indent - side, 1))
    fold.message:ClearAllPoints()
    fold.message:SetPoint("TOPLEFT", fold, "TOPLEFT", indent, -top)
    if not shown then return 0 end
    return VGA.Text.read_height(fold.message) + VGA.Scale.read_draft_size(AFTER)
end

local function update_open_parts(fold, open)
    for _, part in ipairs({ fold.offers, fold.words, fold.stepper, fold.button, fold.message }) do part:SetShown(open) end
end

function VGA.OfferFold.update(fold, plan)
    VGA.Plan.update_kept(fold, plan, VGA.OfferFold.PLAN)
    local kept = fold.plan
    local open = kept.open and true or false
    local row = kept.row_height or VGA.Scale.read_draft_size(LINE)
    update_chevron(fold, open)
    VGA.ItemRow.update(fold.row, { chosen = open })
    update_open_parts(fold, open)
    fold.height = row
    if not (open and kept.width) then
        fold.row:SetSize(fold:GetWidth(), fold:GetHeight())
        return
    end
    local width, indent, side = kept.width, VGA.Scale.read_draft_size(INDENT), VGA.Scale.read_draft_size(SIDE)
    local inner = width - indent - side
    fold.row:SetSize(width, row)
    fold.offers:ClearAllPoints()
    fold.offers:SetPoint("TOPLEFT", fold, "TOPLEFT", indent, -row)
    update_heads(fold, kept.heads, inner)
    local box = update_lines(fold, kept, inner)
    fold.offers:SetSize(inner, box)
    VGA.Group.update(fold.offers)
    local buy_top = row + box + VGA.Scale.read_draft_size(BOX_AFTER)
    update_buying(fold, kept, width, buy_top)
    local message_top = buy_top + VGA.Scale.read_draft_size(BUY + MESSAGE_GAP)
    local message = update_message(fold, kept, width, message_top)
    fold.height = buy_top + VGA.Scale.read_draft_size(BUY + AFTER) + message
    fold.stepper:SetShown(kept.stepper ~= nil and kept.stepper ~= false)
end

function VGA.OfferFold.read_height(fold)
    return fold.height or VGA.Scale.read_draft_size(LINE)
end

function VGA.OfferFold.read_inset()
    return VGA.Scale.read_draft_size(CHEVRON_ROOM)
end
