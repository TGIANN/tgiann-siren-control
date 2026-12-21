tgiLib.VersionCheck("tgiann-lib", "5.0.0")

local validKeys = {
    [SirenKeys.lx] = "number",
    [SirenKeys.airManu] = "number",
}

---@type table<string, boolean>
local lightbarModels = {}
for _, model in pairs(config.sirenControl.lightbar.models) do
    lightbarModels[model] = true
end

local pursuitSync = config.sirenControl.pursuitModeSync

---Mirrors the main siren tone onto tgiann-pursuitmode.
---Tone 1 stays passive, tone 2 -> mode 1, tone 3 -> mode 2, siren off -> passive
---@param veh number
---@param tone number
local function syncPursuitMode(veh, tone)
    if not pursuitSync.enabled or not IsResourceStarted("tgiann-pursuitmode") then return end
    local modeIndex = math.max(tone - 1, 0)
    -- the export awaits the driver's client; never block the state event on it
    CreateThread(function()
        pcall(function()
            exports["tgiann-pursuitmode"]:SetPursuitModeIndex(veh, modeIndex, pursuitSync.force)
        end)
    end)
end

RegisterNetEvent("tgiann-siren-control:server:setState",
    ---@param netId any
    ---@param key any
    ---@param value any
    function(netId, key, value)
        local src = source
        if type(netId) ~= "number" then return end

        local veh = NetworkGetEntityFromNetworkId(netId)
        if not veh or veh == 0 or not DoesEntityExist(veh) or GetEntityType(veh) ~= 2 then return end

        -- lightbar: written by the vehicle's network owner, value is a model name or nil
        if key == SirenKeys.lightbar then
            if value ~= nil and not lightbarModels[value] then return end
            if NetworkGetEntityOwner(veh) ~= src then return end
            Entity(veh).state:set(key, value, true)
            return
        end

        local expectedType = validKeys[key]
        if not expectedType or type(value) ~= expectedType then return end
        if expectedType == "number" and (value < 0 or value > 3 or math.floor(value) ~= value) then return end

        -- the driver writes; with the seat empty (the siren is turned off after the driver got out) only someone next to it
        local driverPed = GetPedInVehicleSeat(veh, -1)
        local srcPed = GetPlayerPed(src)
        if driverPed > 0 and driverPed ~= srcPed then return end
        if driverPed <= 0 and #(GetEntityCoords(srcPed) - GetEntityCoords(veh)) > 15.0 then return end

        if key == SirenKeys.lx and Entity(veh).state[key] ~= value then
            syncPursuitMode(veh, value)
        end

        Entity(veh).state:set(key, value, true)
    end)
