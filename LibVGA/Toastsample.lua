-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: the toasts' samples (K1099): the owner on 30 November 2026, of the brush stroke toasts (K1098): »kann ich auch das auch ohne rare per button oder command testen?«, asked, »/vga toast mit Wahl«. The command »/vga toast« shows LibVGA's centred toasts with sample words, each fading as any other, nothing written and nothing asked of the game: »ort« a known place, white, »entdeckung« a discovery, gold, »rare« a rare creature with a long name, ice blue, »elite« a rare elite, its chevron gold; without a word the place, the rare and the elite together. The words are names, the discovery's line the player's own language's. One task: show the samples.

-- {K1152} {K1151} {K1099} {K1098}

local VGA = LibVGA
VGA.ToastSample = {}
VGA.ToastSample.PLAN = {
    { "word", "string" },
}

local function read_samples()
    local texts = VGA.TEXTS
    return {
        ort = { line = "Westhain", second = "Brückenhof", kind = "place", key = "place", ornate = true, centred = true },
        entdeckung = { line = "Westhain", second = texts.discovery_word .. " · " .. string.format(texts.discovery_xp, 120), kind = "discovery", key = "place", ornate = true, centred = true },
        rare = { line = "Alte Mystikerin Grimmschnauze", kind = "rare", key = "sample:rare", centred = true, tinted = true, chevron = "ice" },
        elite = { line = "Goldmähne", kind = "rare", key = "sample:elite", centred = true, tinted = true, chevron = "rareelite" },
    }
end

function VGA.ToastSample.render(plan)
    local word = plan.word
    local samples = read_samples()
    local chosen = samples[word or ""]
    if chosen then
        VGA.Toast.render(chosen)
        return
    end
    for _, name in ipairs({ "ort", "rare", "elite" }) do VGA.Toast.render(samples[name]) end
end
