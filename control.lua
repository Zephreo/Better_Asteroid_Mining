local resource_prefix = "bam-"
local chunk_delay = 32

local function is_space_surface(surface)
  local zone = remote.call("space-exploration", "get_zone_from_surface_index", {surface_index = surface.index})
  return zone and zone.index
    and remote.call("space-exploration", "get_zone_is_space", {zone_index = zone.index})
end

local function replace_resource(ore, name, amount)
  local replacement = ore.surface.create_entity{
    name = name,
    position = ore.position,
    amount = amount
  }
  if not replacement then return false end

  if ore.valid then
    ore.destroy()
  end
  return true
end

local function convert_chunk(surface, area)
  for _, ore in pairs(surface.find_entities_filtered{area = area, type = "resource"}) do
    local infinite_ore = prototypes.entity[resource_prefix .. ore.name]
    if infinite_ore then
      replace_resource(ore, infinite_ore.name, math.max(ore.amount, infinite_ore.minimum_resource_amount))
    elseif ore.name:sub(1, #resource_prefix) == resource_prefix
      and ore.amount < ore.prototype.minimum_resource_amount then
      ore.amount = ore.prototype.minimum_resource_amount
    end
  end
end

local function restore_finite_resources()
  local originals = {}
  local infinite_names = {}
  for name in pairs(prototypes.get_entity_filtered{{filter = "type", type = "resource"}}) do
    if name:sub(1, #resource_prefix) == resource_prefix then
      local original_name = name:sub(#resource_prefix + 1)
      local original = prototypes.entity[original_name]
      if original and original.type == "resource" then
        originals[name] = original_name
        infinite_names[#infinite_names + 1] = name
      end
    end
  end
  if #infinite_names == 0 then return end

  local count = 0
  for _, surface in pairs(game.surfaces) do
    for _, ore in pairs(surface.find_entities_filtered{name = infinite_names}) do
      if replace_resource(ore, originals[ore.name], ore.amount) then
        count = count + 1
      end
    end
  end
  if count > 0 then
    game.print("Better Asteroid Mining: " .. count .. " ores reverted.")
  end
end

local function apply_startup_setting()
  storage.pending_chunks = {}
  if not settings.startup["bam-enabled"].value then
    restore_finite_resources()
    return
  end

  for _, surface in pairs(game.surfaces) do
    if is_space_surface(surface) then
      for chunk in surface.get_chunks() do
        convert_chunk(surface, chunk.area)
      end
    end
  end
end

script.on_event(defines.events.on_chunk_generated, function(event)
  if not settings.startup["bam-enabled"].value or not is_space_surface(event.surface) then return end

  -- Give Space Exploration and other mods time to finish populating the chunk.
  local pending = storage.pending_chunks or {}
  storage.pending_chunks = pending
  pending[#pending + 1] = {
    surface_index = event.surface.index,
    area = event.area,
    tick = event.tick + chunk_delay
  }
end)

script.on_event(defines.events.on_tick, function(event)
  local pending = storage.pending_chunks
  if not pending then return end

  for index = #pending, 1, -1 do
    local chunk = pending[index]
    if event.tick > chunk.tick then
      local surface = game.get_surface(chunk.surface_index)
      if surface then
        convert_chunk(surface, chunk.area)
      end
      table.remove(pending, index)
    end
  end
end)

script.on_init(apply_startup_setting)
script.on_configuration_changed(apply_startup_setting)
