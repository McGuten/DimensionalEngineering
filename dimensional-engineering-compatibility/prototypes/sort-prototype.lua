-- Coloca un objeto o receta de otro mod en su subgrupo. Si el otro mod lo ha
-- renombrado o desactivado no hace nada: ordenar no puede impedir la carga.
return function(prototype_type, name, subgroup, order)
    local prototype = (data.raw[prototype_type] or {})[name]
    if prototype then
        prototype.subgroup = subgroup
        prototype.order = order
    end
end
