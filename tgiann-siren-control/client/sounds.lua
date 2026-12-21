-- Applies replicated siren state from vehicle entity statebags.
-- Runs on every client: the driver's own set also lands here, so there is a
-- single apply path for the driver and everyone around them.

--- soundId per vehicle handle
---@type table<SirenSoundPool, table<number, number>>
local soundIds = { lx = {}, manu = {} }
--- last applied state per vehicle handle
---@type table<SirenSoundPool, table<number, number>>
local applied = { lx = {}, manu = {} }

---@param pool SirenSoundPool
---@param veh number
local function stopSound(pool, veh)
    local soundId = soundIds[pool][veh]
    if not soundId then return end
    StopSound(soundId)
    ReleaseSoundId(soundId)
    soundIds[pool][veh] = nil
end

---@param pool SirenSoundPool
---@param veh number
---@param soundName string
local function playSound(pool, veh, soundName)
    local soundId = GetSoundId()
    soundIds[pool][veh] = soundId
    PlaySoundFromEntity(soundId, soundName, veh, false, 0, 0)
end

---@param veh number
---@param newState number
local function applyLxSiren(veh, newState)
    if applied.lx[veh] == newState then return end
    stopSound("lx", veh)
    local tones = vehicleUtilty.getToneSounds(veh)
    if newState == 1 then
        if vehicleUtilty.useFiretruckSiren(veh) then
            SetVehicleHasMutedSirens(veh, false)
        else
            playSound("lx", veh, vehicleUtilty.usePowercallSiren(veh) and "VEHICLES_HORNS_AMBULANCE_WARNING" or tones.tone1)
            SetVehicleHasMutedSirens(veh, true)
        end
    elseif newState == 2 then
        playSound("lx", veh, tones.tone2)
        SetVehicleHasMutedSirens(veh, true)
    elseif newState == 3 then
        playSound("lx", veh, vehicleUtilty.useFiretruckSiren(veh) and "VEHICLES_HORNS_AMBULANCE_WARNING" or tones.tone3)
        SetVehicleHasMutedSirens(veh, true)
    else
        SetVehicleHasMutedSirens(veh, true)
    end
    applied.lx[veh] = newState
end

---@param veh number
---@param newState number
local function applyAirManu(veh, newState)
    if applied.manu[veh] == newState then return end
    stopSound("manu", veh)
    local tones = vehicleUtilty.getToneSounds(veh)
    if newState == 1 then
        playSound("manu", veh, vehicleUtilty.useFiretruckSiren(veh) and "VEHICLES_HORNS_FIRETRUCK_WARNING" or "SIRENS_AIRHORN")
    elseif newState == 2 then
        playSound("manu", veh, tones.tone1)
    elseif newState == 3 then
        playSound("manu", veh, tones.tone2)
    end
    applied.manu[veh] = newState
end

vehicleState:track(SirenKeys.lx, applyLxSiren)
vehicleState:track(SirenKeys.airManu, applyAirManu)

-- Stops sounds of vehicles that despawned, died or left scope
SetInterval(function()
    for pool, vehicles in pairs(applied) do
        for veh in pairs(vehicles) do
            local gone = not DoesEntityExist(veh) or IsEntityDead(veh)
            if not gone and pool == "manu" then
                gone = IsVehicleSeatFree(veh, -1)
            end
            if gone then
                stopSound(pool, veh)
                vehicles[veh] = nil
                vehicleState:clearVehicle(veh)
            end
        end
    end
end, config.sirenControl.soundCleanupInterval)
