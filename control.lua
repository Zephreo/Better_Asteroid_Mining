
--Process a chunk mod-handling.
function buff_asteroid_ores(event)
	--Check if enabled.
	if not settings.startup["bam-enabled"] then return end
	--Surface may become invalid.
	if not (event.surface and event.surface.valid) then return end
	local ores = event.surface.find_entities_filtered{area = event.area, type= "resource"}
	--For now we're only nerfing solid ores.
	local surface = event.surface
	for i, ore in pairs(ores) do
		if game.entity_prototypes["bam-" .. ore.name] then
			event.surface.create_entity{name="bam-" .. ore.name, position=ore.position, amount=math.max(ore.amount, game.entity_prototypes["bam-" .. ore.name].minimum_resource_amount)}
			ore.destroy()
		elseif string.find(ore.name, "bam-", 1, true) then
			if ore.amount < ore.prototype.minimum_resource_amount then
				ore.amount = ore.prototype.minimum_resource_amount
			end
		end
	end
end

function delayedChunk(event)
	if not global.updateChunk then
		global.updateChunk = {}
	end
	local zone = remote.call("space-exploration", "get_zone_from_surface_index", {surface_index = event.surface.index})
	if zone and zone.index and remote.call("space-exploration", "get_zone_is_space", {zone_index = zone.index}) then
		--local ev = util.table.deepcopy(event)
		table.insert(global.updateChunk, event)
	end
end

function updateChunk(event)
	if global.updateChunk then
		for i = #global.updateChunk, 1, -1 do
			if event.tick > global.updateChunk[i].tick + 32 then
				buff_asteroid_ores(global.updateChunk[i])
				table.remove(global.updateChunk, i)
			end
		end
	end
end

function retroactivate()
	if global.retroactivated then global.retroactivated = nil end --2022 July, I forget why I did this. Probably migration from older version
	if settings.startup["bam-enabled"] then
		--if global.retroactivated_two then return end
		global.retroactivated_two = true
		for _, surface in pairs(game.surfaces) do
			local zone = remote.call("space-exploration", "get_zone_from_surface_index", {surface_index = surface.index})
			if zone and zone.index and remote.call("space-exploration", "get_zone_is_space", {zone_index = zone.index}) then
				for chunk in surface.get_chunks() do
					local event = {surface=surface, area=chunk.area}
					buff_asteroid_ores(event)
				end
			end
		end
	else
		--Uninstalling the mod
		global.retroactivated_two = nil --In case someone changes their mind without fully removing the mod, they can turn it back on.
		local bam_ores = {}
		local count = 0
		for _, resource in pairs(game.get_filtered_entity_prototypes{{filter="type", type="resource"}}) do
			if string.find(resource.name, "bam-" , 1 , true) then
				local non_bam = string.sub(resource.name, 5)
				if game.entity_prototypes[non_bam] then
					table.insert(bam_ores, resource.name)
				end
			end
		end
		--game.print("bam ore types found to replace: " .. #bam_ores) --Debug
		for _, surface in pairs(game.surfaces) do
			for __, ore in pairs(surface.find_entities_filtered{name=bam_ores}) do
				local non_bam = string.sub(ore.name, 5)
				surface.create_entity{name=non_bam, position=ore.position, amount=ore.amount}
				ore.destroy()
				count = count + 1
			end
		end
		if count > 0 then
			game.print("Better Asteroid Mining: " .. count .. " ores reverted.")
		end
	end
end

script.on_event(defines.events.on_tick, function(event)
	updateChunk(event)
	-- frack(event)
end)

script.on_event(defines.events.on_chunk_generated, delayedChunk)
--script.on_event(defines.events.on_tick, prospectorPlace)

script.on_init(retroactivate)
script.on_configuration_changed(retroactivate)
