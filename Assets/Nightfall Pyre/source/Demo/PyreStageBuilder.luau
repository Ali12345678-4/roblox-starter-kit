--!strict
-- Builds the test arena in edit mode: a dark ring of stone at dusk with an R15 pair and an R6 pair of dummies.
-- Run it with: require(game.ServerStorage.PyreStageBuilder)()
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local STONE = Color3.fromRGB(92, 88, 96)
local STONE_DARK = Color3.fromRGB(64, 61, 70)
local STONE_LIGHT = Color3.fromRGB(122, 116, 124)

local function block(parent: Instance, name: string, size: Vector3, frame: CFrame, color: Color3): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.Size, part.CFrame, part.Color = size, frame, color
	part.Material = Enum.Material.Slate
	part.TopSurface, part.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	part.Parent = parent
	return part
end

local function disc(parent: Instance, name: string, radius: number, top: number, thick: number, color: Color3): Part
	local frame = CFrame.new(0, top - thick / 2, 0) * CFrame.Angles(0, 0, math.pi / 2)
	local part = block(parent, name, Vector3.new(thick, radius * 2, radius * 2), frame, color)
	part.Shape = Enum.PartType.Cylinder
	return part
end

local function column(parent: Instance, random: Random, at: Vector3, height: number)
	local yaw = CFrame.Angles(0, random:NextNumber(0, 6), 0)
	block(parent, "Base", Vector3.new(6.4, 1.6, 6.4), CFrame.new(at + Vector3.new(0, 0.8, 0)) * yaw, STONE_DARK)
	local lift = 1.6
	while lift < height do
		local size = random:NextNumber(3, 5)
		local wobble = CFrame.Angles(0, random:NextNumber(0, 6), 0)
		local drum = block(
			parent,
			"Drum",
			Vector3.new(size, 4.4, 4.4),
			CFrame.new(
				at + Vector3.new(random:NextNumber(-0.12, 0.12), lift + size / 2, random:NextNumber(-0.12, 0.12))
			)
				* wobble
				* CFrame.Angles(0, 0, math.pi / 2),
			STONE
		)
		drum.Shape = Enum.PartType.Cylinder
		lift += size
	end
	-- The broken top.
	block(
		parent,
		"Break",
		Vector3.new(3, 2.4, 3.2),
		CFrame.new(at + Vector3.new(0.3, lift + 0.2, 0)) * yaw * CFrame.Angles(0.35, 0, 0.3),
		STONE_DARK
	)
end

-- Hair, a glowing scarf and coat tails, so the caster has a shape of its own.
local function dress(model: Model)
	local head = model:FindFirstChild("Head") :: BasePart
	local chest = (model:FindFirstChild("UpperTorso") or model:FindFirstChild("Torso")) :: BasePart
	local waist = (model:FindFirstChild("LowerTorso") or chest) :: BasePart
	local function piece(name: string, holder: BasePart, wedge: boolean, size: Vector3, offset: CFrame, color: Color3)
		local part: BasePart = if wedge then Instance.new("WedgePart") else Instance.new("Part")
		part.Name, part.Size, part.Color = name, size, color
		part.Material = Enum.Material.SmoothPlastic
		part.CanCollide, part.CanQuery, part.CanTouch, part.Massless = false, false, false, true
		part.CFrame = holder.CFrame * offset
		local weld = Instance.new("WeldConstraint")
		weld.Part0, weld.Part1 = holder, part
		weld.Parent = part
		part.Parent = model
		return part
	end
	local hair = Color3.fromRGB(34, 20, 54)
	piece("Hair", head, false, Vector3.new(1.34, 0.6, 1.34), CFrame.new(0, 0.46, 0.05), hair)
	piece("Hair", head, false, Vector3.new(1.3, 0.9, 0.5), CFrame.new(0, 0.1, 0.5), hair)
	for index = 0, 8 do
		local turn = CFrame.Angles(0, math.rad(index / 9 * 360 + 15), 0)
		local tall = 0.8 + (index * 7 % 5) * 0.14
		piece(
			"Hair",
			head,
			true,
			Vector3.new(0.5, tall, 0.5),
			CFrame.new(0, 0.82, 0.05) * turn * CFrame.new(0, 0.12, 0.42) * CFrame.Angles(math.rad(38), 0, 0),
			hair
		)
	end
	local glow = Color3.fromRGB(196, 74, 255)
	piece("Scarf", chest, false, Vector3.new(1.5, 0.42, 1.4), CFrame.new(0, chest.Size.Y / 2 + 0.05, 0), glow)
	for index = -1, 1, 2 do
		piece(
			"Scarf",
			chest,
			false,
			Vector3.new(0.42, 2.7 + index * 0.4, 0.1),
			CFrame.new(index * 0.36, chest.Size.Y / 2 - 0.9, 1.15)
				* CFrame.Angles(math.rad(-32), 0, math.rad(index * 12)),
			glow
		)
		piece(
			"Coat",
			waist,
			false,
			Vector3.new(0.95, 1.7, 0.12),
			CFrame.new(index * 0.52, -waist.Size.Y / 2 - 0.55, 0.66)
				* CFrame.Angles(math.rad(-16), 0, math.rad(index * 7)),
			Color3.fromRGB(226, 220, 236)
		)
	end
