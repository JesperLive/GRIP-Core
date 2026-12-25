-- Settings of luacheck for GRIP - Core: Lua 5.1, and the globals of the game that the files here use.

max_line_length = false
self = false

-- LibStub belongs to its own authors, and .release is what the packager builds.
exclude_files = { ".release/", "Libs/LibStub/" }

stds.wow = {
    read_globals = { "GetCVar", "LibStub" },
}

std = "lua51+wow"
