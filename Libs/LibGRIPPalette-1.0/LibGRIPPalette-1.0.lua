-- LibGRIPPalette-1.0
-- The colours that the GRIP addons share, in three presets, and the preset that the game's
-- colourblind mode asks for.
-- (c) 2026 Sataana. All Rights Reserved. See LICENSE in GRIP - Core: https://github.com/JesperLive/GRIP-Core
-- Not licensed for AI training or for reuse through AI tools. See LICENSE section 3.

local MAJOR, MINOR = "LibGRIPPalette-1.0", 1
local lib = LibStub:NewLibrary(MAJOR, MINOR)
if not lib then
    return
end

lib.LIB_VERSION = MAJOR .. "-r" .. MINOR

local PRESET_NAMES = { "Default", "HighContrast", "DeuteranopiaSafe" }

-- A colour that was released once never changes inside 1.0. LibStub keeps one copy of this file
-- for all addons, the newest one, so a new value would repaint an addon that was built and
-- tested with the old one. A new look gets a preset name of its own.
--
-- Red, green, blue and alpha run from 0 to 1. The bg tokens are grounds, from the window to a
-- selected row. accent is a mark, not a ground under text. border is a hairline inside a frame,
-- borderStrong the edge of a frame or a control, borderFocus the edge of the one in use.
local PRESETS = {
    Default = {
        bgMain = { 0.102, 0.102, 0.180, 1 }, -- #1a1a2e
        bgPanel = { 0.086, 0.129, 0.243, 1 }, -- #16213e
        bgInput = { 0.059, 0.090, 0.161, 1 }, -- #0f1729
        bgButton = { 0.118, 0.176, 0.290, 1 }, -- #1e2d4a
        bgRowHover = { 0.059, 0.204, 0.376, 1 }, -- #0f3460
        bgRowSelected = { 0.325, 0.204, 0.514, 1 }, -- #533483
        accent = { 0.922, 0.337, 0.431, 1 }, -- #eb566e
        gripGreen = { 0.000, 0.800, 0.400, 1 }, -- #00cc66
        gold = { 1.000, 0.843, 0.000, 1 }, -- #ffd700
        textPrimary = { 0.933, 0.933, 1.000, 1 }, -- #eeeeff
        textWarning = { 1.000, 0.800, 0.000, 1 }, -- #ffcc00
        textError = { 1.000, 0.592, 0.592, 1 }, -- #ff9797
        textSuccess = { 0.000, 0.800, 0.400, 1 }, -- #00cc66
        border = { 0.200, 0.200, 0.333, 1 }, -- #333355
        borderStrong = { 0.440, 0.440, 0.640, 1 }, -- #7070a3
        borderFocus = { 0.549, 0.549, 0.851, 1 }, -- #8c8cd9
    },
    HighContrast = {
        bgMain = { 0.000, 0.000, 0.000, 1 }, -- #000000
        bgPanel = { 0.050, 0.050, 0.050, 1 }, -- #0d0d0d
        bgInput = { 0.000, 0.000, 0.000, 1 }, -- #000000
        bgButton = { 0.100, 0.100, 0.100, 1 }, -- #1a1a1a
        bgRowHover = { 0.200, 0.200, 0.200, 1 }, -- #333333
        bgRowSelected = { 0.250, 0.250, 0.250, 1 }, -- #404040
        accent = { 1.000, 1.000, 0.000, 1 }, -- #ffff00
        gripGreen = { 0.000, 1.000, 0.000, 1 }, -- #00ff00
        gold = { 1.000, 1.000, 0.000, 1 }, -- #ffff00
        textPrimary = { 1.000, 1.000, 1.000, 1 }, -- #ffffff
        textWarning = { 1.000, 1.000, 0.000, 1 }, -- #ffff00
        textError = { 1.000, 0.545, 0.545, 1 }, -- #ff8b8b
        textSuccess = { 0.000, 1.000, 0.000, 1 }, -- #00ff00
        border = { 0.700, 0.700, 0.700, 1 }, -- #b3b3b3
        borderStrong = { 0.700, 0.700, 0.700, 1 }, -- #b3b3b3
        borderFocus = { 1.000, 1.000, 1.000, 1 }, -- #ffffff
    },
    -- The greens, reds and yellows of Default are blue or orange here.
    DeuteranopiaSafe = {
        bgMain = { 0.102, 0.102, 0.180, 1 }, -- #1a1a2e
        bgPanel = { 0.086, 0.129, 0.243, 1 }, -- #16213e
        bgInput = { 0.059, 0.090, 0.161, 1 }, -- #0f1729
        bgButton = { 0.118, 0.176, 0.290, 1 }, -- #1e2d4a
        bgRowHover = { 0.059, 0.204, 0.376, 1 }, -- #0f3460
        bgRowSelected = { 0.325, 0.204, 0.514, 1 }, -- #533483
        accent = { 0.000, 0.565, 0.886, 1 }, -- #0090e2
        gripGreen = { 0.337, 0.706, 0.914, 1 }, -- #56b4e9
        gold = { 0.902, 0.624, 0.000, 1 }, -- #e69f00
        textPrimary = { 0.933, 0.933, 1.000, 1 }, -- #eeeeff
        textWarning = { 0.902, 0.624, 0.000, 1 }, -- #e69f00
        textError = { 1.000, 0.612, 0.302, 1 }, -- #ff9c4d
        textSuccess = { 0.337, 0.706, 0.914, 1 }, -- #56b4e9
        border = { 0.200, 0.200, 0.333, 1 }, -- #333355
        borderStrong = { 0.440, 0.440, 0.640, 1 }, -- #7070a3
        borderFocus = { 0.337, 0.706, 0.914, 1 }, -- #56b4e9
    },
}

--- The names of the presets, Default first, in a table of the caller's own.
function lib:GetPresetNames()
    local names = {}
    for i, name in ipairs(PRESET_NAMES) do
        names[i] = name
    end
    return names
end

--- The colours of one preset: token = { red, green, blue, alpha }. Each call gives new tables, so
--- an addon may change what it gets, and no other addon sees it.
--- An unknown name gives nil and an error table with a code and a message.
function lib:GetPreset(name)
    local preset = PRESETS[name]
    if not preset then
        return nil, { code = "UNKNOWN_PRESET", message = "no preset is named " .. tostring(name) }
    end
    local colours = {}
    for token, c in pairs(preset) do
        colours[token] = { c[1], c[2], c[3], c[4] }
    end
    return colours, nil
end

--- The preset for a player who lets the game decide: DeuteranopiaSafe while the colourblind mode
--- of the game is on, else Default. HighContrast is only ever a choice of the player.
function lib:ResolveAuto()
    if GetCVar and GetCVar("colorblindMode") == "1" then
        return "DeuteranopiaSafe"
    end
    return "Default"
end
