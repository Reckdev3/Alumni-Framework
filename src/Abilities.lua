local Abilities = {}
-- Only tagged, visible anchors within range are valid targets.
function Abilities.grapple(core, movement, state, root, target, now)
    if now < (state.busy or 0) or typeof(target) ~= "Instance"
        or not target:IsA("BasePart") or not target:IsDescendantOf(workspace)
        or not target:HasTag("AlumniAnchor") then return false end
    local delta = target.Position - root.Position
    if delta.Magnitude < 6 or delta.Magnitude > 85 then return false end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {root.Parent}
    local hit = workspace:Raycast(root.Position, delta, params)
    if not hit or hit.Instance ~= target then return false end
    if not core.spend(state, "Grapple", now, 5, 30) then return false end
    local duration = math.min(0.65, (delta.Magnitude - 4) / 90)
    state.busy = now + duration
    movement.push(root, delta.Unit, 90, duration)
    return true
end
return Abilities
