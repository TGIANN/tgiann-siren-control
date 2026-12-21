local client = {
    sentManu = 0,
    manuMuteActive = false,
    manuMuteTone = 0,
}

local keys = config.sirenControl.keys

---Returns the emergency vehicle the player is currently driving, or false
---@return number|false
local function getDrivenEmergencyVehicle()
    local veh = cache.seat == -1 and cache.vehicle
    if not veh or GetVehicleClass(veh) ~= 18 or editable.isControlBlocked() then return false end
    return veh
end

---Steps the siren tone (1-3, wrapping). Only works while the siren is running.
--- `delta`: 1 = next tone, -1 = previous tone
---@param veh number
---@param delta number
local function changeTone(veh, delta)
    local lxState = vehicleState:get(veh, SirenKeys.lx) or 0
    if lxState < 1 or not IsVehicleSirenOn(veh) then return end

    editable.playInteractionSound(veh, "SirenUpgrade")
    vehicleState:set(veh, SirenKeys.lx, (lxState - 1 + delta) % 3 + 1)
end

local SCROLL_MANU_MS = 400 -- one wheel tick keeps the manual siren alive this long
local scrollManuUntil = 0

---@type { toggleLights?: CKeybind, toggleSiren?: CKeybind, cycleToneUp?: CKeybind, cycleToneDown?: CKeybind, cycleTone?: CKeybind, horn?: CKeybind }
local keybinds = {}

---Wheel input; mirrors the key: tone step while the siren runs, manual siren while it is off
---@param veh number
---@param delta number
local function onScroll(veh, delta)
    if (vehicleState:get(veh, SirenKeys.lx) or 0) < 1 then
        scrollManuUntil = GetGameTimer() + SCROLL_MANU_MS
        return
    end
    changeTone(veh, delta)
end

keybinds.toggleLights = lib.addKeybind({
    name = "siren_lights" .. keys.toggleLights,
    description = t("KEYBIND_TOGGLE_LIGHTS"),
    defaultKey = keys.toggleLights,
    disabled = true,
    onReleased = function()
        local veh = getDrivenEmergencyVehicle()
        if not veh then return end
        local sirenOn = IsVehicleSirenOn(veh)
        editable.playInteractionSound(veh, sirenOn and "SirenOff" or "SirenOn")
        SetVehicleSiren(veh, not sirenOn)
        -- mirror instantly onto the attached lightbar; the periodic sync
        -- only covers remote clients and edge cases
        local lightbar = vehicleUtilty.getAttachedLightbar(veh)
        if lightbar then SetVehicleSiren(lightbar, not sirenOn) end
    end,
})

keybinds.toggleSiren = lib.addKeybind({
    name = "siren_toggle" .. keys.toggleSiren,
    description = t("KEYBIND_TOGGLE_SIREN"),
    defaultKey = keys.toggleSiren,
    disabled = true,
    onReleased = function()
        local veh = getDrivenEmergencyVehicle()
        if not veh then return end
        local lxState = vehicleState:get(veh, SirenKeys.lx) or 0
        if lxState == 0 then
            if IsVehicleSirenOn(veh) then
                editable.playInteractionSound(veh, "SirenUpgrade")
                vehicleState:set(veh, SirenKeys.lx, 1)
            end
        else
            editable.playInteractionSound(veh, "SirenDowngrade")
            vehicleState:set(veh, SirenKeys.lx, 0)
        end
    end,
})

if config.sirenControl.cycleToneWithScroll then
    keybinds.cycleToneUp = lib.addKeybind({
        name = "siren_tone_up" .. keys.cycleToneUp,
        description = t("KEYBIND_CYCLE_TONE_UP"),
        defaultMapper = "MOUSE_WHEEL",
        defaultKey = keys.cycleToneUp,
        disabled = true,
        onPressed = function()
            local veh = getDrivenEmergencyVehicle()
            if not veh then return end
            onScroll(veh, 1)
        end,
    })

    keybinds.cycleToneDown = lib.addKeybind({
        name = "siren_tone_down" .. keys.cycleToneDown,
        description = t("KEYBIND_CYCLE_TONE_DOWN"),
        defaultMapper = "MOUSE_WHEEL",
        defaultKey = keys.cycleToneDown,
        disabled = true,
        onPressed = function()
            local veh = getDrivenEmergencyVehicle()
            if not veh then return end
            onScroll(veh, -1)
        end,
    })
else
    keybinds.cycleTone = lib.addKeybind({
        name = "siren_cycle_tone" .. keys.cycleTone,
        description = t("KEYBIND_CYCLE_TONE"),
        defaultKey = keys.cycleTone,
        disabled = true,
        onReleased = function()
            local veh = getDrivenEmergencyVehicle()
            if not veh then return end
            changeTone(veh, 1)
        end,
    })
end

