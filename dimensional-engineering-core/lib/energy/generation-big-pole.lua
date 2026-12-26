local SupplyArea = require("__dimensional-engineering-core__.lib.energy.supply-area")

function genBigPoles(inputs)
    -- Copy electric furnace
    local item = table.deepcopy(data.raw.item["big-electric-pole"])
    local recipe = table.deepcopy(data.raw.recipe["big-electric-pole"])
    local entity = table.deepcopy(data.raw["electric-pole"]["big-electric-pole"])
    local tech = table.deepcopy(data.raw.technology["electric-energy-distribution-1"])

    --Item
    if inputs.new then
        item.name = "dimensional-engineering-big-electric-pole-" .. inputs.number
    end
    item.icon =
        "__dimensional-engineering-energy__/graphics/icon/big-electric-pole/big-electric-pole-icon-" .. inputs.number .. ".png"
    item.subgroup = inputs.subgroup
    item.order = inputs.order
    item.place_result = item.name

    --Recipe
    recipe.name = item.name
    recipe.icon = item.icon
    recipe.icon_size = 64
    if inputs.new then
        recipe.enabled = false
        recipe.results = { { type = "item", name = item.name, amount = 1 } }
        recipe.ingredients = inputs.ingredients
    end
    if inputs.recipeCategory then recipe.categories = { inputs.recipeCategory } end

    --Entity
    entity.name = item.name
    entity.next_upgrade = inputs.nextUpdate or nil
    entity.fast_replaceable_group = entity.fast_replaceable_group or "big-electric-pole"
    entity.icon = item.icon
    entity.minable.result = item.name
    -- Vanilla tiers keep the base game stats
    if inputs.new then
        entity.maximum_wire_distance = inputs.craftingSpeed
        entity.supply_area_distance = SupplyArea.align(entity, inputs.energyUsage)
        entity.max_health = inputs.maxHealth or entity.max_health
    end

    -- Base
    entity.pictures.layers[1].filename =
        "__dimensional-engineering-energy__/graphics/entities/big-electric-pole/big-electric-pole-" .. inputs.number .. ".png"

    data:extend({entity, recipe, item})

    -- Technology
    if inputs.tech then
        tech.name = "dimensional-engineering-big-electric-pole-" .. inputs.tech.number
        -- The tech number is not the MK level: use the exact name, not "<name> <number>"
        tech.localised_name = { "technology-name." .. tech.name }
        tech.icon = item.icon
        tech.icon_size = 64
        tech.unit.count = inputs.tech.count
        tech.unit.ingredients = inputs.tech.packs
        tech.prerequisites = inputs.tech.prerequisites
        tech.effects = {
            {
                type = "unlock-recipe",
                recipe = item.name
            }
        }
        data:extend({tech})
    end
end
