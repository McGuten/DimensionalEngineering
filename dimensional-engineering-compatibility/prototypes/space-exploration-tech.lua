-- Space Exploration: packs de ciencia de las tecnologias de Dimensional Engineering.
--
-- SE anade packs a las tecnologias de otros mods segun su nivel y a cambio baja las
-- unidades (prototypes/phase-3/technology-procedural.lua). Tambien busca palabras
-- de teletransporte en el nombre, y "dimension" es una de ellas. Las nuestras se
-- excluyen en data-updates.lua y aqui se repite el escalado por nivel de SE, sin
-- esa busqueda. Si SE cambia su tabla de niveles, hay que revisar esta.

local util = require("__space-exploration__/data_util")

local SE = "se-"
local SPECIALISTS = { "astronomic", "biological", "energy", "material" }

-- Multiplicador de unidades por complejidad
local MULTIPLIERS = {
    [6] = 0.6, [7] = 0.5, [8] = 0.4, [9] = 0.3,
    [10] = 0.2, [11] = 0.15, [12] = 0.12, [13] = 0.1
}
-- Las tecnologias infinitas se parten en niveles sueltos hasta esta complejidad
local MAX_SPLIT_COMPLEXITY = 10

local function isOurs(name)
    return string.sub(name, 1, 24) == "dimensional-engineering-"
end

local function isExcluded(name)
    for _, exclusion in pairs(dimensional_engineering_se_exclusions or {}) do
        if string.find(name, exclusion, 1, true) then
            return true
        end
    end
    return false
end

local function has(name, pack)
    return util.tech_has_ingredient(name, pack .. "-science-pack")
end

local function hasSpecialist(name, level)
    for _, specialist in ipairs(SPECIALISTS) do
        if util.tech_has_ingredient(name, SE .. specialist .. "-science-pack-" .. level) then
            return true
        end
    end
    return false
end

local function minComplexity(name)
    for level = 4, 1, -1 do
        if hasSpecialist(name, level) then
            return level + 5
        end
    end
    if has(name, "utility") or has(name, "production") then return 5 end
    if has(name, "space") then return 4 end
    if has(name, "chemical") then return 3 end
    if has(name, "logistic") then return 2 end
    if has(name, "automation") then return 1 end
    return 4
end

local function specialistFor(name)
    if string.find(name, "productivity", 1, true) then
        return SE .. "biological-science-pack"
    end
    for _, word in ipairs({ "laser", "energy", "robots-speed" }) do
        if string.find(name, word, 1, true) then
            return SE .. "energy-science-pack"
        end
    end
    return SE .. "material-science-pack"
end

local function scale(tech, complexity, specialist)
    local add = util.tech_add_ingredients_with_prerequisites
    if complexity >= 4 then add(tech.name, { "chemical-science-pack" }) end
    if complexity >= 5 then add(tech.name, { "space-science-pack" }) end
    if complexity >= 6 then
        add(tech.name, { specialist .. "-" .. math.min(complexity - 5, 4) })
    end
    for deep = 1, math.min(complexity - 9, 4) do
        add(tech.name, { SE .. "deep-space-science-pack-" .. deep })
    end

    local multiplier = MULTIPLIERS[math.min(complexity, 13)] or 1
    local unit = tech.unit
    -- Un nivel nuevo copia las unidades ya reducidas: se parte siempre de las originales
    if unit.count then
        unit.original_count = unit.original_count or unit.count
        unit.count = math.ceil(unit.original_count * multiplier)
    end
    if unit.count_formula then
        unit.original_count_formula = unit.original_count_formula or unit.count_formula
        unit.count_formula = multiplier .. "*(" .. unit.original_count_formula .. ")"
    end
end

local names = {}
for name, tech in pairs(data.raw.technology) do
    if isOurs(name) and tech.unit and not isExcluded(name) then
        table.insert(names, name)
    end
end

for _, name in ipairs(names) do
    local tech = data.raw.technology[name]
    local family, number = string.match(name, "^(.-)%-(%d+)$")
    family = family or name
    if number or tech.max_level then
        local level = tonumber(number) or 1
        local offset = math.max(level, minComplexity(name)) - level
        local maxLevel = tech.max_level or level
        local lastLevel = MAX_SPLIT_COMPLEXITY - offset
        if maxLevel ~= "infinite" then
            lastLevel = math.min(lastLevel, maxLevel)
        end
        local specialist = specialistFor(name)
        scale(tech, level + offset, specialist)
        -- Las infinitas se parten en niveles sueltos, cada uno con sus packs
        for newLevel = level + 1, lastLevel do
            local newTech = util.tech_split_at_level(family, newLevel)
            if newTech then
                if newTech.order then
                    newTech.order = string.gsub(newTech.order, "%d%d%d$", string.format("%03d", newLevel))
                end
                scale(newTech, newLevel + offset, specialist)
            end
        end
    end
end

-- Igual que SE al terminar: los packs especialistas arrastran utilidad o produccion,
-- estos el espacial, y el espacial el de cohetes
local function hasAny(name, specialists)
    for _, specialist in ipairs(specialists) do
        for level = 1, 4 do
            if util.tech_has_ingredient(name, SE .. specialist .. "-science-pack-" .. level) then
                return true
            end
        end
    end
    return false
end

for name in pairs(data.raw.technology) do
    if isOurs(name) then
        if hasAny(name, { "astronomic", "energy" }) then
            util.tech_add_ingredients(name, { "utility-science-pack" })
        end
        if hasAny(name, { "biological", "material" }) then
            util.tech_add_ingredients(name, { "production-science-pack" })
        end
        if has(name, "utility") or has(name, "production") then
            util.tech_add_ingredients(name, { "space-science-pack" }, true)
        end
        if has(name, "space") then
            util.tech_add_ingredients(name, { SE .. "rocket-science-pack" }, true)
        end
    end
end
