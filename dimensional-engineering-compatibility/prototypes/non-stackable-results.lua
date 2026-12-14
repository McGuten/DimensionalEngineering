-- Red de seguridad para las recetas de reciclaje de objetos Dimensional Engineering.
--
-- Algun tier lleva de ingrediente un objeto que no se apila (el spidertron 7 pide
-- una power-armor-mk2). El reciclaje vanilla lo devuelve con probabilidad, pero
-- better_recycling copia esas recetas para sus recicladores mejorados y escala el
-- rendimiento sin mirar si el objeto se apila: el maximo pasa de 1 y Factorio no
-- carga ("is not stackable but has a max count of 2").
--
-- Esta pasada corre al final y, solo en recetas Dimensional Engineering (las copias
-- de reciclaje conservan nuestro nombre), deja en 1 el maximo de cada producto que
-- no se apila, conservando el rendimiento medio hasta ese tope. Una receta valida
-- no se toca, asi que sin otros mods no cambia nada.

local PREFIX = "dimensional-engineering-"

local function find_item(name)
    for item_type in pairs(defines.prototypes.item) do
        local item = data.raw[item_type] and data.raw[item_type][name]
        if item then
            return item
        end
    end
    return nil
end

-- Factorio trata como no apilable todo objeto con stack_size 1 (la power-armor-mk2
-- no lleva la flag "not-stackable"), ademas de los que llevan esa flag.
local function is_not_stackable(name)
    local item = find_item(name)
    if not item then
        return false
    end
    if item.stack_size == 1 then
        return true
    end
    for _, flag in pairs(item.flags or {}) do
        if flag == "not-stackable" then
            return true
        end
    end
    return false
end

-- Maximo que Factorio calcula para un producto: amount (o amount_max) mas uno si
-- hay fraccion extra.
local function max_count(result)
    local base = result.amount or result.amount_max or 0
    local extra = result.extra_count_fraction or 0
    return base + (extra > 0 and 1 or 0)
end

local function clamp(result)
    local base = result.amount or ((result.amount_min or 0) + (result.amount_max or 0)) / 2
    local expected = (base + (result.extra_count_fraction or 0)) * (result.probability or 1)

    result.amount_min = nil
    result.amount_max = nil
    result.probability = nil
    if expected >= 1 then
        result.amount = 1
        result.extra_count_fraction = nil
    else
        result.amount = 0
        result.extra_count_fraction = expected > 0 and expected or nil
    end
end

for name, recipe in pairs(data.raw.recipe) do
    if string.sub(name, 1, #PREFIX) == PREFIX and recipe.results then
        for _, result in pairs(recipe.results) do
            if result.type == "item" and max_count(result) > 1 and is_not_stackable(result.name) then
                clamp(result)
            end
        end
    end
end
