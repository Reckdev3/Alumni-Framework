-- Engine-independent state for server-owned sessions. All times in seconds.
local Core = {}

function Core.runner(now)
    return {energy = 100, updated = now, ready = {}}
end

function Core.tick(r, now, sprint)
    local elapsed = math.max(0, now - r.updated)
    r.updated = now
    r.energy = math.max(0, math.min(100, r.energy + elapsed * (sprint and -16 or 10)))
    return sprint and r.energy > 0
end

function Core.spend(r, name, now, delay, cost)
    if now < (r.ready[name] or 0) or r.energy < cost then return false end
    r.ready[name] = now + delay
    r.energy = r.energy - cost
    return true
end

function Core.race(gates, laps, start)
    assert(gates >= 2 and laps >= 1)
    return {gates=gates, laps=laps, start=start, nextGate=1, lap=1}
end

function Core.pass(r, gate, now)
    if r.time or now < r.start or gate ~= r.nextGate then return false end
    r.nextGate = gate + 1
    if gate == r.gates then
        if r.lap == r.laps then
            r.time = now - r.start
        else
            r.lap = r.lap + 1
            r.nextGate = 1
        end
    end
    return true
end

return Core
