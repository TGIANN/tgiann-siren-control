vehicleUtilty = {}

local fireSirenModels
local powercallModels

---Builds a lookup keyed by model hash: array entries become true,
---map entries (name -> value) keep their value
local function buildModelSet(models)
    local set = {}
    for key, value in pairs(models) do
        if type(key) == "number" then
            set[joaat(value)] = true
        else
            set[joaat(key)] = value
        end
    end
    return set
end

---Vehicles that keep their real wail siren from vehicles.meta
function vehicleUtilty.useFiretruckSiren(veh)
    if not fireSirenModels then fireSirenModels = buildModelSet(config.sirenControl.modelsWithFireSiren) end
    return fireSirenModels[GetEntityModel(veh)] == true
end

---Vehicles whose first siren tone plays the AMBULANCE_WARNING powercall
function vehicleUtilty.usePowercallSiren(veh)
    if not powercallModels then powercallModels = buildModelSet(config.sirenControl.modelsWithPowercall) end
    return powercallModels[GetEntityModel(veh)] == true
end

---Returns the locally spawned ONX lightbar entity of a vehicle, if any
function vehicleUtilty.getAttachedLightbar(veh)
    local record = lightbarUtilty and lightbarUtilty.lightbars[veh]
    if record and DoesEntityExist(record.entity) then return record.entity end
end

local modelSoundSets

---Resolves the siren tone sound set for a vehicle: forced model mapping first,
---then "onx" when an ONX lightbar is attached, otherwise the default set
function vehicleUtilty.getToneSounds(veh)
    if not modelSoundSets then modelSoundSets = buildModelSet(config.sirenControl.modelSoundSets) end
    local setName = modelSoundSets[GetEntityModel(veh)]
    if not setName and vehicleState:get(veh, SirenKeys.lightbar) then setName = "onx" end
    return config.sirenControl.soundSets[setName or "default"]
end
-- built from vehicle.tlua by cfx-lua-ls
