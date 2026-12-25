-------------------------------------------------------------------------------
-- TRASPASO DE OBJETOS CON CALIDAD
--
-- El origen puede ser un inventario (LuaInventory) o una red logistica
-- (LuaLogisticNetwork): los dos cuentan con get_item_count.

local transfer = {}

-- Orden de uso dentro de un mismo objeto: primero la calidad normal y despues
-- las superiores, de menor a mayor nivel. Asi lo mejor se gasta lo ultimo, y
-- quien solo lleva objetos normales no nota diferencia. Sin el mod Quality la
-- lista solo tiene la calidad normal.
local sortedQualities = nil

local function getQualities()
    if not sortedQualities then
        local list = {}
        for name, quality in pairs(prototypes.quality) do
            if name ~= "quality-unknown" then
                list[#list + 1] = quality
            end
        end
        table.sort(list, function(a, b)
            if (a.name == "normal") ~= (b.name == "normal") then
                return a.name == "normal"
            end
            if a.level ~= b.level then
                return a.level < b.level
            end
            return a.name < b.name
        end)
        sortedQualities = {}
        for i, quality in ipairs(list) do
            sortedQualities[i] = quality.name
        end
    end
    return sortedQualities
end

-- Lista { quality, count } de las calidades de |name| presentes en el origen,
-- en orden de uso.
function transfer.stock(from, name)
    local found = {}
    for _, quality in ipairs(getQualities()) do
        local count = from.get_item_count({ name = name, quality = quality })
        if count > 0 then
            found[#found + 1] = { quality = quality, count = count }
        end
    end
    return found
end

-- Disparos que suman los cargadores de un inventario, contando el que este a
-- medio gastar.
local function inventoryRounds(inventory, item, magazine)
    if inventory.get_item_count(item) == 0 then
        return 0
    end
    local rounds = 0
    for i = 1, #inventory do
        local stack = inventory[i]
        if stack.valid_for_read and stack.name == item.name and stack.quality.name == item.quality then
            rounds = rounds + (stack.count - 1) * magazine + stack.ammo
        end
    end
    return rounds
end

-- Retira |count| unidades de un inventario. Devuelve cuantas y los disparos que
-- llevaban: remove se lleva primero el cargador que este empezado.
local function removeFromInventory(inventory, item, count, magazine)
    local before = magazine > 1 and inventoryRounds(inventory, item, magazine) or 0
    local removed = inventory.remove({ name = item.name, quality = item.quality, count = count })
    local after = magazine > 1 and inventoryRounds(inventory, item, magazine) or 0
    return removed, before - after
end

-- Inventarios con los que cada tipo de entidad abastece a la red.
local TRASH = {
    ["logistic-container"] = defines.inventory.logistic_container_trash,
    ["infinity-container"] = defines.inventory.logistic_container_trash,
    ["character"] = defines.inventory.character_trash,
    ["spider-vehicle"] = defines.inventory.spider_trash,
    ["car"] = defines.inventory.car_trash,
    ["cargo-landing-pad"] = defines.inventory.cargo_landing_pad_trash,
    ["rocket-silo"] = defines.inventory.rocket_silo_trash,
    ["space-platform-hub"] = defines.inventory.hub_trash
}
local MAIN = {
    ["logistic-container"] = defines.inventory.chest,
    ["infinity-container"] = defines.inventory.chest,
    ["cargo-landing-pad"] = defines.inventory.cargo_landing_pad_main,
    ["space-platform-hub"] = defines.inventory.hub_main
}

-- Orden habitual de la red. Las papeleras salen como "active-provider".
local SUPPLY_ORDER = { "active-provider", "passive-provider", "buffer", "storage" }

-- No se usa LuaLogisticNetwork.remove_item: si el objeto esta en una papelera
-- (que la red si cuenta) lo busca en el inventario principal del dueno y se
-- queda atascado sin sacar nada. Ademas no dice que cargadores se ha llevado.
local function removeFromNetwork(network, item, count, magazine)
    local removed, rounds = 0, 0
    local supply = network.get_supply_points(item)
    for _, member in ipairs(SUPPLY_ORDER) do
        for _, point in ipairs(supply[member]) do
            local owner = point.owner
            local index = TRASH[owner.type]
            local inventory = index and owner.get_inventory(index)
            -- El inventario principal de quien solo ofrece su papelera (cofre
            -- de peticion, personaje) no es de la red.
            if not inventory or inventory.get_item_count(item) == 0 then
                index = MAIN[owner.type]
                inventory = index and owner.get_inventory(index)
            end
            if inventory then
                local taken, takenRounds = removeFromInventory(inventory, item, count - removed, magazine)
                removed = removed + taken
                rounds = rounds + takenRounds
                if removed >= count then
                    return removed, rounds
                end
            end
        end
    end
    return removed, rounds
end

local function drainRounds(inventory, item, magazine, excess)
    for i = #inventory, 1, -1 do
        if excess <= 0 then
            return
        end
        local stack = inventory[i]
        if stack.valid_for_read and stack.name == item.name and stack.quality.name == item.quality then
            local drained = math.min(excess, (stack.count - 1) * magazine + stack.ammo)
            stack.drain_ammo(drained)
            excess = excess - drained
        end
    end
end

-- Pasa hasta |count| unidades de una sola calidad de |from| a |to| y devuelve
-- cuantas han entrado. Del origen sale exactamente lo que entra en el destino.
function transfer.move(from, to, name, quality, count)
    local item = { name = name, quality = quality }
    local toInventory = to.object_name == "LuaInventory"
    local prototype = prototypes.item[name]
    local magazine = toInventory and prototype.type == "ammo" and prototype.magazine_size or 1
    local before = magazine > 1 and inventoryRounds(to, item, magazine) or 0

    local inserted = to.insert({ name = name, quality = quality, count = count })
    if inserted == 0 then
        return 0
    end

    local remove = from.object_name == "LuaLogisticNetwork" and removeFromNetwork or removeFromInventory
    local removed, rounds = remove(from, item, inserted, magazine)
    if removed < inserted then
        -- El origen no ha dado todo lo que decia tener: se devuelve la diferencia.
        local giveBack = toInventory and to.remove or to.remove_item
        giveBack({ name = name, quality = quality, count = inserted - removed })
    end

    -- insert siempre mete cargadores llenos: sin igualar los disparos, los que
    -- estaban empezados se rellenarian gratis.
    if magazine > 1 then
        drainRounds(to, item, magazine, inventoryRounds(to, item, magazine) - before - rounds)
    end
    return removed
end

return transfer
