-- Tests of GRIP - Core. They run outside the game, with Lua 5.1, from the root of the repository:
--   lua Test/test_core.lua                       the repository itself
--   lua Test/test_core.lua .release/GRIPCore     a package that the BigWigs packager built
-- (c) 2026 Sataana. All Rights Reserved. See LICENSE in GRIP - Core: https://github.com/JesperLive/GRIP-Core
-- Not licensed for AI training or for reuse through AI tools. See LICENSE section 3.

local ADDON = "GRIPCore"
local folder = arg[1] or "."
local is_package = arg[1] ~= nil

local passed, failed = 0, 0
local function check(label, ok, detail)
    if ok then
        passed = passed + 1
        print("PASS  " .. label)
    else
        failed = failed + 1
        print("FAIL  " .. label .. (detail and (": " .. tostring(detail)) or ""))
    end
end

-- The packager writes CRLF line ends, and the repository has LF.
local function read(path)
    local file = io.open(path, "rb")
    if not file then
        return nil
    end
    local text = file:read("*a"):gsub("\r\n", "\n")
    file:close()
    return text
end

-- What LibStub needs from the game.
_G.strmatch = string.match

-- A clone has no LibStub, because the packager fetches it. This does what the test needs of it.
local function stand_in_for_libstub()
    local libs, minors = {}, {}
    local stub = {}
    function stub.NewLibrary(_, major, minor)
        if minors[major] and minors[major] >= minor then
            return nil
        end
        libs[major], minors[major] = libs[major] or {}, minor
        return libs[major]
    end
    function stub.GetLibrary(_, major)
        return libs[major], minors[major]
    end
    return setmetatable(stub, { __call = stub.GetLibrary })
end

