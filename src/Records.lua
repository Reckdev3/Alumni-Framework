-- Require on server only. One namespace per course version.
return function(course)
    local store = game:GetService("DataStoreService"):GetDataStore("AlumniTimes_"..course)
    return {
        load = function(userId)
            return pcall(function() return store:GetAsync(tostring(userId)) end)
        end,
        save = function(userId, seconds)
            assert(seconds > 0 and seconds < math.huge)
            return pcall(function()
                return store:UpdateAsync(tostring(userId), function(old)
                    return math.min(old or seconds, seconds)
                end)
            end)
        end
    }
end
