-- kingz-storerobbery/client/intel.lua
local playerIntel = {}

-- Function to add intel to player's knowledge
function addIntel(intelType, targetStore, data)
    if not playerIntel[intelType] then
        playerIntel[intelType] = {}
    end
    
    playerIntel[intelType][targetStore] = data or true
    
    -- Notify player
    showNotification('Intel Found', "You found some intel about " .. Config.Stores[targetStore].label, 'success')
    
    -- Save intel to server
    TriggerServerEvent('kingz-storerobbery:server:saveIntel', intelType, targetStore, data)
end

-- Function to check if player has intel
function hasIntel(intelType, targetStore)
    return playerIntel[intelType] and playerIntel[intelType][targetStore] or false
end

-- Function to process found intel
function processIntel(intelType, targetStore)
    if intelType == "security_info" then
        -- Reveal security level of target store
        local securityLevel = Config.Stores[targetStore].securityLevel
        addIntel("security_info", targetStore, securityLevel)
        
        showNotification('Security Intel', "Security Level: " .. securityLevel, 'info')
    elseif intelType == "stash_location" then
        -- Reveal hidden stash in target store
        addIntel("stash_location", targetStore, true)
        
        -- Add blip for stash location
        local stashCoords = Config.Stores[targetStore].ownerStash.coords
        local stashBlip = AddBlipForCoord(stashCoords.x, stashCoords.y, stashCoords.z)
        SetBlipSprite(stashBlip, 587)
        SetBlipColour(stashBlip, 5)
        SetBlipScale(stashBlip, 0.7)
        SetBlipAsShortRange(stashBlip, true)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString("Hidden Stash")
        EndTextCommandSetBlipName(stashBlip)
        
        showNotification('Stash Location', "You found the location of a hidden stash", 'info')
        
        -- Remove blip after 5 minutes
        SetTimeout(300000, function()
            RemoveBlip(stashBlip)
        end)
    elseif intelType == "safe_combination" then
        -- Get partial safe combination
        local combination = {}
        for i = 1, 2 do
            combination[i] = math.random(0, 9)
        end
        
        addIntel("safe_combination", targetStore, combination)
        
        showNotification('Safe Combination', "You found part of a safe combination: " .. combination[1] .. "-" .. combination[2] .. "-??", 'info')
    end
end

-- Load player intel from server
RegisterNetEvent('kingz-storerobbery:client:loadIntel', function(intel)
    playerIntel = intel
end)

-- Request intel when player spawns
RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()
    TriggerServerEvent('kingz-storerobbery:server:requestIntel')
end)

-- Create a command to view intel (for debugging)
if Config.Debug then
    RegisterCommand('viewintel', function()
        local intelCount = 0
        local intelInfo = "Your Intel:\n"
        
        for intelType, stores in pairs(playerIntel) do
            for storeId, data in pairs(stores) do
                local store = Config.Stores[storeId]
                if store then
                    intelCount = intelCount + 1
                    local intelDesc = "Unknown"
                    
                    if intelType == "security_info" then
                        intelDesc = "Security Level: " .. tostring(data)
                    elseif intelType == "stash_location" then
                        intelDesc = "Hidden Stash Location"
                    elseif intelType == "safe_combination" then
                        if type(data) == "table" then
                            intelDesc = "Partial Combination: " .. table.concat(data, "-") .. "-??"
                        else
                            intelDesc = "Partial Combination"
                        end
                    end
                    
                    intelInfo = intelInfo .. store.label .. ": " .. intelDesc .. "\n"
                end
            end
        end
        
        if intelCount == 0 then
            intelInfo = "You haven't found any intel yet."
        end
        
        showNotification('Your Intel', intelInfo, 'info')
    end, false)
end

-- Event to show intel details to admin
RegisterNetEvent('kingz-storerobbery:client:showIntelDetails', function(intelDetails)
    local intelInfo = "Player Intel Details:\n"
    
    for _, intel in ipairs(intelDetails) do
        local description = "Unknown"
        
        if intel.type == "security_info" then
            description = "Security Level: " .. tostring(intel.data)
        elseif intel.type == "stash_location" then
            description = "Hidden Stash Location"
        elseif intel.type == "safe_combination" then
            if type(intel.data) == "table" then
                description = "Partial Combination: " .. table.concat(intel.data, "-") .. "-??"
            else
                description = "Partial Combination"
            end
        end
        
        intelInfo = intelInfo .. intel.store .. ": " .. description .. "\n"
    end
    
    showNotification('Player Intel', intelInfo, 'info')
end)

-- Export functions
exports('AddIntel', addIntel)
exports('HasIntel', hasIntel)
exports('ProcessIntel', processIntel)
