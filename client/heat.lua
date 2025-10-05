-- kingz-storerobbery/client/heat.lua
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

-- Function to get current heat level in an area
function getHeatLevel(area)
    return AreaHeat[area] or 0
end

-- Function to adjust police response based on heat
function adjustPoliceResponseForHeat(area)
    local heat = getHeatLevel(area)
    local response = {
        responseTime = 0,
        units = 0,
        backup = false
    }
    
    if heat > 75 then
        -- Maximum police response
        response.responseTime = 10000 -- 10 seconds
        response.units = 4
        response.backup = true
    elseif heat > 50 then
        -- Increased police response
        response.responseTime = 20000 -- 20 seconds
        response.units = 3
        response.backup = math.random(100) > 50
    elseif heat > 25 then
        -- Standard police response
        response.responseTime = 30000 -- 30 seconds
        response.units = 2
        response.backup = false
    else
        -- Minimal police response
        response.responseTime = 45000 -- 45 seconds
        response.units = 1
        response.backup = false
    end
    
    return response
end

-- Register to receive heat updates from server
RegisterNetEvent('kingz-storerobbery:client:updateHeat', function(heatData)
    AreaHeat = heatData
end)

-- Create a context menu to check area heat (for debugging)
if Config.Debug then
    RegisterCommand('checkheat', function()
        local playerCoords = GetEntityCoords(PlayerPedId())
        local area = getAreaFromCoords(playerCoords)
        local heat = getHeatLevel(area)
        
        lib.notify({
            title = 'Area Heat Level',
            description = 'Current heat in ' .. area .. ': ' .. heat .. '%',
            type = 'info',
            icon = 'temperature-high'
        })
    end, false)
end

-- Export functions
exports('GetHeatLevel', getHeatLevel)
exports('AdjustPoliceResponseForHeat', adjustPoliceResponseForHeat)
exports('GetAreaFromCoords', getAreaFromCoords)
