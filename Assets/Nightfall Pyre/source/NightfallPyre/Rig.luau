--!strict
-- Poses a character in code. The same pose works for R6 and R15, and for Motor6D and AnimationConstraint joints.
local Rig = {}
Rig.__index = Rig

-- Angles are in degrees. Pitch swings forward, roll lifts sideways, yaw turns.
export type Turn = { pitch: number?, yaw: number?, roll: number? }
export type Pose = {
	drop: number?, -- Lowers the body, in studs.
	push: number?, -- Moves the body forwards.
	body: Turn?,
	chest: Turn?,
	head: Turn?,
	armR: Turn?,
	armL: Turn?,
	elbowR: number?,
	elbowL: number?,
	legR: Turn?,
	legL: Turn?,
	kneeR: number?,
	kneeL: number?,
}

type Joint = { joint: any, basis: CFrame, rest: CFrame }

type Data = {
	model: Model,
	joints: { [string]: Joint },
	isR6: boolean,
	pose: { [string]: CFrame },
	from: { [string]: CFrame },
	goal: { [string]: CFrame },
	clock: number,
	length: number,
	power: number,
}

export type Rig = typeof(setmetatable({} :: Data, Rig))

local R6_NAMES = {
	["RootJoint"] = "body",
	["Neck"] = "head",
	["Right Shoulder"] = "armR",
	["Left Shoulder"] = "armL",
	["Right Hip"] = "legR",
	["Left Hip"] = "legL",
}
local R15_NAMES = {
	Root = "body",
	Waist = "chest",
	Neck = "head",
	RightShoulder = "armR",
	LeftShoulder = "armL",
	RightElbow = "elbowR",
	LeftElbow = "elbowL",
	RightHip = "legR",
	LeftHip = "legL",
	RightKnee = "kneeR",
	LeftKnee = "kneeL",
}

function Rig.new(model: Model): Rig
	local joints: { [string]: Joint } = {}
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	local isR6 = humanoid ~= nil and humanoid.RigType == Enum.HumanoidRigType.R6
	for _, item in model:GetDescendants() do
		local basis: CFrame?
		if item:IsA("Motor6D") then
			basis = item.C0
		elseif item:IsA("AnimationConstraint") and item.Attachment0 then
			basis = item.Attachment0.CFrame
		end
		local key = R6_NAMES[item.Name] or R15_NAMES[item.Name]
		if basis and key then
			joints[key] = { joint = item, basis = basis.Rotation, rest = (item :: any).Transform }
		end
	end
	return setmetatable({
		model = model,
		joints = joints,
		isR6 = isR6,
		pose = {},
		from = {},
		goal = {},
		clock = 1,
		length = 1,
		power = 2,
	}, Rig)
end

local function turn(t: Turn?): CFrame
	if not t then
		return CFrame.identity
	end
	return CFrame.fromOrientation(math.rad(t.pitch or 0), math.rad(t.yaw or 0), math.rad(t.roll or 0))
end

-- Moves to a pose in `length` seconds. A higher power starts faster and lands softer.
function Rig.to(self: Rig, pose: Pose, length: number, power: number?)
	local goal: { [string]: CFrame } = {}
	local body = CFrame.new(0, -(pose.drop or 0), -(pose.push or 0)) * turn(pose.body)
	local chest = turn(pose.chest)
	if self.isR6 then
		body *= chest
	end
	goal.body, goal.chest = body, chest
	goal.head, goal.armR, goal.armL = turn(pose.head), turn(pose.armR), turn(pose.armL)
	goal.legR, goal.legL = turn(pose.legR), turn(pose.legL)
	goal.elbowR = CFrame.Angles(math.rad(pose.elbowR or 0), 0, 0)
	goal.elbowL = CFrame.Angles(math.rad(pose.elbowL or 0), 0, 0)
	goal.kneeR = CFrame.Angles(math.rad(-(pose.kneeR or 0)), 0, 0)
	goal.kneeL = CFrame.Angles(math.rad(-(pose.kneeL or 0)), 0, 0)
	self.from = table.clone(self.pose)
	self.goal = goal
	self.clock, self.length, self.power = 0, math.max(length, 0.01), power or 3
end

-- `weight` 0 hands the body back to the normal animations.
function Rig.step(self: Rig, dt: number, weight: number)
	self.clock = math.min(self.clock + dt, self.length)
	local share = 1 - (1 - self.clock / self.length) ^ self.power
	for key, joint in self.joints do
		local now = (self.from[key] or CFrame.identity):Lerp(self.goal[key] or CFrame.identity, share)
		self.pose[key] = now
		local wanted = joint.basis:Inverse() * now * joint.basis
		joint.joint.Transform = if weight >= 1 then wanted else joint.rest:Lerp(wanted, weight)
	end
end

function Rig.hand(self: Rig): Vector3
	local model = self.model
	local hand = model:FindFirstChild("RightHand") or model:FindFirstChild("Right Arm")
	if hand and hand:IsA("BasePart") then
		return (hand.CFrame * CFrame.new(0, -hand.Size.Y * 0.5, 0)).Position
	end
	return model:GetPivot().Position + Vector3.new(0, 3, 0)
end

function Rig.release(self: Rig)
	for _, joint in self.joints do
		joint.joint.Transform = joint.rest
	end
end

return Rig
