-- kingz-storerobbery/client/patrols.lua
local activeGuards = {}
local playerDetected = false

-- Function to spawn a security guard
function spawnGuard(storeId, patrolType, routeIndex)
    local store = Config.Stores[storeId]
    local route = Config.PatrolRoutes[storeId][routeIndex]
    
    if not route or #route < 2 then return nil end
    
    -- Select guard model based on patrol type
    local modelIndex = 1
    if patrolType == "armed_guard" then
        modelIndex = 2
    elseif patrolType == "police_patrol" then
        modelIndex = 3
    end
    
    local modelHash = GetHashKey(Config.SecurityPatrols.models[modelIndex])
    
    -- Request and load the model
    RequestModel(modelHash)
    while not HasModelLoaded(modelHash) do
        Wait(10)
    end
    
    -- Create the guard ped
    local startPos = route[1]
    local guard = CreatePed(4, modelHash, startPos.x, startPos.y, startPos.z, 0.0, true, true)
    
    -- Set guard attributes
    SetPedArmour(guard, 50)
    SetPedAccuracy(guard, 60)
    SetPedCanSwitchWeapon(guard, true)
    SetPedDropsWeaponsWhenDead(guard, false)
    SetPedFleeAttributes(guard, 0, false)
    
    -- Give weapon based on patrol type
    GiveWeaponToPed(guard, GetHashKey(Config.SecurityPatrols.weapons[patrolType]), 255, false, true)
    
    -- Set as mission entity so it doesn't get deleted
    SetEntityAsMissionEntity(guard, true, true)
    
    -- Store guard data
    local guardData = {
        ped = guard,
        storeId = storeId,
        patrolType = patrolType,
        route = route,
        currentPoint = 1,
        nextPoint = 2,
        state = "patrolling" -- patrolling, investigating, chasing, returning
    }
    
    -- Start patrol task
    TaskGoToCoordAnyMeans(guard, route[2].x, route[2].y, route[2].z, 1.0, 0, 0, 786603, 0)
    
    table.insert(activeGuards, guardData)
    return #activeGuards
end

-- Function to update guard patrols
function updateGuardPatrols()
    for i, guard in ipairs(activeGuards) do
        if DoesEntityExist(guard.ped) then
            local guardCoords = GetEntityCoords(guard.ped)
            local nextPoint = guard.route[guard.nextPoint]
            
            -- Check if guard reached destination
            if #(guardCoords - nextPoint) < 1.0 then
                -- Update patrol points
                guard.currentPoint = guard.nextPoint
                guard.nextPoint = guard.nextPoint % #guard.route + 1
                
                -- Move to next point
                if guard.state == "patrolling" then
                    TaskGoToCoordAnyMeans(guard.ped, 
                        guard.route[guard.nextPoint].x, 
                        guard.route[guard.nextPoint].y, 
                        guard.route[guard.nextPoint].z, 
                        1.0, 0, 0, 786603, 0)
                end
            end
            
            -- Check for player detection
            if guard.state == "patrolling" or guard.state == "investigating" then
                local playerCoords = GetEntityCoords(PlayerPedId())
                local distance = #(guardCoords - playerCoords)
                
                if distance < Config.SecurityPatrols.detectionRange then
                    -- Calculate detection chance based on stealth skill
                    local detectionChance = Config.SecurityPatrols.detectionChance.base
                    
                    if Config.UseSkillSystem then
                        local stealthLevel = exports['kingz-skills']:GetLocalLevel(Config.Skills.Stealth.Name)
                        detectionChance = detectionChance + (stealthLevel * Config.SecurityPatrols.detectionChance.perStealthLevel)
                        detectionChance = math.max(5, detectionChance) -- Minimum 5% chance
                    end
                    
                    -- Check if player is detected
                    if math.random(100) <= detectionChance then
                        -- Player detected!
                        guard.state = "chasing"
                        TaskGoToEntityWhileAimingAtEntity(guard.ped, PlayerPedId(), PlayerPedId(), 2.0, true, 0, 0, true, true, GetHashKey(Config.SecurityPatrols.weapons[guard.patrolType]))
                        
                        -- Alert player
                        showNotification('Detected!', "You've been spotted by security!", 'error')
                        
                        -- Alert other guards
                        for _, otherGuard in ipairs(activeGuards) do
                            if otherGuard.storeId == guard.storeId and otherGuard.state == "patrolling" then
                                otherGuard.state = "investigating"
                                TaskGoToCoordAnyMeans(otherGuard.ped, playerCoords.x, playerCoords.y, playerCoords.z, 2.0, 0, 0, 786603, 0)
                            end
                        end
                        
                        -- Set global detection flag
                        playerDetected = true
                        
                        -- Alert police after delay
                        SetTimeout(5000, function()
                            if playerDetected then
                                TriggerServerEvent('kingz-storerobbery:server:alertPolice', playerCoords, "security_alarm")
                            end
                        end)
                    end
                end
            elseif guard.state == "chasing" then
                -- Continue chasing player
                local playerCoords = GetEntityCoords(PlayerPedId())
                TaskGoToEntityWhileAimingAtEntity(guard.ped, PlayerPedId(), PlayerPedId(), 2.0, true, 0, 0, true, true, GetHashKey(Config.SecurityPatrols.weapons[guard.patrolType]))
                
                -- Check if guard should shoot
                local distance = #(GetEntityCoords(guard.ped) - playerCoords)
                if distance < 15.0 and guard.patrolType ~= "security_guard" then
                    -- Armed guards and police will shoot
                    TaskShootAtEntity(guard.ped, PlayerPedId(), 5000, GetHashKey("FIRING_PATTERN_FULL_AUTO"))
                end
            end
        else
            -- Guard entity no longer exists, remove from table
            table.remove(activeGuards, i)
        end
    end
