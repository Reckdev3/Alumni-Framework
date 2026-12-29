local Movement = {}
Movement.actions = {
    Dash = {speed=76, duration=0.16, delay=1.4, cost=20},
    Slide = {speed=45, duration=0.8, delay=2.5, cost=12}
}

function Movement.push(root, direction, speed, duration)
    local attachment = Instance.new("Attachment")
    attachment.Parent = root
    local drive = Instance.new("LinearVelocity")
    drive.Attachment0 = attachment
    drive.VectorVelocity = direction * speed
    drive.MaxForce = root.AssemblyMass * 1200
    drive.Parent = root
    local debris = game:GetService("Debris")
    debris:AddItem(drive, duration)
    debris:AddItem(attachment, duration)
end

function Movement.use(core, state, name, humanoid, root, now)
    local action = Movement.actions[name]
    if not action or now < (state.busy or 0) then return false end
    if name == "Slide" and humanoid.FloorMaterial == Enum.Material.Air then return false end
    local look = root.CFrame.LookVector
    local flat = Vector3.new(look.X, 0, look.Z)
    if flat.Magnitude < 0.01 then return false end
    if not core.spend(state, name, now, action.delay, action.cost) then return false end
    state.busy = now + action.duration
    Movement.push(root, flat.Unit, action.speed, action.duration)
    return true
end
return Movement
