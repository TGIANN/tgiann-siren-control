---@class (exact) SirenInteractionSoundConfig
---@field provider "auto"|"tgiann-sounds"|"xsound"|"interact-sound"
---@field maxDistance number
---@field volume number

---@class (exact) SirenControlKeysConfig
---@field toggleLights string
---@field toggleSiren string
---@field cycleTone string
---@field cycleToneUp string
---@field cycleToneDown string
---@field horn string

---@class (exact) SirenSoundSet
---@field tone1 string
---@field tone2 string
---@field tone3 string

---@class (exact) SirenLightbarConfig
---@field enabled boolean
---@field modIndex number
---@field checkInterval number
---@field collision boolean
---@field models table<number, string>

---@class (exact) SirenPursuitModeSyncConfig
---@field enabled boolean
---@field force boolean

---@class (exact) SirenControlConfig
---@field disableDistantSirens boolean
---@field modelsWithFireSiren string[]
---@field modelsWithPowercall string[]
---@field interactionSound SirenInteractionSoundConfig
---@field soundCleanupInterval number
---@field stopSirenOnDriverExit boolean
---@field soundSets table<string, SirenSoundSet>
---@field modelSoundSets table<string, string>
---@field lightbar SirenLightbarConfig
---@field pursuitModeSync SirenPursuitModeSyncConfig
---@field cycleToneWithScroll boolean
---@field keys SirenControlKeysConfig

---@alias SirenSoundPool "lx"|"manu"

--- the client asks the server to write a vehicle's state (the server checks it)
---@event tgiann-siren-control:server:setState fun(netId: integer, key: string, value?: number|boolean|string)
