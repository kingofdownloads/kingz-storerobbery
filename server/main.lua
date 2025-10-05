-- kingz-storerobbery/server/main.lua
local QBCore = exports['qb-core']:GetCoreObject()

-- Cooldown timers
local StoreCooldowns = {}
local RegisterCooldowns = {}
local SafeCooldowns = {}

-- Function to check if store is on cooldown
function isStoreOnCooldown(storeId)
    return StoreCooldowns[storeId] ~= nil
end

-- Function to check if register is on cooldown
function isRegisterOnCooldown(storeId, registerId)
    local key = storeId .. "_" .. registerId
    return RegisterCooldowns[key] ~= nil
end

-- Function to check if safe is on cooldown
function isSafeOnCooldown(storeId)
    return SafeCooldowns[storeId] ~= nil
end

-- Function to set store cooldown
function setStoreCooldown(storeId)
    StoreCooldowns[storeId] = true
    SetTimeout(Config.StoreCooldown * 1000, function()
        StoreCooldowns[storeId] = nil
    end)
end

-- Function to set register cooldown
function setRegisterCooldown(storeId, registerId)
    local key = storeId .. "_" .. registerId
    RegisterCooldowns[key] = true
    Config.Stores[storeId].registers[registerId].robbed = true
    
    SetTimeout(Config.RegisterCooldown * 1000, function()
        RegisterCooldowns[key] = nil
        Config.Stores[storeId].registers[registerId].robbed = false
    end)
end

-- Function to set safe cooldown
function setSafeCooldown(storeId)
    SafeCooldowns[storeId] = true
    Config.Stores[storeId].safe.robbed = true
    
    SetTimeout(Config.SafeCooldown * 1000, function()
        SafeCooldowns[storeId] = nil
        Config.Stores[storeId].safe.robbed = false
    end)
end

-- Function to give register reward
function giveRegisterReward(source, storeId)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if not Player then return end
    
    -- Calculate money reward
    local moneyAmount = math.random(Config.Loot.Register.DirtyMoney.Min, Config.Loot.Register.DirtyMoney.Max)
    
    -- Apply skill bonus if enabled
    if Config.UseSkillSystem then
        local skillLevel = exports['kingz-skills']:GetSkillLevel(src, Config.Skills.Robbery.Name)
        moneyAmount = moneyAmount + (skillLevel * Config.Loot.Register.DirtyMoney.BonusPerLevel)
    end
    
    -- Give dirty money
    Player.Functions.AddItem('dirtymoney', moneyAmount)
    TriggerClientEvent('inventory:client:ItemBox', src, QBCore.Shared.Items['dirtymoney'], "add")
    
    -- Check for additional items
    for _, item in ipairs(Config.Loot.Register.Items) do
        if math.random(100) <= item.Chance then
            local amount = math.random(item.Amount.Min, item.Amount.Max)
            Player.Functions.AddItem(item.Name, amount)
            TriggerClientEvent('inventory:client:ItemBox', src, QBCore.Shared.Items[item.Name], "add")
        end
    end
    
    -- Notify player
    if Config.NotificationSystem == "ox_lib" then
        TriggerClientEvent('ox_lib:notify', src, {
            title = 'Register Looted',
            description = 'You got $' .. moneyAmount .. ' in dirty money',
            type = 'success'
        })
    else
        TriggerClientEvent('QBCore:Notify', src, 'You got $' .. moneyAmount .. ' in dirty money', 'success')
    end
end

-- Function to give safe reward
function giveSafeReward(source, storeId)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if not Player then return end
    
    -- Calculate money reward
    local moneyAmount = math.random(Config.Loot.Safe.DirtyMoney.Min, Config.Loot.Safe.DirtyMoney.Max)
    
    -- Apply skill bonus if enabled
    if Config.UseSkillSystem then
        local skillLevel = exports['kingz-skills']:GetSkillLevel(src, Config.Skills.Robbery.Name)
        moneyAmount = moneyAmount + (skillLevel * Config.Loot.Safe.DirtyMoney.BonusPerLevel)
    end
    
    -- Give dirty money
    Player.Functions.AddItem('dirtymoney', moneyAmount)
    TriggerClientEvent('inventory:client:ItemBox', src, QBCore.Shared.Items['dirtymoney'], "add")
    
    -- Check for additional items
    for _, item in ipairs(Config.Loot.Safe.Items) do
        if math.random(100) <= item.Chance then
            local amount = math.random(item.Amount.Min, item.Amount.Max)
            Player.Functions.AddItem(item.Name, amount)
            TriggerClientEvent('inventory:client:ItemBox', src, QBCore.Shared.Items[item.Name], "add")
        end
    end
    
    -- Notify player
    if Config.NotificationSystem == "ox_lib" then
        TriggerClientEvent('ox_lib:notify', src, {
            title = 'Safe Cracked',
            description = 'You got $' .. moneyAmount .. ' in dirty money',
            type = 'success'
        })
    else
        TriggerClientEvent('QBCore:Notify', src, 'You got $' .. moneyAmount .. ' in dirty money', 'success')
    end
end

