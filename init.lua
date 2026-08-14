
-- translation and mod path

local S = core.get_translator(core.get_current_modname())
local path = core.get_modpath(core.get_current_modname()) .. "/"

-- Check for custom mob spawn file

local input = io.open(path .. "spawn.lua", "r")

if input then
	mobs.custom_spawn_beaver = true
	input:close()
	input = nil
end

-- Load Beaver

dofile(path .. "beaver.lua")

-- Load custom spawning if found

if mobs.custom_spawn_beaver then
	dofile(path .. "spawn.lua")
end

-- Lucky Blocks

if core.get_modpath("lucky_block") and rawget(_G, "lucky_block") then
	lucky_block:add_blocks({
		{"spw", "mobs_beaver:beaver", 3},
		{"dro", {"mobs:meat_raw", "default:stick"}, 5}
	})
end

print("[MOD] Mobs Beaver loaded")
