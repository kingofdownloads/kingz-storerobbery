-- kingz-storerobbery/client/time.lua
local currentHour = 0
local currentMinute = 0
local isNightTime = false

-- Function to check if a store is open
function isStoreOpen(storeId)
    local store = Config.Stores[storeId]
    
    if not store.openingHours then
        return true -- Always open if no hours specified
    end
    
    if store.openingHours.open == 0 and store.openingHours.close == 24 then
        return true -- 24/7 store
    end
    
    local gameHour = GetClockHours()
    
    if store.openingHours.open < store.openingHours.close then
        -- Normal opening hours (e.g., 8am to 8pm)
        return gameHour >= store.openingHours.open and gameHour < store.openingHours.close
    else
        -- Overnight hours (e.g., 10pm to 6am)
        return gameHour >= store.openingHours.open or gameHour < store.openingHours.close
    end
end

-- Function to get current time period
function getTimePeriod()
    local hour = GetClockHours()
    
    if hour >= 5 and hour < 12 then
        return "morning"
    elseif hour >= 12 and hour < 18 then
        return "afternoon"
    elseif hour >= 18 and hour < 22 then
        return "evening"
    else
        return "night"
    end
end

-- Function to adjust robbery difficulty based on time
function adjustDifficultyForTime(baseSettings)
    local timePeriod = getTimePeriod()
    local settings = json.decode(json.encode(baseSettings)) -- Deep copy
    
    if timePeriod == "night" then
        -- Harder at night but more rewarding
        if settings.difficulty == "easy" then
            settings.difficulty = "medium"
        elseif settings.difficulty == "medium" then
            settings.difficulty = "hard"
        end
        
        -- Increase reward multiplier
        settings.rewardMultiplier = (settings.rewardMultiplier or 1.0) * 1.5
    elseif timePeriod == "morning" then
        -- Easier in the morning but less rewarding
        if settings.difficulty == "hard" then
            settings.difficulty = "medium"
        elseif settings.difficulty == "medium" then
            settings.difficulty = "easy"
        end
        
        -- Decrease reward multiplier
        settings.rewardMultiplier = (settings.rewardMultiplier or 1.0) * 0.8
    end
    
    return settings
end

-- Update time variables
CreateThread(function()
    while true do
        currentHour = GetClockHours()
        currentMinute = GetClockMinutes()
        isNightTime = (currentHour >= 22 or currentHour < 6)
        
        Wait(60000) -- Update every minute
    end
end)

-- Export functions
exports('IsStoreOpen', isStoreOpen)
exports('GetTimePeriod', getTimePeriod)
exports('AdjustDifficultyForTime', adjustDifficultyForTime)
