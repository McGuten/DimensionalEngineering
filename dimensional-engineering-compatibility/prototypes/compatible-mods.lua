-- Orbital Ion Cannon compatibility
if mods["Orbital Ion Cannon"] then
    data.raw["ammo-turret"]["ion-cannon-targeter"].next_upgrade = nil
    data.raw["ammo-turret"]["ion-cannon-targeter"].fast_replaceable_group = nil
end

-- Kux Orbital Ion Cannon compatibility
if mods["Kux-OrbitalIonCannon"] then
    data.raw["ammo-turret"]["ion-cannon-targeter"].next_upgrade = nil
    data.raw["ammo-turret"]["ion-cannon-targeter"].fast_replaceable_group = nil
end

-- Loader Redux compatibility
if mods["LoaderRedux"] and mods["dimensional-engineering-transport"] then
    data.raw["loader"]["express-loader"].next_upgrade = "dimensional-engineering-loader-04"
end

-- AAI Industry compatibility
if mods["aai-industry"] then
    data.raw["offshore-pump"]["offshore-pump"].collision_box = { { -0.6, -1.05 }, { 0.6, 0.3 } }
    data.raw["offshore-pump"]["offshore-pump"].selection_box = { { -0.6, -1.49 }, { 0.6, 0.49 } }
end

-- Krastorio 2 compatibility
-- Solo las tuberias vanilla y las Dimensional Engineering: las de otros mods (las submarinas de
-- underwater-pipes, por ejemplo) traen su propia colision y no se tocan.
if mods["Krastorio2"] or mods["Krastorio2-spaced-out"] then
    for _, pipeType in ipairs({ "pipe", "pipe-to-ground" }) do
        for name, pipe in pairs(data.raw[pipeType]) do
            if name == pipeType or string.sub(name, 1, 24) == "dimensional-engineering-" then
                pipe.collision_mask = { layers = { item = true, object = true, water_tile = true } }
            end
        end
    end
end

-- Cargo Ships compatibility
if mods["cargo-ships"] then
    data.raw["radar"]["or_radar"].next_upgrade = nil
    -- or_lamp is (temporarily?) commented out in the cargo ships mod currently, thus causing an error on startup when attempting to set next_upgrade
    --data.raw["lamp"]["or_lamp"].next_upgrade = nil
    data.raw["mining-drill"]["oil_rig"].next_upgrade = nil
end

-- AAI Industry and Space Exploration compatibility
if mods["aai-industry"] and mods["space-exploration"] then
    data.raw["offshore-pump"]["offshore-pump"].next_upgrade = nil
end

-- Bob's mods compatibility
-- Bob's crea sus tiers copiando la entidad vanilla despues de que Dimensional Engineering la haya
-- tocado, y le cambia el fast_replaceable_group. Factorio exige que toda cadena
-- de next_upgrade comparta grupo, asi que aqui se recolocan las dos cadenas.

