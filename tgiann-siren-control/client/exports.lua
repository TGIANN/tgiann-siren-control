-- Programmatic siren control, mirrors what the keybinds do.
-- State-changing exports must run on the driver's client: the server rejects
-- siren state writes from other players while a driver is seated.

---@param veh? number defaults to the player's current vehicle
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
---@param veh? number
---@param state boolean
---@return boolean success
exports("SetLights", function(veh, state)
    veh = resolveVehicle(veh)
    if not veh then return false end
    setLights(veh, state == true)
    return true
end)

---Toggles the emergency lights (same as the toggleLights key)
---@param veh? number
---@return boolean success
exports("ToggleLights", function(veh)
    veh = resolveVehicle(veh)
    if not veh then return false end
    setLights(veh, not IsVehicleSirenOn(veh))
    return true
end)

---Sets the main siren tone: 0 = off, 1-3 = tone; turns the lights on when needed
---@param veh? number
---@param tone number
---@return boolean success
exports("SetSirenTone", function(veh, tone)
    veh = resolveVehicle(veh)
    if not veh or type(tone) ~= "number" or tone < 0 or tone > 3 then return false end
    if tone > 0 and not IsVehicleSirenOn(veh) then setLights(veh, true) end
    vehicleState:set(veh, SirenKeys.lx, tone)
    return true
end)

---Toggles the main siren on/off (same as the toggleSiren key)
---@param veh? number
---@return boolean success
exports("ToggleSiren", function(veh)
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
---@param veh? number
---@return boolean success
exports("CycleTone", function(veh)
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

---@param veh? number
---@return number tone 0 = off, 1-3 = active tone
exports("GetSirenTone", function(veh)
    veh = resolveVehicle(veh)
    if not veh then return 0 end
    return vehicleState:get(veh, SirenKeys.lx) or 0
end)

---@param veh? number
---@return boolean
exports("AreLightsOn", function(veh)
    veh = resolveVehicle(veh)
    if not veh then return false end
    return IsVehicleSirenOn(veh)
end)

---@param veh? number
---@return number state 0 = off, 1 = airhorn, 2 = manual siren, 3 = both
exports("GetAirManuState", function(veh)
    veh = resolveVehicle(veh)
    if not veh then return 0 end
    return vehicleState:get(veh, SirenKeys.airManu) or 0
end)

---@param veh? number
---@return string? model attached lightbar model name
exports("GetLightbarModel", function(veh)
    veh = resolveVehicle(veh)
    if not veh then return end
    return vehicleState:get(veh, SirenKeys.lightbar)
end)

---@param veh? number
---@return number? entity locally spawned lightbar entity handle
exports("GetLightbarEntity", function(veh)
    veh = resolveVehicle(veh)
    if not veh then return end
    return vehicleUtilty.getAttachedLightbar(veh)
end)
