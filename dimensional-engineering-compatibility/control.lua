-- DiscoScience: solo anima los laboratorios que conoce por nombre (de serie,
-- el vanilla "lab"). Los tiers de laboratorio de Dimensional Engineering ya
-- heredan del vanilla la preparacion de la fase de datos; aqui se registran en
-- partida con el mismo tamano que el vanilla. DiscoScience reinicia su lista al
-- cambiar la configuracion, asi que se registran de nuevo cada vez (la
-- dependencia opcional hace que esto corra despues de su propia inicializacion).

local LAB_PREFIX = "dimensional-engineering-lab-"

local function register_disco_science_labs()
    local interface = remote.interfaces["DiscoScience"]
    if not (interface and interface.setLabScale) then
        return
    end
    local labs = prototypes.get_entity_filtered({ { filter = "type", type = "lab" } })
    for name, _ in pairs(labs) do
        if string.sub(name, 1, #LAB_PREFIX) == LAB_PREFIX then
            remote.call("DiscoScience", "setLabScale", name, 1)
        end
    end
end

-- Warp Drive Machine: cada suelo de la nave admite una lista de nombres o tipos
-- de maquina, y lo que no conoce lo manda al suelo de los ensambladores (cian).
-- Nuestros tiers son del mismo tipo que la maquina vanilla pero con otro nombre,
-- asi que se registran en el suelo de su maquina base. WDM rehace sus listas al
-- cambiar la configuracion; la dependencia opcional hace que esto corra despues.

local WDM_PREFIX = "dimensional-engineering-"
local WDM_TILE_COLOR_BY_BASE = {
    ["oil-refinery"] = "black",
    ["chemical-plant"] = "black",
    ["centrifuge"] = "yellow",
    ["foundry"] = "orange",
    ["rocket-silo"] = "brown",
}

local function register_warp_drive_machine_buildings()
    local interface = remote.interfaces["WDM"]
    if not (interface and interface.add_building_to_tile_color) then
        return
    end
    for name, _ in pairs(prototypes.entity) do
        if string.sub(name, 1, #WDM_PREFIX) == WDM_PREFIX then
            local base = string.match(string.sub(name, #WDM_PREFIX + 1), "^(.-)%-%d+$")
            local color = base and WDM_TILE_COLOR_BY_BASE[base]
            if color then
                remote.call("WDM", "add_building_to_tile_color", color, name)
            end
        end
    end
end

local function on_setup()
    register_disco_science_labs()
    register_warp_drive_machine_buildings()
end

script.on_init(on_setup)
script.on_configuration_changed(on_setup)
