-- The industrial furnace is built from two T10 electric furnaces, so it costs
-- the same science packs as the T10 technology and a bit more research.
local previousUnit = data.raw.technology["dimensional-engineering-advanced-material-processing-11"].unit

data:extend(
    {
        {
            type = "technology",
            name = "dimensional-engineering-advanced-material-processing-12",
            icons = {
                {
                    icon = "__base__/graphics/technology/advanced-material-processing.png",
                    icon_size = 256
                },
                {
                    icon = "__dimensional-engineering-resources__/graphics/icon/industrial-furnace/industrial-furnace-icon.png",
                    icon_size = 32,
                    scale = 4,
                    shift = { 56, 56 }
                }
            },
            effects = {
                {
                    type = "unlock-recipe",
                    recipe = "dimensional-engineering-industrial-furnace"
                }
            },
            prerequisites = {
                "dimensional-engineering-advanced-material-processing-11",
                "utility-science-pack"
            },
            unit = {
                count = math.ceil(previousUnit.count * 1.3 / 10) * 10,
                ingredients = table.deepcopy(previousUnit.ingredients),
                time = 30
            }
        }
    }
)

-- Its number is not a level: use the exact name, not "<name> <number>"
local tech = data.raw.technology["dimensional-engineering-advanced-material-processing-12"]
tech.localised_name = { "technology-name." .. tech.name }

local function add_unlocks(technology_name, recipe_names)
    local technology = data.raw.technology[technology_name]

    if technology == nil or technology.effects == nil then
        return
    end

    for _, recipe_name in pairs(recipe_names) do
        table.insert(technology.effects, {
            type = "unlock-recipe",
            recipe = recipe_name
        })
    end
end

add_unlocks("concrete", {"dimensional-engineering-stone-dust", "dimensional-engineering-stone-brick"})
add_unlocks("sulfur-processing", {"dimensional-engineering-coal-dust", "dimensional-engineering-refined-coal"})
add_unlocks("uranium-processing", {"dimensional-engineering-uranium-dust", "dimensional-engineering-uranium-processing"})
