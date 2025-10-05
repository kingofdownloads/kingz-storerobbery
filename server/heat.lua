-- kingz-storerobbery/server/heat.lua
local AreaHeat = {
    ["north"] = 0,
    ["south"] = 0,
    ["east"] = 0,
    ["west"] = 0,
    ["central"] = 0
}

-- Function to get area from coordinates
function getAreaFromCoords(coords)
    if coords.y > 0 then
        if coords.x > 0 then
            return "north"
        else
            return "west"
        end
    else
        if coords.x > 0 then
            return "east"
        else
            return "south"
        end
    end
    
    return "central" -- Default
end

-- Function to increase heat in an area
function increaseHeat(coords, amount)
    local area = getAreaFromCoords(coords)
    AreaHeat[area] = math.min(100, (AreaHeat[area] or 0) + amount)
    
    -- Broadcast updated heat to all clients
    TriggerClientEvent('kingz-storerobbery:client:updateHeat', -1, AreaHeat)
    
    -- Schedule heat reduction
    SetTimeout(Config.HeatDecayTime or 300000, function() -- 5 minutes default
        reduceHeat(area, Config.HeatDecayAmount or 10)
    end)
    
    return AreaHeat[area]
end

-- Function to reduce heat in an area
function reduceHeat(area, amount)
    AreaHeat[area] = math.max(0, (AreaHeat[area] or 0) - amount)
    
    -- Broadcast updated heat to all clients
    TriggerClientEvent('kingz-storerobbery:client:updateHeat', -1, AreaHeat)
    
    return AreaHeat[area]
end

-- Register server events
RegisterNetEvent('kingz-storerobbery:server:increaseHeat', function(coords, amount)
    increaseHeat(coords, amount)
end)

-- Export functions
exports('IncreaseHeat', increaseHeat)
exports('ReduceHeat', reduceHeat)
exports('GetAreaHeat', function() return AreaHeat end)
exports('GetAreaFromCoords', getAreaFromCoords)

-- Command to check heat levels (admin only)
RegisterCommand('heatlevels', function(source, args)
    local src = source
    if src > 0 then
        local Player = QBCore.Functions.GetPlayer(src)
        if Player.PlayerData.job.name == "admin" or Player.PlayerData.job.name == "police" and Player.PlayerData.job.grade.level >= 4 then
            local heatInfo = "Current Heat Levels:\n"
            for area, heat in pairs(AreaHeat) do
                heatInfo = heatInfo .. area .. ": " .. heat .. "%\n"
            end
            
            if Config.NotificationSystem == "ox_lib" then
                TriggerClientEvent('ox_lib:notify', src, {
                    title = 'Area Heat Levels',
                    description = heatInfo,
                    type = 'inform',
                    duration = 10000
                })
            else
                TriggerClientEvent('QBCore:Notify', src, heatInfo, 'primary', 10000)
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
    else
        -- If executed from server console
        print("Current Heat Levels:")
        for area, heat in pairs(AreaHeat) do
            print(area .. ": " .. heat .. "%")
        end
    end
end, true)

-- Command to reset heat levels (admin only)
RegisterCommand('resetheat', function(source, args)
    local src = source
    if src > 0 then
        local Player = QBCore.Functions.GetPlayer(src)
        if Player.PlayerData.job.name == "admin" or Player.PlayerData.job.name == "police" and Player.PlayerData.job.grade.level >= 4 then
            for area, _ in pairs(AreaHeat) do
                AreaHeat[area] = 0
            end
            
            TriggerClientEvent('kingz-storerobbery:client:updateHeat', -1, AreaHeat)
            
            if Config.NotificationSystem == "ox_lib" then
                TriggerClientEvent('ox_lib:notify', src, {
                    title = 'Heat Reset',
                    description = 'All area heat levels have been reset',
                    type = 'success'
                })
            else
                TriggerClientEvent('QBCore:Notify', src, 'All area heat levels have been reset', 'success')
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
    else
        -- If executed from server console
        for area, _ in pairs(AreaHeat) do
            AreaHeat[area] = 0
        end
        TriggerClientEvent('kingz-storerobbery:client:updateHeat', -1, AreaHeat)
        print("All area heat levels have been reset")
    end
end, true)
