-- Space Exploration y Krastorio 2: los tiers de Dimensional Engineering heredan lo que el mod
-- externo anade despues a la entidad base.
--
-- Cada tier de Dimensional Engineering es una copia de la entidad vanilla hecha en la fase data. SE y
-- K2 tocan la vanilla despues (categorias como "kiln", packs de laboratorio,
-- capas de colision para el espacio), asi que esos cambios no llegan a las
-- copias: el horno MK2 no acepta las recetas nuevas, el laboratorio MK2 no
-- acepta los packs nuevos y, si cambia la colision, Factorio no carga porque
-- next_upgrade exige la misma mascara en toda la cadena.
--
-- Este mod carga despues de SE y K2 (dependencias opcionales), asi que aqui ya
-- se ve el resultado final. Para cada entidad que no es Dimensional Engineering y cuyo next_upgrade
-- apunta a un Dimensional Engineering, se recorre la cadena de tiers de Dimensional Engineering y se les pasa:
--   - la mascara de colision de la base (copia exacta)
--   - las categorias de crafteo, entradas de laboratorio y categorias de
--     recurso de la base (union: nada de lo propio del tier se pierde)

local function isDimensional(name)
    return string.sub(name, 1, 24) == "dimensional-engineering-"
end

local function addMissing(target, source)
    local present = {}
    for _, value in ipairs(target) do
        present[value] = true
    end
    for _, value in ipairs(source) do
        if not present[value] then
            present[value] = true
            table.insert(target, value)
        end
    end
end

local LIST_FIELDS = { "crafting_categories", "inputs", "resource_categories" }

local function syncTier(base, tier)
    tier.collision_mask = table.deepcopy(base.collision_mask)
    for _, field in ipairs(LIST_FIELDS) do
        if type(base[field]) == "table" then
            if type(tier[field]) ~= "table" then
                tier[field] = {}
            end
            addMissing(tier[field], base[field])
        end
    end
end

for _, prototypes in pairs(data.raw) do
    local synced = {}
    for name, base in pairs(prototypes) do
        local nextName = base.next_upgrade
        if not isDimensional(name) and type(nextName) == "string" and isDimensional(nextName) then
            while type(nextName) == "string" and isDimensional(nextName) and not synced[nextName] and prototypes[nextName] do
                synced[nextName] = true
                local tier = prototypes[nextName]
                syncTier(base, tier)
                nextName = tier.next_upgrade
            end
        end
    end

    -- Tiers que se han quedado fuera de la cadena: K2 hace que el lab vanilla
    -- mejore a su kr-advanced-lab, y dimensional-engineering-lab-02 ya no cuelga de nadie. Su base
    -- se reconoce por el nombre: "dimensional-engineering-lab-02" sale de "lab".
    for name, tier in pairs(prototypes) do
        if isDimensional(name) and not synced[name] then
            local baseName = string.match(name, "^dimensional%-engineering%-(.+)%-%d+$")
            local base = baseName and prototypes[baseName]
            if base then
                syncTier(base, tier)
            end
        end
    end
end
