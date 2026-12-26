local applyTierArt = require("__dimensional-engineering-core__.lib.space-age.tier-art")

function genAgriculturalTower(inputs)
    -- Copy agricultural-tower
    local item = table.deepcopy(data.raw.item["agricultural-tower"])
    local recipe = table.deepcopy(data.raw.recipe["agricultural-tower"])
    local entity = table.deepcopy(data.raw["agricultural-tower"]["agricultural-tower"])
    -- Use a technology with unit field as base
    local tech = table.deepcopy(data.raw.technology["production-science-pack"])

    --Item
    if inputs.new then
        item.name = "dimensional-engineering-agricultural-tower-" .. inputs.number
    end
    item.icon = "__dimensional-engineering-space-age__/graphics/icon/agricultural-tower/agricultural-tower-" .. string.format("%02d", inputs.number) .. ".png"
    item.subgroup = inputs.subgroup
    item.order = inputs.order
    item.place_result = item.name

    --Recipe
    recipe.name = item.name
    recipe.icon = item.icon
    recipe.icon_size = 64
    if inputs.new and inputs.recipeCategory then
        if inputs.recipeCategory then recipe.categories = { inputs.recipeCategory } end
    end
    if inputs.new then
        recipe.enabled = false
    end
    if inputs.new then
        recipe.ingredients = inputs.ingredients
        recipe.results = { { type = "item", name = item.name, amount = 1 } }
    end

    --Entity
    entity.name = item.name
    entity.next_upgrade = inputs.nextUpdate or nil
    entity.icon = item.icon
    entity.minable.result = item.name
    -- Vanilla tiers keep the base game stats
    if inputs.new then
        entity.radius = inputs.radius
        entity.crane_energy_usage = inputs.energyUsage .. "kW"
        entity.energy_usage = inputs.energyUsage .. "kW"
    end
    entity.fast_replaceable_group = entity.fast_replaceable_group or "agricultural-tower"

    -- Sin overlay propio: Wube movio la animacion a un sheet aparte y dejo el
    -- cuerpo estatico, asi que no hay donde mapear la region recoloreada. La
    -- entidad no esta en el manifiesto y esto cae al tinte de reserva.
    applyTierArt(entity, "agricultural-tower", tonumber(inputs.number))

    data:extend({ entity, recipe, item })

    -- Technology
    if inputs.tech then
        tech.name = "dimensional-engineering-agricultural-tower-" .. inputs.tech.number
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
        data:extend({ tech })
    end
end
