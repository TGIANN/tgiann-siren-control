---@diagnostic disable: lowercase-global -- tgiann-lib's globals, as in every tgiann script
tgiLibExports = exports["tgiann-lib"]
config = tgiLibExports:getConfig()

config.langs = {}

config.sirenControl = {
    disableDistantSirens = true,                                 -- disable the ambient distant cop car siren sounds
    modelsWithFireSiren = { "firetruk" },                        -- models with the real firetruck siren: wail from vehicles.meta, airhorn = FIRETRUCK_WARNING, tone 3 = AMBULANCE_WARNING
    modelsWithPowercall = { "ambulance", "firetruk", "lguard" }, -- models whose first siren tone plays the AMBULANCE_WARNING powercall instead of tone1
    interactionSound = {                                         -- click sound played when the driver toggles the siren
        provider = "auto",                                       -- "auto": first started of tgiann-sounds > xsound > interact-sound, or force one of them
        maxDistance = 2.0,                                       -- how far other players can hear the click
        volume = 0.35,                                           -- click sound volume (0.0 - 1.0)
    },
    soundCleanupInterval = 500,                                  -- ms; how often orphaned siren sounds are checked and cleaned
    stopSirenOnDriverExit = true,                                -- true: siren sound turns off when the driver leaves the seat
    soundSets = {                                                -- siren tone sounds; tone3 for firetrucks is always AMBULANCE_WARNING
        default = {                                              -- vanilla emergency vehicles
            tone1 = "VEHICLES_HORNS_SIREN_1",
            tone2 = "VEHICLES_HORNS_SIREN_2",
            tone3 = "VEHICLES_HORNS_POLICE_WARNING",
        },
        onx = { -- ONX/WiseGuy pack vehicles
            tone1 = "RESIDENT_VEHICLES_SIREN_WAIL_02",
            tone2 = "RESIDENT_VEHICLES_SIREN_QUICK_02",
            tone3 = "VEHICLES_HORNS_POLICE_WARNING",
        },
    },
    modelSoundSets = { -- force a sound set for specific models; vehicles with an ONX lightbar attached use "onx" automatically
        -- ["police"] = "onx",
    },
    lightbar = {             -- ONX lightbar attach system (models streamed by emergency-b-lightbars)
        enabled = true,      -- attach lightbar models based on the vehicle tuning mod
        modIndex = 49,       -- vehicle mod slot that stores the selected lightbar
        checkInterval = 250, -- ms; how often owned vehicles are checked for lightbar changes
        collision = false,   -- true: the attached lightbar has collision with the world (false recommended)
        models = {           -- mod slot value -> lightbar model
            [4] = "onx_pol_lbar_mdn1a",
            [5] = "onx_pol_lbar_mdn1b",
            [6] = "onx_pol_lbar_mdn1c",
            [7] = "onx_pol_lbar_mdn2a",
            [8] = "onx_pol_lbar_os1a",
            [9] = "onx_pol_lbar_os2a",
            [10] = "onx_pol_lbar_os2b",
            [11] = "onx_pol_lbar_os3a",
            [12] = "onx_pol_lbar_mdn3a",
            [13] = "onx_pol_lbar_mdn3b",
            [14] = "onx_ems_lbar_mdn1a",
            [15] = "onx_ems_lbar_mdn1b",
            [16] = "onx_ems_lbar_mdn1c",
            [17] = "onx_amb_lbar_mdn1a",
            [18] = "onx_amb_lbar_mdn1b",
            [19] = "onx_amb_lbar_mdn1c",
        },
    },
    pursuitModeSync = {  -- sync the siren tone with tgiann-pursuitmode
        enabled = false, -- true: changing the siren tone also sets the pursuit mode (tone 1 = passive, tone 2 = mode 1, tone 3 = mode 2)
        force = true,    -- true: the mode change skips pursuitmode blocking checks (scan requirement, cooldown, speed)
    },
    -- true: the mouse wheel replaces the cycleTone key, false: the cycleTone key is used
    -- both do the same: change the tone while the siren runs, play the manual siren while it is off
    cycleToneWithScroll = true,
    keys = {                            -- default keys; players can rebind under Settings > Key Bindings > FiveM
        toggleLights = "Q",             -- toggle emergency lights
        toggleSiren = "LMENU",          -- left alt; toggle the main siren on/off
        cycleTone = "Y",                -- tap: cycle siren tone / hold while siren is off: manual siren
        cycleToneUp = "IOM_WHEEL_UP",   -- mouse wheel up: next tone (only used when cycleToneWithScroll is true)
        cycleToneDown = "IOM_WHEEL_DOWN", -- mouse wheel down: previous tone (only used when cycleToneWithScroll is true)
        horn = "E",                     -- airhorn
    },
}