-- The files that the .toc names, in its order ---------------------------
local toc = read(folder .. "/" .. ADDON .. ".toc") or ""
local files = {}
for line in toc:gmatch("[^\n]+") do
    line = line:gsub("^%s+", ""):gsub("%s+$", ""):gsub("\\", "/")
    if line ~= "" and line:sub(1, 1) ~= "#" then
        files[#files + 1] = line
    end
end
check("the .toc names files", #files > 0)

local ours = {}
for _, path in ipairs(files) do
    local text = read(folder .. "/" .. path)
    local name = path:match("^Libs/(LibGRIP[^/]+)/")
    if name then
        ours[#ours + 1] = { name = name, path = path, text = text }
    end
    if not text and path == "Libs/LibStub/LibStub.lua" and not is_package then
        print("NOTE  " .. path .. " is not there. The packager fetches it, and a stand-in serves here.")
        _G.LibStub = stand_in_for_libstub()
    else
        check(path .. " is there", text ~= nil)
        local before = {}
        for key in pairs(_G) do
            before[key] = true
        end
        local chunk, err = loadstring(text or "error('missing')", "@" .. path)
        local ok = chunk ~= nil
        if chunk then
            ok, err = pcall(chunk, ADDON, {})
        end
        check(path .. " loads", ok, err)
        if name then
            local new = {}
            for key in pairs(_G) do
                if not before[key] then
                    new[#new + 1] = tostring(key)
                end
            end
            check(path .. " makes no global", #new == 0, table.concat(new, ", "))
        end
    end
end
check("the .toc names a library of GRIP - Core", #ours > 0)

for _, lib in ipairs(ours) do
    -- Its own test file, which lies in the repository and never in a package.
    local path = "Libs/" .. lib.name .. "/Tests/" .. lib.name .. "_Tests.lua"
    local lines, real_print = {}, print
    _G.print = function(...)
        lines[#lines + 1] = tostring((...))
    end
    local ok, err = pcall(dofile, path)
    _G.print = real_print
    local result = lines[#lines] or ""
    local good, bad = result:match("(%d+) passed, (%d+) failed")
    for i = 1, #lines - 1 do
        print("      " .. lines[i])
    end
    check(path .. ": " .. result, ok and tonumber(good or 0) > 0 and bad == "0", err)

    -- Several addons bring the same library. A second copy leaves the first one alone. A newer copy
    -- takes over the same table with every function, so an addon that asked for it earlier sees the
    -- new ones, and an older copy that loads after it changes nothing.
    local first = LibStub(lib.name, true)
    -- Loads one more copy. Gives the number of values that changed and of functions that did not.
    local function load_over(text)
        local held = {}
        for key, value in pairs(first or {}) do
            held[key] = value
        end
        pcall(loadstring(text))
        local changed, old_functions = 0, 0
        for key, value in pairs(held) do
            if first[key] ~= value then
                changed = changed + 1
            elseif type(value) == "function" then
                old_functions = old_functions + 1
            end
        end
        return changed, old_functions
    end
    local function still_there()
        return first ~= nil and LibStub(lib.name, true) == first
    end
    check(lib.name .. ": a second copy of the same version changes nothing", load_over(lib.text) == 0 and still_there())

    local newer, n = lib.text:gsub('(local MAJOR, MINOR = "[^"]+", )(%d+)', function(head, minor)
        return head .. (tonumber(minor) + 1)
    end)
    local changed, old_functions = load_over(newer)
    check(lib.name .. ": a newer copy takes over", n == 1 and changed > 0 and old_functions == 0 and still_there())
    check(lib.name .. ": an older copy after it changes nothing", load_over(lib.text) == 0 and still_there())
end

-- What the readme says of the palette: its presets, its functions and its colours ------
local readme = read("README.md") or ""
local palette = LibStub("LibGRIPPalette-1.0", true)
if palette then
    local names = ("`%s`, `%s` and `%s`"):format(unpack(palette:GetPresetNames()))
    check("README.md names the presets", readme:find("gives the names of the presets: " .. names, 1, true) ~= nil)
    for key, value in pairs(palette) do
        if type(value) == "function" then
            check("README.md describes " .. key, readme:find("\n- `Palette:" .. key .. "(", 1, true) ~= nil)
        end
    end
    -- One more copy, with a number that no release has: a LIB_VERSION that is a fixed text cannot match.
    local source = read(folder .. "/Libs/LibGRIPPalette-1.0/LibGRIPPalette-1.0.lua") or ""
    pcall(loadstring((source:gsub('(local MAJOR, MINOR = "[^"]+", )%d+', "%1" .. 4711))))
    local version = palette.LIB_VERSION
    check("LIB_VERSION names the copy that is loaded", version == "LibGRIPPalette-1.0-r4711", version)
    -- The line has to be there, and its example has to look like a real LIB_VERSION.
    local line = readme:match("\n(%- `Palette%.LIB_VERSION`[^\n]*)") or "no line"
    check("README.md describes LIB_VERSION", line:find("`LibGRIPPalette%-1%.0%-r%d+`") ~= nil, line)
    for key in readme:gmatch("\n%- `Palette:(%w+)%(") do
        check("the library has " .. key, type(palette[key]) == "function")
    end
    local rest, strange = palette:GetPreset("Default"), {}
    for cell in readme:gmatch("\n| (`[^|]+) |") do
        for token in cell:gmatch("`(%w+)`") do
            if not rest[token] then
                strange[#strange + 1] = token
            end
            rest[token] = nil
        end
    end
    check("README.md lists every colour, once", next(rest) == nil and #strange == 0, next(rest) or strange[1])
end
check("README.md names this addon in its OptionalDeps", readme:find("## OptionalDeps: " .. ADDON, 1, true) ~= nil)

-- The sample of the readme: with the library, without it, and without LibStub ------
local sample = readme:match("```lua\n(.-)\n```")
check("README.md has a sample", sample ~= nil)
local function run_sample(libstub)
    local seen = {}
    local function note(name)
        return function(_, ...)
            seen[name] = select("#", ...)
        end
    end
    local sandbox = {
        LibStub = libstub,
        unpack = unpack,
        frame = { SetBackdropColor = note("ground"), SetBackdropBorderColor = note("edge") },
        title = { SetTextColor = note("text") },
    }
    local chunk = assert(loadstring(sample or "error('no sample')"))
    local ok, err = pcall(setfenv(chunk, sandbox))
    return ok, err, seen
end
local ok, err, seen = run_sample(_G.LibStub)
check("the sample paints with the library", ok and seen.ground == 4 and seen.edge == 4 and seen.text == 4, err)
ok, err, seen = run_sample(function(major, silent)
    assert(silent, "Cannot find a library instance of " .. major)
end)
check("the sample does nothing without the library", ok and next(seen) == nil, err)
ok, err, seen = run_sample(nil)
check("the sample does nothing without LibStub", ok and next(seen) == nil, err)

-- The texts that go along -----------------------------------------------
local notices = "\n" .. (read(folder .. "/THIRD-PARTY-NOTICES.txt") or "") .. "\n"
for _, path in ipairs(files) do
    local place = path:match("^(Libs/[^/]+)/")
    if place and not place:find("^Libs/LibGRIP") then
        local found = notices:find("\n" .. place .. "\n", 1, true)
        check("THIRD-PARTY-NOTICES.txt has a section for " .. place, found)
    end
end
for _, name in ipairs({ "LICENSE", "AGENTS.md" }) do
    check(name .. " is there", read(folder .. "/" .. name) ~= nil)
end
local interface = toc:match("## Interface: ([^\n]+)") or ""
check("the .toc is for Retail", interface:find("%f[%d]12%d%d%d%d%f[%D]"))
check("the .toc is for WoW Forever", interface:find("%f[%d]16%d%d%d%f[%D]"))
local version = toc:match("\n## Version: ([^\n]+)")
if not is_package then
    check("the .toc leaves the version to the packager", version == "@project-version@")
else
    check("the .toc of the package names a version", version and not toc:find("@project-version@", 1, true))
    for _, lib in ipairs(ours) do
        local path = "Libs/" .. lib.name .. "/Tests/" .. lib.name .. "_Tests.lua"
        check("the package has no " .. path, read(folder .. "/" .. path) == nil)
    end
    for _, name in ipairs({ "Test/test_core.lua", "README.md", "CHANGELOG.md", "Libs/LibStub/tests/test.lua" }) do
        check("the package has no " .. name, read(folder .. "/" .. name) == nil)
    end
end

print(("RESULT %d passed, %d failed"):format(passed, failed))
os.exit(failed == 0 and 0 or 1)
