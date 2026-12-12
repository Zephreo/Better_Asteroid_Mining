local infinite_resources = {}
local exceptions = {
  tibGrowthNode = true,
  tibGrowthNode_Infinite = true,
  ["tiberium-ore"] = true
}

for _, ore in pairs(data.raw.resource) do
  local minable = ore.minable
  local product = minable and minable.results and minable.results[1]
  if minable and (minable.result or (product and product.type == "item"))
    and not ore.infinite and ore.autoplace and not exceptions[ore.name] then
    local infinite_ore = table.deepcopy(ore)
    infinite_ore.name = "bam-" .. ore.name
    infinite_ore.infinite = true
    infinite_ore.minimum = 800
    infinite_ore.normal = 8000
    infinite_ore.autoplace = nil
    infinite_ore.localised_name = {"entity-name.bam-resource", ore.localised_name or {"entity-name." .. ore.name}}
    infinite_resources[#infinite_resources + 1] = infinite_ore
  end
end

data:extend(infinite_resources)
