syncUtilty = {}

---pcall-wrapped lib.waitFor: returns the value, or nil instead of erroring on timeout
function syncUtilty.waitUntil(cb, errMessage, timeout)
    local ok, value = pcall(lib.waitFor, cb, errMessage, timeout)
    if not ok then
        print("syncUtilty.waitUntil error: " .. value)
        return nil
    end
    return value
end

if not IsDuplicityVersion() then
    ---Vehicle-scoped statebag change listener: resolves the vehicle from the bag
    ---name (waiting shortly because the statebag replay can fire before the entity
    ---is created on this client), validates it, then calls cb(veh, value)
    function syncUtilty.onVehicleState(key, cb)
        AddStateBagChangeHandler(key, "", function(bagName, _, value)
            local veh = syncUtilty.waitUntil(function()
                local entity = GetEntityFromStateBagName(bagName)
                if entity > 0 then return entity end
            end, "failed to resolve vehicle from statebag: " .. key, 2000)
            if not veh or not DoesEntityExist(veh) or IsEntityDead(veh) or GetEntityType(veh) ~= 2 then return end
            cb(veh, value)
        end)
    end
end
-- built from sync.tlua by cfx-lua-ls
