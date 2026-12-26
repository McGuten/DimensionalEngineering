local RepairSpeedScaling = require("__dimensional-engineering-core__.lib.repair-speed-scaling")
local Braking = require("__dimensional-engineering-core__.lib.trains.braking")

function genLocomotives(inputs)
    -- Copy electric furnace
    local item = table.deepcopy(data.raw["item-with-entity-data"]["locomotive"])
    local recipe = table.deepcopy(data.raw.recipe["locomotive"])
    local entity = table.deepcopy(data.raw["locomotive"]["locomotive"])
    local tech = table.deepcopy(data.raw.technology["railway"])

    --Item
    if inputs.new then
        item.name = "dimensional-engineering-locomotive-" .. inputs.number
    end
    item.icon =
        "__dimensional-engineering-trains__/graphics/icon/locomotive/locomotive-" .. inputs.number .. ".png"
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
    -- entity.next_upgrade = inputs.nextUpdate or nil
    entity.icon = item.icon
    entity.minable.result = item.name
    local vanilla = data.raw["locomotive"]["locomotive"]
    -- Vanilla tiers keep the base game stats
    if inputs.new then
        entity.max_speed = inputs.maxSpeed or entity.max_speed
        if inputs.maxPower then entity.max_power = inputs.maxPower .. "kW" end
        entity.weight = inputs.weight or entity.weight
        entity.max_health = inputs.health or entity.max_health
    end
    if inputs.new then Braking.scaleBrakingForce(vanilla, entity) end
    -- Vanilla tiers keep the base game stats
    if inputs.new then
        entity.repair_speed_modifier = inputs.repairSpeedModifier or RepairSpeedScaling.conservative(inputs.repairBaseHealth or 1000, entity.max_health)
    end
    entity.fast_replaceable_group = entity.fast_replaceable_group or "locomotive"
    if mods["Krastorio2"] then
        entity.equipment_grid = "kr-locomotive-grid"
    end

    data:extend({entity, recipe, item})

    -- Technology
    if inputs.tech then
        tech.name = "dimensional-engineering-locomotive-" .. inputs.tech.number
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