end

-- Function to start security patrols for a store
function startSecurityPatrols(storeId)
    -- Check if store is closed
    local store = Config.Stores[storeId]
    if not store.openingHours or (GetClockHours() >= store.openingHours.open and GetClockHours() < store.openingHours.close) then
        -- Store is open, no patrols
        return
    end
    
    -- Determine security level
    local securityLevel = store.securityLevel or "medium"
    local patrolCount = Config.SecurityPatrols.patrolDensity[securityLevel]
    
    -- Spawn guards based on security level
    for i = 1, patrolCount do
        local patrolType = "security_guard"
        
        -- Higher chance of armed guards at higher security levels
        if securityLevel == "high" and math.random(100) > 50 then
            patrolType = "armed_guard"
        elseif securityLevel == "medium" and math.random(100) > 80 then
            patrolType = "armed_guard"
        end
        
        -- Spawn guard with random patrol route
        local routeIndex = math.random(#Config.PatrolRoutes[storeId])
        spawnGuard(storeId, patrolType, routeIndex)
    end
end

-- Function to clean up all guards
function cleanupGuards()
    for _, guard in ipairs(activeGuards) do
        if DoesEntityExist(guard.ped) then
            DeleteEntity(guard.ped)
        end
    end
    activeGuards = {}
    playerDetected = false
end

-- Function to check if a guard is nearby
function isGuardNearby(storeId, distance)
    local playerCoords = GetEntityCoords(PlayerPedId())
    
    for _, guard in ipairs(activeGuards) do
        if guard.storeId == storeId and DoesEntityExist(guard.ped) then
            local guardCoords = GetEntityCoords(guard.ped)
            if #(playerCoords - guardCoords) < distance then
                return true
            end
        end
    end
    
    return false
end

-- Start patrol update loop
CreateThread(function()
    while true do
        if #activeGuards > 0 then
            updateGuardPatrols()
            Wait(Config.SecurityPatrols.updateInterval)
        else
            Wait(1000)
        end
    end
end)

-- Check for store closing/opening times
CreateThread(function()
    while true do
        local hour = GetClockHours()
        
        for storeId, store in pairs(Config.Stores) do
            if store.openingHours then
                -- Check if store just closed
                if hour == store.openingHours.close then
                    -- Start security patrols
                    startSecurityPatrols(storeId)
                elseif hour == store.openingHours.open then
                    -- Clean up guards for this store
                    for i = #activeGuards, 1, -1 do
                        if activeGuards[i].storeId == storeId and DoesEntityExist(activeGuards[i].ped) then
                            DeleteEntity(activeGuards[i].ped)
                            table.remove(activeGuards, i)
                        end
                    end
                end
            end
        end
        
        Wait(60000) -- Check every minute
    end
end)

-- Clean up on resource stop
AddEventHandler('onResourceStop', function(resourceName)
    if resourceName == GetCurrentResourceName() then
        cleanupGuards()
    end
end)

-- Export functions
exports('SpawnGuard', spawnGuard)
exports('CleanupGuards', cleanupGuards)
exports('IsGuardNearby', isGuardNearby)