-- Los tiers de Dimensional Engineering que cuelgan de una entidad vanilla siguen el grupo con el que
-- acaba esa entidad (Bob's lo reasigna despues de que carguemos).
local function follow_vanilla_group(entityType, vanillaName)
    local entities = data.raw[entityType]
    local vanilla = entities and entities[vanillaName]
    if not vanilla then
        return
    end
    local group = vanilla.fast_replaceable_group
    local seen = { [vanillaName] = true }
    local nextName = vanilla.next_upgrade
    -- La cadena puede pasar primero por los tiers de Bob's antes de llegar a los Dimensional Engineering.
    while nextName and not seen[nextName] and entities[nextName] do
        seen[nextName] = true
        if string.sub(nextName, 1, 24) == "dimensional-engineering-" then
            entities[nextName].fast_replaceable_group = group
        end
        nextName = entities[nextName].next_upgrade
    end
end

-- Un tier de Bob's que hereda al copiar el vanilla nuestra mejora (hacia un Dimensional Engineering)
-- la pierde: cada mod mantiene su propia cadena.
local function drop_inherited_dimensional_upgrade(entityType, names)
    local entities = data.raw[entityType]
    for _, name in ipairs(names) do
        local entity = entities and entities[name]
        if entity and entity.next_upgrade and string.sub(entity.next_upgrade, 1, 24) == "dimensional-engineering-" then
            entity.next_upgrade = nil
        end
    end
end

if mods["bobpower"] and mods["dimensional-engineering-nuclear"] then
    drop_inherited_dimensional_upgrade("boiler", { "bob-heat-exchanger-2", "bob-heat-exchanger-3", "bob-heat-exchanger-4" })
    follow_vanilla_group("boiler", "heat-exchanger")
end
if mods["bobpower"] and mods["dimensional-engineering-energy"] then
    local bobPoles = {}
    for name, _ in pairs(data.raw["electric-pole"]) do
        if string.sub(name, 1, 4) == "bob-" then
            table.insert(bobPoles, name)
        end
    end
    drop_inherited_dimensional_upgrade("electric-pole", bobPoles)
    follow_vanilla_group("electric-pole", "medium-electric-pole")
    follow_vanilla_group("electric-pole", "big-electric-pole")
    follow_vanilla_group("electric-pole", "substation")
end

-- SpidertronEnhancements copia cada spidertron en una entidad "dummy" con otra
-- caja de colision, y la copia conserva el next_upgrade hacia nuestro tier
-- siguiente. Factorio exige la misma caja en toda la cadena: la copia no se
-- coloca ni se mejora, asi que pierde el enlace.
if mods["SpidertronEnhancements"] and mods["dimensional-engineering-vehicles"] then
    for name, spider in pairs(data.raw["spider-vehicle"] or {}) do
        if string.sub(name, 1, 30) == "spidertron-enhancements-dummy-" and spider.next_upgrade then
            spider.next_upgrade = nil
        end
    end
end
-- Creative Mod clona entidades vanilla (el propulsor de Space Age, por ejemplo)
-- con su propio fast_replaceable_group, y el clon conserva el next_upgrade hacia
-- nuestro tier 2. Factorio exige el mismo grupo en toda la cadena: las entidades
-- creativas no se mejoran, asi que pierden el enlace.
if mods["creative-mod"] then
    for _, prototypes in pairs(data.raw) do
        for name, entity in pairs(prototypes) do
            if string.sub(name, 1, 13) == "creative-mod_" and type(entity.next_upgrade) == "string"
                and string.sub(entity.next_upgrade, 1, 24) == "dimensional-engineering-" then
                entity.next_upgrade = nil
            end
        end
    end
end
if mods["bobtech"] and mods["dimensional-engineering-automation"] then
    local inputLab = "bob-advanced-logistic-science-pack"
    if data.raw.item[inputLab] then
        for name, lab in pairs(data.raw["lab"]) do
            if string.sub(name, 1, 28) == "dimensional-engineering-lab-" or string.sub(name, 1, 31) == "dimensional-engineering-biolab-" then
                local present = false
                for _, input in ipairs(lab.inputs) do
                    if input == inputLab then
                        present = true
                    end
                end
                if not present then
                    table.insert(lab.inputs, inputLab)
                end
            end
        end
    end
end

-- Warp Drive Machine
-- Copia entidades vanilla (poste mediano, taladro, pipe-to-ground...) y se
-- queda con nuestra mejora hacia el tier de Dimensional Engineering. El terminal de energia es un poste
-- de otro tamano, y Factorio no carga si next_upgrade apunta a otro tamano; en
-- el resto, el planificador de mejoras cambiaria piezas de la nave por las Dimensional Engineering.
if mods["Warp-Drive-Machine"] then
    for _, prototypes in pairs(data.raw) do
        for name, prototype in pairs(prototypes) do
            local prefix = string.sub(name, 1, 4)
            local own = prefix == "wdm_" or prefix == "wmd_" or string.sub(name, 1, 5) == "warp_"
            if own and type(prototype.next_upgrade) == "string"
                and string.sub(prototype.next_upgrade, 1, 24) == "dimensional-engineering-" then
                prototype.next_upgrade = nil
            end
        end
    end
end

-- Transport drones
if mods["Transport_Drones"] and mods["dimensional-engineering-transport"] then
    data.raw["pump"]["transport-depot-writer"].next_upgrade = nil
end
