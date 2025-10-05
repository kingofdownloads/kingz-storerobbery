-- kingz-storerobbery/doorlock.lua
-- This file contains door configurations for doorlock systems

-- Function to register doors with the appropriate doorlock system
local function SetupDoors()
    -- Example door configuration for 24/7 stores
    local doors = {
        -- 24/7 Innocence Blvd
        {
            name = 'store_247_1_backdoor',
            objName = 'v_ilev_247door',
            objCoords = vector3(29.73, -1349.22, 29.5),
            textCoords = vector3(29.73, -1349.22, 29.5),
            authorizedJobs = { 'police' },
            locked = true,
            distance = 3.0,
            doorId = 'store_247_1_backdoor'
        },
        -- 24/7 Clinton Ave
        {
            name = 'store_247_2_backdoor',
            objName = 'v_ilev_247door',
            objCoords = vector3(374.43, 323.39, 103.57),
            textCoords = vector3(374.43, 323.39, 103.57),
            authorizedJobs = { 'police' },
            locked = true,
            distance = 3.0,
            doorId = 'store_247_2_backdoor'
        },
        -- Rob's Liquor San Andreas Ave
        {
            name = 'liquor_1_backdoor',
            objName = 'v_ilev_ml_door1',
            objCoords = vector3(-1482.55, -375.96, 40.16),
            textCoords = vector3(-1482.55, -375.96, 40.16),
            authorizedJobs = { 'police' },
            locked = true,
            distance = 3.0,
            doorId = 'liquor_1_backdoor'
        },
        -- Rob's Liquor Prosperity St
        {
            name = 'liquor_2_backdoor',
            objName = 'v_ilev_ml_door1',
            objCoords = vector3(-1224.59, -911.89, 12.33),
            textCoords = vector3(-1224.59, -911.89, 12.33),
            authorizedJobs = { 'police' },
            locked = true,
            distance = 3.0,
            doorId = 'liquor_2_backdoor'
        }
    }
    
    -- Check if ox_doorlock is available and configured to be used
    if Config.DoorLockSystem == "ox_doorlock" then
        -- Try to use ox_doorlock
        local success = pcall(function()
            for _, door in ipairs(doors) do
                local oxDoor = {
                    name = door.name,
                    coords = door.objCoords,
                    model = door.objName,
                    lock = true,
                    lockOnly = true,
                    hideUi = true,
                    groups = {
                        ['police'] = 0
                    }
                }
                exports.ox_doorlock:registerDoor(oxDoor)
            end
        end)
        
        -- Fallback to qb-doorlock if ox_doorlock fails
        if not success then
            for _, door in ipairs(doors) do
                TriggerEvent('qb-doorlock:server:setupDoors', door)
            end
        end
    else
        -- Default to qb-doorlock
        for _, door in ipairs(doors) do
            TriggerEvent('qb-doorlock:server:setupDoors', door)
        end
    end
end

-- Call the setup function when the resource starts
AddEventHandler('onResourceStart', function(resourceName)
    if resourceName == GetCurrentResourceName() then
        SetTimeout(2000, function() -- Give doorlock time to load
            SetupDoors()
        end)
    end
end)

-- Function to unlock a specific door
function unlockDoor(doorId)
    -- Check if ox_doorlock is available and configured to be used
    if Config.DoorLockSystem == "ox_doorlock" then
        -- Try to use ox_doorlock
        local success = pcall(function()
            exports.ox_doorlock:setDoorState(doorId, false)
        end)
        
        -- Fallback to qb-doorlock if ox_doorlock fails
        if not success then
            TriggerEvent('qb-doorlock:server:updateState', doorId, false, false, false, true)
        end
    else
        -- Default to qb-doorlock
        TriggerEvent('qb-doorlock:server:updateState', doorId, false, false, false, true)
    end
end

-- Register server event to unlock backdoor
RegisterNetEvent('kingz-storerobbery:server:unlockBackdoor', function(storeId)
    local doorId = storeId .. '_backdoor'
    unlockDoor(doorId)
end)

-- Export functions
exports('UnlockDoor', unlockDoor)
