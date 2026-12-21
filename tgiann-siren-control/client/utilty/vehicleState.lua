---@class (exact) VehicleStateManager : OxClass
---@field mirror table<string, table<number, any>>
---@field listeners table<string, (fun(veh: number, value: any))[]>
---@field constructor fun(self: VehicleStateManager)
---@field track fun(self: VehicleStateManager, key: string, onChange?: fun(veh: number, value: any))
---@field apply fun(self: VehicleStateManager, key: string, veh: number, value: any)
---@field get fun(self: VehicleStateManager, veh: number, key: string):any
---@field set fun(self: VehicleStateManager, veh: number, key: string, value: number|boolean|string|nil)
---@field clearVehicle fun(self: VehicleStateManager, veh: number)
local VehicleStateManager = Class("VehicleStateManager") --@as VehicleStateManager

function VehicleStateManager:constructor()
    self.mirror = {}
    self.listeners = {}
end

---Tracks a statebag key: mirrors every change locally, optionally calls
---onChange(veh, value) for every mirrored change
---@param key string
---@param onChange? fun(veh: number, value: any)
function VehicleStateManager:track(key, onChange)
    if not self.mirror[key] then
        self.mirror[key] = {}
        self.listeners[key] = {}

        syncUtilty.onVehicleState(key, function(veh, value)
            self:apply(key, veh, value)
        end)
    end

    if onChange then
        local listeners = self.listeners[key]
        listeners[#listeners + 1] = onChange
    end
end

---@param key string
---@param veh number
---@param value any
function VehicleStateManager:apply(key, veh, value)
    self.mirror[key][veh] = value
    local listeners = self.listeners[key]
    for i = 1, #listeners do
        listeners[i](veh, value)
    end
end

---@param veh number
---@param key string
---@return any
function VehicleStateManager:get(veh, key)
    local pool = self.mirror[key]
    return pool and pool[veh]
end

---Requests the server to write the state; updates the mirror optimistically
---so per-frame reads settle instantly, the authoritative value lands via the
---change handler
---@param veh number
---@param key string
---@param value number|boolean|string|nil
function VehicleStateManager:set(veh, key, value)
    local pool = self.mirror[key]
    if pool then pool[veh] = value end
    TriggerServerEvent("tgiann-siren-control:server:setState", NetworkGetNetworkIdFromEntity(veh), key, value)
end

---Clears every tracked key of a vehicle handle; entity handles get recycled,
---a new vehicle must not inherit the old one's state
---@param veh number
function VehicleStateManager:clearVehicle(veh)
    for _, pool in pairs(self.mirror) do
        pool[veh] = nil
    end
end

---@type VehicleStateManager
vehicleState = VehicleStateManager:new()
