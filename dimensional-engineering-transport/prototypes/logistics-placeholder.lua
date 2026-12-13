-- Con Space Age el Mk4 es la cinta turbo vanilla y dimensional-engineering-logistics-4 no se usa.
-- Hasta 2.1.1, en cambio, cada Logistics desbloqueaba el Mk siguiente, y la
-- migracion JSON renombra la antigua logistics-4 (la del Mk5) a dimensional-engineering-logistics-4.
-- Esta tecnologia oculta existe solo para que su estado sobreviva a la carga y la
-- migracion dimensional-engineering-transport-2.1.2.lua pueda pasarlo a dimensional-engineering-logistics-5.
data:extend({
    {
        type = "technology",
        name = "dimensional-engineering-logistics-4",
        icon = "__base__/graphics/technology/logistics-1.png",
        icon_size = 256,
        hidden = true,
        enabled = false,
        visible_when_disabled = false,
        effects = {},
        unit = {
            count = 1,
            ingredients = { { "automation-science-pack", 1 } },
            time = 1
        }
    }
})
