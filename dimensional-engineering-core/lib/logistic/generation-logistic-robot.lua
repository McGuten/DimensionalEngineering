function genLogisticRobots(inputs)
    -- Copy logistic robot prototype
    local item = table.deepcopy(data.raw.item["logistic-robot"])
    local recipe = table.deepcopy(data.raw.recipe["logistic-robot"])
    local entity = table.deepcopy(data.raw["logistic-robot"]["logistic-robot"])
    local tech = table.deepcopy(data.raw.technology["logistic-robotics"])

    --Item
    if inputs.new then
        item.name = "dimensional-engineering-logistic-robot-" .. inputs.number
    end
    item.icon = "__dimensional-engineering-logistics__/graphics/icons/logistic-robot/logistic-robot-icon-" .. inputs.number .. ".png"
    item.subgroup = inputs.subgroup
    item.order = inputs.order
    item.place_result = item.name

    --Recipe
    recipe.name = item.name
    recipe.icon = item.icon
    recipe.icon_size = 64
    recipe.enabled = false
    if inputs.new then
        recipe.results = { { type = "item", name = item.name, amount = 1 } }
        recipe.ingredients = inputs.ingredients
    end
    if inputs.recipeCategory then recipe.categories = { inputs.recipeCategory } end

    --Entity
    entity.name = item.name
    entity.next_upgrade = inputs.nextUpdate or nil
    entity.icon = item.icon
    entity.minable.result = item.name
    -- Vanilla tiers keep the base game stats
    if inputs.new then
        entity.speed = inputs.speed
        entity.max_energy = inputs.maxEnergy .. "MJ"
    end

    -- Idle
    entity.idle.filename =
        "__dimensional-engineering-logistics__/graphics/entities/logistic-robot/logistic-robot-" .. inputs.number .. ".png"
    -- Idle
    entity.idle_with_cargo.filename =
        "__dimensional-engineering-logistics__/graphics/entities/logistic-robot/logistic-robot-" .. inputs.number .. ".png"
    -- Idle
    entity.in_motion.filename =
        "__dimensional-engineering-logistics__/graphics/entities/logistic-robot/logistic-robot-" .. inputs.number .. ".png"
    -- Idle
    entity.in_motion_with_cargo.filename =
        "__dimensional-engineering-logistics__/graphics/entities/logistic-robot/logistic-robot-" .. inputs.number .. ".png"

    data:extend({entity, recipe, item})

    -- Technology
    if inputs.tech then
        tech.name = "dimensional-engineering-logistic-robot-" .. inputs.tech.number
        -- The tech number is not the MK level: use the name of the item it unlocks
        tech.localised_name = { "item-name." .. item.name }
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
