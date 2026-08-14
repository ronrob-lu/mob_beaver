
-- Beaver for Luanti / Minetest / Mineclonia
-- Built with Mobs Redo API for seamless integration with mobs_animal and other mob packs.

local modname = core.get_current_modname() or "mobs_beaver"
local S = core.get_translator(modname)
local mob_name = modname .. ":beaver"

-- Beaver definition

mobs:register_mob(mob_name, {
	stepheight = 0.6,
	type = "animal",
	passive = false,
	attack_type = "dogfight",
	group_attack = false,
	owner_loyal = true,
	attack_npcs = false,
	reach = 2,
	damage = 2,
	attack_chance = 90,
	hp_min = 10,
	hp_max = 20,
	armor = 100,
	collisionbox = {-0.3, 0.0, -0.3, 0.3, 0.45, 0.3},
	visual = "mesh",
	mesh = "mobs_beaver.b3d",
	visual_size = {x = 0.2, y = 0.2},
	textures = {
		{"mobs_beaver.png"}
	},
	makes_footstep_sound = true,
	sounds = {
		random = "default_dig_crumbly",
		damage = "default_dig_snappy",
		death = "default_dig_snappy"
	},
	walk_velocity = 1.0,
	run_velocity = 2.2,
	jump = true,
	jump_height = 4,
	pushable = true,
	drops = {
		{name = "mobs:meat_raw", chance = 1, min = 1, max = 2},
		{name = "default:stick", chance = 1, min = 1, max = 3},
		{name = "mobs:leather", chance = 2, min = 0, max = 1}
	},
	water_damage = 0,
	lava_damage = 5,
	light_damage = 0,
	fear_height = 3,
	floats = 0,
	fly_in = {
		"default:water_source", "default:water_flowing",
		"default:river_water_source", "default:river_water_flowing",
		"mcl_core:water_source", "mcl_core:water_flowing",
		"group:water"
	},
	animation = {
		speed_normal = 30,
		stand_start = 250, stand_end = 400, stand_speed = 30,
		stand1_start = 610, stand1_end = 920, stand1_speed = 30, -- gnawing on wood idle
		walk_start = 940, walk_end = 965, walk_speed = 25,
		run_start = 940, run_end = 965, run_speed = 35,
		fly_start = 980, fly_end = 1005, fly_speed = 20, -- swim animation in water
		jump_start = 1020, jump_end = 1055, jump_speed = 30, jump_loop = false,
		punch_start = 1045, punch_end = 1060, punch_speed = 30,
		die_start = 1020, die_end = 1055, die_speed = 30, die_loop = false, die_rotate = true
	},
	follow = {
		"group:sapling", "group:wood", "group:tree",
		"default:stick", "default:apple", "farming:carrot",
		"mcl_core:stick", "mcl_core:apple", "mcl_farming:carrot_item",
		"ethereal:twigs", "ethereal:birch_twig"
	},
	view_range = 8,
	replace_rate = 10,
	replace_what = {
		{"group:sapling", "air", 0},
		{"default:dry_shrub", "air", 0},
		{"group:grass", "air", 0},
		{"ethereal:twigs", "air", 0},
		{"mcl_core:dry_shrub", "air", 0},
		{"mcl_core:dead_bush", "air", 0}
	},

	on_rightclick = function(self, clicker)

		-- feed or tame (feeds, breeds, and tames)
		if mobs:feed_tame(self, clicker, 6, true, true) then return end
		-- protect with protection rune
		if mobs:protect(self, clicker) then return end
		-- capture with net or lasso
		if mobs:capture_mob(self, clicker, 0, 5, 60, false, nil) then return end
	end
})

-- Spawning registration

if not mobs.custom_spawn_animal and not mobs.custom_spawn_beaver then

	local spawn_nodes = {
		"default:dirt_with_grass", "default:dirt", "default:sand",
		"default:river_water_source"
	}
	local spawn_neighbors = {
		"default:water_source", "default:water_flowing",
		"default:river_water_source", "default:river_water_flowing",
		"group:water", "group:wood", "group:tree"
	}

	if core.get_modpath("ethereal") then
		table.insert(spawn_nodes, "ethereal:prairie_dirt")
		table.insert(spawn_nodes, "ethereal:grove_dirt")
	end

	if core.get_modpath("mcl_core") then
		spawn_nodes = {
			"mcl_core:dirt_with_grass", "mcl_core:dirt",
			"mcl_core:sand", "mcl_core:water_source"
		}
		spawn_neighbors = {
			"mcl_core:water_source", "mcl_core:water_flowing",
			"group:water", "group:wood", "group:tree"
		}
	end

	mobs:spawn({
		name = mob_name,
		nodes = spawn_nodes,
		neighbors = spawn_neighbors,
		min_light = 10,
		interval = 60,
		chance = 8000,
		min_height = 0,
		max_height = 120,
		day_toggle = true
	})
end

-- Spawn egg registration

mobs:register_egg(mob_name, S("Beaver"), "mobs_beaver_inv.png", 0)

-- Compatibility aliases for cross-pack integration

mobs:alias_mob("mobs:beaver", mob_name)

if mob_name ~= "mobs_animal:beaver" then
	mobs:alias_mob("mobs_animal:beaver", mob_name)
end

if mob_name ~= "mobs_beaver:beaver" then
	mobs:alias_mob("mobs_beaver:beaver", mob_name)
end
