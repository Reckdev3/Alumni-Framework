local Animation = {}
function Animation.bank(humanoid, ids)
    local rig = humanoid.RigType.Name
    local animator = humanoid:WaitForChild("Animator", 5)
    assert(animator and ids[rig], "Animator or rig mapping missing")
    local tracks, current = {}, nil
    for name, id in pairs(ids[rig]) do
        local asset = Instance.new("Animation")
        asset.AnimationId = "rbxassetid://" .. id
        tracks[name] = animator:LoadAnimation(asset)
        asset:Destroy()
    end
    return {
        play = function(name, fade, priority)
            local track = assert(tracks[name], "Unknown track")
            if current then current:Stop(fade or 0.15) end
            track.Priority = priority or Enum.AnimationPriority.Action
            track:Play(fade or 0.15)
            current = track
            return track
        end,
        destroy = function()
            for _, track in pairs(tracks) do track:Stop(0) track:Destroy() end
        end
    }
end
return Animation
