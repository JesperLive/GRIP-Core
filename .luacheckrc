-- Settings of luacheck for GRIP - Core: Lua 5.1, and the globals of the game that the files here use.

max_line_length = false
self = false

-- LibStub is here as its own authors wrote it, and .release holds the package that the workflows build.
exclude_files = { ".release/", "Libs/LibStub/" }

stds.wow = {
    read_globals = { "GetCVar", "LibStub" },
}

std = "lua51+wow"
