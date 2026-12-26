function genOffshorePumps(inputs)
    -- Copy electric furnace
    local item = table.deepcopy(data.raw.item["offshore-pump"])
    local recipe = table.deepcopy(data.raw.recipe["offshore-pump"])
    local entity = table.deepcopy(data.raw["offshore-pump"]["offshore-pump"])
    local tech = table.deepcopy(data.raw.technology["advanced-oil-processing"])

    --Item
    if inputs.new then
        item.name = "dimensional-engineering-offshore-pump-" .. inputs.number
    end
    item.icon =
        "__dimensional-engineering-mining__/graphics/icon/offshore-pump/offshore-pump-icon-" .. inputs.number .. ".png"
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
    entity.icon = item.icon
    entity.minable.result = item.name
    -- Vanilla tiers keep the base game stats
    if inputs.new then
        entity.pumping_speed = inputs.craftingSpeed
        -- Una bomba no mueve por tick mas de lo que le cabe dentro. Con cuatro veces su
        -- velocidad da siempre lo que anuncia; las vanilla ya cumplen y no cambian.
        entity.fluid_box.volume = math.max(entity.fluid_box.volume, math.ceil(inputs.craftingSpeed * 4))
        entity.energy_source.emissions_per_minute = inputs.pollution
    end
    entity.fast_replaceable_group = entity.fast_replaceable_group or "offshore-pump"

    -- North
    entity.graphics_set.animation.north.layers[1].filename =
        "__dimensional-engineering-mining__/graphics/entities/offshore-pump/north/offshore-pump-north-" .. inputs.number .. ".png"

    -- East
    entity.graphics_set.animation.east.layers[1].filename =
        "__dimensional-engineering-mining__/graphics/entities/offshore-pump/east/offshore-pump-east-" .. inputs.number .. ".png"

    -- South
    entity.graphics_set.animation.south.layers[1].filename =
        "__dimensional-engineering-mining__/graphics/entities/offshore-pump/south/offshore-pump-south-" .. inputs.number .. ".png"

    -- West
    entity.graphics_set.animation.west.layers[1].filename =
        "__dimensional-engineering-mining__/graphics/entities/offshore-pump/west/offshore-pump-west-" .. inputs.number .. ".png"

    data:extend({entity, recipe, item})

    -- Technology
    if inputs.tech then
        tech.name = "dimensional-engineering-offshore-pump-" .. inputs.tech.number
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
