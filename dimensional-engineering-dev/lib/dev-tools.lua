-- Dimensional Engineering Development Tools Library
-- Utility functions for debugging and testing

local DevTools = {}

local function isSyntheticSpawner(name)
    return string.find(name, "^creative%-mod_enemy%-object_") ~= nil
end

-- Helper to format tables for logging
local function tableToString(tbl, indent)
    indent = indent or 0
    local result = {}
    local prefix = string.rep("  ", indent)
    
    if type(tbl) ~= "table" then
        return tostring(tbl)
    end
    
    for k, v in pairs(tbl) do
        if type(v) == "table" then
            table.insert(result, prefix .. tostring(k) .. ": {")
            table.insert(result, tableToString(v, indent + 1))
            table.insert(result, prefix .. "}")
        else
            table.insert(result, prefix .. tostring(k) .. ": " .. tostring(v))
        end
    end
    
    return table.concat(result, "\n")
end

-- Report all unit-spawners in the game
function DevTools.reportSpawners()
    log("[dimensional-engineering-dev] === SPAWNERS REPORT ===")
    
    if not data.raw["unit-spawner"] then
        log("[dimensional-engineering-dev] No spawners found in data.raw")
        return
    end
    
    local spawnerCount = 0
    local syntheticSpawnerCount = 0
    local spawnersByMod = {}
    
    for name, spawner in pairs(data.raw["unit-spawner"]) do
        if isSyntheticSpawner(name) then
            syntheticSpawnerCount = syntheticSpawnerCount + 1
        else
            spawnerCount = spawnerCount + 1

            -- Determine which mod this spawner belongs to
            local modName = "unknown"
            if string.find(name, "^dimensional%-engineering%-") then
                modName = "dimensional-engineering-enemies"
            elseif string.find(name, "^biter%-spawner") or string.find(name, "^spitter%-spawner") then
                modName = "base"
            end

            spawnersByMod[modName] = spawnersByMod[modName] or {}
            table.insert(spawnersByMod[modName], {
                name = name,
                hasAutoplace = spawner.autoplace ~= nil,
                autoplaceOrder = spawner.autoplace and spawner.autoplace.order or "none",
                resultUnitsCount = spawner.result_units and #spawner.result_units or 0
            })
        end
    end
    
    log("[dimensional-engineering-dev] Total gameplay spawners: " .. spawnerCount)
    log("[dimensional-engineering-dev] Skipped synthetic debug spawners: " .. syntheticSpawnerCount)
    
    for modName, spawners in pairs(spawnersByMod) do
        log("[dimensional-engineering-dev] --- " .. modName .. " (" .. #spawners .. " spawners) ---")
        for _, s in ipairs(spawners) do
            local autoplaceInfo = s.hasAutoplace and ("order=" .. s.autoplaceOrder) or "NO AUTOPLACE!"
            log("[dimensional-engineering-dev]   " .. s.name .. " [" .. autoplaceInfo .. "] units=" .. s.resultUnitsCount)
        end
    end
end

-- Report all units (biters/spitters) in the game
function DevTools.reportUnits()
    log("[dimensional-engineering-dev] === UNITS REPORT ===")
    
    if not data.raw["unit"] then
        log("[dimensional-engineering-dev] No units found in data.raw")
        return
    end
    
    local unitCount = 0
    local unitsByType = {
        biters_ours = {},
        spitters_ours = {},
        biters_vanilla = {},
        spitters_vanilla = {},
        other = {}
    }
    
    for name, unit in pairs(data.raw["unit"]) do
        unitCount = unitCount + 1
        
        local category = "other"
        if string.find(name, "^dimensional%-engineering%-.*%-biter") then
            category = "biters_ours"
        elseif string.find(name, "^dimensional%-engineering%-.*%-spitter") then
            category = "spitters_ours"
        elseif string.find(name, "%-biter$") or string.find(name, "%-biter%-") then
            category = "biters_vanilla"
        elseif string.find(name, "%-spitter$") or string.find(name, "%-spitter%-") then
            category = "spitters_vanilla"
        end
        
        table.insert(unitsByType[category], name)
    end
    
    log("[dimensional-engineering-dev] Total units: " .. unitCount)
    log("[dimensional-engineering-dev] Dimensional Engineering Biters: " .. #unitsByType.biters_ours)
    log("[dimensional-engineering-dev] Dimensional Engineering Spitters: " .. #unitsByType.spitters_ours)
    log("[dimensional-engineering-dev] Vanilla Biters: " .. #unitsByType.biters_vanilla)
    log("[dimensional-engineering-dev] Vanilla Spitters: " .. #unitsByType.spitters_vanilla)
    log("[dimensional-engineering-dev] Other: " .. #unitsByType.other)
end

-- Report all damage types
function DevTools.reportDamageTypes()
    log("[dimensional-engineering-dev] === DAMAGE TYPES REPORT ===")
    
    if not data.raw["damage-type"] then
        log("[dimensional-engineering-dev] No damage types found in data.raw")
        return
    end
    
    local damageTypes = {}
    for name, _ in pairs(data.raw["damage-type"]) do
        table.insert(damageTypes, name)
    end
    
    table.sort(damageTypes)
    
    log("[dimensional-engineering-dev] Available damage types (" .. #damageTypes .. "):")
    for _, name in ipairs(damageTypes) do
        log("[dimensional-engineering-dev]   - " .. name)
    end
end

-- Report autoplace controls for enemies
function DevTools.reportAutoplaceControls()
    log("[dimensional-engineering-dev] === AUTOPLACE CONTROLS REPORT ===")
    
    if not data.raw["autoplace-control"] then
        log("[dimensional-engineering-dev] No autoplace controls found")
        return
    end
    
    local enemyControls = {}
    for name, control in pairs(data.raw["autoplace-control"]) do
        if control.category == "enemy" then
            table.insert(enemyControls, name)
        end
    end
    
    table.sort(enemyControls)
    
    log("[dimensional-engineering-dev] Enemy autoplace controls (" .. #enemyControls .. "):")
    for _, name in ipairs(enemyControls) do
        log("[dimensional-engineering-dev]   - " .. name)
    end
end

-- Report what units each spawner can spawn
function DevTools.reportSpawnerUnits()
    log("[dimensional-engineering-dev] === SPAWNER -> UNITS MAPPING ===")
    
    if not data.raw["unit-spawner"] then
        log("[dimensional-engineering-dev] No spawners found")
        return
    end
    
    -- Only report Dimensional Engineering spawners to keep log readable
    for name, spawner in pairs(data.raw["unit-spawner"]) do
        if string.find(name, "^dimensional%-engineering%-") then
            log("[dimensional-engineering-dev] " .. name .. ":")
            if spawner.result_units then
                for _, result in ipairs(spawner.result_units) do
                    local unitName = result[1]
                    local spawnPoints = result[2]
                    local spawnInfo = {}
                    if type(spawnPoints) == "table" then
                        for _, point in ipairs(spawnPoints) do
                            table.insert(spawnInfo, string.format("%.2f@%.1f", point[2] or point.weight or 0, point[1] or point.evolution_factor or 0))
                        end
                    end
                    log("[dimensional-engineering-dev]   -> " .. unitName .. " [" .. table.concat(spawnInfo, ", ") .. "]")
                end
            else
                log("[dimensional-engineering-dev]   (no result_units defined!)")
            end
        end
    end
end

-- Report enemy statistics summary
function DevTools.reportEnemySummary()
    log("[dimensional-engineering-dev] === ENEMY SUMMARY ===")
    
    local stats = {
        spawners = { total = 0, with_autoplace = 0, without_autoplace = 0 },
        units = { total = 0, biters = 0, spitters = 0 },
        worms = { total = 0 },
        synthetic_spawners = 0
    }
    
    -- Count spawners
    if data.raw["unit-spawner"] then
        for name, spawner in pairs(data.raw["unit-spawner"]) do
            if isSyntheticSpawner(name) then
                stats.synthetic_spawners = stats.synthetic_spawners + 1
            else
                stats.spawners.total = stats.spawners.total + 1
                if spawner.autoplace then
                    stats.spawners.with_autoplace = stats.spawners.with_autoplace + 1
                else
                    stats.spawners.without_autoplace = stats.spawners.without_autoplace + 1
                    log("[dimensional-engineering-dev] WARNING: Spawner without autoplace: " .. name)
                end
            end
        end
    end
    
    -- Count units
    if data.raw["unit"] then
        for name, _ in pairs(data.raw["unit"]) do
            stats.units.total = stats.units.total + 1
            if string.find(name, "biter") then
                stats.units.biters = stats.units.biters + 1
            elseif string.find(name, "spitter") then
                stats.units.spitters = stats.units.spitters + 1
            end
        end
    end
    
    -- Count worms (turrets with specific names)
    if data.raw["turret"] then
        for name, _ in pairs(data.raw["turret"]) do
            if string.find(name, "worm") then
                stats.worms.total = stats.worms.total + 1
            end
        end
    end
    
    log("[dimensional-engineering-dev] Spawners: " .. stats.spawners.total .. " total (" .. stats.spawners.with_autoplace .. " with autoplace, " .. stats.spawners.without_autoplace .. " without)")
    log("[dimensional-engineering-dev] Synthetic debug spawners skipped: " .. stats.synthetic_spawners)
    log("[dimensional-engineering-dev] Units: " .. stats.units.total .. " total (" .. stats.units.biters .. " biters, " .. stats.units.spitters .. " spitters)")
    log("[dimensional-engineering-dev] Worms: " .. stats.worms.total .. " total")
    
    -- Calculate expected Dimensional Engineering enemies
    local expectedOursBiters = 4 * 10 * 2  -- 4 types * 10 tiers * 2 (normal + behemoth)
    local expectedOursSpitters = 8 * 10 * 2  -- 8 types * 10 tiers * 2
    local expectedOursBiterSpawners = 4
    local expectedOursSpitterSpawners = 8
    
    log("[dimensional-engineering-dev] Expected Dimensional Engineering biters: " .. expectedOursBiters)
    log("[dimensional-engineering-dev] Expected Dimensional Engineering spitters: " .. expectedOursSpitters)
    log("[dimensional-engineering-dev] Expected Dimensional Engineering biter spawners: " .. expectedOursBiterSpawners)
    log("[dimensional-engineering-dev] Expected Dimensional Engineering spitter spawners: " .. expectedOursSpitterSpawners)
end

return DevTools
