-- Condiciones de construccion por superficie (presion, gravedad...): cada tier
-- Dimensional Engineering lleva las de su maquina vanilla.
--
-- Los tiers se copian de la vanilla en la fase data. Si otro mod cambia despues
-- la vanilla (factorio-space-platform-start quita la presion minima a la caldera
-- para poder ponerla en plataformas), los tiers se quedaban con la condicion
-- antigua. Se copia tal cual, tambien si el mod externo anade restricciones.
--
-- La base se busca por nombre y no por next_upgrade: otros mods copian maquinas
-- vanilla con su mejora hacia nuestro tier, y se tomarian por la base.

-- Familias cuyo nombre no coincide con el de la entidad vanilla
local BASE_NAMES = {
    ["assembling-machine"] = "assembling-machine-3",
    ["fusion-reactor-building"] = "fusion-reactor",
    ["lamp"] = "small-lamp",
    ["roboport-charging"] = "roboport",
    ["roboport-compact"] = "roboport",
    ["roboport-construction"] = "roboport",
    ["roboport-logistic"] = "roboport",
    ["tesla-turret-sa"] = "tesla-turret",
}

for kind, prototypes in pairs(data.raw) do
    -- Las recetas tienen sus propias surface_conditions, decididas por tier
    if kind ~= "recipe" then
        for name, tier in pairs(prototypes) do
            local family = string.match(name, "^dimensional%-engineering%-(.+)%-%d+$")
            local base = family and prototypes[BASE_NAMES[family] or family]
            if base and (base.surface_conditions or tier.surface_conditions) then
                tier.surface_conditions = table.deepcopy(base.surface_conditions)
            end
        end
    end
end
