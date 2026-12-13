-- Asteroid productivity (vanilla, infinite) also boosts the orbit dust chain:
-- the Dimensional Engineering crushing recipes and the mashing step that turns chunks into dust.
-- Without this, high research levels make vanilla crushing beat the dust path.
-- Runs in data-updates so the vanilla technology already exists.
if not mods["space-age"] then
    return
end

local tech = data.raw.technology["asteroid-productivity"]
if not tech then
    return
end

local recipes = {
    "dimensional-engineering-metallic-asteroid-mashing",
    "dimensional-engineering-carbonic-asteroid-mashing",
    "dimensional-engineering-oxide-asteroid-mashing",
    "dimensional-engineering-metallic-asteroid-crushing",
    "dimensional-engineering-carbonic-asteroid-crushing",
    "dimensional-engineering-oxide-asteroid-crushing",
    "dimensional-engineering-advanced-metallic-asteroid-crushing",
    "dimensional-engineering-advanced-carbonic-asteroid-crushing",
    "dimensional-engineering-advanced-oxide-asteroid-crushing"
}

-- Same step as the vanilla effects, so the bonus always matches.
local change = 0.1
for _, effect in pairs(tech.effects or {}) do
    if effect.type == "change-recipe-productivity" and effect.recipe == "metallic-asteroid-crushing" then
        change = effect.change
        break
    end
end

tech.effects = tech.effects or {}
for _, recipe in ipairs(recipes) do
    if data.raw.recipe[recipe] then
        table.insert(tech.effects, { type = "change-recipe-productivity", recipe = recipe, change = change })
    end
end
