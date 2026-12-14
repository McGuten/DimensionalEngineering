-- Red de seguridad para las cadenas de mejora que llegan a un tier de Dimensional Engineering.
--
-- Las entidades vanilla llevan un next_upgrade hacia nuestro tier 2. Cuando otro
-- mod copia una de ellas (EditorExtensions con su super poste, los "-converter"
-- de omnimatter_fluid, los dummy de SpidertronEnhancements...), la copia hereda
-- el enlace pero cambia el grupo o la caja, y Factorio no carga: exige que el
-- destino tenga el mismo fast_replaceable_group, la misma caja de colision y la
-- misma mascara de colision.
--
-- Esta pasada corre la ultima y quita solo los enlaces hacia un tier Dimensional
-- Engineering que Factorio rechazaria. Un enlace valido no se toca, asi que en una
-- partida sin otros mods no cambia nada. Los arreglos concretos de
-- compatible-mods.lua siguen delante: este es el ultimo recurso.

local PREFIX = "dimensional-engineering-"

local function point(p)
    if not p then
        return 0, 0
    end
    return p.x or p[1] or 0, p.y or p[2] or 0
end

local function same_box(a, b)
    a = a or { { 0, 0 }, { 0, 0 } }
    b = b or { { 0, 0 }, { 0, 0 } }
    local ax1, ay1 = point(a.left_top or a[1])
    local ax2, ay2 = point(a.right_bottom or a[2])
    local bx1, by1 = point(b.left_top or b[1])
    local bx2, by2 = point(b.right_bottom or b[2])
    local eps = 1 / 512
    return math.abs(ax1 - bx1) < eps and math.abs(ay1 - by1) < eps
        and math.abs(ax2 - bx2) < eps and math.abs(ay2 - by2) < eps
end

-- Solo se comparan las mascaras declaradas en las dos entidades: si falta una,
-- Factorio pone la de su tipo y no sabemos cual es sin adivinar.
local function same_mask(a, b)
    if not a or not b then
        return true
    end
    local la, lb = a.layers or {}, b.layers or {}
    for layer, on in pairs(la) do
        if on and not lb[layer] then
            return false
        end
    end
    for layer, on in pairs(lb) do
        if on and not la[layer] then
            return false
        end
    end
    return true
end

for typeName, prototypes in pairs(data.raw) do
    for name, entity in pairs(prototypes) do
        local target = entity.next_upgrade
        if type(target) == "string" and string.sub(target, 1, #PREFIX) == PREFIX then
            local upgrade = prototypes[target]
            if upgrade and (entity.fast_replaceable_group ~= upgrade.fast_replaceable_group
                    or not same_box(entity.collision_box, upgrade.collision_box)
                    or not same_mask(entity.collision_mask, upgrade.collision_mask)) then
                log("Dimensional Engineering: " .. typeName .. " '" .. name .. "' pierde next_upgrade '"
                    .. target .. "' (no encaja con el destino)")
                entity.next_upgrade = nil
            end
        end
    end
end
