-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's window with pages, as the accepted catalogue draws it (manual/view/vga-catalogue.html »Fenster mit Seiten«, K0775) after the settings (manual/view/vga-settings-apple.html, K0565): LibVGA's dialog with its head, pin, close and, where named, its foot (K0783); at its left the menu bar, LibVGA's sidebar of groups and entries (K0565); at its right the chosen page under its title; one page shown at a time. Its user names the title, the groups, the pages - each a key, a title and the maker that fills it - and, where it must, what follows a choice, where its pages begin and how far they keep from the edges; it lays the window by VGA.PagedWindow.update with its width and, where not the tallest page's, its height; the settings and the auction window are made so (K0790). The page keeps the gap on its right as on its left, so a list's group and the controls above it end short of the window's edge (K0839). A window whose page holds content of a fixed width - a bank tab's slots - takes its width from it, VGA.PagedWindow.read_width(window, content), the sidebar, the gaps and the frame added, so the content never runs over the edge at any size (K0896).

-- {K1198} {K1138} {K1136} {K0896} {K0839} {K0790} {K0565} {K0783} {K0775}

local VGA = LibVGA
VGA.PagedWindow = {}

local function create_pages(window, pages)
    window.pages, window.order, window.titles = {}, {}, {}
    for index, entry in ipairs(pages) do
        local page = CreateFrame("Frame", nil, window.body)
        entry.build(page)
        window.pages[entry.key] = page
        window.order[index] = entry.key
        window.titles[entry.key] = entry.title
    end
end

local function update_page(window, key)
    local plan = window.plan
    if plan.on_redirect and plan.on_redirect(window, key) then return end
    window.chosen = key
    window.heading:SetText(window.titles[key] or "")
    for name, page in pairs(window.pages) do page:SetShown(name == key) end
    VGA.Sidebar.update(window.sidebar, { chosen = key })
    if plan.on_page then plan.on_page(window, key) end
    if window.tallest then window:SetHeight(window.tallest) end
end

local WINDOW_FIELDS = { "name", "title", "foot", "buttons", "head_buttons", "band", "status", "note", "money" }

local function read_window_plan(plan)
    local made = {}
    for _, field in ipairs(WINDOW_FIELDS) do made[field] = plan[field] end
    return made
end

function VGA.PagedWindow.create(plan)
    local window = VGA.Window.create(read_window_plan(plan))
    window.vga_paged, window.plan, window.vga_pagedwindow = true, plan, {}
    create_pages(window, plan.pages)
    window.heading = VGA.Text.create(window.body, { kind = "title", colour = VGA.COLOURS.ink })
    local function render_page(_, key) update_page(window, key) end
    window.sidebar = VGA.Sidebar.create(window.body, { groups = plan.groups, on_choose = render_page })
    return window
end

local function read_band(window)
    if window.plan.page_top then return window.plan.page_top() end
    return math.ceil(window.heading:GetStringHeight()) + 2 * VGA.Scale.read_size(-2)
end

local function update_pages_placed(window, side, gap)
    local band, inset = read_band(window), window.plan.page_inset and window.plan.page_inset() or 0
    for _, page in pairs(window.pages) do
        page:ClearAllPoints()
        page:SetPoint("TOPLEFT", window.body, "TOPLEFT", side + gap, -band)
        page:SetPoint("BOTTOMRIGHT", window.body, "BOTTOMRIGHT", -inset, inset)
    end
    return band
end

local function read_tallest(window, band, side_height)
    local tallest = 0
    for _, page in pairs(window.pages) do tallest = math.max(tallest, page.wanted and math.max(page.wanted + band, side_height) or 0) end
    return tallest > 0 and VGA.Window.read_frame_height(window) + tallest or nil
end

function VGA.PagedWindow.read_width(window, content)
    return content + VGA.Sidebar.read_width(window.sidebar) + 2 * VGA.Scale.read_size(0) + 2 * VGA.Scale.read_size(-4)
end

local function update_laid(window, width)
    local height = window.vga_pagedwindow.plan.height or nil
    VGA.Window.update(window)
    local side, gap = VGA.Sidebar.read_width(window.sidebar), VGA.Scale.read_size(0)
    VGA.Sidebar.update(window.sidebar, { chosen = window.chosen })
    local side_height = VGA.Sidebar.read_height(window.sidebar)
    window.sidebar:ClearAllPoints()
    window.sidebar:SetPoint("TOPLEFT", window.body, "TOPLEFT")
    window.sidebar:SetPoint("BOTTOMLEFT", window.body, "BOTTOMLEFT")
    window.sidebar:SetWidth(side)
    window.heading:SetFontObject(VGA.Face.read_font("title"))
    window.heading:ClearAllPoints()
    window.heading:SetPoint("TOPLEFT", window.body, "TOPLEFT", side + gap, -VGA.Scale.read_size(-2))
    local band = update_pages_placed(window, side, gap)
    window.tallest = height or read_tallest(window, band, side_height)
    window:SetWidth(width)
    if window.tallest then window:SetHeight(window.tallest) end
    window.page_width = width - side - 2 * gap - 2 * VGA.Scale.read_size(-4)
    window.band = band
end

function VGA.PagedWindow.read_band(window)
    return window.band
end

local function update_chosen(window, key)
    window.chosen = key
    window.heading:SetText(window.titles[key] or "")
end

local function update_titles(window, titles)
    for key, title in pairs(titles) do window.titles[key] = title end
    window.heading:SetText(window.titles[window.chosen] or "")
end

function VGA.PagedWindow.read_page(window)
    return window.chosen
end

function VGA.PagedWindow.read_heading_height(window)
    return math.ceil(window.heading:GetStringHeight())
end

VGA.PagedWindow.PLAN = {
    { "name", "string" },
    { "title", "string" },
    { "groups", "table" },
    { "pages", "table" },
    { "on_page", "function" },
    { "on_redirect", "function" },
    { "page_top", "function" },
    { "page_inset", "function" },
    { "foot", "boolean" },
    { "buttons", "table" },
    { "head_buttons", "table" },
    { "band", "boolean" },
    { "status", "boolean" },
    { "note", "string" },
    { "money", "boolean" },
    { "chosen", "string", update_chosen },
    { "titles", "table", update_titles },
    { "height", "number|false" },
    { "width", "number", update_laid },
    { "page", "string", update_page },
}

function VGA.PagedWindow.update(window, plan)
    VGA.Plan.update_kept(window.vga_pagedwindow, plan, VGA.PagedWindow.PLAN)
    VGA.Plan.update(window, plan, VGA.PagedWindow.PLAN)
end
