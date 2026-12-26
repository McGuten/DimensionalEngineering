-- Compatibility
require("prototypes.compatible-mods")

-- Los laboratorios por tier aceptan los packs que otros mods anaden al vanilla
require("prototypes.lab-inputs")

if mods["space-exploration"] or mods["Krastorio2"] or mods["Krastorio2-spaced-out"] then
    -- Los tiers de Dimensional Engineering heredan lo que SE / K2 anaden despues a la entidad base
    require("prototypes.tier-sync")
end

if mods["space-exploration"] then
    -- Packs de ciencia por nivel, sin tomar las tecnologias por teletransporte
    require("prototypes.space-exploration-tech")
end

if (mods["Krastorio2"] or mods["Krastorio2-spaced-out"]) and mods["dimensional-engineering-nuclear"] then
    -- Reactor, intercambiador y tuberia de calor Dimensional Engineering escalan desde la base de K2
    require("prototypes.nuclear-rescale")
end

-- Los tiers se pueden construir en las mismas superficies que la maquina vanilla
require("prototypes.surface-sync")

if mods["Warehousing"] then
    -- Warehouse sort
    require("prototypes.sort-warehouse")
end

if mods["aai-containers"] then
    -- Warehouse sort
    require("prototypes.sort-aai-containers")
end

if mods["deep-storage-unit"] then
    -- Warehouse sort
    require("prototypes.sort-deep-storage-unit")
end

if mods["fluid-memory-storage"] then
    -- Warehouse sort
    require("prototypes.sort-fluid-memory-storage")
end

if mods["logistic-memory-units"] then
    -- Warehouse sort
    require("prototypes.sort-logistic-memory-units")
end

if mods["deadlock-beltboxes-loaders"] then
    -- Deadlock sort
    require("prototypes.sort-deadlock")

    if mods["dimensional-engineering-transport"] then
        if deadlock and deadlock.add_tier then
            -- This function uses Deadlock's API to add tiers of loaders and beltboxes.
            local colours = {
                ["04"] = { r = 239, g = 142, b = 231 },
                ["05"] = { r = 76, g = 216, b = 69 },
                ["06"] = { r = 119, g = 79, b = 53 },
                ["07"] = { r = 112, g = 54, b = 151 },
                ["08"] = { r = 217, g = 216, b = 215 },
                ["09"] = { r = 206, g = 99, b = 1 },
                ["10"] = { r = 75, g = 77, b = 235 }
            }
            local belts = data.raw["transport-belt"] or {}
            for tier = 4, 10 do
                local number = string.format("%02d", tier)
                local belt = "dimensional-engineering-transport-belt-" .. number
                -- With Space Age tier 4 is the vanilla turbo belt, so there is no belt 04
                if belts[belt] then
                    deadlock.add_tier({
                        transport_belt = belt,
                        colour = colours[number],
                        underground_belt = "dimensional-engineering-underground-belt-" .. number,
                        splitter = "dimensional-engineering-splitter-" .. number,
                        groundBelt30 = "dimensional-engineering-underground-belt-30-" .. number,
                        groundBelt50 = "dimensional-engineering-underground-belt-50-" .. number,
                        technology = "dimensional-engineering-logistics-" .. tier,
                        order = "d"
                    })
                end
            end
        end

        -- Deadlock5Dim sort
        require("prototypes.sort-deadlock-integrations")
    end
end

-- Ultima pasada: quita los enlaces de mejora hacia un tier Dimensional Engineering que
-- otros mods heredan al copiar entidades y que Factorio rechazaria
require("prototypes.upgrade-chain-guard")

-- Recetas de reciclaje (better_recycling) que devolverian mas de un objeto que no
-- se apila: Factorio no las acepta
require("prototypes.non-stackable-results")
