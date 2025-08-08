-- Services
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer

-- Remotes
local remotesFolder = ReplicatedStorage:WaitForChild("StuntRemotes")
local RollEvent = remotesFolder:WaitForChild("RollEvent")
local VaultEvent = remotesFolder:WaitForChild("VaultEvent")
local TrampolineTouched = remotesFolder:WaitForChild("TrampolineTouched")

-- UI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "StuntHUD"
screenGui.ResetOnSpawn = false
screenGui.Parent = player:WaitForChild("PlayerGui")

local infoLabel = Instance.new("TextLabel")
infoLabel.Name = "Info"
infoLabel.Size = UDim2.new(0, 420, 0, 60)
infoLabel.Position = UDim2.new(0, 10, 0, 10)
infoLabel.BackgroundTransparency = 0.2
infoLabel.BackgroundColor3 = Color3.fromRGB(20,20,20)
infoLabel.TextColor3 = Color3.fromRGB(255,255,255)
infoLabel.TextXAlignment = Enum.TextXAlignment.Left
infoLabel.TextYAlignment = Enum.TextYAlignment.Top
infoLabel.Font = Enum.Font.GothamSemibold
infoLabel.TextSize = 18
infoLabel.TextWrapped = true
infoLabel.Text = "Stuntman Controls\nR: Roll (ground)\nV: Vault (near orange box)\nBounce on green trampoline!"
infoLabel.Parent = screenGui

local promptLabel = Instance.new("TextLabel")
promptLabel.Name = "Prompt"
promptLabel.Size = UDim2.new(0, 250, 0, 32)
promptLabel.Position = UDim2.new(0.5, -125, 0.75, 0)
promptLabel.BackgroundTransparency = 0.35
promptLabel.BackgroundColor3 = Color3.fromRGB(20,20,20)
promptLabel.TextColor3 = Color3.fromRGB(255,255,255)
promptLabel.Font = Enum.Font.GothamBold
promptLabel.TextSize = 20
promptLabel.Visible = false
promptLabel.Text = "Press V to Vault"
promptLabel.Parent = screenGui

-- State
local canRoll = true
local canVault = true
local lastVaultPromptVisible = false

-- Helpers
local function getCharacter()
	local character = player.Character or player.CharacterAdded:Wait()
	return character
end

local function getHumanoid()
	local character = getCharacter()
	return character:WaitForChild("Humanoid")
end

local function getRootPart()
	local character = getCharacter()
	return character:WaitForChild("HumanoidRootPart")
end

-- Trampoline detection
local function onCharacterAdded(character)
	-- connect touch events
	character:WaitForChild("HumanoidRootPart").Touched:Connect(function(hit)
		if hit and hit:IsA("BasePart") and hit.Parent then
			local springTag = hit:FindFirstChild("IsTrampoline")
			if springTag then
				TrampolineTouched:FireServer()
			end
		end
	end)
end

player.CharacterAdded:Connect(onCharacterAdded)
if player.Character then onCharacterAdded(player.Character) end

-- Input actions
local function doRoll()
	if not canRoll then return end
	local humanoid = getHumanoid()
	if humanoid.FloorMaterial == Enum.Material.Air then return end
	canRoll = false

	-- Camera FOV bump and slight speed boost
	local camera = workspace.CurrentCamera
	local originalFov = camera.FieldOfView
	camera.FieldOfView = math.clamp(originalFov + 10, 70, 100)

	local root = getRootPart()
	local forward = root.CFrame.LookVector
	root.Velocity = root.Velocity + forward * 25

	RollEvent:FireServer()

	task.delay(0.25, function()
		camera.FieldOfView = originalFov
	end)

	task.delay(0.9, function()
		canRoll = true
	end)
end

local function findVaultTarget()
	local root = getRootPart()
	local origin = root.Position
	local direction = root.CFrame.LookVector * 8
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Blacklist
	params.FilterDescendantsInstances = { player.Character }
	local result = workspace:Raycast(origin, direction, params)
	if result and result.Instance then
		local inst = result.Instance
		local tag = inst:FindFirstChild("IsVaultObject") or (inst.Parent and inst.Parent:FindFirstChild("IsVaultObject"))
		if tag and tag:IsA("BoolValue") and tag.Value == true then
			return inst
		end
	end
	return nil
end

local function doVault()
	if not canVault then return end
	local target = findVaultTarget()
	if not target then return end
	canVault = false

	local root = getRootPart()
	local up = Vector3.new(0, 1, 0)
	local forward = root.CFrame.LookVector

	-- Add upward-forward impulse for a simple vault-like motion
	root.Velocity = root.Velocity + (forward * 35) + (up * 35)
	VaultEvent:FireServer()

	task.delay(1.0, function()
		canVault = true
	end)
end

-- Prompt visibility
RunService.RenderStepped:Connect(function()
	local target = findVaultTarget()
	local visible = target ~= nil
	if visible ~= lastVaultPromptVisible then
		promptLabel.Visible = visible
		lastVaultPromptVisible = visible
	end
end)

-- Keybinds
UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end
	if input.KeyCode == Enum.KeyCode.R then
		doRoll()
	elseif input.KeyCode == Enum.KeyCode.V then
		doVault()
	end
end)