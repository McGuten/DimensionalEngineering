-------------------------------------------------------------------------------
-- Dimensional Engineering Mod - Global recipe multipliers
-- Applies "Global Recipe Cost Multiplier" and "Crafting Time Multiplier" to every
-- Dimensional Engineering recipe, whatever module or generator it comes from.
-- Runs once, from data-final-fixes.lua.
-------------------------------------------------------------------------------

local CostConfig = require("__dimensional-engineering-core__.lib.costs.config")

local PREFIX = "dimensional-engineering-"
local MAX_ITEM_AMOUNT = 65535     -- Factorio stores item amounts in 16 bits
local MIN_RECYCLING_TIME = 0.0011 -- same floor as __recycler__/recycling.lua
local RECYCLING_TIME_RATIO = 16
local RECYCLING_LOSS = 4

local costMultiplier = CostConfig.getGlobalRecipeCostMultiplier()
local timeMultiplier = CostConfig.getCraftingTimeMultiplier()

-- Item types where the previous tier is an ingredient of the next one but there
-- is no placed entity or equipment to compare (magazines, capsules, guns, armor).
local CHAINED_ITEM_TYPES = { ammo = true, capsule = true, gun = true, armor = true }

local function isRecycling(recipe)
    for _, category in pairs(recipe.categories or {}) do
        if category == "recycling" then
            return true
        end
    end
    return recipe.category == "recycling"
end

local function hasFlag(item, wanted)
    for _, flag in pairs(item.flags or {}) do
        if flag == wanted then
            return true
        end
    end
    return false
end

local function findPrototype(baseType, name)
    for typeName in pairs(defines.prototypes[baseType]) do
        local prototype = data.raw[typeName] and data.raw[typeName][name]
        if prototype then
            return prototype, typeName
        end
    end
end

-- What an item is: the type of the entity or equipment it places, or its own type.
local kindCache = {}
local function getItemKind(name)
    local kind = kindCache[name]
    if kind then
        return kind
    end

    kind = {}
    local item, itemType = findPrototype("item", name)
    if item then
        local placed
        if item.place_result then
            _, placed = findPrototype("entity", item.place_result)
        elseif item.place_as_equipment_result then
            _, placed = findPrototype("equipment", item.place_as_equipment_result)
        end
        kind.placed = placed
        kind.chained = CHAINED_ITEM_TYPES[itemType] and itemType or nil
        kind.stackable = itemType ~= "armor" and not hasFlag(item, "not-stackable")
    end

    kindCache[name] = kind
    return kind
end

local function getSingleProduct(recipe)
    local product
    for _, result in pairs(recipe.results or {}) do
        if result.type == "item" then
            if product or not result.amount then
                return nil
            end
            product = result
        end
    end
    return product
end

-- The machine being upgraded is not a material: multiplying it would multiply the
-- cost again at every tier (x10 in T2 would be x10^9 in T10).
local function isPreviousTier(ingredient, product)
    if not product then
        return false
    end

    local kind = getItemKind(ingredient.name)
    local productKind = getItemKind(product.name)
    if kind.placed then
        return kind.placed == productKind.placed
    end
    return kind.chained ~= nil and kind.chained == productKind.chained and ingredient.amount == 1
end

local function getScaledAmount(ingredient, product)
    if costMultiplier == 1 or ingredient.fixedAmount or not ingredient.amount then
        return ingredient.amount
    end
    if ingredient.type == "item" and
        (getItemKind(ingredient.name).stackable == false or isPreviousTier(ingredient, product)) then
        return ingredient.amount
    end

    -- The small margin keeps 30 * 0.1 from becoming 4 because of the decimals
    return math.max(1, math.ceil(ingredient.amount * costMultiplier - 1e-9))
end

local function isClose(left, right)
    return math.abs(left - right) <= 1e-6 * math.max(1, math.abs(right))
end

-- The recycling recipes already exist at this point, made from the recipe before the
-- multipliers. Only what still matches that recipe is updated, so changes made by
-- other mods are kept.
local function syncRecycling(recipe, oldAmounts, oldTime)
    local product = getSingleProduct(recipe)
    local recycling = product and data.raw.recipe[product.name .. "-recycling"]
    if not recycling or not isRecycling(recycling) then
        return
    end

    local divisor = RECYCLING_LOSS * product.amount
    for index, ingredient in pairs(recipe.ingredients or {}) do
        local oldAmount = oldAmounts[index]
        if ingredient.type == "item" and oldAmount ~= ingredient.amount then
            for _, result in pairs(recycling.results or {}) do
                if result.name == ingredient.name and result.amount and
                    isClose(result.amount + (result.extra_count_fraction or 0), oldAmount / divisor) then
                    result.amount = math.floor(ingredient.amount / divisor)
                    result.extra_count_fraction = (ingredient.amount % divisor) / divisor
                end
            end
        end
    end

    local function recyclingTime(time)
        return math.max(time / RECYCLING_TIME_RATIO / product.amount, MIN_RECYCLING_TIME)
    end
    local newTime = recipe.energy_required or 0.5
    if newTime ~= oldTime and isClose(recycling.energy_required or 0.5, recyclingTime(oldTime)) then
        recycling.energy_required = recyclingTime(newTime)
    end
end

for name, recipe in pairs(data.raw.recipe) do
    if string.sub(name, 1, #PREFIX) == PREFIX and not isRecycling(recipe) then
        local oldAmounts = {}
        local oldTime = recipe.energy_required or 0.5

        if recipe.ingredients then
            -- New tables: two recipes may share theirs, and it would be scaled twice
            local ingredients = {}
            local product = getSingleProduct(recipe)
            for index, ingredient in pairs(recipe.ingredients) do
                local scaled = table.deepcopy(ingredient)
                scaled.amount = getScaledAmount(ingredient, product)
                if scaled.type == "item" and scaled.amount and scaled.amount > MAX_ITEM_AMOUNT then
                    scaled.amount = MAX_ITEM_AMOUNT
                end
                oldAmounts[index] = ingredient.amount
                ingredients[index] = scaled
            end
            recipe.ingredients = ingredients
        end
        if timeMultiplier ~= 1 then
            recipe.energy_required = oldTime * timeMultiplier
        end

        syncRecycling(recipe, oldAmounts, oldTime)
    end
end

-- Mark left by CostCalculator.processIngredients; Factorio does not know it
for _, recipe in pairs(data.raw.recipe) do
    for _, ingredient in pairs(recipe.ingredients or {}) do
        ingredient.fixedAmount = nil
    end
end
