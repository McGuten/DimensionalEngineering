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

script.on_init(register_disco_science_labs)
script.on_configuration_changed(register_disco_science_labs)