keybinds.horn = lib.addKeybind({
    name = "siren_horn" .. keys.horn,
    description = t("KEYBIND_HORN"),
    defaultKey = keys.horn,
    disabled = true,
})

---@param disabled boolean
local function setKeybindsDisabled(disabled)
    for _, keybind in pairs(keybinds) do
        keybind:disable(disabled)
    end
end

---Turns a siren state off with the frontend nav beep
---@param veh number
---@param key string
---@param value number|boolean
local function resetStateWithBeep(veh, key, value)
    PlaySoundFrontend(-1, "NAV_UP_DOWN", "HUD_FRONTEND_DEFAULT_SOUNDSET", true)
    vehicleState:set(veh, key, value)
end

---Per-frame housekeeping while driving an emergency vehicle: control blocks,
---radio off, lights-off auto reset and the hold-based airhorn/manual state
---@param veh number
local function handleEmergencyVehicle(veh)
    DisableControlAction(0, 86, true) -- INPUT_VEH_HORN
    DisableControlAction(0, 81, true) -- INPUT_VEH_NEXT_RADIO
    DisableControlAction(0, 82, true) -- INPUT_VEH_PREV_RADIO
    DisableControlAction(0, 85, true) -- INPUT_VEH_RADIO_WHEEL
    DisableControlAction(0, 80, true) -- INPUT_VEH_CIN_CAM

    SetVehRadioStation(veh, "OFF")
    SetVehicleRadioEnabled(veh, false)

    local lxState = vehicleState:get(veh, SirenKeys.lx) or 0
    local sirenOn = IsVehicleSirenOn(veh)

    -- lights turned off: main siren falls back to off
    if not sirenOn and lxState > 0 then
        resetStateWithBeep(veh, SirenKeys.lx, 0)
        lxState = 0
    end

    local blocked = editable.isControlBlocked()
    local manuHeld = keybinds.cycleTone and keybinds.cycleTone.isPressed or GetGameTimer() < scrollManuUntil
    local actvManu = not blocked and lxState < 1 and manuHeld or false
    local actvHorn = not blocked and keybinds.horn.isPressed or false

    local manuState = 0
    if actvHorn and actvManu then
        manuState = 3
    elseif actvHorn then
        manuState = 1
    elseif actvManu then
        manuState = 2
    end

    -- airhorn temporarily mutes the main siren tone, restored on release
    if not vehicleUtilty.useFiretruckSiren(veh) then
        if manuState == 1 then
            if lxState > 0 and not client.manuMuteActive then
                client.manuMuteTone = lxState
                client.manuMuteActive = true
                vehicleState:set(veh, SirenKeys.lx, 0)
            end
        elseif client.manuMuteActive then
            client.manuMuteActive = false
            vehicleState:set(veh, SirenKeys.lx, client.manuMuteTone)
        end
    end

    if client.sentManu ~= manuState then
        client.sentManu = manuState
        vehicleState:set(veh, SirenKeys.airManu, manuState)
    end
end

local driverLoopActive = false

---Per-frame control loop; only alive while the player is driving
---@param veh number|false
local function startDriverLoop(veh)
    if driverLoopActive or not veh then return end
    driverLoopActive = true

    client.sentManu = 0
    client.manuMuteActive = false
    local isEmergency = GetVehicleClass(veh) == 18

    if isEmergency then
        setKeybindsDisabled(false)
        -- seed the statebag so everyone in scope mutes the default GTA wail
        if vehicleState:get(veh, SirenKeys.lx) == nil then
            vehicleState:set(veh, SirenKeys.lx, 0)
        end
    end

    CreateThread(function()
        Wait(0)
        while cache.seat == -1 and cache.vehicle == veh do
            DisableControlAction(0, 84, true) -- INPUT_VEH_PREV_RADIO_TRACK
            DisableControlAction(0, 83, true) -- INPUT_VEH_NEXT_RADIO_TRACK
            if isEmergency then handleEmergencyVehicle(veh) end
            Wait(0)
        end
        driverLoopActive = false
        if isEmergency then
            setKeybindsDisabled(true)
            -- optional ONX-style behaviour: siren sound stops when the driver leaves
            if config.sirenControl.stopSirenOnDriverExit and DoesEntityExist(veh) then
                if (vehicleState:get(veh, SirenKeys.lx) or 0) > 0 then vehicleState:set(veh, SirenKeys.lx, 0) end
            end
        end
        if cache.seat == -1 and cache.vehicle then startDriverLoop(cache.vehicle) end
    end)
end

lib.onCache("seat", function(seat)
    if seat ~= -1 then return end
    startDriverLoop(cache.vehicle)
end)

lib.onCache("vehicle", function(veh)
    if veh and cache.seat == -1 then startDriverLoop(veh) end
end)

if config.sirenControl.disableDistantSirens then
    SetInterval(function()
        DistantCopCarSirens(false)
    end, 100)
end