-- Function to give liquor safe reward
function giveLiquorSafeReward(source, storeId)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if not Player then return end
    
    -- Calculate money reward
    local moneyAmount = math.random(Config.Loot.LiquorSafe.DirtyMoney.Min, Config.Loot.LiquorSafe.DirtyMoney.Max)
    
    -- Apply skill bonus if enabled
    if Config.UseSkillSystem then
        local skillLevel = exports['kingz-skills']:GetSkillLevel(src, Config.Skills.Robbery.Name)
        moneyAmount = moneyAmount + (skillLevel * Config.Loot.LiquorSafe.DirtyMoney.BonusPerLevel)
    end
    
    -- Give dirty money
    Player.Functions.AddItem('dirtymoney', moneyAmount)
    TriggerClientEvent('inventory:client:ItemBox', src, QBCore.Shared.Items['dirtymoney'], "add")
    
    -- Check for additional items
    for _, item in ipairs(Config.Loot.LiquorSafe.Items) do
        if math.random(100) <= item.Chance then
            local amount = math.random(item.Amount.Min, item.Amount.Max)
            Player.Functions.AddItem(item.Name, amount)
            TriggerClientEvent('inventory:client:ItemBox', src, QBCore.Shared.Items[item.Name], "add")
        end
    end
    
    -- Notify player
    if Config.NotificationSystem == "ox_lib" then
        TriggerClientEvent('ox_lib:notify', src, {
            title = 'Liquor Safe Cracked',
            description = 'You got $' .. moneyAmount .. ' in dirty money',
            type = 'success'
        })
    else
        TriggerClientEvent('QBCore:Notify', src, 'You got $' .. moneyAmount .. ' in dirty money', 'success')
    end
end

-- Function to give owner stash reward
function giveOwnerStashReward(source, storeId)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if not Player then return end
    
    -- Calculate money reward
    local moneyAmount = math.random(Config.Loot.OwnerStash.DirtyMoney.Min, Config.Loot.OwnerStash.DirtyMoney.Max)
    
    -- Apply skill bonus if enabled
    if Config.UseSkillSystem then
        local skillLevel = exports['kingz-skills']:GetSkillLevel(src, Config.Skills.Robbery.Name)
        moneyAmount = moneyAmount + (skillLevel * Config.Loot.OwnerStash.DirtyMoney.BonusPerLevel)
    end
    
    -- Give dirty money
    Player.Functions.AddItem('dirtymoney', moneyAmount)
    TriggerClientEvent('inventory:client:ItemBox', src, QBCore.Shared.Items['dirtymoney'], "add")
    
    -- Check for additional items
    for _, item in ipairs(Config.Loot.OwnerStash.Items) do
        if math.random(100) <= item.Chance then
            local amount = math.random(item.Amount.Min, item.Amount.Max)
            Player.Functions.AddItem(item.Name, amount)
            TriggerClientEvent('inventory:client:ItemBox', src, QBCore.Shared.Items[item.Name], "add")
        end
    end
    
    -- Notify player
    if Config.NotificationSystem == "ox_lib" then
        TriggerClientEvent('ox_lib:notify', src, {
            title = 'Hidden Stash Found',
            description = 'You got $' .. moneyAmount .. ' in dirty money',
            type = 'success'
        })
    else
        TriggerClientEvent('QBCore:Notify', src, 'You got $' .. moneyAmount .. ' in dirty money', 'success')
    end
end

-- Callback to get police count
QBCore.Functions.CreateCallback('kingz-storerobbery:server:getPoliceCount', function(source, cb)
    local cops = 0
    for _, v in pairs(QBCore.Functions.GetQBPlayers()) do
        if v.PlayerData.job.name == "police" and v.PlayerData.job.onduty then
            cops = cops + 1
        end
    end
    cb(cops)
end)

-- Register events
RegisterNetEvent('kingz-storerobbery:server:registerRobbed', function(storeId, registerId)
    local src = source
    
    if isRegisterOnCooldown(storeId, registerId) then
        if Config.NotificationSystem == "ox_lib" then
            TriggerClientEvent('ox_lib:notify', src, {
                title = 'Register Empty',
                description = 'This register was recently robbed',
                type = 'error'
            })
        else
            TriggerClientEvent('QBCore:Notify', src, 'This register was recently robbed', 'error')
        end
        return
    end
    
    setRegisterCooldown(storeId, registerId)
end)

RegisterNetEvent('kingz-storerobbery:server:safeRobbed', function(storeId)
    local src = source
    
    if isSafeOnCooldown(storeId) then
        if Config.NotificationSystem == "ox_lib" then
            TriggerClientEvent('ox_lib:notify', src, {
                title = 'Safe Empty',
                description = 'This safe was recently robbed',
                type = 'error'
            })
        else
            TriggerClientEvent('QBCore:Notify', src, 'This safe was recently robbed', 'error')
        end
        return
    end
    
    setSafeCooldown(storeId)
    setStoreCooldown(storeId) -- Set the entire store on cooldown
end)

RegisterNetEvent('kingz-storerobbery:server:giveRegisterReward', function(storeId)
    local src = source
    giveRegisterReward(src, storeId)
end)

