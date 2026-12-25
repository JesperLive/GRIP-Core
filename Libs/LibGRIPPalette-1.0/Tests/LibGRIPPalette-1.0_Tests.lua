-- Tests of LibGRIPPalette-1.0. They run outside the game: lua Test/test_core.lua from the root of the repository.
-- (c) 2026 Sataana. All Rights Reserved. See LICENSE in GRIP - Core: https://github.com/JesperLive/GRIP-Core
-- Not licensed for AI training or for reuse through AI tools. See LICENSE section 3.

local lib = LibStub and LibStub:GetLibrary("LibGRIPPalette-1.0", true)
if not lib then
    error("LibGRIPPalette-1.0 not loaded")
end

local passed, failed = 0, 0
local function check(label, ok, detail)
    if ok then
        passed = passed + 1
    else
        failed = failed + 1
        print("FAIL: " .. label .. (detail and (": " .. detail) or ""))
    end
end

-- The 48 colours once more, so that a changed value in the library fails here.
local EXPECTED = {
    Default = {
        bgMain = { 0.102, 0.102, 0.180 },
        bgPanel = { 0.086, 0.129, 0.243 },
        bgInput = { 0.059, 0.090, 0.161 },
        bgButton = { 0.118, 0.176, 0.290 },
        bgRowHover = { 0.059, 0.204, 0.376 },
        bgRowSelected = { 0.325, 0.204, 0.514 },
        accent = { 0.922, 0.337, 0.431 },
        gripGreen = { 0.000, 0.800, 0.400 },
        gold = { 1.000, 0.843, 0.000 },
        textPrimary = { 0.933, 0.933, 1.000 },
        textWarning = { 1.000, 0.800, 0.000 },
        textError = { 1.000, 0.592, 0.592 },
        textSuccess = { 0.000, 0.800, 0.400 },
        border = { 0.200, 0.200, 0.333 },
        borderStrong = { 0.440, 0.440, 0.640 },
        borderFocus = { 0.549, 0.549, 0.851 },
    },
    HighContrast = {
        bgMain = { 0.000, 0.000, 0.000 },
        bgPanel = { 0.050, 0.050, 0.050 },
        bgInput = { 0.000, 0.000, 0.000 },
        bgButton = { 0.100, 0.100, 0.100 },
        bgRowHover = { 0.200, 0.200, 0.200 },
        bgRowSelected = { 0.250, 0.250, 0.250 },
        accent = { 1.000, 1.000, 0.000 },
        gripGreen = { 0.000, 1.000, 0.000 },
        gold = { 1.000, 1.000, 0.000 },
        textPrimary = { 1.000, 1.000, 1.000 },
        textWarning = { 1.000, 1.000, 0.000 },
        textError = { 1.000, 0.545, 0.545 },
        textSuccess = { 0.000, 1.000, 0.000 },
        border = { 0.700, 0.700, 0.700 },
        borderStrong = { 0.700, 0.700, 0.700 },
        borderFocus = { 1.000, 1.000, 1.000 },
    },
    DeuteranopiaSafe = {
        bgMain = { 0.102, 0.102, 0.180 },
        bgPanel = { 0.086, 0.129, 0.243 },
        bgInput = { 0.059, 0.090, 0.161 },
        bgButton = { 0.118, 0.176, 0.290 },
        bgRowHover = { 0.059, 0.204, 0.376 },
        bgRowSelected = { 0.325, 0.204, 0.514 },
        accent = { 0.000, 0.565, 0.886 },
        gripGreen = { 0.337, 0.706, 0.914 },
        gold = { 0.902, 0.624, 0.000 },
        textPrimary = { 0.933, 0.933, 1.000 },
        textWarning = { 0.902, 0.624, 0.000 },
        textError = { 1.000, 0.612, 0.302 },
        textSuccess = { 0.337, 0.706, 0.914 },
        border = { 0.200, 0.200, 0.333 },
        borderStrong = { 0.440, 0.440, 0.640 },
        borderFocus = { 0.337, 0.706, 0.914 },
    },
}

