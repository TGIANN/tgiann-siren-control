editable = {}

---Blocks siren key handling while the pause menu or phone is open
---@return boolean
function editable.isControlBlocked()
    return IsPauseMenuActive()
end

local providerOrder = { "tgiann-sounds", "xsound", "interact-sound" }

---@return string?
local function getSoundProvider()
    local forced = config.sirenControl.interactionSound.provider
    if forced ~= "auto" then return forced end
    return FirstStartedResource(providerOrder)
end

---Plays the siren toggle click sound near the vehicle
---xsound/interact-sound: copy the SirenOn/SirenOff/SirenUpgrade/SirenDowngrade .ogg files
---into xsound/html/sounds or interact-sound/client/html/sounds or tgiann-sounds/html/sounds
---@param veh number
---@param soundFile "SirenOn" | "SirenOff" | "SirenUpgrade" | "SirenDowngrade"
function editable.playInteractionSound(veh, soundFile)
    local soundConfig = config.sirenControl.interactionSound
    local provider = getSoundProvider()

    if provider == "tgiann-sounds" then
        TriggerEvent("tgiann-sounds:play-sound", {
            entity = veh,
            soundFile = soundFile,
            checkDistance = true,
            loop = false,
            maxDistance = soundConfig.maxDistance,
            soundMaxVolume = soundConfig.volume,
            sync = true,
        })
    elseif provider == "xsound" then
        exports.xsound:PlayUrlPos("tgiann-siren-click", "./sounds/" .. soundFile .. ".ogg", soundConfig.volume, GetEntityCoords(veh))
        exports.xsound:Distance("tgiann-siren-click", soundConfig.maxDistance)
    elseif provider == "interact-sound" then
        TriggerServerEvent("InteractSound_SV:PlayWithinDistance", soundConfig.maxDistance, soundFile, soundConfig.volume)
    end
end
