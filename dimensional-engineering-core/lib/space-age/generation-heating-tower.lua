local TierBadgeIcons = require("__dimensional-engineering-core__.lib.icon-tier-badge")

function genHeatingTower(inputs)
    local tierNumber = tonumber(inputs.number) or 1
    local tieredIcons = TierBadgeIcons.buildTieredIcons("__space-age__/graphics/icons/heating-tower.png", tierNumber, 64)

    -- En el tier 1 (la torre vanilla) se conservan `icon` e `icon_size`:
    -- con `icons` Factorio los ignora, pero otros mods (Muluna) leen su `.icon`.
    local function setPrototypeIcons(prototype)
        if inputs.new then
            prototype.icon = nil
            prototype.icon_size = nil
        end
        prototype.icons = table.deepcopy(tieredIcons)
    end

    -- Copy heating-tower (type is reactor)
    local item = table.deepcopy(data.raw.item["heating-tower"])
    local recipe = table.deepcopy(data.raw.recipe["heating-tower"])
    local entity = table.deepcopy(data.raw["reactor"]["heating-tower"])
    -- Use a technology with unit field as base
    local tech = table.deepcopy(data.raw.technology["production-science-pack"])

    --Item
    if inputs.new then
        item.name = "dimensional-engineering-heating-tower-" .. inputs.number
    end
    setPrototypeIcons(item)
    item.subgroup = inputs.subgroup
    item.order = inputs.order
    item.place_result = item.name

    --Recipe
    recipe.name = item.name
    setPrototypeIcons(recipe)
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
    setPrototypeIcons(entity)
    entity.minable.result = item.name
    -- Vanilla tiers keep the base game stats
    if inputs.new then
        entity.consumption = inputs.consumption .. "MW"
    end
    entity.fast_replaceable_group = entity.fast_replaceable_group or "heating-tower"

    data:extend({ entity, recipe, item })

    -- Technology
    if inputs.tech then
        tech.name = "dimensional-engineering-heating-tower-" .. inputs.tech.number
        setPrototypeIcons(tech)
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
