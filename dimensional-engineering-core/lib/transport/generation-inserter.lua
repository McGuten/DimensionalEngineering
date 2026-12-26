local CostCalculator = require("__dimensional-engineering-core__.lib.costs.calculator")

-- Los sprites se escriben enteros en vez de parchear los del inserter copiado:
-- otros mods (Bob's, Angel's...) redefinen los graficos vanilla con otra forma
-- (sin `sheet`, con `layers`...) y el parche rompia la carga.
local GFX = "__dimensional-engineering-transport__/graphics/entities/inserter/"

function fiveDimInserterPlatform(number)
    return {
        sheet = {
            filename = GFX .. "inserter-platform-" .. number .. ".png",
            priority = "extra-high",
            width = 105,
            height = 79,
            shift = util.by_pixel(1.5, 7.5 - 1),
            scale = 0.5
        }
    }
end

function fiveDimInserterHand(file, width, height)
    return {
        filename = GFX .. file,
        priority = "extra-high",
        width = width,
        height = height,
        scale = 0.25
    }
end

-- Velocidades de una familia de insertadores, de su version vanilla (posicion 1)
-- al ultimo tier.
--
-- El brazo tarda ticks enteros: medio giro (0.5 vueltas) son floor(0.5 / velocidad)
-- ticks y nunca menos de uno. Por eso la curva se reparte en ticks y no en
-- velocidad: el ultimo tier llega a un tick por giro y cada tier anterior tarda
-- al menos uno mas que el siguiente, sin pasar de lo que tarda el vanilla.
local HALF_TURN = 0.5

-- El medio tick de margen evita que un redondeo cambie los ticks por giro (el
-- 0.04 vanilla son 12.5).
local function rotationForTicks(ticks)
    return HALF_TURN / (ticks + 0.5)
end

function fiveDimInserterTierSpeeds(base, totalTiers)
    local ticks = {}
    for tier = 1, totalTiers do
        local rotation = CostCalculator.calculateCappedMachineWorkValue(
            base.rotation_speed, tier, totalTiers, rotationForTicks(1))
        ticks[tier] = math.max(1, math.floor(HALF_TURN / rotation + 1e-6))
    end
    for tier = totalTiers - 1, 2, -1 do
        ticks[tier] = math.min(ticks[1], math.max(ticks[tier], ticks[tier + 1] + 1))
    end

    local speeds = { { rotation = base.rotation_speed, extension = base.extension_speed } }
    for tier = 2, totalTiers do
        local rotation = math.max(base.rotation_speed, rotationForTicks(ticks[tier]))
        speeds[tier] = {
            rotation = rotation,
            extension = base.extension_speed * rotation / base.rotation_speed
        }
    end
    return speeds
end

-- Consumo de un tier, en kJ por vuelta, kJ por casilla y kW en reposo. La potencia
-- del brazo es energia por velocidad: se divide por lo que gana en velocidad para
-- que la potencia suba por tier con el factor de energia, como en el resto de
-- maquinas. La posicion 1 es el insertador vanilla, sin cambios.
function fiveDimInserterTierEnergy(base, tier, speeds)
    local speedRatio = speeds[tier].rotation / speeds[1].rotation
    local function perTurn(energy)
        local kilojoules = util.parse_energy(energy or "0kJ") / 1000
        if tier == 1 then return kilojoules end
        return CostCalculator.scaleEnergy(kilojoules / speedRatio, tier, true)
    end

    -- parse_energy da los vatios en julios por tick
    local drain = util.parse_energy(base.energy_source.drain or "0kW") * 60 / 1000
    return {
        movement = perTurn(base.energy_per_movement),
        rotation = perTurn(base.energy_per_rotation),
        drain = CostCalculator.scaleMachineEnergy(drain, tier, 3)
    }
end

