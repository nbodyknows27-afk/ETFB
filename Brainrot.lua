local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local brainrotFolder = workspace:WaitForChild("Brainrots")

------------------------------------------------
-- STATES
------------------------------------------------

local currentSpeed = 16
local godMode = false
local espEnabled = false
local autoCollect = false

------------------------------------------------
-- GUI
------------------------------------------------

local gui = Instance.new("ScreenGui")
gui.Parent = player:WaitForChild("PlayerGui")

local main = Instance.new("Frame")
main.Size = UDim2.new(0,320,0,380)
main.Position = UDim2.new(0.35,0,0.3,0)
main.BackgroundColor3 = Color3.fromRGB(25,25,25)
main.Parent = gui
main.Active = true
main.Draggable = true

Instance.new("UICorner", main).CornerRadius = UDim.new(0,12)

-- Smooth fade in
main.BackgroundTransparency = 1
TweenService:Create(main,TweenInfo.new(0.4),{BackgroundTransparency=0}):Play()

------------------------------------------------
-- TITLE
------------------------------------------------

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1,0,0,40)
title.BackgroundTransparency = 1
title.Text = "Brainrot Ultimate Panel"
title.TextColor3 = Color3.new(1,1,1)
title.Font = Enum.Font.GothamBold
title.TextSize = 18
title.Parent = main

------------------------------------------------
-- MINIMIZE
------------------------------------------------

local minimized = false

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.new(0,30,0,30)
minBtn.Position = UDim2.new(1,-70,0,5)
minBtn.Text = "-"
minBtn.Parent = main

minBtn.MouseButton1Click:Connect(function()
	minimized = not minimized
	
	local goalSize = minimized and UDim2.new(0,320,0,45) or UDim2.new(0,320,0,380)
	TweenService:Create(main,TweenInfo.new(0.3),{Size=goalSize}):Play()
end)

------------------------------------------------
-- SPEED
------------------------------------------------

local speedBox = Instance.new("TextBox")
speedBox.Size = UDim2.new(0.9,0,0,30)
speedBox.Position = UDim2.new(0.05,0,0.18,0)
speedBox.PlaceholderText = "Enter Speed"
speedBox.Parent = main

local speedBtn = Instance.new("TextButton")
speedBtn.Size = UDim2.new(0.9,0,0,30)
speedBtn.Position = UDim2.new(0.05,0,0.28,0)
speedBtn.Text = "Set Speed"
speedBtn.Parent = main

speedBtn.MouseButton1Click:Connect(function()
	local num = tonumber(speedBox.Text)
	if num then
		currentSpeed = num
	end
end)

RunService.RenderStepped:Connect(function()
	local char = player.Character
	if char then
		local hum = char:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.WalkSpeed = currentSpeed
		end
	end
end)

------------------------------------------------
-- GOD MODE
------------------------------------------------

local godBtn = Instance.new("TextButton")
godBtn.Size = UDim2.new(0.9,0,0,30)
godBtn.Position = UDim2.new(0.05,0,0.40,0)
godBtn.Text = "God Mode: OFF"
godBtn.Parent = main

godBtn.MouseButton1Click:Connect(function()
	godMode = not godMode
	godBtn.Text = godMode and "God Mode: ON" or "God Mode: OFF"
end)

RunService.Heartbeat:Connect(function()
	if godMode then
		local char = player.Character
		if char then
			local hum = char:FindFirstChildOfClass("Humanoid")
			if hum then
				hum.Health = hum.MaxHealth
			end
		end
	end
end)

------------------------------------------------
-- ESP (Rarity Colors)
------------------------------------------------

local rarityColors = {
	Common = Color3.fromRGB(200,200,200),
	Rare = Color3.fromRGB(0,170,255),
	Epic = Color3.fromRGB(170,0,255),
	Legendary = Color3.fromRGB(255,170,0)
}

local function createESP(obj)
	if obj:FindFirstChild("ESP") then return end

	local bill = Instance.new("BillboardGui")
	bill.Name = "ESP"
	bill.Size = UDim2.new(0,200,0,70)
	bill.AlwaysOnTop = true
	bill.StudsOffset = Vector3.new(0,3,0)
	bill.Parent = obj

	local text = Instance.new("TextLabel")
	text.Size = UDim2.new(1,0,1,0)
	text.BackgroundTransparency = 1
	text.Font = Enum.Font.GothamBold
	text.TextSize = 14
	text.Parent = bill

	local level = obj:FindFirstChild("Level")
	local rarity = obj:FindFirstChild("Rarity")

	local r = rarity and rarity.Value or "Common"
	text.TextColor3 = rarityColors[r] or Color3.new(1,1,1)

	text.Text =
		obj.Name..
		"\nLevel: "..(level and level.Value or "N/A")..
		"\nRarity: "..r
end

local espBtn = Instance.new("TextButton")
espBtn.Size = UDim2.new(0.9,0,0,30)
espBtn.Position = UDim2.new(0.05,0,0.52,0)
espBtn.Text = "ESP: OFF"
espBtn.Parent = main

espBtn.MouseButton1Click:Connect(function()
	espEnabled = not espEnabled
	espBtn.Text = espEnabled and "ESP: ON" or "ESP: OFF"
end)

RunService.RenderStepped:Connect(function()
	if espEnabled then
		for _,v in pairs(brainrotFolder:GetChildren()) do
			createESP(v)
		end
	end
end)

------------------------------------------------
-- BEST 3 BRAINROTS (Sorted)
------------------------------------------------

local bestBtn = Instance.new("TextButton")
bestBtn.Size = UDim2.new(0.9,0,0,30)
bestBtn.Position = UDim2.new(0.05,0,0.64,0)
bestBtn.Text = "Collect Best 3"
bestBtn.Parent = main

bestBtn.MouseButton1Click:Connect(function()

	local brainrots = {}

	for _,v in pairs(brainrotFolder:GetChildren()) do
		table.insert(brainrots,v)
	end

	table.sort(brainrots,function(a,b)
		local la = a:FindFirstChild("Level")
		local lb = b:FindFirstChild("Level")
		return (la and la.Value or 0) > (lb and lb.Value or 0)
	end)

	for i=1,math.min(3,#brainrots) do
		-- Replace with your own collect function
		print("Collected:",brainrots[i].Name)
	end

end)

------------------------------------------------
-- AUTO COLLECT
------------------------------------------------

local autoBtn = Instance.new("TextButton")
autoBtn.Size = UDim2.new(0.9,0,0,30)
autoBtn.Position = UDim2.new(0.05,0,0.76,0)
autoBtn.Text = "Auto Collect: OFF"
autoBtn.Parent = main

autoBtn.MouseButton1Click:Connect(function()
	autoCollect = not autoCollect
	autoBtn.Text = autoCollect and "Auto Collect: ON" or "Auto Collect: OFF"
end)

task.spawn(function()
	while true do
		task.wait(1)

		if autoCollect then
			local stats = player:FindFirstChild("leaderstats")
			if stats and stats:FindFirstChild("Money") then
				for _,v in pairs(brainrotFolder:GetChildren()) do
					local money = v:FindFirstChild("Money")
					if money then
						stats.Money.Value += money.Value
						money.Value = 0
					end
				end
			end
		end
	end
end)
