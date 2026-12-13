-- Campos de la central nuclear que se reescalan cuando K2 cambia la entidad
-- vanilla. Cada tier de Dimensional Engineering guarda su proporcion respecto a la vanilla:
--   - "ratio": el tier vale lo mismo veces la base nueva que veces la vanilla
--     (energia, potencia, calor especifico, bonus de vecinos).
--   - "offset": el tier se desplaza lo mismo que la base (temperaturas).
-- La base se lee siempre de la entidad tras K2: nada de numeros de K2 aqui.

return {
    {
        type = "reactor",
        base = "nuclear-reactor",
        prefix = "dimensional-engineering-nuclear-reactor-",
        fields = {
            { path = { "consumption" }, kind = "power" },
            { path = { "neighbour_bonus" }, kind = "number" },
            { path = { "energy_source", "effectivity" }, kind = "number" },
            { path = { "heat_buffer", "max_transfer" }, kind = "power" },
            { path = { "heat_buffer", "specific_heat" }, kind = "energy" }
        }
    },
    {
        type = "boiler",
        base = "heat-exchanger",
        prefix = "dimensional-engineering-heat-exchanger-",
        fields = {
            { path = { "energy_consumption" }, kind = "power" },
            { path = { "target_temperature" }, kind = "temperature" },
            { path = { "energy_source", "max_transfer" }, kind = "power" },
            { path = { "energy_source", "specific_heat" }, kind = "energy" },
            { path = { "energy_source", "min_working_temperature" }, kind = "temperature" }
        }
    },
    {
        type = "heat-pipe",
        base = "heat-pipe",
        prefix = "dimensional-engineering-heat-pipe-",
        fields = {
            { path = { "heat_buffer", "max_transfer" }, kind = "power" },
            { path = { "heat_buffer", "specific_heat" }, kind = "energy" }
        }
    }
}
