if mods["space-exploration"] then
    -- Space Exploration toma por teletransporte cualquier tecnologia con "dimension"
    -- en el nombre y la manda al final del arbol. Se excluyen aqui las nuestras y
    -- prototypes/space-exploration-tech.lua les aplica despues el resto del escalado.
    -- Guarda las exclusiones que ya habia: SE tampoco escala esas.
    se_procedural_tech_exclusions = se_procedural_tech_exclusions or {}
    dimensional_engineering_se_exclusions = table.deepcopy(se_procedural_tech_exclusions)
    table.insert(se_procedural_tech_exclusions, "dimensional-engineering-")
end
