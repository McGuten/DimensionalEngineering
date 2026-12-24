-- Compatibility
require("prototypes.compatible-mods")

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
        if deadlock then
            -- This funtion uses Deadlock's API to add tiers of loaders and beltboxes.
            deadlock.add_tier({
                transport_belt = "dimensional-engineering-transport-belt-04",
                colour = {
                    r = 239,
                    g = 142,
                    b = 231
                },
                underground_belt = "dimensional-engineering-underground-belt-04",
                splitter = "dimensional-engineering-splitter-04",
                groundBelt30 = "dimensional-engineering-underground-belt-30-04",
                groundBelt50 = "dimensional-engineering-underground-belt-50-04",
                technology = "dimensional-engineering-logistics-4",
                order = "d"
            })
            -- rgba(76,216,69,255)
            deadlock.add_tier({
                transport_belt = "dimensional-engineering-transport-belt-05",
                colour = {
                    r = 76,
                    g = 216,
                    b = 69
                },
                underground_belt = "dimensional-engineering-underground-belt-05",
                splitter = "dimensional-engineering-splitter-05",
                groundBelt30 = "dimensional-engineering-underground-belt-30-05",
                groundBelt50 = "dimensional-engineering-underground-belt-50-05",
                technology = "dimensional-engineering-logistics-5",
                order = "d"
            })
            -- rgba(119,79,53,255)
            deadlock.add_tier({
                transport_belt = "dimensional-engineering-transport-belt-06",
                colour = {
                    r = 119,
                    g = 79,
                    b = 53
                },
                underground_belt = "dimensional-engineering-underground-belt-06",
                splitter = "dimensional-engineering-splitter-06",
                groundBelt30 = "dimensional-engineering-underground-belt-30-06",
                groundBelt50 = "dimensional-engineering-underground-belt-50-06",
                technology = "dimensional-engineering-logistics-6",
                order = "d"
            })
            -- rgba(112,54,151,255)
            deadlock.add_tier({
                transport_belt = "dimensional-engineering-transport-belt-07",
                colour = {
                    r = 112,
                    g = 54,
                    b = 151
                },
                underground_belt = "dimensional-engineering-underground-belt-07",
                splitter = "dimensional-engineering-splitter-07",
                groundBelt30 = "dimensional-engineering-underground-belt-30-07",
                groundBelt50 = "dimensional-engineering-underground-belt-50-07",
                technology = "dimensional-engineering-logistics-7",
                order = "d"

            })
            -- rgba(217,216,215,255)
            deadlock.add_tier({
                transport_belt = "dimensional-engineering-transport-belt-08",
                colour = {
                    r = 217,
                    g = 216,
                    b = 215
                },
                underground_belt = "dimensional-engineering-underground-belt-08",
                splitter = "dimensional-engineering-splitter-08",
                groundBelt30 = "dimensional-engineering-underground-belt-30-08",
                groundBelt50 = "dimensional-engineering-underground-belt-50-08",
                technology = "dimensional-engineering-logistics-8",
                order = "d"
            })
            -- rgba(206,99,1,255)
            deadlock.add_tier({
                transport_belt = "dimensional-engineering-transport-belt-09",
                colour = {
                    r = 206,
                    g = 99,
                    b = 1
                },
                underground_belt = "dimensional-engineering-underground-belt-09",
                splitter = "dimensional-engineering-splitter-09",
                groundBelt30 = "dimensional-engineering-underground-belt-30-09",
                groundBelt50 = "dimensional-engineering-underground-belt-50-09",
                technology = "dimensional-engineering-logistics-9",
                order = "d"
            })
            -- rgba(75,77,235,255)
            deadlock.add_tier({
                transport_belt = "dimensional-engineering-transport-belt-10",
                colour = {
                    r = 75,
                    g = 77,
                    b = 235
                },
                underground_belt = "dimensional-engineering-underground-belt-10",
                splitter = "dimensional-engineering-splitter-10",
                groundBelt30 = "dimensional-engineering-underground-belt-30-10",
                groundBelt50 = "dimensional-engineering-underground-belt-50-10",
                technology = "dimensional-engineering-logistics-10",
                order = "d"
            })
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
