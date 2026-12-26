-- Pipe collision masks and upgrade chains.
--
-- This mod leaves the vanilla pipes alone, but something else can give them their
-- own collision mask (dimensional-engineering-compatibility does with Krastorio 2,
-- so the player can walk over them). Factorio requires an entity and its
-- next_upgrade target to have the same collision mask, so any mod that links its
-- own pipes to the vanilla ones through next_upgrade would then fail to load with
-- "next_upgrade target ... must have the same collision mask".
--
-- Instead of patching mods one by one, every pipe linked to the vanilla ones by
-- next_upgrade (in either direction, transitively) gets the vanilla mask.

local PIPE_TYPES = { "pipe", "pipe-to-ground" }

for _, pipe_type in pairs(PIPE_TYPES) do
    local prototypes = data.raw[pipe_type] or {}
    local root = prototypes[pipe_type]

    if root and root.collision_mask then
        -- Undirected next_upgrade graph inside this prototype type
        local links = {}
        local function link(a, b)
            links[a] = links[a] or {}
            links[b] = links[b] or {}
            links[a][b] = true
            links[b][a] = true
        end
        for name, prototype in pairs(prototypes) do
            local target = prototype.next_upgrade
            if target and prototypes[target] then
                link(name, target)
            end
        end

        -- Everything reachable from the vanilla prototype shares its mask
        local visited = { [root.name] = true }
        local queue = { root.name }
        while #queue > 0 do
            local current = table.remove(queue)
            for neighbour in pairs(links[current] or {}) do
                if not visited[neighbour] then
                    visited[neighbour] = true
                    table.insert(queue, neighbour)
                    prototypes[neighbour].collision_mask = table.deepcopy(root.collision_mask)
                end
            end
        end
    end
end

-- Arrastrar cinta con el subterraneo largo (ajuste de inicio, apagado por defecto).
--
-- Factorio coloca al arrastrar el subterraneo que la cinta tiene en
-- related_underground_belt. Con el ajuste, cada cinta vanilla o Dimensional
-- Engineering pasa a usar el subterraneo de 50 casillas de su misma velocidad.
if settings.startup["dimensional-engineering-belt-drag-long-underground"].value then
    local LONG_PATTERN = "^dimensional%-engineering%-.*underground%-belt%-50%-%d%d$"
    local VANILLA_BELTS = {
        ["transport-belt"] = true,
        ["fast-transport-belt"] = true,
        ["express-transport-belt"] = true,
        ["turbo-transport-belt"] = true
    }
    local longBySpeed = {}
    for name, underground in pairs(data.raw["underground-belt"] or {}) do
        if string.match(name, LONG_PATTERN) and underground.speed then
            table.insert(longBySpeed, { speed = underground.speed, name = name })
        end
    end
    for name, belt in pairs(data.raw["transport-belt"] or {}) do
        if (VANILLA_BELTS[name] or string.sub(name, 1, 24) == "dimensional-engineering-") and belt.speed then
            for _, long in ipairs(longBySpeed) do
                if math.abs(long.speed - belt.speed) < 1e-6 then
                    belt.related_underground_belt = long.name
                    break
                end
            end
        end
    end
end
