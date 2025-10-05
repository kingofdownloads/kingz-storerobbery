-- kingz-storerobbery/client/clerks.lua
local activeNPCs = {}
local clerkBehaviors = Config.ClerkSettings.behaviors

-- Function to spawn store clerk
function spawnClerk(storeId)
    local store = Config.Stores[storeId]
    
    -- Check if store has clerk position defined
    if not store.clerkPosition then return nil end
    
    -- Select random clerk model
    local clerkModels = Config.ClerkSettings.models
    local modelHash = GetHashKey(clerkModels[math.random(#clerkModels)])
    
    -- Request and load the model
    RequestModel(modelHash)
    while not HasModelLoaded(modelHash) do
        Wait(10)
    end
    
    -- Create the clerk ped
    local pos = store.clerkPosition
    local clerk = CreatePed(4, modelHash, pos.x, pos.y, pos.z, pos.w, false, true)
    
    -- Set clerk attributes
    SetEntityAsMissionEntity(clerk, true, true)
    SetBlockingOfNonTemporaryEvents(clerk, true)
    SetPedFleeAttributes(clerk, 0, false)
    
    -- Randomly decide if clerk has weapon
    local hasWeapon = math.random(100) <= Config.ClerkSettings.weaponChance
    if hasWeapon then
        local weapon = Config.ClerkSettings.weapons[math.random(#Config.ClerkSettings.weapons)]
        GiveWeaponToPed(clerk, GetHashKey(weapon), 50, false, true)
    end
    
    -- Assign random behavior
    local behavior = clerkBehaviors[math.random(#clerkBehaviors)]
    
    -- Store clerk data
    local clerkData = {
        ped = clerk,
        storeId = storeId,
                behavior = behavior,
        hasWeapon = hasWeapon,
        intimidated = false
    }
    
    -- Add to active NPCs
    activeNPCs[storeId] = clerkData
    
    return clerk
end

-- Function to handle clerk during robbery
function handleClerk(storeId)
    local clerkData = activeNPCs[storeId]
    
    -- If no clerk data, try to spawn one
    if not clerkData then
        local clerk = spawnClerk(storeId)
        if not clerk then
            -- No clerk position defined or spawn failed
            return true
        end
        clerkData = activeNPCs[storeId]
    end
    
    -- Check if clerk is already intimidated
    if clerkData.intimidated then
        return true
    end
    
    -- Calculate intimidation chance based on player's intimidation skill
    local intimidationLevel = 50 -- Base chance
    if Config.UseSkillSystem then
        local skillLevel = exports['kingz-skills']:GetLocalLevel("intimidation") or 0
        intimidationLevel = intimidationLevel + (skillLevel * 2) -- +2% per level
    end
    
    -- Get threshold based on clerk behavior
    local threshold = Config.ClerkSettings.intimidationThreshold[clerkData.behavior] or 50
    
    -- Check if intimidation is successful
    if intimidationLevel >= threshold then
        -- Clerk is intimidated
        clerkData.intimidated = true
        
        -- Make clerk put hands up
        TaskHandsUp(clerkData.ped, 30000, PlayerPedId(), -1, false)
        
        showNotification('Clerk Intimidated', 'The clerk is cooperating', 'success')
        return true
    else
        -- Intimidation failed
        if clerkData.behavior == "brave" and clerkData.hasWeapon then
            -- Clerk fights back
            showNotification('Clerk Fighting Back', 'The clerk is fighting back!', 'error')
            TaskCombatPed(clerkData.ped, PlayerPedId(), 0, 16)
            
            -- Alert police
            local coords = GetEntityCoords(clerkData.ped)
            TriggerServerEvent('kingz-storerobbery:server:alertPolice', coords, "clerk_alarm")
            
            return false
        elseif clerkData.behavior == "sneaky" then
            -- Clerk triggers silent alarm
            showNotification('Clerk Intimidated', 'You intimidate the clerk, but they seem nervous', 'info')
            TaskHandsUp(clerkData.ped, 30000, PlayerPedId(), -1, false)
            
            -- Silent alarm
            SetTimeout(math.random(3000, 8000), function()
                local coords = GetEntityCoords(clerkData.ped)
                TriggerServerEvent('kingz-storerobbery:server:alertPolice', coords, "silent_alarm")
            end)
            
            clerkData.intimidated = true
            return true
        else
            -- Cowardly clerk complies anyway
            showNotification('Clerk Intimidated', 'The clerk complies out of fear', 'success')
            TaskHandsUp(clerkData.ped, 30000, PlayerPedId(), -1, false)
            
            clerkData.intimidated = true
            return true
        end
    end
end

-- Function to clean up clerks
function cleanupClerks()
    for storeId, clerkData in pairs(activeNPCs) do
        if DoesEntityExist(clerkData.ped) then
            DeleteEntity(clerkData.ped)
        end
    end
    activeNPCs = {}
end

-- Spawn clerks when stores open
CreateThread(function()
    -- Wait for resources to load
    Wait(5000)
    
    -- Initial clerk spawn for open stores
    for storeId, store in pairs(Config.Stores) do
        if not store.openingHours or exports['kingz-storerobbery']:IsStoreOpen(storeId) then
            spawnClerk(storeId)
        end
    end
    
    -- Check for store opening/closing times
    while true do
        local hour = GetClockHours()
        
        for storeId, store in pairs(Config.Stores) do
            if store.openingHours then
                -- Check if store just opened
                if hour == store.openingHours.open then
                    -- Spawn clerk
                    spawnClerk(storeId)
                elseif hour == store.openingHours.close then
                    -- Remove clerk
                    if activeNPCs[storeId] and DoesEntityExist(activeNPCs[storeId].ped) then
                        DeleteEntity(activeNPCs[storeId].ped)
                        activeNPCs[storeId] = nil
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
        cleanupClerks()
    end
end)

-- Export functions
exports('SpawnClerk', spawnClerk)
exports('HandleClerk', handleClerk)
