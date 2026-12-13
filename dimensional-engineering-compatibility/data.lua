-- Krastorio 2 y Dimensional Engineering Nuclear: guarda la central vanilla antes de que K2 la
-- cambie, para reescalar los tiers en data-final-fixes
if (mods["Krastorio2"] or mods["Krastorio2-spaced-out"]) and mods["dimensional-engineering-nuclear"] then
    require("prototypes.nuclear-base")
end
