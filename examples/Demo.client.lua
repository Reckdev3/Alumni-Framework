local player = game.Players.LocalPlayer
local kit = game.ReplicatedStorage:WaitForChild("AlumniKit")
local event = kit:WaitForChild("Controls")
local camera = require(kit.Alumni).Camera
local input = game:GetService("UserInputService")
local mouse = player:GetMouse()
local gui = Instance.new("ScreenGui")
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")
local label = Instance.new("TextLabel")
label.AnchorPoint = Vector2.new(0.5,0)
label.Position = UDim2.fromScale(0.5,0.04)
label.Size = UDim2.fromScale(0.65,0.105)
label.BackgroundColor3 = Color3.fromRGB(17,23,36)
label.BackgroundTransparency = 0.12
label.TextColor3 = Color3.fromRGB(141,255,225)
label.Font = Enum.Font.GothamBold
label.TextScaled = true
label.Parent = gui
Instance.new("UICorner",label)
local keys = {Q="Dash",C="Slide",E="Grapple",LeftShift="Sprint"}
input.InputBegan:Connect(function(key, used)
    local action = keys[key.KeyCode.Name]
    if used or not action then return end
    if action == "Grapple" then event:FireServer(action,mouse.Target)
    else event:FireServer(action,true) end
end)
input.InputEnded:Connect(function(key)
    if key.KeyCode == Enum.KeyCode.LeftShift then event:FireServer("Sprint",false) end
end)
event.OnClientEvent:Connect(function()
    camera.shake(0.32,0.18)
    camera.fov(82,0.1)
    task.wait(0.15)
    camera.fov(70,0.3)
end)
while task.wait(0.1) do
    local remaining = (player:GetAttribute("StartTime") or 0) - workspace:GetServerTimeNow()
    local status = remaining > 0 and tostring(math.ceil(remaining)) or player:GetAttribute("Status")
    label.Text = string.format("%s   •   Energy %d\nShift  Sprint     Q  Dash     C  Slide     E  Aim at orange cube",
        status or "Loading",player:GetAttribute("Stamina") or 0)
end
