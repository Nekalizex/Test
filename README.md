-- Агрессивный тайминг
local DUPE_DELAY = 0.015
local BATCH_SIZE = 10
local COOLDOWN = 0.2

local function aggroDupe()
    while running do
        extractEvent:FireServer("StarExtract")
        
        -- Спам коллекта без задержки в течение 150мс
        local start = tick()
        repeat
            for i = 1, BATCH_SIZE do
                collectEvent:FireServer("Stars")
            end
            task.wait()
        until tick() - start > 0.15
        
        starsDuped = starsDuped + (BATCH_SIZE * 3)
        task.wait(COOLDOWN)
    end
end