RegisterNetEvent('kingz-storerobbery:server:giveSafeReward', function(storeId)
    local src = source
    giveSafeReward(src, storeId)
end)

RegisterNetEvent('kingz-storerobbery:server:giveLiquorSafeReward', function(storeId)
    local src = source
    giveLiquorSafeReward(src, storeId)
end)

RegisterNetEvent('kingz-storerobbery:server:giveOwnerStashReward', function(storeId)
    local src = source
    giveOwnerStashReward(src, storeId)
end)

RegisterNetEvent('kingz-storerobbery:server:unlockBackdoor', function(storeId)
    local src = source
    
    -- Handle door lock based on selected system
    if Config.DoorLockSystem == "ox_doorlock" then
        -- Try to use ox_doorlock if available
        local doorId = storeId .. '_backdoor'
        local success = pcall(function()
            exports.ox_doorlock:setDoorState(doorId, false)
        end)
        
        -- Fallback to qb-doorlock if ox_doorlock fails
        if not success then
            TriggerEvent('qb-doorlock:server:updateState', doorId, false, false, false, true)
        end
    else
        -- Default to qb-doorlock
        local doorId = storeId .. '_backdoor'
        TriggerEvent('qb-doorlock:server:updateState', doorId, false, false, false, true)
    end
    
    -- Notify player
    if Config.NotificationSystem == "ox_lib" then
        TriggerClientEvent('ox_lib:notify', src, {
            title = 'Door Unlocked',
            description = 'You unlocked the backdoor',
            type = 'success'
        })
    else
        TriggerClientEvent('QBCore:Notify', src, 'You unlocked the backdoor', 'success')
    end
end)

RegisterNetEvent('kingz-storerobbery:server:alertPolice', function(coords, type)
    -- This function is called when security guards detect the player
    -- or when a silent alarm is triggered
    
    -- Get all police officers
    local players = QBCore.Functions.GetQBPlayers()
    for _, v in pairs(players) do
        if v.PlayerData.job.name == "police" and v.PlayerData.job.onduty then
            -- Send alert to police
            if type == "security_alarm" then
                if Config.NotificationSystem == "ox_lib" then
                    TriggerClientEvent('ox_lib:notify', v.PlayerData.source, {
                                                title = 'Security Alarm',
                        description = 'Security alarm triggered at a store',
                        type = 'inform'
                    })
                else
                    TriggerClientEvent('QBCore:Notify', v.PlayerData.source, 'Security alarm triggered at a store', 'primary')
                end
            elseif type == "silent_alarm" then
                if Config.NotificationSystem == "ox_lib" then
                    TriggerClientEvent('ox_lib:notify', v.PlayerData.source, {
                        title = 'Silent Alarm',
                        description = 'Silent alarm triggered at a store',
                        type = 'inform'
                    })
                else
                    TriggerClientEvent('QBCore:Notify', v.PlayerData.source, 'Silent alarm triggered at a store', 'primary')
                end
            elseif type == "clerk_alarm" then
                if Config.NotificationSystem == "ox_lib" then
                    TriggerClientEvent('ox_lib:notify', v.PlayerData.source, {
                        title = 'Armed Robbery',
                        description = 'Store clerk reported an armed robbery',
                        type = 'inform'
                    })
                else
                    TriggerClientEvent('QBCore:Notify', v.PlayerData.source, 'Store clerk reported an armed robbery', 'primary')
                end
            end
            
            -- Add blip for police
            TriggerClientEvent('kingz-storerobbery:client:policeAlert', v.PlayerData.source, coords, type)
        end
    end
    
    -- Increase area heat
    local area = exports['kingz-storerobbery']:GetAreaFromCoords(coords)
    exports['kingz-storerobbery']:IncreaseHeat(coords, 10) -- Increase heat by 10
end)

-- Command to reset cooldowns (admin only)
QBCore.Commands.Add('resetstores', 'Reset all store cooldowns (Admin Only)', {}, false, function(source, args)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    
    if Player.PlayerData.job.name == "admin" or Player.PlayerData.job.name == "police" and Player.PlayerData.job.grade.level >= 4 then
        StoreCooldowns = {}
        RegisterCooldowns = {}
        SafeCooldowns = {}
        
        -- Reset all store states
        for storeId, store in pairs(Config.Stores) do
            for i, register in ipairs(store.registers) do
                Config.Stores[storeId].registers[i].robbed = false
            end
            Config.Stores[storeId].safe.robbed = false
        end
        
        if Config.NotificationSystem == "ox_lib" then
            TriggerClientEvent('ox_lib:notify', src, {
                title = 'Stores Reset',
                description = 'All store cooldowns have been reset',
                type = 'success'
            })
        else
            TriggerClientEvent('QBCore:Notify', src, 'All store cooldowns have been reset', 'success')
        end
    else
        if Config.NotificationSystem == "ox_lib" then
            TriggerClientEvent('ox_lib:notify', src, {
                title = 'Access Denied',
                description = 'You do not have permission to use this command',
                type = 'error'
            })
        else
            TriggerClientEvent('QBCore:Notify', src, 'You do not have permission to use this command', 'error')
        end
    end
end)
