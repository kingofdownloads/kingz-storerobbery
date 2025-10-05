local QBCore = exports['qb-core']:GetCoreObject()
local currentStore = nil
local storeBlips = {}
local isRobbing = false

-- Function to show notification based on selected system
function showNotification(title, message, type, icon)
    if Config.NotificationSystem == "ox_lib" then
        exports.ox_lib:notify({
            title = title,
            description = message,
            type = type,
            icon = icon or ''
        })
    else -- Default to QBCore notifications
        if type == "error" then
            QBCore.Functions.Notify(message, "error")
        elseif type == "success" then
            QBCore.Functions.Notify(message, "success")
        else
            QBCore.Functions.Notify(message, "primary")
        end
    end
end

-- Function to start progress bar based on selected system
function startProgressBar(label, duration, dict, anim, flags, disableControls, callback)
    if Config.ProgressBarSystem == "ox_lib" then
        if exports.ox_lib:progressBar({
            duration = duration,
            label = label,
            useWhileDead = false,
            canCancel = true,
            disable = disableControls or {
                car = true,
                move = true,
                combat = true
            },
            anim = {
                dict = dict,
                clip = anim,
                flags = flags or 16
            },
        }) then
            callback(true)
        else
            callback(false)
        end
    else -- Default to QBCore progressbar
        QBCore.Functions.Progressbar(label:lower():gsub(" ", "_"), label, duration, false, true, {
            disableMovement = true,
            disableCarMovement = true,
            disableMouse = false,
            disableCombat = true,
        }, {
            animDict = dict,
            anim = anim,
            flags = flags or 16,
        }, {}, {}, function() -- Done
            callback(true)
        end, function() -- Cancel
            callback(false)
        end)
    end
end

-- Function to check if player has required item
function hasRequiredItem(item)
    local Player = QBCore.Functions.GetPlayerData()
    for _, v in pairs(Player.items) do
        if v.name == item then
            return true
        end
    end
    return false
end

-- Function to get player skill level
function getSkillLevel(skill)
    if not Config.UseSkillSystem then return 0 end
    return exports['kingz-skills']:GetLocalLevel(skill)
end

-- Function to adjust difficulty based on skill level
function adjustDifficulty(baseSettings, skillType)
    if not Config.UseSkillSystem then return baseSettings end
    
    local skillLevel = getSkillLevel(Config.Skills[skillType].Name)
    local settings = json.decode(json.encode(baseSettings)) -- Deep copy
    
    -- Adjust difficulty based on skill level
    if skillType == "Lockpicking" then
        if skillLevel >= Config.Skills.Lockpicking.LevelEffects.Expert then
            settings.difficulty = "easy"
            settings.pins = math.max(3, settings.pins - 2)
        elseif skillLevel >= Config.Skills.Lockpicking.LevelEffects.Hard then
            settings.difficulty = "easy"
            settings.pins = math.max(4, settings.pins - 1)
        elseif skillLevel >= Config.Skills.Lockpicking.LevelEffects.Medium then
            settings.difficulty = "medium"
        end
    elseif skillType == "Hacking" then
        if skillLevel >= Config.Skills.Hacking.LevelEffects.Expert then
            settings.difficulty = "easy"
            if settings.gridSize then settings.gridSize = math.max(3, settings.gridSize - 1) end
        elseif skillLevel >= Config.Skills.Hacking.LevelEffects.Hard then
            settings.difficulty = "medium"
        end
    end
    
    -- Also adjust for time of day
    settings = exports['kingz-storerobbery']:AdjustDifficultyForTime(settings)
    
    return settings
end

-- Function to create store blips
function createStoreBlips()
    for k, v in pairs(Config.Stores) do
        local register = v.registers[1]
        local blip = AddBlipForCoord(register.coords.x, register.coords.y, register.coords.z)
        
        SetBlipSprite(blip, v.type == "convenience" and 52 or 93)
        SetBlipScale(blip, 0.7)
        SetBlipColour(blip, 0)
        SetBlipAsShortRange(blip, true)
        
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString(v.label)
        EndTextCommandSetBlipName(blip)
        
        storeBlips[k] = blip
    end
