local Rounds = {}
-- Snapshot a FIFO queue. Remaining players retain their order.
function Rounds.take(queue, minimum, maximum)
    assert(minimum > 0 and maximum >= minimum)
    local group = {}
    if #queue >= minimum then
        for i=1,math.min(#queue, maximum) do group[i] = table.remove(queue,1) end
    end
    return group
end
function Rounds.results(races)
    local rows = {}
    for player, race in pairs(races) do
        if race.time then table.insert(rows, {name=player.Name, time=race.time}) end
    end
    table.sort(rows, function(a,b) return a.time < b.time end)
    return rows
end
return Rounds
