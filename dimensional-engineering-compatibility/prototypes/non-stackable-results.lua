-- Red de seguridad para las recetas de reciclaje de objetos Dimensional Engineering.
--
-- Algun tier lleva de ingrediente un objeto que no se apila (el spidertron 7 pide
-- una power-armor-mk2). El reciclaje vanilla lo devuelve con probabilidad, pero
-- better_recycling copia esas recetas para sus recicladores mejorados y escala el
-- rendimiento sin mirar si el objeto se apila: el maximo pasa de 1 y Factorio no
-- carga ("is not stackable but has a max count of 2").
--
-- Esta pasada corre al final y, solo en recetas Dimensional Engineering (las copias
-- de reciclaje conservan nuestro nombre), reparte cada producto rechazado en
-- productos de 1 como maximo, sin cambiar la media que devuelve la receta. Una
-- receta valida no se toca, asi que sin otros mods no cambia nada.

local PREFIX = "dimensional-engineering-"

-- Lo que Factorio no deja apilar, comprobado en 2.1.27 con un objeto de cada tipo.
-- Un stack_size de 1 no basta: trozos de asteroide, armas, vehiculos, satelites o
-- proyectiles de artilleria se aceptan en cualquier cantidad.
local NOT_STACKABLE_TYPES = {
    ["blueprint"] = true,
    ["blueprint-book"] = true,
    ["copy-paste-tool"] = true,
    ["deconstruction-item"] = true,
    ["item-with-inventory"] = true,
    ["spidertron-remote"] = true,
    ["upgrade-item"] = true,
}

local function find_item(name)
    for item_type in pairs(defines.prototypes.item) do
        local item = data.raw[item_type] and data.raw[item_type][name]
        if item then
            return item
        end
    end
    return nil
end

local function is_not_stackable(name)
    local item = find_item(name)
    if not item then
        return false
    end
    if NOT_STACKABLE_TYPES[item.type] then
        return true
    end
    -- De las armaduras, solo las que llevan rejilla de equipo.
    if item.type == "armor" and item.equipment_grid then
        return true
    end
    for _, flag in pairs(item.flags or {}) do
        if flag == "not-stackable" then
            return true
        end
    end
    return false
end

-- Cantidad minima y maxima sin contar la fraccion extra. Factorio usa amount_min
-- como maximo si amount_max es menor.
local function amount_range(result)
    if result.amount then
        return result.amount, result.amount
    end
    local min = result.amount_min or 0
    return min, math.max(min, result.amount_max or 0)
end

-- Maximo que Factorio calcula para un producto: la cantidad mayor mas uno si hay
-- fraccion extra.
local function max_count(result)
    local _, max = amount_range(result)
    return max + ((result.extra_count_fraction or 0) > 0 and 1 or 0)
end

-- Productos de 1 como maximo que suman la misma media: uno seguro por cada unidad
-- entera y otro con la fraccion que sobra. shared_probability se conserva tal cual
-- en cada uno, asi que no entra en la cuenta.
local function split(result)
    local min, max = amount_range(result)
    local expected = ((min + max) / 2 + (result.extra_count_fraction or 0))
        * (result.independent_probability or 1)
    local whole = math.floor(expected)
    local fraction = expected - whole

    local products = {}
    local function add(amount, extra)
        local product = table.deepcopy(result)
        product.amount = amount
        product.extra_count_fraction = extra
        product.amount_min = nil
        product.amount_max = nil
        product.independent_probability = nil
        if #products > 0 then
            -- Se descuentan de la receta entera, no una vez por producto.
            product.ignored_by_stats = nil
            product.ignored_by_productivity = nil
        end
        table.insert(products, product)
    end

    for _ = 1, whole do
        add(1, nil)
    end
    if fraction > 0 or whole == 0 then
        add(0, fraction > 0 and fraction or nil)
    end
    return products
end

for name, recipe in pairs(data.raw.recipe) do
    if string.sub(name, 1, #PREFIX) == PREFIX and recipe.results then
        local results = {}
        local changed = false
        for _, result in ipairs(recipe.results) do
            if result.type == "item" and max_count(result) > 1 and is_not_stackable(result.name) then
                changed = true
                for _, product in ipairs(split(result)) do
                    table.insert(results, product)
                end
            else
                table.insert(results, result)
            end
        end
        if changed then
            -- Con un solo producto la receta toma de el nombre e icono; al repartirlo
            -- hay que decirselo.
            if #recipe.results == 1 and #results > 1 and not recipe.main_product then
                recipe.main_product = recipe.results[1].name
            end
            recipe.results = results
        end
    end
end