end

local function dummy(parent: Instance, name: string, r6: boolean, at: CFrame, look: { [string]: Color3 })
	local description = Instance.new("HumanoidDescription")
	description.HeadColor, description.LeftArmColor, description.RightArmColor = look.Skin, look.Arms, look.Arms
	description.TorsoColor, description.LeftLegColor, description.RightLegColor = look.Body, look.Legs, look.Legs
	local kind = if r6 then Enum.HumanoidRigType.R6 else Enum.HumanoidRigType.R15
	local model = Players:CreateHumanoidModelFromDescriptionAsync(description, kind)
	model.Name = name
	local animate = model:FindFirstChild("Animate")
	if animate then
		animate:Destroy()
	end
	local humanoid = model:FindFirstChildOfClass("Humanoid") :: Humanoid
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	model.Parent = parent
	local root = model:FindFirstChild("HumanoidRootPart") :: BasePart
	root.Anchored = true
	local foot = humanoid.HipHeight + root.Size.Y / 2 + (if r6 then 2 else 0)
	model:PivotTo(at * CFrame.new(0, foot, 0))
	if string.find(name, "Caster") then
		dress(model)
	end
end

return function()
	for _, name in { "PyreStage", "Baseplate" } do
		local old = Workspace:FindFirstChild(name)
		if old then
			old:Destroy()
		end
	end
	local random = Random.new(11)
	local stage = Instance.new("Folder")
	stage.Name = "PyreStage"

	-- Floor: rings of stone, each one a finger higher than the last.
	block(stage, "Plain", Vector3.new(2000, 4, 2000), CFrame.new(0, -4.2, 0), Color3.fromRGB(58, 54, 62))
	disc(stage, "Outer", 78, -0.9, 3, STONE_DARK)
	disc(stage, "Step", 70, -0.35, 2.4, STONE)
	disc(stage, "Floor", 64, 0, 2, STONE_DARK)
	disc(stage, "Inlay", 44, 0.03, 2, STONE_LIGHT)
	disc(stage, "Middle", 42.6, 0.06, 2, STONE)
	-- Loose slabs break the flat floor without catching the feet.
	for _ = 1, 46 do
		local angle, away = random:NextNumber(0, 6.283), math.sqrt(random:NextNumber()) * 60
		local size = random:NextNumber(4, 10)
		local slab = block(
			stage,
			"Slab",
			Vector3.new(size, 0.2, size * random:NextNumber(0.5, 0.9)),
			CFrame.new(math.cos(angle) * away, random:NextNumber(0, 0.04), math.sin(angle) * away)
				* CFrame.Angles(0, random:NextNumber(0, 6), 0),
			STONE_DARK:Lerp(STONE_LIGHT, random:NextNumber(0, 0.45))
		)
		slab.CanCollide = false
	end

	-- Broken columns stand round the edge. The side of the camera stays open.
	for index = 0, 17 do
		local angle = index / 18 * math.pi * 2 + random:NextNumber(-0.06, 0.06)
		local at = Vector3.new(math.cos(angle) * 71, -0.4, math.sin(angle) * 71)
		column(stage, random, at, random:NextNumber(9, 30))
		if random:NextNumber() < 0.6 then
			local fallen = at * 0.86 + Vector3.new(random:NextNumber(-5, 5), 0, random:NextNumber(-5, 5))
			local drum = block(
				stage,
				"Fallen",
				Vector3.new(random:NextNumber(3, 6), 4, 4),
				CFrame.new(fallen.X, 1.7, fallen.Z) * CFrame.Angles(0, random:NextNumber(0, 6), 0),
				STONE
			)
			drum.Shape = Enum.PartType.Cylinder
		end
	end

	-- Low jagged hills far away give the sky an edge.
	for index = 0, 30 do
		local angle = index / 31 * math.pi * 2
		local away, tall = random:NextNumber(620, 820), random:NextNumber(80, 210)
		local hill = Instance.new("WedgePart")
		hill.Name = "Hill"
		hill.Anchored, hill.CanCollide, hill.CastShadow = true, false, false
		hill.Material, hill.Color = Enum.Material.Slate, Color3.fromRGB(62, 54, 72)
		hill.Size = Vector3.one * tall * 1.1
		hill.CFrame = CFrame.new(math.cos(angle) * away, -tall * 0.25, math.sin(angle) * away)
			* CFrame.Angles(0, random:NextNumber(0, 6), 0)
			* CFrame.Angles(random:NextNumber(0.5, 0.9), 0, random:NextNumber(0.5, 0.9))
		hill.Parent = stage
	end

	-- Dummies.
	local dark = {
		Skin = Color3.fromRGB(240, 222, 216),
		Arms = Color3.fromRGB(214, 206, 226),
		Body = Color3.fromRGB(226, 220, 236),
		Legs = Color3.fromRGB(38, 30, 52),
	}
	local plain = {
		Skin = Color3.fromRGB(240, 226, 206),
		Arms = Color3.fromRGB(224, 206, 178),
		Body = Color3.fromRGB(196, 96, 58),
		Legs = Color3.fromRGB(92, 78, 74),
	}
	local south = CFrame.lookAt(Vector3.new(0, 0.06, 17), Vector3.new(0, 0.06, -17))
	local north = CFrame.lookAt(Vector3.new(0, 0.06, -17), Vector3.new(0, 0.06, 17))
	dummy(stage, "CasterR15", false, south, dark)
	dummy(stage, "TargetR15", false, north, plain)
	-- The R6 pair waits in ReplicatedStorage. The demo script swaps the pairs.
	local spare = ReplicatedStorage:FindFirstChild("PyreDummies")
	if spare then
		spare:Destroy()
	end
	local folder = Instance.new("Folder")
	folder.Name = "PyreDummies"
	folder.Parent = ReplicatedStorage
	dummy(folder, "CasterR6", true, south, dark)
	dummy(folder, "TargetR6", true, north, plain)
	stage.Parent = Workspace

	local spawn = Workspace:FindFirstChildOfClass("SpawnLocation")
	if spawn then
		spawn.Transparency, spawn.CanCollide = 1, false
		spawn.Size = Vector3.new(4, 0.2, 4)
		spawn.CFrame = CFrame.lookAt(Vector3.new(-14, 0.3, 42), Vector3.new(0, 0.3, -17))
		for _, child in spawn:GetChildren() do
			child:Destroy()
		end
	end

	-- Dusk with a warm horizon, so purple light stands out from it.
	Lighting.ClockTime = 17.4
	Lighting.GeographicLatitude = 28
	Lighting.Brightness = 2.6
	Lighting.Ambient = Color3.fromRGB(104, 94, 110)
	Lighting.OutdoorAmbient = Color3.fromRGB(142, 130, 150)
	Lighting.ExposureCompensation = 0.1
	local air = Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
	air.Density, air.Offset, air.Haze, air.Glare = 0.3, 0.15, 2.2, 0.3
	air.Color, air.Decay = Color3.fromRGB(226, 184, 160), Color3.fromRGB(150, 92, 96)
	air.Parent = Lighting
	local depth = Lighting:FindFirstChildOfClass("DepthOfFieldEffect")
	if depth then
		depth.Enabled = false
	end
end
