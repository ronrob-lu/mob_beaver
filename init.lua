local path = minetest.get_modpath("mob_beaver")

local mob_beaver_dams = {} -- Localize global state

mobs:register_mob("mob_beaver:beaver", {
	stepheight = 0.5,
	type = "animal",
	passive = false,
	attack_type = "dogfight",
	group_attack = true,
	owner_loyal = true,
	attack_npcs = false,
	reach = 1.5,
	damage = 2,
	attack_chance = 90,
	hp_min = 15,
	hp_max = 25,
	armor = 100,
	collisionbox = {-0.2, 0, -0.2, 0.2, 0.2, 0.2},
	visual = "mesh",
	mesh = "beaver.b3d",
	textures = {
		{"beaver.png"}
	},
	visual_size = {x = 0.2, y = 0.2},
	makes_footstep_sound = true,
	sounds = {},
	walk_chance = 5,
	walk_velocity = 1,
	run_velocity = 2,
	jump = true,
	jump_height = 1.26,
	fly = true,
	fly_in = {"default:water_source", "default:river_water_source", "mcl_core:water_source", "mcl_core:river_water"},
	fall_speed = -10,
	fall_damage = true,
	follow = {"default:stick", "mcl_core:stick", "group:wood"},
	view_range = 15,
	drops = {
		{name = "mobs:meat_raw", chance = 2, min = 1, max = 3}
	},
	water_damage = 0,
	lava_damage = 5,
	light_damage = 0,
	fear_height = 3,
	animation = {
		speed_normal = 40,
		speed_run = 40,
		stand_start = 250,
		stand_end = 400,
		walk_start = 940,
		walk_end = 965,
		run_start = 940,
		run_end = 965,
		gnaw_start = 610,
		gnaw_end = 920,
		gnaw_speed = 40,
		swim_start = 980,
		swim_end = 1005,
		swim_speed = 20,
		jump_start = 1020,
		jump_end = 1055,
		punch_start = 1045,
		punch_end = 1060,
	},

	on_rightclick = function(self, clicker)
		if mobs:feed_tame(self, clicker, 20, true, true) then return end
		if mobs:protect(self, clicker) then return end
		if mobs:capture_mob(self, clicker, 0, 5, 50, false, nil) then return end
	end,

	-- Beaver eats grass
	replace_rate = 10,
	replace_what = {"default:grass_1", "default:grass_2", "default:grass_3", "default:grass_4", "default:grass_5", "mcl_core:tallgrass"},
	replace_with = "air",

	do_custom = function(self, dtime)
		-- Only run custom logic if not attacking and not breeding/following
		if self.state == "attack" or self.state == "runaway" or self.following or self.state == "flop" then
			return true
		end

		local pos = self.object:get_pos()
		if not pos then return true end

		-- Initialize custom state if needed
		if not self.beaver_state then
			self.beaver_state = "idle"
			self.anim = nil
		end

		self.beaver_timer = (self.beaver_timer or 0) + dtime

		if self.beaver_state == "idle" then
			self.anim = nil -- Reset animation state so standard AI can override
			if self.beaver_timer > 1 then
				self.beaver_timer = 0
				-- Randomly decide to look for a tree
				if math.random(1, 5) == 1 then
					self.beaver_state = "seeking_tree"
				end
			end
			return true -- let standard AI do stuff

		elseif self.beaver_state == "seeking_tree" then
			if not self.target_tree then
				if self.beaver_timer > 1 then
					self.beaver_timer = 0
					-- Find a tree nearby
					local radius = 15
					local min_pos = {x = pos.x - radius, y = pos.y - radius, z = pos.z - radius}
					local max_pos = {x = pos.x + radius, y = pos.y + radius, z = pos.z + radius}
					local trees = minetest.find_nodes_in_area(min_pos, max_pos, {"group:tree"})

					if #trees > 0 then
						-- Filter out trees that are too high to reach (prevent paralysis)
						-- Also make sure we only grab the base to prevent floating trees
						local reachable_trees = {}
						for _, tpos in ipairs(trees) do
							if tpos.y <= math.floor(pos.y + 1.5) then
								-- Double check that it's actually the lowest trunk block or close to it
								local node_below = minetest.get_node({x=tpos.x, y=tpos.y-1, z=tpos.z})
								if minetest.get_item_group(node_below.name, "tree") == 0 then
									table.insert(reachable_trees, tpos)
								end
							end
						end

						if #reachable_trees > 0 then
							self.target_tree = reachable_trees[math.random(1, #reachable_trees)]
						else
							self.beaver_state = "idle"
							self.anim = nil
							return false
						end
					else
						-- No trees found, go back to idle
						self.beaver_state = "idle"
						self.anim = nil
						return false
					end
				else
					return false
				end
			end

			-- Move towards the tree
			local dist = vector.distance(pos, self.target_tree)
			if dist < 2 then
				-- Reached the tree
				self.beaver_state = "gnawing"
				self.gnaw_timer = 0
			else
				-- Keep moving
				local dir = vector.direction(pos, self.target_tree)
				local yaw = minetest.dir_to_yaw(dir)
				self.object:set_yaw(yaw)
				local vel = vector.multiply(dir, self.run_velocity)
				-- If in air and moving down towards target, apply downward y, else fall normally
				local current_vel = self.object:get_velocity()
				if current_vel then
					if vel.y < 0 and self.object:get_velocity().y <= 0 then
						-- let it move downward naturally or explicitly
						vel.y = math.min(current_vel.y, vel.y)
					elseif vel.y > 0 and (minetest.get_item_group(minetest.get_node(pos).name, "water") > 0) then
						-- swimming up
					else
						vel.y = current_vel.y
					end
				end
				self.object:set_velocity(vel)
				if not self.anim or self.anim ~= "walk" then
					mobs:set_animation(self, "walk")
					self.anim = "walk"
				end
			end
			return false -- stop standard movement AI

		elseif self.beaver_state == "gnawing" then
			-- Stop moving
			self.object:set_velocity({x=0, y=self.object:get_velocity().y or 0, z=0})

			if not self.anim or self.anim ~= "gnaw" then
				mobs:set_animation(self, "gnaw")
				self.anim = "gnaw"
			end

			if self.beaver_timer > 1 then
				self.beaver_timer = 0
				self.gnaw_timer = (self.gnaw_timer or 0) + 1
			end

			if self.gnaw_timer and self.gnaw_timer > 3 then
				-- Gnawing complete
				if self.target_tree then
					local node = minetest.get_node_or_nil(self.target_tree)
					if node and minetest.get_item_group(node.name, "tree") > 0 then
						-- Remember the node name
						self.carried_log = node.name

						-- Remove the tree block(s) up to 2 blocks high
						minetest.remove_node(self.target_tree)

						local top_pos = {x=self.target_tree.x, y=self.target_tree.y+1, z=self.target_tree.z}
						local top_node = minetest.get_node_or_nil(top_pos)
						if top_node and top_node.name == node.name then
							minetest.remove_node(top_pos)
						end

						-- Transition to building dam
						self.beaver_state = "building_dam"
					else
						-- Tree disappeared before we finished gnawing
						self.beaver_state = "idle"
						self.anim = nil
					end
				end
				self.target_tree = nil
				self.gnaw_timer = 0
			end
			return false

		elseif self.beaver_state == "building_dam" then
			if not self.carried_log then
				self.beaver_state = "idle"
				self.anim = nil
				return
			end

			if not self.dam_blueprint or #self.dam_blueprint == 0 then
				local radius = 30
				local min_pos = {x = pos.x - radius, y = pos.y - radius, z = pos.z - radius}
				local max_pos = {x = pos.x + radius, y = pos.y + radius, z = pos.z + radius}
				local water_nodes = minetest.find_nodes_in_area(min_pos, max_pos, {"group:water"})

				if #water_nodes > 0 then
					local dam_center = water_nodes[math.random(1, #water_nodes)]

					-- Check for existing dam logic
					local too_close = false
					for _, dpos in ipairs(mob_beaver_dams) do
						if vector.distance(dam_center, dpos) < 100 then
							too_close = true
							dam_center = dpos
							break
						end
					end

					if not too_close then
						table.insert(mob_beaver_dams, dam_center)
					end

					-- Scan upward to find the true surface level of this body of water
					local top_y = dam_center.y
					while top_y < dam_center.y + 10 do
						local check_pos = {x=dam_center.x, y=top_y+1, z=dam_center.z}
						local check_node = minetest.get_node(check_pos)
						if minetest.get_item_group(check_node.name, "water") > 0 then
							top_y = top_y + 1
						else
							break
						end
					end

					-- Build dam blueprint by scanning river width
					self.dam_blueprint = {}
					-- Deterministic axis based on dam_center to ensure beavers collaborate correctly
					local axis = ((dam_center.x + dam_center.z) % 2 == 0) and "x" or "z"
					local limit = 20

					for d = -limit, limit do
						local cx = dam_center.x + (axis == "x" and d or math.sin(d * 0.5))
						local cz = dam_center.z + (axis == "z" and d or math.sin(d * 0.5))

						-- Find riverbed by raycasting down from the surface
						local current_y = top_y
						local found_water = false
						while current_y > top_y - 10 do
							local tpos = {x=math.floor(cx), y=current_y, z=math.floor(cz)}
							local tnode = minetest.get_node(tpos)
							if minetest.get_item_group(tnode.name, "water") > 0 then
								table.insert(self.dam_blueprint, tpos)
								found_water = true
							elseif tnode.name == "air" then
								table.insert(self.dam_blueprint, tpos)
							else
								break -- hit solid ground (riverbed)
							end
							current_y = current_y - 1
						end

						-- Only add cap block if this column was actually in the river (found water)
						if found_water then
							local cap_pos = {x=math.floor(cx), y=top_y+1, z=math.floor(cz)}
							table.insert(self.dam_blueprint, cap_pos)
						end
					end
				else
					self.beaver_state = "idle"
					self.anim = nil
					return
				end
			end

			if not self.target_dam_pos then
				-- Pick next unbuilt position from blueprint
				for i, bpos in ipairs(self.dam_blueprint) do
					local bnode = minetest.get_node(bpos)
					if bnode.name == "air" or minetest.get_item_group(bnode.name, "water") > 0 then
						self.target_dam_pos = bpos
						break
					end
				end

				if not self.target_dam_pos then
					-- Dam is fully built or we couldn't find a spot
					self.dam_blueprint = nil
					self.beaver_state = "idle"
					self.anim = nil
					return
				end
			end

			-- Move towards the dam position
			local dist = vector.distance(pos, self.target_dam_pos)
			if dist < 2 then
				-- Arrived, place block
				minetest.set_node(self.target_dam_pos, {name = self.carried_log})
				self.carried_log = nil
				self.target_dam_pos = nil
				self.beaver_state = "idle"
				self.anim = nil
			else
				-- Keep moving
				local dir = vector.direction(pos, self.target_dam_pos)
				local yaw = minetest.dir_to_yaw(dir)
				self.object:set_yaw(yaw)
				local vel = vector.multiply(dir, self.run_velocity)
				local current_vel = self.object:get_velocity()
				if current_vel then
					if vel.y < 0 and self.object:get_velocity().y <= 0 then
						-- let it move downward naturally or explicitly
						vel.y = math.min(current_vel.y, vel.y)
					elseif vel.y > 0 and (minetest.get_item_group(minetest.get_node(pos).name, "water") > 0) then
						-- swimming up
					else
						vel.y = current_vel.y
					end
				end
				self.object:set_velocity(vel)

				local cvel = self.object:get_velocity()
				if cvel and (cvel.y > 0.1 or cvel.y < -0.1) then
					if not self.anim or self.anim ~= "swim" then
						mobs:set_animation(self, "swim")
						self.anim = "swim"
					end
				else
					if not self.anim or self.anim ~= "walk" then
						mobs:set_animation(self, "walk")
						self.anim = "walk"
					end
				end
			end
			return false
		end

		return true
	end,

})

mobs:register_egg("mob_beaver:beaver", "Beaver", "default_wood.png", 1)

if not mobs.custom_spawn_animal then
	mobs:spawn({
		name = "mob_beaver:beaver",
		nodes = {"default:dirt_with_grass", "default:dirt", "mcl_core:dirt_with_grass", "mcl_core:dirt"},
		neighbors = {"default:river_water_source", "mcl_core:river_water"},
		min_light = 10,
		interval = 60,
		chance = 15000,
		min_height = -31000,
		max_height = 31000,
		day_toggle = true,
	})
end
