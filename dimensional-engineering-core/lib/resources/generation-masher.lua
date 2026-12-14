-- Arte propio del masher (no hereda nada del horno electrico). Los tamanos y
-- shift salen de scripts/build-masher-sprites.py: si se regenera el arte, se
-- copian de lo que imprime.
local masherPath = "__dimensional-engineering-resources__/graphics/entities/masher/"

local function masherAnimation(file, width, height, shift, extra)
    local anim = {
        filename = masherPath .. file,
        priority = "high",
        width = width,
        height = height,
        frame_count = 16,
        line_length = 8,
        animation_speed = 0.5,
        shift = shift,
        scale = 0.5,
    }
    for k, v in pairs(extra or {}) do anim[k] = v end
    return anim
end

local function masherGraphics(number)
    return {
        animation = {
            layers = {
                {
                    filename = masherPath .. "masher-" .. number .. ".png",
                    priority = "high",
                    width = 200,
                    height = 221,
                    shift = {0.0016, -0.1328},
                    scale = 0.5,
                },
                {
                    filename = masherPath .. "masher-shadow.png",
                    priority = "high",
                    width = 268,
                    height = 221,
                    shift = {0.5328, -0.1328},
                    draw_as_shadow = true,
                    scale = 0.5,
                },
            },
        },
        working_visualisations = {
            { animation = masherAnimation("masher-rollers.png", 64, 34, {-0.0016, -1.0781}) },
            {
                fadeout = true,
                animation = masherAnimation("masher-light.png", 29, 29, {0.6109, 0.2328},
                    { draw_as_glow = true, blend_mode = "additive" }),
            },
        },
    }
end

function genMasher(inputs)
    -- Copy electric furnace
    local item = table.deepcopy(data.raw.item["electric-furnace"])
    local recipe = table.deepcopy(data.raw.recipe["electric-furnace"])
    local entity = table.deepcopy(data.raw["furnace"]["electric-furnace"])
    local tech = table.deepcopy(data.raw.technology["advanced-material-processing"])

    --Item
    item.name = "dimensional-engineering-masher-" .. inputs.number
    item.icon = "__dimensional-engineering-resources__/graphics/icon/masher/masher-icon-" .. inputs.number .. ".png"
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
    entity.crafting_speed = inputs.craftingSpeed
    entity.module_slots = inputs.moduleSlots
    entity.energy_usage = inputs.energyUsage .. "kW"
    entity.graphics_set = masherGraphics(inputs.number)
    entity.crafting_categories = {"mashering"}
    -- The masher is a deepcopy of the electric furnace, which allows quality.
    -- Mashing only re-shapes raw ore into dust, so quality here is just noise and
    -- a cheap way to launder quality from raw mining; block it at the machine
    -- level (keeps productivity, speed, consumption and pollution).
    entity.allowed_effects = {"consumption", "speed", "pollution", "productivity"}
    entity.energy_source.emissions_per_minute = inputs.pollution
    entity.fast_replaceable_group = "dimensional-engineering-masher"

    data:extend({entity, recipe, item})

    if inputs.tech then
        -- Technology
        tech.name = "dimensional-engineering-masher-" .. inputs.tech.number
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
        -- Add dust recipes unlock to first masher technology
        if inputs.tech.number == 1 then
            table.insert(tech.effects, { type = "unlock-recipe", recipe = "dimensional-engineering-iron-dust" })
            table.insert(tech.effects, { type = "unlock-recipe", recipe = "dimensional-engineering-copper-dust" })
            table.insert(tech.effects, { type = "unlock-recipe", recipe = "dimensional-engineering-iron-plate" })
            table.insert(tech.effects, { type = "unlock-recipe", recipe = "dimensional-engineering-copper-plate" })
        end
        data:extend({tech})
    end
end
