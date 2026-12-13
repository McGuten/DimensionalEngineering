-- Robots cargo size
if settings.startup["dimensional-engineering-storage"].value then
    require("prototypes.worker-robots-storage")
end

-- Inserters capacity
if settings.startup["dimensional-engineering-stack"].value then
    require("prototypes.stack")
end

-- Laboratoy speed
if settings.startup["dimensional-engineering-speed"].value then
    require("prototypes.tech-speed")
    if not mods["space-age"] then
        require("prototypes.tech-productivity")
    end
end

--Speed research for ammo and turrets
if settings.startup["dimensional-engineering-speed-gun-turret"].value then
    require("prototypes.bullet-ammo")
    require("prototypes.laser-turret")
end

--Braking
if settings.startup["dimensional-engineering-braking"].value then
    require("prototypes.braking")
end

-- Player upgrades
require("prototypes.worker-robots-battery")
require("prototypes.crafting-speed")
require("prototypes.mining-speed")