function genInserters(inputs)
    -- Copy electric furnace
    local copyName = inputs.copyName
    local item = table.deepcopy(data.raw.item[copyName])
    local recipe = table.deepcopy(data.raw.recipe[copyName])
    local entity = table.deepcopy(data.raw["inserter"][copyName])

    --Item
    if inputs.new then
        item.name = "dimensional-engineering-inserter-" .. inputs.number
    end
    local inserterName = item.name  -- Save for technology unlock
    item.icon = "__dimensional-engineering-transport__/graphics/icon/inserter/inserter/inserter-icon-" .. inputs.number .. ".png"
    item.subgroup = "transport-inserter"
    item.order = inputs.order
    item.place_result = item.name

    --Recipe
    recipe.name = item.name
    recipe.icon = item.icon
    recipe.icon_size = 64
    if inputs.new then
        recipe.enabled = false
        recipe.results = { { type = "item", name = item.name, amount = 1 } }
        recipe.ingredients = inputs.ingredients.inserter
    end
    if inputs.recipeCategory then recipe.categories = { inputs.recipeCategory } end

    --Entity
    entity.name = item.name
    entity.next_upgrade = inputs.nextUpdate.inserter or nil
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

    entity.platform_picture = fiveDimInserterPlatform(inputs.number)
    entity.hand_base_picture = fiveDimInserterHand("inserter-hand-base.png", 32, 136)
    entity.hand_open_picture = fiveDimInserterHand("inserter-hand-open.png", 72, 164)
    entity.hand_closed_picture = fiveDimInserterHand("inserter-hand-closed.png", 72, 164)

    data:extend({ entity, recipe, item })

    local copyName = "bulk-inserter"
    local item = table.deepcopy(data.raw.item[copyName])
    local recipe = table.deepcopy(data.raw.recipe[copyName])
    local entity = table.deepcopy(data.raw["inserter"][copyName])
    local tech = table.deepcopy(data.raw.technology["bulk-inserter"])

    --Item
    if inputs.number ~= "01" then
        item.name = "dimensional-engineering-bulk-inserter-" .. inputs.number
    end
    local bulkInserter = item.name
    item.icon = "__dimensional-engineering-transport__/graphics/icon/inserter/bulk-inserter/bulk-inserter-icon-" .. inputs.number .. ".png"
    item.subgroup = "transport-bulk-inserter"
    item.order = inputs.order
    item.place_result = item.name

    --Recipe
    recipe.name = item.name
    recipe.icon = item.icon
    recipe.icon_size = 64
    if inputs.new or inputs.number ~= '01' then
        recipe.enabled = false
        recipe.results = { { type = "item", name = item.name, amount = 1 } }
        recipe.ingredients = inputs.ingredients.bulkInserter
    end
    if inputs.recipeCategory then recipe.categories = { inputs.recipeCategory } end

    --Entity
    entity.name = item.name
    entity.next_upgrade = inputs.nextUpdate.bulkInserter or nil
    entity.icon = item.icon
    entity.minable.result = item.name
    -- Vanilla tiers keep the base game stats
    if inputs.new or inputs.number ~= '01' then
        entity.extension_speed = inputs.bulkExtensionSpeed or inputs.extensionSpeed
        entity.rotation_speed = inputs.bulkRotationSpeed or inputs.rotationSpeed
        entity.energy_per_movement = (inputs.bulkEnergyMovement or inputs.energyMovement * 4) .. "kJ"
        entity.energy_per_rotation = (inputs.bulkEnergyRotation or inputs.energyRotation * 4) .. "kJ"
        entity.pickup_position = { 0, -1 }
        entity.insert_position = { 0, 1.2 }
        entity.energy_source.drain = (inputs.bulkEnergyDrain or inputs.energyDrain) .. "kW"
    end
    entity.fast_replaceable_group = entity.fast_replaceable_group or "inserter"

    entity.platform_picture = fiveDimInserterPlatform(inputs.number)
    entity.hand_base_picture = fiveDimInserterHand("stack-inserter-hand-base.png", 32, 136)
    entity.hand_open_picture = fiveDimInserterHand("inserter-hand-open.png", 72, 164)
    entity.hand_closed_picture = fiveDimInserterHand("inserter-hand-closed.png", 72, 164)

    data:extend({ entity, recipe, item })

    -- Technology
    if inputs.tech then
        tech.name = "dimensional-engineering-bulk-inserter-" .. inputs.tech.number
        -- tech.icon = itemTransportBelt.icon
        -- tech.icon_size = 64
        tech.unit.count = inputs.tech.count
        tech.unit.ingredients = inputs.tech.packs
        tech.prerequisites = inputs.tech.prerequisites
        tech.effects = {
            {
                type = "unlock-recipe",
                recipe = bulkInserter
            },
            {
                type = "unlock-recipe",
                recipe = inserterName
            },
        }
        data:extend({ tech })
    end
end