end

-- Function to alert police
function alertPolice(coords, type)
    if math.random(100) > Config.CallPoliceChance then return end
    
    local data = {
        coords = coords,
        dispatchCode = '10-90'
    }
    
    if Config.PoliceDispatchType == "ps-dispatch" then
        if type == "register" then
            TriggerServerEvent('ps-dispatch:server:notify', {
                dispatchCode = '10-90',
                description = "Store Register Robbery",
                coords = coords
            })
        elseif type == "safe" then
            TriggerServerEvent('ps-dispatch:server:notify', {
                dispatchCode = '10-90',
                description = "Store Safe Robbery",
                coords = coords
            })
        elseif type == "liquor" then
            TriggerServerEvent('ps-dispatch:server:notify', {
                dispatchCode = '10-90',
                description = "Liquor Store Robbery",
                coords = coords
            })
        end
    elseif Config.PoliceDispatchType == "cd_dispatch" then
        -- CD Dispatch implementation
        local dispatchData = {
            message = type == "register" and "Store Register Robbery" or 
                     (type == "safe" and "Store Safe Robbery" or "Liquor Store Robbery"),
            codeName = '10-90',
            coords = coords,
            gender = 0,
            priority = 2,
            origin = {x = coords.x, y = coords.y, z = coords.z},
            dispatchMessage = "Robbery in progress"
        }
        TriggerServerEvent('cd_dispatch:AddNotification', dispatchData)
    else
        -- Default QBCore police alert
        TriggerServerEvent('police:server:policeAlert', 'Store robbery in progress')
    end
    
    -- Increase area heat
    TriggerServerEvent('kingz-storerobbery:server:increaseHeat', coords, 
        type == "register" and Config.HeatIncreaseRegister or 
        (type == "liquor" and Config.HeatIncreaseLiquor or Config.HeatIncreaseSafe))
end

