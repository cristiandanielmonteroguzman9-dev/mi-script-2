--// SERVICES
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

--// REMOTE
local DashEvent = ReplicatedStorage:FindFirstChild("DashEvent")
if not DashEvent then
	DashEvent = Instance.new("RemoteEvent")
	DashEvent.Name = "DashEvent"
	DashEvent.Parent = ReplicatedStorage
end

--// CONFIG
local DASH_POWER = 150
local COOLDOWN = 1

local cooldowns = {}

----------------------------------------------------
--// SERVER LOGIC (DASH + SECURITY)
----------------------------------------------------
DashEvent.OnServerEvent:Connect(function(player)
	local last = cooldowns[player]
	if last and os.clock() - last < COOLDOWN then return end
	cooldowns[player] = os.clock()

	local char = player.Character
	if not char then return end

	local root = char:FindFirstChild("HumanoidRootPart")
	if not root then return end

	local direction = root.CFrame.LookVector
	root.AssemblyLinearVelocity = direction * DASH_POWER
end)

----------------------------------------------------
--// SIMPLE DAMAGE SYSTEM (OPTIONAL BASE COMBAT)
----------------------------------------------------
local function setupCharacter(char)
	local hum = char:WaitForChild("Humanoid")

	hum.Touched:Connect(function(hit)
		local enemy = hit.Parent
		if not enemy or enemy == char then return end

		local enemyHum = enemy:FindFirstChild("Humanoid")
		if enemyHum then
			enemyHum:TakeDamage(20)
		end
	end)
end

Players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(setupCharacter)
end)

----------------------------------------------------
--// CLIENT AUTO SCRIPT (UI + KEY + MOBILE)
--// (se inserta automáticamente)
----------------------------------------------------
local function createClient(player)
	local gui = Instance.new("ScreenGui")
	gui.Name = "SanguineUI"
	gui.ResetOnSpawn = false
	gui.Parent = player:WaitForChild("PlayerGui")

	local button = Instance.new("TextButton")
	button.Size = UDim2.new(0, 140, 0, 55)
	button.Position = UDim2.new(0.78, 0, 0.75, 0)
	button.Text = "SANGUINE Z"
	button.BackgroundColor3 = Color3.fromRGB(120, 0, 0)
	button.TextColor3 = Color3.new(1,1,1)
	button.Parent = gui

	local canDash = true

	local function Dash()
		if not canDash then return end
		canDash = false

		DashEvent:FireServer()

		task.delay(COOLDOWN, function()
			canDash = true
		end)
	end

	button.MouseButton1Click:Connect(Dash)

	-- teclado Z
	game:GetService("UserInputService").InputBegan:Connect(function(input, gp)
		if gp then return end
		if input.KeyCode == Enum.KeyCode.Z then
			Dash()
		end
	end)
end

Players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Wait()
	task.wait(1)
	createClient(player)
end)
