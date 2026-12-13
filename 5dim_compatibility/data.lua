-- Krastorio 2 y 5Dim's Nuclear: guarda la central vanilla antes de que K2 la
-- cambie, para reescalar los tiers en data-final-fixes
if (mods["Krastorio2"] or mods["Krastorio2-spaced-out"]) and mods["5dim_nuclear"] then
    require("prototypes.nuclear-base")
end
