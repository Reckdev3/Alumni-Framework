local Camera = {}
local tweenService = game:GetService("TweenService")
function Camera.fov(value, seconds)
    local tween = tweenService:Create(workspace.CurrentCamera, TweenInfo.new(seconds), {FieldOfView=value})
    tween:Play()
    return tween
end
function Camera.shake(strength, seconds)
    local run = game:GetService("RunService")
    local start = os.clock()
    run:UnbindFromRenderStep("AlumniShake")
    run:BindToRenderStep("AlumniShake", Enum.RenderPriority.Camera.Value + 1, function()
        local t = os.clock()-start
        if t >= seconds then run:UnbindFromRenderStep("AlumniShake") return end
        local cam = workspace.CurrentCamera
        local a = strength * (1-t/seconds)
        cam.CFrame = cam.CFrame * CFrame.new(math.noise(t*31,1)*a, math.noise(1,t*37)*a,0)
    end)
end
function Camera.shot(goal, seconds)
    local cam = workspace.CurrentCamera
    local previous, frame = cam.CameraType, cam.CFrame
    cam.CameraType = Enum.CameraType.Scriptable
    local tween = tweenService:Create(cam, TweenInfo.new(seconds), {CFrame=goal})
    tween:Play()
    tween.Completed:Wait()
    cam.CFrame = frame
    cam.CameraType = previous
end
return Camera
