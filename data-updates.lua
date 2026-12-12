local toAdd = {}
local exceptions = {["tibGrowthNode"]= true, ["tibGrowthNode_Infinite"]=true, ["tiberium-ore"]=true }

--debug
-- data.raw["mining-drill"]["burner-mining-drill"].resource_categories = { "basic-solid", "prospecting" }
-- data.raw.resource.stone.category = "prospecting"

--Prospecting
local ores = data.raw.resource

--Fake fluid
-- table.insert(toAdd, {
--         type = "fluid",
--         name = "prospector-fluid",
--         default_temperature = 25,
--         heat_capacity = "0.1KJ",
--         base_color = {r=0.75, g=0.65, b=0.1},
--         flow_color = {r=0.7, g=1, b=0.1},
--         max_temperature = 100,
--         icon = "__base__/graphics/icons/info.png",
--         icon_size = 32,
--         order = "a[fluid]-f[prospector-fluid]"
-- })

for i, ore in pairs(ores) do
    if not ore.infinite and
    --ore.minable and
    (ore.minable.result or (ore.minable.results and ore.minable.results[1].type == "item"))
    and ore.autoplace --Only handle ores that can be generated naturally.  Should prevent weird interactions like Prospector making depleted infinite ores.
    and not exceptions[ore.name] then
        local temp = util.table.deepcopy(ore)

        temp.name = "bam-" .. ore.name
        temp.infinite = true
        temp.minimum = 800
        temp.normal = 8000
        temp.autoplace = nil
        temp.localised_name = {"entity-name.bam-resource", ore.localised_name or {"entity-name." .. ore.name}}

        log("Adding " .. temp.name)

        table.insert(toAdd, temp)
    end
end

data:extend(toAdd)