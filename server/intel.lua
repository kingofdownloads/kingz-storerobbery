-- kingz-storerobbery/server/intel.lua
local PlayerIntel = {}

-- Function to save player intel
RegisterNetEvent('kingz-storerobbery:server:saveIntel', function(intelType, targetStore, data)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    
    if not Player then return end
    
    local citizenid = Player.PlayerData.citizenid
    
    if not PlayerIntel[citizenid] then
        PlayerIntel[citizenid] = {}
    end
    
    if not PlayerIntel[citizenid][intelType] then
        PlayerIntel[citizenid][intelType] = {}
    end
    
    PlayerIntel[citizenid][intelType][targetStore] = data or true
end)

-- Function to load player intel
RegisterNetEvent('kingz-storerobbery:server:requestIntel', function()
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    
    if not Player then return end
    
    local citizenid = Player.PlayerData.citizenid
    
    if PlayerIntel[citizenid] then
        TriggerClientEvent('kingz-storerobbery:client:loadIntel', src, PlayerIntel[citizenid])
    else
        TriggerClientEvent('kingz-storerobbery:client:loadIntel', src, {})
    end
end)

-- Function to get player intel (for other resources)
function getPlayerIntel(citizenid)
    return PlayerIntel[citizenid] or {}
end

-- Export functions
exports('GetPlayerIntel', getPlayerIntel)

-- Command to view player intel (admin only)
RegisterCommand('playerintel', function(source, args)
    local src = source
    if src > 0 then
        local Player = QBCore.Functions.GetPlayer(src)
        if Player.PlayerData.job.name == "admin" then
            if not args[1] then
                if Config.NotificationSystem == "ox_lib" then
                    TriggerClientEvent('ox_lib:notify', src, {
                        title = 'Missing Argument',
                        description = 'Please specify a player ID',
                        type = 'error'
                    })
                else
                    TriggerClientEvent('QBCore:Notify', src, 'Please specify a player ID', 'error')
                end
                return
            end
            
            local targetId = tonumber(args[1])
            local TargetPlayer = QBCore.Functions.GetPlayer(targetId)
            
            if not TargetPlayer then
                if Config.NotificationSystem == "ox_lib" then
                    TriggerClientEvent('ox_lib:notify', src, {
                        title = 'Player Not Found',
                        description = 'Player with ID ' .. targetId .. ' not found',
                        type = 'error'
                    })
                else
                    TriggerClientEvent('QBCore:Notify', src, 'Player with ID ' .. targetId .. ' not found', 'error')
                end
                return
            end
            
            local citizenid = TargetPlayer.PlayerData.citizenid
            local intel = PlayerIntel[citizenid] or {}
            
            local intelCount = 0
            for _, stores in pairs(intel) do
                for _ in pairs(stores) do
                    intelCount = intelCount + 1
                end
            end
            
            if Config.NotificationSystem == "ox_lib" then
                TriggerClientEvent('ox_lib:notify', src, {
                    title = 'Player Intel',
                    description = 'Player has ' .. intelCount .. ' pieces of intel',
                    type = 'inform'
                })
            else
                TriggerClientEvent('QBCore:Notify', src, 'Player has ' .. intelCount .. ' pieces of intel', 'primary')
            end
            
            -- Send detailed intel to admin
            local intelDetails = {}
            for intelType, stores in pairs(intel) do
                for storeId, data in pairs(stores) do
                    local storeName = Config.Stores[storeId] and Config.Stores[storeId].label or "Unknown Store"
                    table.insert(intelDetails, {
                        type = intelType,
                        store = storeName,
                        data = data
                    })
                end
            end
            
            TriggerClientEvent('kingz-storerobbery:client:showIntelDetails', src, intelDetails)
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
    end
end, true)

-- Command to clear player intel (admin only)
RegisterCommand('clearintel', function(source, args)
    local src = source
    if src > 0 then
        local Player = QBCore.Functions.GetPlayer(src)
        if Player.PlayerData.job.name == "admin" then
            if not args[1] then
                if Config.NotificationSystem == "ox_lib" then
                    TriggerClientEvent('ox_lib:notify', src, {
                        title = 'Missing Argument',
                        description = 'Please specify a player ID',
                        type = 'error'
                    })
                else
                    TriggerClientEvent('QBCore:Notify', src, 'Please specify a player ID', 'error')
                end
                return
            end
            
            local targetId = tonumber(args[1])
            local TargetPlayer = QBCore.Functions.GetPlayer(targetId)
            
            if not TargetPlayer then
                if Config.NotificationSystem == "ox_lib" then
                    TriggerClientEvent('ox_lib:notify', src, {
                        title = 'Player Not Found',
                        description = 'Player with ID ' .. targetId .. ' not found',
                        type = 'error'
                    })
                else
                    TriggerClientEvent('QBCore:Notify', src, 'Player with ID ' .. targetId .. ' not found', 'error')
                end
                return
            end
            
            local citizenid = TargetPlayer.PlayerData.citizenid
            PlayerIntel[citizenid] = {}
            
            TriggerClientEvent('kingz-storerobbery:client:loadIntel', targetId, {})
            
            if Config.NotificationSystem == "ox_lib" then
                TriggerClientEvent('ox_lib:notify', src, {
                    title = 'Intel Cleared',
                    description = 'Cleared all intel for player ' .. targetId,
                    type = 'success'
                })
                
                TriggerClientEvent('ox_lib:notify', targetId, {
                    title = 'Intel Cleared',
                    description = 'An admin has cleared your intel',
                    type = 'inform'
                })
            else
                TriggerClientEvent('QBCore:Notify', src, 'Cleared all intel for player ' .. targetId, 'success')
                TriggerClientEvent('QBCore:Notify', targetId, 'An admin has cleared your intel', 'primary')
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
    end
end, true)