-- Function to rob register
function robRegister(storeId, registerId)
    local store = Config.Stores[storeId]
    local register = store.registers[registerId]
    
    if register.robbed then
        showNotification('Register Empty', 'This register is empty', 'error')
        return
    end
    
    -- Check if store is open
    if not exports['kingz-storerobbery']:IsStoreOpen(storeId) then
        -- Check for security guards
        local guardNearby = exports['kingz-storerobbery']:IsGuardNearby(storeId, 10.0)
        if guardNearby then
            showNotification('Security Alert', 'Security guards are patrolling the area', 'error')
            return
        end
    end
    
    -- Check for police
    QBCore.Functions.TriggerCallback('kingz-storerobbery:server:getPoliceCount', function(cops)
        if cops < Config.RequiredPolice then
            showNotification('Not Enough Police', 'There are not enough police on duty', 'error')
            return
        end
        
        -- Check if player has weapon
        if not IsPedArmed(PlayerPedId(), 7) then
            showNotification('No Weapon', 'You need a weapon to rob the register', 'error')
            return
        end
        
        -- Check for clerk
        local clerkHandled = exports['kingz-storerobbery']:HandleClerk(storeId)
        if not clerkHandled then
            return
        end
        
        isRobbing = true
        currentStore = storeId
        
        -- Start minigame
        local minigameSettings = adjustDifficulty(Config.Minigames.Register, "Lockpicking")
        
        if Config.Minigames.Register.Type == "skillbar" then
            exports['kingz-minigames']:SkillBar(minigameSettings, function(success)
                if success then
                    -- Start progress bar
                    startProgressBar('Emptying Register...', 20000, "veh@break_in@0h@p_m_one@", "low_force_entry_ds", 16, nil, function(success)
                        if success then
                            isRobbing = false
                            TriggerServerEvent('kingz-storerobbery:server:registerRobbed', storeId, registerId)
                            TriggerServerEvent('kingz-storerobbery:server:giveRegisterReward', storeId)
                            
                            -- Alert police
                            alertPolice(register.coords, "register")
                            
                            -- Add XP if using skill system
                            if Config.UseSkillSystem then
                                TriggerServerEvent('kingz-skills:server:AddSkillXP', Config.Skills.Robbery.Name, Config.Skills.Robbery.XPSuccess)
                            end
                            
                            -- Chance to find intel
                            if math.random(100) <= 15 then
                                local intelType = Config.IntelTypes[math.random(#Config.IntelTypes)]
                                local targetStore = storeId
                                
                                -- Sometimes find intel about other stores
                                if math.random(100) <= 50 then
                                    local stores = {}
                                    for k, v in pairs(Config.Stores) do
                                        if k ~= storeId then
                                            table.insert(stores, k)
                                        end
                                    end
                                    
                                    if #stores > 0 then
                                        targetStore = stores[math.random(#stores)]
                                    end
                                end
                                
                                exports['kingz-storerobbery']:ProcessIntel(intelType, targetStore)
                            end
                        else
                            isRobbing = false
                            showNotification('Cancelled', 'You cancelled the robbery', 'error')
                        end
                    end)
                else
                    isRobbing = false
                    showNotification('Failed', 'Failed to crack the register', 'error')
                    
                    -- Add small XP for trying
                    if Config.UseSkillSystem then
                        TriggerServerEvent('kingz-skills:server:AddSkillXP', Config.Skills.Robbery.Name, Config.Skills.Robbery.XPFail)
                    end
                    
                    -- Alert police
                    alertPolice(register.coords, "register")
                end
            end)
        elseif Config.Minigames.Register.Type == "lockpick" then
            exports['kingz-minigames']:Lockpick(minigameSettings, function(success)
                -- Similar implementation as above
                if success then
                    -- Start progress bar
                    startProgressBar('Emptying Register...', 20000, "veh@break_in@0h@p_m_one@", "low_force_entry_ds", 16, nil, function(success)
                        if success then
                            isRobbing = false
                            TriggerServerEvent('kingz-storerobbery:server:registerRobbed', storeId, registerId)
                            TriggerServerEvent('kingz-storerobbery:server:giveRegisterReward', storeId)
                            
                            -- Alert police
                            alertPolice(register.coords, "register")
                            
                            -- Add XP if using skill system
                            if Config.UseSkillSystem then
                                TriggerServerEvent('kingz-skills:server:AddSkillXP', Config.Skills.Robbery.Name, Config.Skills.Robbery.XPSuccess)
                            end
                        else
                            isRobbing = false
                            showNotification('Cancelled', 'You cancelled the robbery', 'error')
                        end
                    end)
                else
                    isRobbing = false
                    showNotification('Failed', 'Failed to crack the register', 'error')
                    
                    -- Add small XP for trying
                    if Config.UseSkillSystem then
                        TriggerServerEvent('kingz-skills:server:AddSkillXP', Config.Skills.Robbery.Name, Config.Skills.Robbery.XPFail)
                    end
                    
                    -- Alert police
                    alertPolice(register.coords, "register")
                end
            end)
        end
    end)
end

-- Function to rob safe
function robSafe(storeId)
    local store = Config.Stores[storeId]
    local safe = store.safe
    
    if safe.robbed then
        showNotification('Safe Empty', 'This safe has already been emptied', 'error')
        return
    end
    
    -- Check for required item if it's a liquor store
    if store.type == "liquor" and safe.requiredItem then
        if not hasRequiredItem(safe.requiredItem) then
            showNotification('Missing Item', 'You need a ' .. safe.requiredItem .. ' to open this safe', 'error')
            return
        end
    end
    
    -- Check if store is open
    if not exports['kingz-storerobbery']:IsStoreOpen(storeId) then
        -- Check for security guards
        local guardNearby = exports['kingz-storerobbery']:IsGuardNearby(storeId, 10.0)
        if guardNearby then
            showNotification('Security Alert', 'Security guards are patrolling the area', 'error')
            return
        end
    end
    
    -- Check for police
    QBCore.Functions.TriggerCallback('kingz-storerobbery:server:getPoliceCount', function(cops)
        if cops < Config.RequiredPolice then
            showNotification('Not Enough Police', 'There are not enough police on duty', 'error')
            return
        end
        
        isRobbing = true
        currentStore = storeId
        
        -- Choose minigame based on store type
        local minigameType = store.type == "liquor" and Config.Minigames.LiquorSafe or Config.Minigames.Safe
        local minigameSettings = adjustDifficulty(minigameType, "Hacking")
        
        -- Check if player has intel about safe combination
        local hasSafeIntel = exports['kingz-storerobbery']:HasIntel("safe_combination", storeId)
        if hasSafeIntel then
            showNotification('Intel Used', 'You use the partial combination you found', 'success')
            minigameSettings.difficulty = "easy"
        end
        
        if minigameType.Type == "memorygame" then
            exports['kingz-minigames']:MemoryGame(minigameSettings, function(success)
                                if success then
                    -- Start progress bar
                    startProgressBar('Cracking Safe...', 25000, "anim@heists@ornate_bank@grab_cash", "grab", 16, nil, function(success)
                        if success then
                            isRobbing = false
                            TriggerServerEvent('kingz-storerobbery:server:safeRobbed', storeId)
                            
                            if store.type == "liquor" then
                                TriggerServerEvent('kingz-storerobbery:server:giveLiquorSafeReward', storeId)
                            else
                                TriggerServerEvent('kingz-storerobbery:server:giveSafeReward', storeId)
                            end
                            
                            -- Alert police
                            alertPolice(safe.coords, store.type == "liquor" and "liquor" or "safe")
                            
                            -- Add XP if using skill system
                            if Config.UseSkillSystem then
                                TriggerServerEvent('kingz-skills:server:AddSkillXP', Config.Skills.Hacking.Name, Config.Skills.Hacking.XPSuccess)
                            end
                        else
                            isRobbing = false
                            showNotification('Cancelled', 'You cancelled the safe cracking', 'error')
                        end
                    end)
                else
                    isRobbing = false
                    showNotification('Failed', 'Failed to crack the safe', 'error')
                    
                    -- Add small XP for trying
                    if Config.UseSkillSystem then
                        TriggerServerEvent('kingz-skills:server:AddSkillXP', Config.Skills.Hacking.Name, Config.Skills.Hacking.XPFail)
                    end
                    
                    -- Alert police
                    alertPolice(safe.coords, store.type == "liquor" and "liquor" or "safe")
                end
            end)
        elseif minigameType.Type == "wirecut" then
            exports['kingz-minigames']:WireCut(minigameSettings, function(success)
                -- Similar implementation as above
                if success then
                    -- Start progress bar
                    startProgressBar('Cracking Safe...', 25000, "anim@heists@ornate_bank@grab_cash", "grab", 16, nil, function(success)
                        if success then
                            isRobbing = false
                            TriggerServerEvent('kingz-storerobbery:server:safeRobbed', storeId)
                            
                            if store.type == "liquor" then
                                TriggerServerEvent('kingz-storerobbery:server:giveLiquorSafeReward', storeId)
                            else
                                TriggerServerEvent('kingz-storerobbery:server:giveSafeReward', storeId)
                            end
                            
                            -- Alert police
                            alertPolice(safe.coords, store.type == "liquor" and "liquor" or "safe")
                            
                            -- Add XP if using skill system
                            if Config.UseSkillSystem then
                                TriggerServerEvent('kingz-skills:server:AddSkillXP', Config.Skills.Hacking.Name, Config.Skills.Hacking.XPSuccess)
                            end
                        else
                            isRobbing = false
                            showNotification('Cancelled', 'You cancelled the safe cracking', 'error')
                        end
                    end)
                else
                    isRobbing = false
                    showNotification('Failed', 'Failed to crack the safe', 'error')
                    
                    -- Add small XP for trying
                    if Config.UseSkillSystem then
                        TriggerServerEvent('kingz-skills:server:AddSkillXP', Config.Skills.Hacking.Name, Config.Skills.Hacking.XPFail)
                    end
                    
                    -- Alert police
                    alertPolice(safe.coords, store.type == "liquor" and "liquor" or "safe")
                end
            end)
        elseif minigameType.Type == "safehack" then
            exports['kingz-minigames']:SafeHack(minigameSettings, function(success)
                -- Similar implementation as above
                if success then
                    -- Start progress bar
                    startProgressBar('Cracking Safe...', 25000, "anim@heists@ornate_bank@grab_cash", "grab", 16, nil, function(success)
                        if success then
                            isRobbing = false
                            TriggerServerEvent('kingz-storerobbery:server:safeRobbed', storeId)
                            
                            if store.type == "liquor" then
                                TriggerServerEvent('kingz-storerobbery:server:giveLiquorSafeReward', storeId)
                            else
                                TriggerServerEvent('kingz-storerobbery:server:giveSafeReward', storeId)
                            end
                            
                            -- Alert police
                            alertPolice(safe.coords, store.type == "liquor" and "liquor" or "safe")
                            
                            -- Add XP if using skill system
                            if Config.UseSkillSystem then
                                TriggerServerEvent('kingz-skills:server:AddSkillXP', Config.Skills.Hacking.Name, Config.Skills.Hacking.XPSuccess)
                            end
                        else
                            isRobbing = false
                            showNotification('Cancelled', 'You cancelled the safe cracking', 'error')
                        end
                    end)
                else
                    isRobbing = false
                    showNotification('Failed', 'Failed to crack the safe', 'error')
                    
                    -- Add small XP for trying
                    if Config.UseSkillSystem then
                        TriggerServerEvent('kingz-skills:server:AddSkillXP', Config.Skills.Hacking.Name, Config.Skills.Hacking.XPFail)
                    end
                    
                    -- Alert police
                    alertPolice(safe.coords, store.type == "liquor" and "liquor" or "safe")
                end
            end)
        end
    end)
end

-- Function to rob owner stash
function robOwnerStash(storeId)
    local store = Config.Stores[storeId]
    local stash = store.ownerStash
    
    -- Check if player has intel about stash location
    if stash.hidden and not exports['kingz-storerobbery']:HasIntel("stash_location", storeId) then
        showNotification('Hidden Stash', 'You need to find intel about hidden stashes first', 'error')
        return
    end
    
    -- Check if store is open
    if not exports['kingz-storerobbery']:IsStoreOpen(storeId) then
        -- Check for security guards
        local guardNearby = exports['kingz-storerobbery']:IsGuardNearby(storeId, 10.0)
        if guardNearby then
            showNotification('Security Alert', 'Security guards are patrolling the area', 'error')
            return
        end
    end
    
    -- Check for police
    QBCore.Functions.TriggerCallback('kingz-storerobbery:server:getPoliceCount', function(cops)
        if cops < Config.RequiredPolice then
            showNotification('Not Enough Police', 'There are not enough police on duty', 'error')
            return
        end
        
        isRobbing = true
        currentStore = storeId
        
        -- Start progress bar
        startProgressBar('Searching Hidden Stash...', 15000, "anim@gangops@facility@servers@bodysearch@", "player_search", 16, nil, function(success)
            if success then
                isRobbing = false
                TriggerServerEvent('kingz-storerobbery:server:giveOwnerStashReward', storeId)
                
                -- Alert police
                alertPolice(stash.coords, "safe")
                
                -- Add XP if using skill system
                if Config.UseSkillSystem then
                    TriggerServerEvent('kingz-skills:server:AddSkillXP', Config.Skills.Robbery.Name, Config.Skills.Robbery.XPSuccess * 2) -- Double XP for finding stash
                end
            else
                isRobbing = false
                showNotification('Cancelled', 'You cancelled the search', 'error')
            end
        end)
    end)
end

-- Function to lockpick backdoor
function lockpickBackdoor(storeId)
    local store = Config.Stores[storeId]
    local backdoor = store.backdoor
    
    if not QBCore.Functions.HasItem("lockpick") then
        showNotification('Missing Item', 'You need a lockpick', 'error')
        return
    end
    
    -- Check if store is open
    if exports['kingz-storerobbery']:IsStoreOpen(storeId) then
        showNotification('Store Open', 'The store is open, try the front door', 'error')
        return
    end
    
    -- Check for security guards
    local guardNearby = exports['kingz-storerobbery']:IsGuardNearby(storeId, 10.0)
    if guardNearby then
        showNotification('Security Alert', 'Security guards are patrolling the area', 'error')
        return
    end
    
    isRobbing = true
    
    -- Start minigame
    local minigameSettings = adjustDifficulty(Config.Minigames.BackDoor, "Lockpicking")
    
    exports['kingz-minigames']:Lockpick(minigameSettings, function(success)
        if success then
            showNotification('Success', 'You picked the lock!', 'success')
            
            -- Add XP if using skill system
            if Config.UseSkillSystem then
                TriggerServerEvent('kingz-skills:server:AddSkillXP', Config.Skills.Lockpicking.Name, Config.Skills.Lockpicking.XPSuccess)
            end
            
            -- Unlock the door (you would need to implement this based on your doorlock system)
            TriggerServerEvent('kingz-storerobbery:server:unlockBackdoor', storeId)
        else
            showNotification('Failed', 'Lockpicking failed', 'error')
            
            -- Add small XP for trying
            if Config.UseSkillSystem then
                TriggerServerEvent('kingz-skills:server:AddSkillXP', Config.Skills.Lockpicking.Name, Config.Skills.Lockpicking.XPFail)
            end
            
            -- Alert police
            alertPolice(backdoor.coords, "register")
        end
        
        isRobbing = false
    end)
end

-- Function to create targets based on selected system
function createTargets()
    -- Create targets for all stores
    for storeId, store in pairs(Config.Stores) do
        for registerId, register in ipairs(store.registers) do
            if Config.TargetSystem == "ox_target" then
                exports.ox_target:addBoxZone({
                    coords = register.coords,
                    size = vec3(0.6, 0.4, 0.4),
                    rotation = 0.0,
                    debug = Config.Debug,
                    options = {
                        {
                            name = "store_register_" .. storeId .. "_" .. registerId,
                            icon = "fas fa-cash-register",
                            label = "Rob Register",
                            distance = 1.5,
                            onSelect = function()
                                robRegister(storeId, registerId)
                            end,
                            canInteract = function()
                                return not isRobbing
                            end
                        }
                    }
                })
            else -- Default to qb-target
                exports['qb-target']:AddBoxZone(
                    "store_register_" .. storeId .. "_" .. registerId,
                    register.coords,
                    0.6, 0.4,
                    {
                        name = "store_register_" .. storeId .. "_" .. registerId,
                        heading = 0.0,
                        debugPoly = Config.Debug,
                        minZ = register.coords.z - 0.2,
                        maxZ = register.coords.z + 0.2,
                    },
                    {
                        options = {
                            {
                                icon = "fas fa-cash-register",
                                label = "Rob Register",
                                action = function()
                                    robRegister(storeId, registerId)
                                end,
                                canInteract = function()
                                    return not isRobbing
                                end
                            }
                        },
                        distance = 1.5
                    }
                )
            end
        end
        
        -- Create target for safe
        if Config.TargetSystem == "ox_target" then
            exports.ox_target:addBoxZone({
                coords = store.safe.coords,
                size = vec3(1.0, 1.0, 1.0),
                rotation = 0.0,
                debug = Config.Debug,
                options = {
                    {
                        name = "store_safe_" .. storeId,
                        icon = "fas fa-vault",
                        label = "Crack Safe",
                        distance = 1.5,
                        onSelect = function()
                            robSafe(storeId)
                        end,
                        canInteract = function()
                            return not isRobbing
                        end
                    }
                }
            })
        else -- Default to qb-target
            exports['qb-target']:AddBoxZone(
                "store_safe_" .. storeId,
                store.safe.coords,
                1.0, 1.0,
                {
                    name = "store_safe_" .. storeId,
                    heading = 0.0,
                    debugPoly = Config.Debug,
                    minZ = store.safe.coords.z - 0.5,
                    maxZ = store.safe.coords.z + 0.5,
                },
                {
                    options = {
                        {
                            icon = "fas fa-vault",
                            label = "Crack Safe",
                            action = function()
                                robSafe(storeId)
                            end,
                            canInteract = function()
                                return not isRobbing
                            end
                        }
                    },
                    distance = 1.5
                }
            )
        end
        
        -- Create target for backdoor
        if Config.TargetSystem == "ox_target" then
            exports.ox_target:addBoxZone({
                coords = store.backdoor.coords,
                size = vec3(1.0, 1.0, 1.0),
                rotation = store.backdoor.heading,
                debug = Config.Debug,
                options = {
                    {
                        name = "store_backdoor_" .. storeId,
                        icon = "fas fa-key",
                        label = "Lockpick Door",
                        distance = 1.5,
                        onSelect = function()
                            lockpickBackdoor(storeId)
                        end,
                        canInteract = function()
                            return not isRobbing and QBCore.Functions.HasItem("lockpick")
                        end
                    }
                }
            })
        else -- Default to qb-target
            exports['qb-target']:AddBoxZone(
                "store_backdoor_" .. storeId,
                store.backdoor.coords,
                1.0, 1.0,
                {
                    name = "store_backdoor_" .. storeId,
                    heading = store.backdoor.heading,
                    debugPoly = Config.Debug,
                    minZ = store.backdoor.coords.z - 0.5,
                    maxZ = store.backdoor.coords.z + 0.5,
                },
                {
                    options = {
                        {
                            icon = "fas fa-key",
                            label = "Lockpick Door",
                            action = function()
                                lockpickBackdoor(storeId)
                            end,
                            canInteract = function()
                                return not isRobbing and QBCore.Functions.HasItem("lockpick")
                            end
                        }
                    },
                    distance = 1.5
                }
            )
        end
        
        -- Create target for owner stash if it exists
        if store.ownerStash then
            if Config.TargetSystem == "ox_target" then
                exports.ox_target:addBoxZone({
                    coords = store.ownerStash.coords,
                    size = vec3(1.0, 1.0, 1.0),
                    rotation = 0.0,
                    debug = Config.Debug,
                    options = {
                        {
                            name = "store_stash_" .. storeId,
                            icon = "fas fa-box-open",
                            label = "Search Hidden Stash",
                            distance = 1.5,
                            onSelect = function()
                                robOwnerStash(storeId)
                            end,
                            canInteract = function()
                                -- Only show if player has intel or stash isn't hidden
                                return not isRobbing and (not store.ownerStash.hidden or exports['kingz-storerobbery']:HasIntel("stash_location", storeId))
                            end
                        }
                    }
                })
            else -- Default to qb-target
                exports['qb-target']:AddBoxZone(
                    "store_stash_" .. storeId,
                    store.ownerStash.coords,
                    1.0, 1.0,
                    {
                        name = "store_stash_" .. storeId,
                        heading = 0.0,
                        debugPoly = Config.Debug,
                        minZ = store.ownerStash.coords.z - 0.5,
                        maxZ = store.ownerStash.coords.z + 0.5,
                    },
                    {
                        options = {
                            {
                                icon = "fas fa-box-open",
                                label = "Search Hidden Stash",
                                action = function()
                                    robOwnerStash(storeId)
                                end,
                                canInteract = function()
                                    -- Only show if player has intel or stash isn't hidden
                                    return not isRobbing and (not store.ownerStash.hidden or exports['kingz-storerobbery']:HasIntel("stash_location", storeId))
                                end
                            }
                        },
                        distance = 1.5
                    }
                )
            end
        end
    end
end

-- Initialize the resource
CreateThread(function()
    -- Wait for resources to load
    Wait(2000)
    
    -- Create blips
    createStoreBlips()
    
    -- Create targets
    createTargets()
end)

-- Clean up on resource stop
AddEventHandler('onResourceStop', function(resourceName)
    if resourceName ~= GetCurrentResourceName() then return end
    
    -- Remove blips
    for _, blip in pairs(storeBlips) do
        RemoveBlip(blip)
    end
end)

-- Export functions
exports('IsRobbing', function() return isRobbing end)
