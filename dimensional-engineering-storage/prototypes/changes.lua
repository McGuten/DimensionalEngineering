-- Storage tank changes
data.raw["storage-tank"]["storage-tank"].fast_replaceable_group = data.raw["storage-tank"]["storage-tank"].fast_replaceable_group or "storage-tank"

-- Steel chest changes - enable fast replace and set next upgrade
data.raw["container"]["steel-chest"].fast_replaceable_group = data.raw["container"]["steel-chest"].fast_replaceable_group or "container"
data.raw["container"]["steel-chest"].next_upgrade = "dimensional-engineering-steel-chest-02"

-- Logistic chest changes (only if dimensional-engineering-logistics is installed)
if mods["dimensional-engineering-logistics"] then
    data.raw["logistic-container"]["passive-provider-chest"].next_upgrade = "dimensional-engineering-passive-provider-chest-02"
    data.raw["logistic-container"]["active-provider-chest"].next_upgrade = "dimensional-engineering-active-provider-chest-02"
    data.raw["logistic-container"]["storage-chest"].next_upgrade = "dimensional-engineering-storage-chest-02"
    data.raw["logistic-container"]["buffer-chest"].next_upgrade = "dimensional-engineering-buffer-chest-02"
    data.raw["logistic-container"]["requester-chest"].next_upgrade = "dimensional-engineering-requester-chest-02"
end