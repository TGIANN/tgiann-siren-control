-- Local lightbar system: every client spawns its own NON-NETWORKED lightbar
-- and attaches it to vehicles in scope. Only the model name replicates via the
-- vehicle statebag (published by the network owner from the tuning mod), so no
-- client ever waits on network spawns, entity streaming or ownership requests.
--- vehicle handle -> local lightbar (read by vehicle.lua, so it exists even with lightbars off)
---@type table<number, { entity: number, model: string }>
lightbars = {}

if not config.sirenControl.lightbar.enabled then return end

local lightbarConfig = config.sirenControl.lightbar
--- vehicle handle -> spawn generation, invalidates stale spawns
---@type table<number, number>
local spawnGen = {}

---@param veh number
local function deleteLightbar(veh)
    local record = lightbars[veh]
    if not record then return end
    lightbars[veh] = nil
    if DoesEntityExist(record.entity) then DeleteEntity(record.entity) end
end

---Spawns the local lightbar and attaches it; the model streams per client,
---nothing here touches the network
---@param veh number
---@param model string
---@param gen number
local function spawnLightbar(veh, model, gen)
    local hash = joaat(model)
    if not lib.requestModel(hash, 10000) then return end

    -- the state may have moved on while the model streamed in
    if spawnGen[veh] ~= gen or not DoesEntityExist(veh) then
        SetModelAsNoLongerNeeded(hash)
        return
    end

    local coords = GetEntityCoords(veh)
    local lightbar = CreateVehicle(hash, coords.x, coords.y, coords.z, 0.0, false, false)
    SetModelAsNoLongerNeeded(hash)
    if lightbar == 0 then return end

    SetEntityAsMissionEntity(lightbar, true, true)
    AttachEntityToEntity(
        lightbar, veh,
        GetEntityBoneIndexByName(veh, "misc_1"),
        0.0, 0.0, 0.0,
        0.0, 0.0, 0.0,
        false, false,
        lightbarConfig.collision,
        false, 0, true
    )
    SetVehicleHasMutedSirens(lightbar, true)
    SetVehicleSiren(lightbar, IsVehicleSirenOn(veh))
    FreezeEntityPosition(lightbar, true)
    SetEntityCollision(lightbar, lightbarConfig.collision, lightbarConfig.collision)
    SetEntityCompletelyDisableCollision(lightbar, lightbarConfig.collision, lightbarConfig.collision)

    lightbars[veh] = { entity = lightbar, model = model }
end

-- statebag handlers run in a restricted context: entity work needs a thread
vehicleState:track(SirenKeys.lightbar, function(veh, model)
    spawnGen[veh] = (spawnGen[veh] or 0) + 1
    local gen = spawnGen[veh]
    CreateThread(function()
        local record = lightbars[veh]
        if record and record.model == model and DoesEntityExist(record.entity) then return end
        deleteLightbar(veh)
        if model then spawnLightbar(veh, model, gen) end
    end)
end)

-- Owner side: publishes the lightbar model from the tuning mod slot
SetInterval(function()
    local playerId = cache.playerId
    for _, veh in ipairs(GetGamePool("CVehicle")) do
        if GetVehicleClass(veh) == 18
            and NetworkGetEntityIsNetworked(veh)
            and NetworkGetEntityOwner(veh) == playerId then
            local modIndex = GetVehicleMod(veh, lightbarConfig.modIndex)
            local expectedModel = modIndex > 1 and lightbarConfig.models[modIndex] or nil
            if vehicleState:get(veh, SirenKeys.lightbar) ~= expectedModel then
                vehicleState:set(veh, SirenKeys.lightbar, expectedModel)
            end
        end
    end
end, lightbarConfig.checkInterval)

-- Mirrors the siren light state onto the local lightbar and cleans up
-- lightbars whose vehicle despawned, died or left scope
SetInterval(function()
    for veh, record in pairs(lightbars) do
        if not DoesEntityExist(veh) or IsEntityDead(veh) or not DoesEntityExist(record.entity) then
            deleteLightbar(veh)
            spawnGen[veh] = nil
        else
            local sirenOn = IsVehicleSirenOn(veh)
            if IsVehicleSirenOn(record.entity) ~= sirenOn then
                SetVehicleSiren(record.entity, sirenOn)
            end
        end
    end
end, 250)

-- Statebag change handlers don't replay for vehicles already in scope when this resource (re)starts
CreateThread(function()
    for _, veh in ipairs(GetGamePool("CVehicle")) do
        if NetworkGetEntityIsNetworked(veh) then
            local model = Entity(veh).state[SirenKeys.lightbar]
            if model then vehicleState:apply(SirenKeys.lightbar, veh, model) end
        end
    end
end)

AddEventHandler("onResourceStop", function(resourceName)
    if resourceName ~= cache.resource then return end
    for veh in pairs(lightbars) do
        deleteLightbar(veh)
    end
end)
