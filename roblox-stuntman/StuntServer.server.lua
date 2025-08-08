-- Services
local ServerStorage = game:GetService("ServerStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

-- Config
local COURSE_FOLDER_NAME = "StuntCourse"
local REMOTES_FOLDER_NAME = "StuntRemotes"

local AWARD_POINTS = {
	Roll = 5,
	Vault = 10,
	Trampoline = 3,
}

local ACTION_COOLDOWN = {
	Roll = 1.0,
	Vault = 1.2,
	Trampoline = 0.6,
}

-- Remotes
local remotesFolder = ReplicatedStorage:FindFirstChild(REMOTES_FOLDER_NAME) or Instance.new("Folder")
remotesFolder.Name = REMOTES_FOLDER_NAME
remotesFolder.Parent = ReplicatedStorage

local RollEvent = remotesFolder:FindFirstChild("RollEvent") or Instance.new("RemoteEvent")
RollEvent.Name = "RollEvent"
RollEvent.Parent = remotesFolder

local VaultEvent = remotesFolder:FindFirstChild("VaultEvent") or Instance.new("RemoteEvent")
VaultEvent.Name = "VaultEvent"
VaultEvent.Parent = remotesFolder

local TrampolineTouched = remotesFolder:FindFirstChild("TrampolineTouched") or Instance.new("RemoteEvent")
TrampolineTouched.Name = "TrampolineTouched"
TrampolineTouched.Parent = remotesFolder

-- Leaderstats
local function ensureLeaderstats(player: Player)
	local leaderstats = player:FindFirstChild("leaderstats")
	if not leaderstats then
		leaderstats = Instance.new("Folder")
		leaderstats.Name = "leaderstats"
		leaderstats.Parent = player
	end

	local score = leaderstats:FindFirstChild("Score")
	if not score then
		score = Instance.new("IntValue")
		score.Name = "Score"
		score.Value = 0
		score.Parent = leaderstats
	end

	return leaderstats
end

-- Course builder
local function buildPart(props)
	local part = Instance.new("Part")
	part.Name = props.name or "Part"
	part.Anchored = true
	part.Size = props.size or Vector3.new(10, 1, 10)
	part.Position = props.position or Vector3.new(0, 0.5, 0)
	part.Color = props.color or Color3.fromRGB(255, 255, 255)
	part.Material = props.material or Enum.Material.SmoothPlastic
	part.CanCollide = true
	part.Parent = props.parent
	if props.orientation then
		part.Orientation = props.orientation
	end
	if props.customize then
		props.customize(part)
	end
	return part
end

local function buildCourse()
	local course = workspace:FindFirstChild(COURSE_FOLDER_NAME)
	if course then
		return course
	end
	course = Instance.new("Folder")
	course.Name = COURSE_FOLDER_NAME
	course.Parent = workspace

	-- Spawn pad
	buildPart({
		name = "SpawnPad",
		size = Vector3.new(20, 1, 20),
		position = Vector3.new(0, 0.5, 0),
		color = Color3.fromRGB(200, 200, 200),
		material = Enum.Material.Concrete,
		parent = course,
	})

	-- Ramp
	buildPart({
		name = "Ramp",
		size = Vector3.new(12, 1, 30),
		position = Vector3.new(0, 5, -40),
		orientation = Vector3.new(-20, 0, 0),
		color = Color3.fromRGB(253, 234, 141),
		material = Enum.Material.WoodPlanks,
		parent = course,
	})

	-- Vault box
	local vaultBox = buildPart({
		name = "VaultBox",
		size = Vector3.new(8, 6, 8),
		position = Vector3.new(18, 3, -10),
		color = Color3.fromRGB(255, 170, 127),
		material = Enum.Material.Wood,
		parent = course,
	})
	local vaultTag = Instance.new("BoolValue")
	vaultTag.Name = "IsVaultObject"
	vaultTag.Value = true
	vaultTag.Parent = vaultBox

	-- Trampoline
	local trampoline = buildPart({
		name = "Trampoline",
		size = Vector3.new(12, 2, 12),
		position = Vector3.new(-18, 1, -10),
		color = Color3.fromRGB(102, 187, 106),
		material = Enum.Material.Neon,
		parent = course,
		customize = function(p)
			local spring = Instance.new("StringValue")
			spring.Name = "IsTrampoline"
			spring.Value = "true"
			spring.Parent = p
		end
	})

	-- Safety walls
	buildPart({ name = "WallBack", size = Vector3.new(80, 20, 1), position = Vector3.new(0, 10, -70), color = Color3.fromRGB(180,180,180), material = Enum.Material.Concrete, parent = course })
	buildPart({ name = "WallLeft", size = Vector3.new(1, 20, 80), position = Vector3.new(-40, 10, -30), color = Color3.fromRGB(180,180,180), material = Enum.Material.Concrete, parent = course })
	buildPart({ name = "WallRight", size = Vector3.new(1, 20, 80), position = Vector3.new(40, 10, -30), color = Color3.fromRGB(180,180,180), material = Enum.Material.Concrete, parent = course })

	return course
end

-- Point awarding with cooldowns
local lastActionAtByUserId: {[number]: {[string]: number}} = {}

local function canAward(userId: number, action: string)
	local now = os.clock()
	lastActionAtByUserId[userId] = lastActionAtByUserId[userId] or {}
	local last = lastActionAtByUserId[userId][action] or 0
	if now - last >= (ACTION_COOLDOWN[action] or 1) then
		lastActionAtByUserId[userId][action] = now
		return true
	end
	return false
end

local function awardPoints(player: Player, action: string)
	if not player or not player.Parent then return end
	local leaderstats = ensureLeaderstats(player)
	if canAward(player.UserId, action) then
		local points = AWARD_POINTS[action] or 0
		local score = leaderstats:FindFirstChild("Score")
		if score then
			score.Value += points
		end
	end
end

-- Remote handlers
RollEvent.OnServerEvent:Connect(function(player)
	awardPoints(player, "Roll")
end)

VaultEvent.OnServerEvent:Connect(function(player)
	awardPoints(player, "Vault")
end)

TrampolineTouched.OnServerEvent:Connect(function(player)
	awardPoints(player, "Trampoline")
	-- Add a bounce impulse server-side to ensure consistency
	local character = player.Character
	if character and character:FindFirstChild("HumanoidRootPart") then
		local hrp = character.HumanoidRootPart
		local bodyVelocity = Instance.new("BodyVelocity")
		bodyVelocity.MaxForce = Vector3.new(0, 100000, 0)
		bodyVelocity.Velocity = Vector3.new(0, 70, 0)
		bodyVelocity.Parent = hrp
		game.Debris:AddItem(bodyVelocity, 0.2)
	end
end)

-- Player added
Players.PlayerAdded:Connect(function(player)
	ensureLeaderstats(player)
end)

-- Init
buildCourse()