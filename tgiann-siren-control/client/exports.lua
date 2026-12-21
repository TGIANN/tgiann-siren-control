-- Programmatic siren control, mirrors what the keybinds do.
-- State-changing exports must run on the driver's client: the server rejects
-- siren state writes from other players while a driver is seated.

--- `veh`: defaults to the player's current vehicle
---@param veh? number
---@return number|nil
local function resolveVehicle(veh)
    veh = veh or cache.vehicle
    if not veh or not DoesEntityExist(veh) or GetVehicleClass(veh) ~= 18 then return nil end
    return veh
end

---@param veh number
---@param state boolean
local function setLights(veh, state)
    SetVehicleSiren(veh, state)
    local lightbar = vehicleUtilty.getAttachedLightbar(veh)
    if lightbar then SetVehicleSiren(lightbar, state) end
end

---Turns the emergency lights on/off (same as the toggleLights key)
exports("SetLights",
    ---@param veh? number
    ---@param state boolean
    ---@return boolean
    function(veh, state)
        veh = resolveVehicle(veh)
        if not veh then return false end
        setLights(veh, state == true)
        return true
    end)

---Toggles the emergency lights (same as the toggleLights key)
exports("ToggleLights",
    ---@param veh? number
    ---@return boolean
    function(veh)
        veh = resolveVehicle(veh)
        if not veh then return false end
        setLights(veh, not IsVehicleSirenOn(veh))
        return true
    end)

---Sets the main siren tone: 0 = off, 1-3 = tone; turns the lights on when needed
exports("SetSirenTone",
    ---@param veh? number
    ---@param tone number
    ---@return boolean
    function(veh, tone)
        veh = resolveVehicle(veh)
        if not veh or type(tone) ~= "number" or tone < 0 or tone > 3 then return false end
        if tone > 0 and not IsVehicleSirenOn(veh) then setLights(veh, true) end
        vehicleState:set(veh, SirenKeys.lx, tone)
        return true
    end)

---Toggles the main siren on/off (same as the toggleSiren key)
exports("ToggleSiren",
    ---@param veh? number
    ---@return boolean
    function(veh)
        veh = resolveVehicle(veh)
        if not veh then return false end
        local tone = vehicleState:get(veh, SirenKeys.lx) or 0
        if tone > 0 then
            vehicleState:set(veh, SirenKeys.lx, 0)
        else
            if not IsVehicleSirenOn(veh) then setLights(veh, true) end
            vehicleState:set(veh, SirenKeys.lx, 1)
        end
        return true
    end)

---Cycles the siren tone 1 -> 2 -> 3 -> 1 (same as the cycleTone key); starts the siren when off
exports("CycleTone",
    ---@param veh? number
    ---@return boolean
    function(veh)
        veh = resolveVehicle(veh)
        if not veh then return false end
        local tone = vehicleState:get(veh, SirenKeys.lx) or 0
        if tone > 0 then
            vehicleState:set(veh, SirenKeys.lx, tone % 3 + 1)
        else
            if not IsVehicleSirenOn(veh) then setLights(veh, true) end
            vehicleState:set(veh, SirenKeys.lx, 1)
        end
        return true
    end)

--- Returns the tone: 0 = off, 1-3 = active tone
exports("GetSirenTone",
    ---@param veh? number
    ---@return number
    function(veh)
        veh = resolveVehicle(veh)
        if not veh then return 0 end
        return vehicleState:get(veh, SirenKeys.lx) or 0
    end)

exports("AreLightsOn",
    ---@param veh? number
    ---@return boolean
    function(veh)
        veh = resolveVehicle(veh)
        if not veh then return false end
        return IsVehicleSirenOn(veh)
    end)

--- Returns the state: 0 = off, 1 = airhorn, 2 = manual siren, 3 = both
exports("GetAirManuState",
    ---@param veh? number
    ---@return number
    function(veh)
        veh = resolveVehicle(veh)
        if not veh then return 0 end
        return vehicleState:get(veh, SirenKeys.airManu) or 0
    end)

--- Returns the model: attached lightbar model name
exports("GetLightbarModel",
    ---@param veh? number
    ---@return string?
    function(veh)
        veh = resolveVehicle(veh)
        if not veh then return end
        return vehicleState:get(veh, SirenKeys.lightbar)
    end)

--- Returns the entity: locally spawned lightbar entity handle
exports("GetLightbarEntity",
    ---@param veh? number
    ---@return number?
    function(veh)
        veh = resolveVehicle(veh)
        if not veh then return end
        return vehicleUtilty.getAttachedLightbar(veh)
    end)