local TOKEN_COUNT = 16

for name, colours in pairs(EXPECTED) do
    local preset = lib:GetPreset(name)
    local count = 0
    for token, c in pairs(preset) do
        count = count + 1
        local e = colours[token]
        check(
            name .. "." .. token,
            e and #c == 4 and c[1] == e[1] and c[2] == e[2] and c[3] == e[3] and c[4] == 1,
            table.concat(c, ", ")
        )
    end
    check(name .. " has sixteen tokens", count == TOKEN_COUNT, tostring(count))
end

-- The names, and tables of the caller's own.
local names = lib:GetPresetNames()
check(
    "GetPresetNames gives the three names, Default first",
    #names == 3 and names[1] == "Default" and names[2] == "HighContrast" and names[3] == "DeuteranopiaSafe"
)
names[1] = "Changed"
check("a changed list of names stays with its caller", lib:GetPresetNames()[1] == "Default")

local mine = lib:GetPreset("Default")
mine.bgMain[1] = 0.5
mine.gold = nil
local next_one = lib:GetPreset("Default")
check("a changed colour stays with its caller", next_one.bgMain[1] == 0.102)
check("a removed token stays with its caller", next_one.gold ~= nil)

-- Unknown names. An entry of the list keeps nil apart from the end of the list.
for _, entry in ipairs({ { "NoSuchPreset" }, { nil }, { 7 } }) do
    local result, err = lib:GetPreset(entry[1])
    check(
        "GetPreset(" .. tostring(entry[1]) .. ") gives UNKNOWN_PRESET",
        result == nil and type(err) == "table" and err.code == "UNKNOWN_PRESET" and type(err.message) == "string"
    )
end

-- The colourblind mode of the game.
local saved_GetCVar = _G.GetCVar
local asked
local function answer(value)
    _G.GetCVar = function(name)
        asked = name
        return value
    end
    return lib:ResolveAuto()
end
check("ResolveAuto with the mode on", answer("1") == "DeuteranopiaSafe")
check("ResolveAuto asks for colorblindMode", asked == "colorblindMode")
check("ResolveAuto with the mode off", answer("0") == "Default")
check("ResolveAuto without a value", answer(nil) == "Default")
_G.GetCVar = nil
check("ResolveAuto without GetCVar", lib:ResolveAuto() == "Default")
_G.GetCVar = saved_GetCVar

-- The contrast that README.md promises, by the formula of WCAG 2.
local function luminance(c)
    local sum = 0
    for i, weight in ipairs({ 0.2126, 0.7152, 0.0722 }) do
        local v = c[i]
        v = v <= 0.04045 and v / 12.92 or ((v + 0.055) / 1.055) ^ 2.4
        sum = sum + weight * v
    end
    return sum
end

local function contrast(a, b)
    local la, lb = luminance(a), luminance(b)
    return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05)
end

local readme = assert(io.open("README.md", "rb"))
local promise = "at least ([%d.]+) to 1 on every ground but one%. On `bgRowSelected` it is at least ([%d.]+) to 1"
local on_most, on_selected = readme:read("*a"):match(promise)
readme:close()
assert(on_most, "README.md promises no contrast")
for _, name in ipairs(lib:GetPresetNames()) do
    local preset = lib:GetPreset(name)
    for _, text in ipairs({ "textPrimary", "textWarning", "textError", "textSuccess" }) do
        for _, ground in ipairs({ "bgMain", "bgPanel", "bgInput", "bgButton", "bgRowHover", "bgRowSelected" }) do
            local lowest = tonumber(ground == "bgRowSelected" and on_selected or on_most)
            local ratio = contrast(preset[text], preset[ground])
            check(("%s: %s on %s"):format(name, text, ground), ratio >= lowest, ("%.2f"):format(ratio))
        end
    end
end

print(("LibGRIPPalette-1.0 tests: %d passed, %d failed"):format(passed, failed))
