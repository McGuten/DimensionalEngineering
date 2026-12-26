require("__dimensional-engineering-core__.lib.transport.generation-inserter")

function genStackInserters(inputs)
    -- El insertador de pila vanilla lo trae Space Age o, sin el DLC, el mod stack-inserters.
    if data.raw["inserter"][inputs.copyName] then
        local item = table.deepcopy(data.raw.item[inputs.copyName])
        local recipe = table.deepcopy(data.raw.recipe[inputs.copyName])
        local entity = table.deepcopy(data.raw["inserter"][inputs.copyName])
        local tech = table.deepcopy(data.raw.technology["stack-inserter"])

        --Item
        if inputs.number ~= "01" then
            item.name = "dimensional-engineering-stack-inserter-" .. inputs.number
        end
        local stackInserter = item.name
        item.icon = "__dimensional-engineering-transport__/graphics/icon/inserter/stack-filter-inserter/stack-filter-inserter-icon-" ..
            inputs.number .. ".png"
        item.subgroup = "transport-stack-inserter"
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
        entity.next_upgrade = inputs.nextUpdate
        entity.icon = item.icon
        entity.minable.result = item.name
        -- Vanilla tiers keep the base game stats
        if inputs.new then
            entity.extension_speed = inputs.extensionSpeed
            entity.rotation_speed = inputs.rotationSpeed
            entity.energy_per_movement = inputs.energyMovement .. "kJ"
            entity.energy_per_rotation = inputs.energyRotation .. "kJ"
            entity.pickup_position = { 0, -1 }
            entity.insert_position = { 0, 1.2 }
            entity.energy_source.drain = inputs.energyDrain .. "kW"
        end
        entity.fast_replaceable_group = entity.fast_replaceable_group or "inserter"

        -- La mano base se queda la del stack inserter de Space Age.
        entity.platform_picture = fiveDimInserterPlatform(inputs.number)
        entity.hand_open_picture = fiveDimInserterHand("filter-inserter-hand-open.png", 72, 164)
        entity.hand_closed_picture = fiveDimInserterHand("filter-inserter-hand-closed.png", 72, 164)

        data:extend({ entity, recipe, item })

        -- Technology
        if inputs.tech then
            tech.name = "dimensional-engineering-stack-inserter-" .. inputs.tech.number
            -- tech.icon = itemTransportBelt.icon
            -- tech.icon_size = 64
            tech.unit.count = inputs.tech.count
            tech.unit.ingredients = inputs.tech.packs
            tech.prerequisites = inputs.tech.prerequisites
            tech.effects = {
                {
                    type = "unlock-recipe",
                    recipe = stackInserter
                },
            }
            data:extend({ tech })
        end
    end
end
