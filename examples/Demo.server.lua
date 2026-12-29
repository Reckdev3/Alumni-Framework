-- Empty baseplate demo. Insert the model under ReplicatedStorage first.
local Players = game:GetService("Players")
local folder = game.ReplicatedStorage:WaitForChild("AlumniKit")
local A = require(folder.Alumni)
local event = Instance.new("RemoteEvent")
event.Name = "Controls"
event.Parent = folder
local states, races, queue = {}, {}, {}
local clock = function() return workspace:GetServerTimeNow() end
local function block(name, position, size, color)
    local p = Instance.new("Part")
    p.Name, p.Anchored, p.Size = name, true, size
    p.Position, p.Color, p.Parent = position, color, workspace
    return p
end
block("Track", Vector3.new(0,4,-90), Vector3.new(52,2,226), Color3.fromRGB(38,47,69))
local hook = block("Anchor",Vector3.new(0,18,-75),Vector3.new(5,5,5), Color3.fromRGB(255,174,48))
hook:AddTag("AlumniAnchor")
for i=1,3 do
    local gate = block("Gate"..i,Vector3.new(0,17,-60*i),Vector3.new(52,24,3), Color3.fromRGB(35,232,198))
    gate.CanCollide, gate.CanQuery, gate.Transparency = false, false, 0.72
    gate.Touched:Connect(function(part)
        local player = Players:GetPlayerFromCharacter(part.Parent)
        local race = player and races[player]
        if not race or not A.Core.pass(race, i, clock()) then return end
        player:SetAttribute("Status", race.time and string.format("Finished in %.2fs",race.time) or "Gate "..i.." / 3")
    end)
end
local function join(player)
    if states[player] then return end
    states[player] = A.Core.runner(clock())
    table.insert(queue,player)
    player:SetAttribute("Status","Queued for next heat")
    player.CharacterAdded:Connect(function()
        local s = states[player]
        if s then s.sprint = false end
    end)
end
Players.PlayerAdded:Connect(join)
for _,p in ipairs(Players:GetPlayers()) do join(p) end
Players.PlayerRemoving:Connect(function(p)
    states[p], races[p] = nil,nil
    local index = table.find(queue,p)
    if index then table.remove(queue,index) end
end)
event.OnServerEvent:Connect(function(p, action, argument)
    local s, race, now = states[p], races[p], clock()
    if not s or not race or now < race.start or race.time then return end
    if action == "Sprint" then s.sprint = argument == true return end
    if now < (s.request or 0) then return end
    s.request = now + 0.08
    local char = p.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local h = char and char:FindFirstChildOfClass("Humanoid")
    if not root or not h or h.Health <= 0 then return end
    local accepted
    if action == "Grapple" then
        accepted = A.Abilities.grapple(A.Core,A.Movement,s,root,argument,now)
    elseif action == "Slide" or action == "Dash" then
        accepted = A.Movement.use(A.Core,s,action,h,root,now)
    end
    if accepted then event:FireClient(p,action) end
end)
task.spawn(function()
    while task.wait(0.1) do
        local now = clock()
        for p,s in pairs(states) do
            local race = races[p]
            local active = race and now >= race.start and not race.time
            local sprint = A.Core.tick(s,now,active and s.sprint)
            if s.energy == 0 then s.sprint = false end
            local h = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
            if h then h.WalkSpeed = race and now < race.start and 0 or (sprint and 28 or 16) end
            p:SetAttribute("Stamina", math.floor(s.energy))
        end
    end
end)
while task.wait(1) do
    local group = A.Rounds.take(queue,1,8)
    local start = clock()+3
    for index,p in ipairs(group) do
        local char = p.Character
        if char and char:FindFirstChild("HumanoidRootPart") then
            char:PivotTo(CFrame.new((index-4.5)*5,9,0))
            states[p] = A.Core.runner(clock())
            races[p] = A.Core.race(3,1,start)
            p:SetAttribute("StartTime",start)
            p:SetAttribute("Status","Run through the three green gates")
        else
            table.insert(queue,p)
        end
    end
    if next(races) then
        repeat
            task.wait(0.25)
            local running = false
            for _,race in pairs(races) do if not race.time then running = true end end
        until not running or clock() >= start+35
        local results = A.Rounds.results(races)
        local winner = results[1]
        for p in pairs(races) do
            p:SetAttribute("Status",winner and string.format("Winner  %s  %.2fs",winner.name,winner.time) or "Time up")
            table.insert(queue,p)
        end
        races = {}
        task.wait(4)
    end
end
