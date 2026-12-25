--!strict
-- Test controls for Nightfall Pyre. F plays the attack. The panel shows the other keys and works by touch as well.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Pyre = require(ReplicatedStorage:WaitForChild("NightfallPyre")) :: any

local player = Players.LocalPlayer
local stage = Workspace:WaitForChild("PyreStage")
local spare = ReplicatedStorage:WaitForChild("PyreDummies")

local settings = { R6 = false, Cinematic = true, LowQuality = false, ReducedMotion = false, Slow = false }

local function dummy(name: string): Model
	return stage:WaitForChild(name .. (if settings.R6 then "R6" else "R15")) :: Model
end

local function cast(caster: Model, target: Model)
	if Pyre.isPlaying() then
		return
	end
	Pyre.LowQuality = settings.LowQuality
	Pyre.Speed = if settings.Slow then 0.3 else 1
	Pyre.play({
		caster = caster,
		target = target,
		cinematic = settings.Cinematic,
		reducedMotion = settings.ReducedMotion,
	})
end

local function dummyCasts()
	cast(dummy("Caster"), dummy("Target"))
end

-- The own character casts at the target. It stands still and faces the target until the attack ends.
local function playerCasts()
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if Pyre.isPlaying() or not character or not root or not root:IsA("BasePart") then
		return
	end
	local target = dummy("Target")
	local goal = target:GetPivot().Position
	local away = (root.Position - goal) * Vector3.new(1, 0, 1)
	local step = if away.Magnitude < 1 then Vector3.zAxis else away.Unit
	-- The shots need room, so a caster who stands too close or too far moves to a good distance.
	local at = goal + step * math.clamp(away.Magnitude, 24, 46)
	at = Vector3.new(at.X, root.Position.Y, at.Z)
	root.Anchored = true
	character:PivotTo(CFrame.lookAt(at, Vector3.new(goal.X, at.Y, goal.Z)))
	local other = dummy("Caster")
	other.Parent = spare
	cast(character, target)
	task.spawn(function()
		while Pyre.isPlaying() do
			task.wait()
		end
		root.Anchored = false
		if other.Parent == spare and (other.Name == "CasterR6") == settings.R6 then
			other.Parent = stage
		end
	end)
end

local function swapPair()
	if Pyre.isPlaying() then
		return
	end
	for _, name in { "Caster", "Target" } do
		local old = dummy(name)
		local new = spare:FindFirstChild(name .. (if settings.R6 then "R15" else "R6"))
		if new then
			old.Parent = spare
			new.Parent = stage
		end
	end
	settings.R6 = not settings.R6
end

-- Panel ------------------------------------------------------------------------------------------------------

local gui = Instance.new("ScreenGui")
gui.Name = "PyreDemo"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local panel = Instance.new("Frame")
panel.AnchorPoint = Vector2.new(0, 1)
panel.Position = UDim2.new(0, 14, 1, -14)
panel.AutomaticSize = Enum.AutomaticSize.XY
panel.BackgroundTransparency = 1
panel.Parent = gui
local list = Instance.new("UIListLayout")
list.Padding = UDim.new(0, 5)
list.SortOrder = Enum.SortOrder.LayoutOrder
list.Parent = panel

local refresh: { () -> () } = {}

local function button(order: number, key: Enum.KeyCode, text: () -> string, run: () -> (), strong: boolean?)
	local item = Instance.new("TextButton")
	item.LayoutOrder = order
	item.Size = UDim2.fromOffset(if strong then 236 else 206, if strong then 46 else 30)
	item.BackgroundColor3 = if strong then Color3.fromRGB(118, 40, 214) else Color3.fromRGB(20, 14, 32)
	item.BackgroundTransparency = if strong then 0.05 else 0.3
	item.TextColor3 = Color3.fromRGB(246, 236, 255)
	item.Font = if strong then Enum.Font.GothamBold else Enum.Font.GothamMedium
	item.TextSize = if strong then 18 else 13
	item.TextXAlignment = Enum.TextXAlignment.Left
	item.Parent = panel
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = item
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 12)
	pad.Parent = item
	table.insert(refresh, function()
		item.Text = `{key.Name}   {text()}`
	end)
	local function press()
		run()
		for _, update in refresh do
			update()
		end
	end
	item.Activated:Connect(press)
	UserInputService.InputBegan:Connect(function(input, handled)
		if not handled and input.KeyCode == key then
			press()
		end
	end)
end

local function switch(order: number, key: Enum.KeyCode, name: string, label: string)
	local values = settings :: { [string]: boolean }
	button(order, key, function()
		return `{label}: {if values[name] then "on" else "off"}`
	end, function()
		values[name] = not values[name]
	end)
end

button(1, Enum.KeyCode.F, function()
	return "NIGHTFALL PYRE"
end, playerCasts, true)
button(2, Enum.KeyCode.G, function()
	return "Watch the dummy cast it"
end, dummyCasts)
button(3, Enum.KeyCode.R, function()
	return `Dummies: {if settings.R6 then "R6" else "R15"}`
end, swapPair)
switch(4, Enum.KeyCode.C, "Cinematic", "Directed camera")
switch(5, Enum.KeyCode.T, "Slow", "Slow motion")
switch(6, Enum.KeyCode.L, "LowQuality", "Phone quality")
switch(7, Enum.KeyCode.M, "ReducedMotion", "Reduced motion")
button(8, Enum.KeyCode.H, function()
	return "Hide this panel"
end, function()
	gui.Enabled = not gui.Enabled
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, gui.Enabled)
	UserInputService.MouseIconEnabled = gui.Enabled
end)
for _, update in refresh do
	update()
end

Pyre.preload()
