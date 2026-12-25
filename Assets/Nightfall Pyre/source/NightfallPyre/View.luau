--!strict
-- Camera, colour and bloom of the attack. Everything is put back at the end.
local Lighting = game:GetService("Lighting")

local View = {}
View.__index = View

export type Shot = { from: Vector3, look: Vector3, view: number, roll: number? }

type Data = {
	camera: Camera,
	cinematic: boolean,
	calm: boolean,
	saved: { type: Enum.CameraType, frame: CFrame, view: number },
	shot: Shot?,
	before: Shot?,
	clock: number,
	length: number,
	power: number,
	trauma: number,
	punch: number,
	time: number,
	grade: ColorCorrectionEffect,
	bloom: BloomEffect,
	lastPunch: number,
}

export type View = typeof(setmetatable({} :: Data, View))

function View.new(camera: Camera, cinematic: boolean, calm: boolean): View
	local grade = Instance.new("ColorCorrectionEffect")
	grade.Name = "PyreGrade"
	grade.Parent = Lighting
	local bloom = Instance.new("BloomEffect")
	bloom.Name = "PyreBloom"
	bloom.Intensity, bloom.Size, bloom.Threshold = 0, 22, 1.7
	bloom.Parent = Lighting
	local self = setmetatable(
		{
			camera = camera,
			cinematic = cinematic,
			calm = calm,
			saved = { type = camera.CameraType, frame = camera.CFrame, view = camera.FieldOfView },
			clock = 0,
			length = 1,
			power = 2,
			trauma = 0,
			punch = 0,
			time = 0,
			grade = grade,
			bloom = bloom,
			lastPunch = 0,
		} :: Data,
		View
	)
	if cinematic then
		camera.CameraType = Enum.CameraType.Scriptable
	end
	return self
end

local function mix(a: Shot, b: Shot, share: number): Shot
	return {
		from = a.from:Lerp(b.from, share),
		look = a.look:Lerp(b.look, share),
		view = a.view + (b.view - a.view) * share,
		roll = (a.roll or 0) + ((b.roll or 0) - (a.roll or 0)) * share,
	}
end

function View.current(self: View): Shot?
	if self.before and self.shot then
		local share = self.clock / self.length
		return mix(self.before, self.shot, 1 - (1 - share) ^ self.power)
	end
	return self.shot
end

-- Glides to a shot. Length 0 is a cut.
function View.go(self: View, shot: Shot, length: number, power: number?)
	self.before = if length > 0 then self:current() else nil
	self.shot, self.clock, self.length, self.power = shot, 0, math.max(length, 0.01), power or 3
end

function View.shake(self: View, amount: number)
	if not self.calm then
		self.trauma = math.min(1, math.max(self.trauma, amount))
	end
end

function View.kick(self: View, degrees: number)
	if not self.calm then
		self.punch = degrees
	end
end

function View.step(self: View, dt: number)
	self.time += dt
	self.clock = math.min(self.clock + dt, self.length)
	self.trauma = math.max(0, self.trauma - dt * 1.25)
	self.punch *= math.exp(-dt * 7)
	local camera = self.camera
	local shot = self:current()
	if self.cinematic and shot then
		camera.CFrame = CFrame.lookAt(shot.from, shot.look) * CFrame.Angles(0, 0, math.rad(shot.roll or 0))
		camera.FieldOfView = math.clamp(shot.view + self.punch, 20, 110)
	else
		camera.FieldOfView = math.clamp(self.saved.view + self.punch, 20, 110)
	end
	local power = self.trauma * self.trauma
	if power > 0.0005 then
		local t = self.time * 24
		local function wave(seed: number): number
			return math.clamp(math.noise(t, seed) * 2, -1, 1) * power
		end
		camera.CFrame *= CFrame.new(wave(1) * 1.1, wave(2) * 1.1, 0) * CFrame.Angles(
			wave(3) * 0.035,
			wave(4) * 0.035,
			wave(5) * 0.06
		)
	end
end

function View.destroy(self: View)
	self.grade:Destroy()
	self.bloom:Destroy()
	local camera = self.camera
	camera.FieldOfView = self.saved.view
	if self.cinematic then
		camera.CameraType = self.saved.type
	end
end

return View
