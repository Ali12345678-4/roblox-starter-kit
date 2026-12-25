--!strict
--!native
-- The timeline of the attack: what is drawn, moved, lit and heard at each moment.
local Workspace = game:GetService("Workspace")

local Paint = require(script.Parent.Paint)
local Rig = require(script.Parent.Rig)
local Rocks = require(script.Parent.Rocks)
local Sounds = require(script.Parent.Sounds)
local View = require(script.Parent.View)

local Cells = Paint.Cells

-- The moments of the attack, in seconds.
local CAST = 1.12 -- The sun leaves the hand.
local HIT = 1.62 -- It reaches the target and swells to an eclipse.
local FALL = 2.24 -- The eclipse falls in on itself.
local BLAST = 2.46 -- Impact frames and eruption.
local PILLAR_END = 3.95
local LENGTH = 7.6
local HOLD = 0.16 -- Everything stands still at the impact, in real seconds.

local WHITE = Color3.new(1, 1, 1)
local LILAC = Color3.fromRGB(247, 214, 255)
local MAGENTA = Color3.fromRGB(214, 84, 255)
local VIOLET = Color3.fromRGB(128, 44, 236)
local DEEP = Color3.fromRGB(70, 22, 140)
local INK = Color3.fromRGB(7, 2, 9)
local SHADE = Color3.new(0.25, 0.1, 0.27) -- Turns a flame texture into a dark one.

local Attack = {}
Attack.__index = Attack
Attack.Length = LENGTH

type Event = { time: number, run: () -> () }
type Painter = { start: number, stop: number, run: (share: number, time: number, dt: number) -> () }

type Data = {
	paint: Paint.Paint,
	view: View.View?,
	casterRig: Rig.Rig,
	targetRig: Rig.Rig,
	rocks: Rocks.Rocks,
	sounds: Sounds.Sounds,
	events: { Event },
	painters: { Painter },
	time: number,
	hold: number,
	power: number, -- See Light.luau.
	dark: number,
	heat: number,
	flashes: boolean,
	done: boolean,
	random: Random,
	folder: Folder,
	parts: { Instance },
	home: { [Model]: CFrame },
}

export type Attack = typeof(setmetatable({} :: Data, Attack))
export type Setup = {
	caster: Model,
	target: Model,
	cinematic: boolean,
	calm: boolean,
	silent: boolean,
	ownsView: boolean,
}

local function outCubic(x: number): number
	return 1 - (1 - x) ^ 3
end
local function inCubic(x: number): number
	return x * x * x
end
local function outBack(x: number): number
	local y = x - 1
	return 1 + 2.7 * y ^ 3 + 1.7 * y ^ 2
end
local function smooth(a: number, b: number, x: number): number
	local t = math.clamp((x - a) / (b - a), 0, 1)
	return t * t * (3 - 2 * t)
end

function Attack.at(self: Attack, time: number, run: () -> ())
	table.insert(self.events, { time = time, run = run })
end

function Attack.during(self: Attack, start: number, stop: number, run: (share: number, time: number, dt: number) -> ())
	table.insert(self.painters, { start = start, stop = stop, run = run })
end

-- 1 is normal speed. The hold at the impact stops everything except the camera.
function Attack.rate(self: Attack): number
	return if self.hold > 0 then 0.04 else 1
end

-- Impact frames: white on black, then black on white. Each lasts a few hundredths of a second in real time.
local function impact(grade: ColorCorrectionEffect, share: number)
	if share < 0.72 then
		grade.Saturation = -1
		grade.TintColor = WHITE
		if share < 0.36 then
			grade.Contrast, grade.Brightness = 3, 0
		else
			grade.Contrast, grade.Brightness = -3, 0.35
		end
	end
end

function Attack.look(self: Attack, dt: number)
	self.hold = math.max(0, self.hold - dt)
	if self.view then
		self.view:step(dt)
	end
end

function Attack.advance(self: Attack, dt: number, realDt: number)
	local before = self.time
	local now = before + dt
	self.time = now
	for _, event in self.events do
		if event.time > before and event.time <= now then
			event.run()
		end
	end
	for _, painter in self.painters do
		if now >= painter.start and now < painter.stop then
			painter.run((now - painter.start) / (painter.stop - painter.start), now, dt)
		end
	end
	if self.hold > 0 and self.view and self.flashes then
		impact(self.view.grade, 1 - self.hold / HOLD)
	end
	self.rocks:step(dt)
	local weight = smooth(0, 0.12, now) * (1 - smooth(LENGTH - 0.45, LENGTH, now))
	self.casterRig:step(dt, weight)
	self.targetRig:step(dt, weight)
	self.sounds:step(realDt)
	if now >= LENGTH then
		self:finish()
	end
end

function Attack.finish(self: Attack)
	if self.done then
		return
	end
	self.done = true
	self.casterRig:release()
	self.targetRig:release()
	self.rocks:destroy()
	self.sounds:destroy()
	if self.view then
		self.view:destroy()
	end
	for _, part in self.parts do
		part:Destroy()
	end
	for model, frame in self.home do
		if model.Parent then
			model:PivotTo(frame)
		end
	end
end

-- Choreography ---------------------------------------------------------------------------------------------

local function choreograph(self: Attack, setup: Setup)
	local paint, random, view = self.paint, self.random, self.view
	local quality = paint.quality
	local up = Vector3.yAxis

	local ignore = RaycastParams.new()
	ignore.FilterType = Enum.RaycastFilterType.Exclude
	ignore.FilterDescendantsInstances = { setup.caster, setup.target, self.folder }
	local function ground(point: Vector3): Vector3
		local hit = Workspace:Raycast(point + up * 6, up * -40, ignore)
		return if hit then hit.Position else point - up * 3
	end

	local casterFoot = ground(setup.caster:GetPivot().Position)
	local targetFoot = ground(setup.target:GetPivot().Position)
	local flat = (targetFoot - casterFoot) * Vector3.new(1, 0, 1)
	local dir = if flat.Magnitude > 0.5 then flat.Unit else Vector3.zAxis
	local side = dir:Cross(up)
	local heart = targetFoot + up * 4.4 -- The middle of the eclipse.
	local span = flat.Magnitude

	local function many(count: number): number
		return math.max(1, math.floor(count * quality + 0.5))
	end
	local function between(a: number, b: number): number
		return random:NextNumber(a, b)
	end
	local function around(): Vector3
		local a = between(0, math.pi * 2)
		return Vector3.new(math.cos(a), 0, math.sin(a))
	end
	local function either<T>(a: T, b: T): T
		return if random:NextNumber() < 0.5 then a else b
	end

	-- Lights ------------------------------------------------------------------
	-- They point down, so they light the ground and the bodies, but not the flames above.
	local function lamp(range: number): (Part, SpotLight)
		local part = Instance.new("Part")
		part.Name = "PyreLamp"
		part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch = true, false, false, false
		part.Transparency, part.Size, part.CastShadow = 1, Vector3.one * 0.2, false
		local light = Instance.new("SpotLight")
		light.Face, light.Angle, light.Shadows = Enum.NormalId.Bottom, 170, false
		light.Color, light.Range, light.Brightness = MAGENTA, range, 0
		light.Parent = part
		part.Parent = self.folder
		table.insert(self.parts, part)
		return part, light
	end
	local sunLamp, sunLight = lamp(34)
	local groundLamp, groundLight = lamp(60)
	groundLamp.Position = targetFoot + up * 30

	-- A small lamp in front of the caster paints the body in the light of the fire.
	local bodyPart = Instance.new("Part")
	bodyPart.Name = "PyreLamp"
	bodyPart.Anchored, bodyPart.CanCollide, bodyPart.CanQuery, bodyPart.CanTouch = true, false, false, false
	bodyPart.Transparency, bodyPart.Size, bodyPart.CastShadow = 1, Vector3.one * 0.2, false
	local bodyLight = Instance.new("PointLight")
	bodyLight.Color, bodyLight.Range, bodyLight.Brightness = MAGENTA, 16, 0
	bodyLight.Parent = bodyPart
	bodyPart.Parent = self.folder
	table.insert(self.parts, bodyPart)

	-- The black sun is a real ball, so it hides what is behind it.
	local ball = Instance.new("Part")
	ball.Name = "PyreSun"
	ball.Shape = Enum.PartType.Ball
	ball.Anchored, ball.CanCollide, ball.CanQuery, ball.CanTouch, ball.CastShadow = true, false, false, false, false
	ball.Material, ball.Color = Enum.Material.Neon, Color3.fromRGB(5, 1, 10)
	ball.Size = Vector3.one * 0.05
	ball.Transparency = 1
	ball.Parent = self.folder
	table.insert(self.parts, ball)

	local sunAt = self.casterRig:hand() + up * 2
	local throwFrom = sunAt

	local function path(share: number): Vector3
		return throwFrom:Lerp(heart, share) + up * math.sin(math.clamp(share, 0, 1) * math.pi) * 1.6
	end
	local function travel(time: number): number
		return math.clamp((time - CAST) / (HIT - CAST), 0, 1) ^ 1.25
	end
	local function sunRadius(time: number): number
		if time < CAST then
			local grow = outBack(smooth(0.16, 0.78, time)) * 1.35
			return grow * (1 - 0.42 * smooth(CAST - 0.16, CAST - 0.02, time)) * (1 + 0.05 * math.sin(time * 31))
		elseif time < HIT then
			return 1.6
		elseif time < FALL then
			local share = (time - HIT) / (FALL - HIT)
			return 0.95
				+ (5.1 - 0.95) * outBack(math.clamp(share * 2.6, 0, 1))
				+ math.sin(time * 40) * 0.07
				+ share * 0.5
		end
		local share = math.clamp((time - FALL) / (BLAST - 0.07 - FALL), 0, 1)
		return math.max(0, 5.6 * (1 - inCubic(share)) - 0.06)
	end

	-- Poses -------------------------------------------------------------------
	local caster, target = self.casterRig, self.targetRig
	self:at(0.001, function()
		caster:to({
			drop = 0.5,
			body = { pitch = -14, yaw = -18 },
			chest = { pitch = -14, yaw = -14 },
			head = { pitch = -12, yaw = 18 },
			armR = { pitch = 34, roll = 24 },
			armL = { pitch = -36, roll = -26 },
			elbowR = 60,
			elbowL = 34,
			legR = { pitch = -24 },
			legL = { pitch = 42 },
			kneeR = 38,
			kneeL = 48,
		}, 0.24, 3)
	end)
	self:at(0.2, function()
		caster:to({
			drop = 0.12,
			body = { pitch = 8, yaw = 10 },
			chest = { pitch = 14, yaw = 16 },
			head = { pitch = 24, yaw = -12 },
			armR = { pitch = 176, roll = 8 },
			armL = { pitch = -28, roll = -38 },
			elbowR = 6,
			elbowL = 30,
			legR = { pitch = -14, roll = 7 },
			legL = { pitch = 12, roll = -7 },
			kneeR = 10,
			kneeL = 12,
		}, 0.5, 3)
	end)
	self:at(CAST - 0.2, function()
		caster:to({
			drop = 0.35,
			push = -0.4,
			body = { pitch = 18, yaw = 34 },
			chest = { pitch = 20, yaw = 30 },
			head = { pitch = -6, yaw = -48 },
			armR = { pitch = 205, roll = 16 },
			armL = { pitch = 74, roll = -12 },
			elbowR = 34,
			elbowL = 8,
			legR = { pitch = -30, roll = 6 },
			legL = { pitch = 30, roll = -6 },
			kneeR = 34,
			kneeL = 18,
		}, 0.17, 3)
	end)
	self:at(CAST - 0.03, function()
		caster:to({
			drop = 0.85,
			push = 1.3,
			body = { pitch = -26, yaw = -34 },
			chest = { pitch = -22, yaw = -34 },
			head = { pitch = 22, yaw = 44 },
			armR = { pitch = 92, roll = -8 },
			armL = { pitch = -62, roll = -30 },
			elbowR = 0,
			elbowL = 26,
			legR = { pitch = -46 },
			legL = { pitch = 62 },
			kneeR = 22,
			kneeL = 66,
		}, 0.11, 4)
	end)
	self:at(HIT + 0.1, function()
		caster:to({
			drop = 0.7,
			push = 0.9,
			body = { pitch = -18, yaw = -30 },
			chest = { pitch = -12, yaw = -26 },
			head = { pitch = 16, yaw = 40 },
			armR = { pitch = 96, roll = 4 },
			armL = { pitch = -50, roll = -40 },
			elbowR = 14,
			elbowL = 40,
			legR = { pitch = -40 },
			legL = { pitch = 56 },
			kneeR = 20,
			kneeL = 60,
		}, 0.5, 2)
	end)
	-- The hand closes, and the sun falls in.
	self:at(FALL, function()
		caster:to({
			drop = 0.3,
			push = 0.2,
			body = { pitch = 6, yaw = 26 },
			chest = { pitch = 6, yaw = 28 },
			head = { pitch = 2, yaw = -44 },
			armR = { pitch = 72, roll = 30 },
			armL = { pitch = -20, roll = -24 },
			elbowR = 96,
			elbowL = 30,
			legR = { pitch = -22, roll = 6 },
			legL = { pitch = 24, roll = -6 },
			kneeR = 20,
			kneeL = 22,
		}, 0.2, 4)
	end)
	self:at(4.4, function()
		caster:to({
			body = { yaw = 6 },
			chest = { pitch = -6, yaw = 6 },
			head = { pitch = -6, yaw = -8 },
			armR = { pitch = 8, roll = 8 },
			armL = { pitch = -4, roll = -8 },
			elbowR = 16,
			elbowL = 14,
			legR = { pitch = -6, roll = 4 },
			legL = { pitch = 8, roll = -4 },
			kneeR = 4,
			kneeL = 8,
		}, 1.2, 2)
	end)
	self:at(0.5, function()
		target:to({
			drop = 0.4,
			body = { pitch = -6, yaw = 8 },
			chest = { pitch = -8 },
			head = { pitch = 14 },
			armR = { pitch = 66, roll = 6 },
			armL = { pitch = 78, roll = -6 },
			elbowR = 80,
			elbowL = 86,
			legR = { pitch = -22 },
			legL = { pitch = 26 },
			kneeR = 30,
			kneeL = 26,
		}, 0.4, 3)
	end)
	self:at(HIT, function()
		target:to({
			body = { pitch = 34 },
			chest = { pitch = 26 },
			head = { pitch = 34 },
			armR = { pitch = -40, roll = 70 },
			armL = { pitch = -40, roll = -70 },
			legR = { pitch = -30, roll = 12 },
			legL = { pitch = -14, roll = -12 },
			kneeR = 50,
			kneeL = 34,
		}, 0.14, 4)
	end)
	self:at(BLAST + 0.12, function()
		target:to({
			drop = 2.35,
			body = { pitch = 86, yaw = 12 },
			head = { pitch = 8, yaw = 30 },
			armR = { pitch = 30, roll = 74 },
			armL = { pitch = -10, roll = -58 },
			elbowR = 20,
			elbowL = 44,
			legR = { pitch = 6, roll = 16 },
			legL = { pitch = 22, roll = -10 },
			kneeR = 12,
			kneeL = 40,
		}, 0.3, 2)
	end)

	-- Camera, light and colour --------------------------------------------------
	if view then
		local function shot(from: Vector3, look: Vector3, angle: number, roll: number?): View.Shot
			return { from = from, look = look, view = angle, roll = roll }
		end
		view:go(shot(casterFoot + dir * 15 + side * 9 + up * 2.4, casterFoot + up * 5, 58), 0)
		view:go(shot(casterFoot + dir * 11.5 + side * 5.5 + up * 1.4, casterFoot + up * 6, 54, -3), 1, 1.6)
		-- The throw is seen from the side, so the whole streak fits in the picture.
		self:at(CAST - 0.12, function()
			view:go(
				shot(
					casterFoot + dir * span * 0.2 + side * 21 + up * 4.5,
					casterFoot + dir * span * 0.3 + up * 5,
					72,
					3
				),
				0.13,
				3
			)
		end)
		self:at(CAST + 0.03, function()
			view:go(
				shot(casterFoot + dir * span * 0.62 + side * 23 + up * 4.2, casterFoot + dir * span * 0.78 + up * 5, 72),
				HIT - CAST,
				1.3
			)
		end)
		self:at(HIT, function()
			view:go(shot(targetFoot - dir * 17 + side * 21 + up * 2.6, targetFoot + up * 5.5, 62, -3), 0.2, 4)
		end)
		self:at(HIT + 0.21, function()
			view:go(shot(targetFoot - dir * 16 + side * 17.5 + up * 2.2, targetFoot + up * 5, 50, -6), FALL - HIT, 1.4)
		end)
		-- The blast is seen past the caster, who stands dark against it.
		self:at(BLAST, function()
			view:go(shot(casterFoot - dir * 9 + side * 9 + up * 5.5, targetFoot + up * 13, 74, 2), 0)
			view:go(shot(casterFoot - dir * 14 + side * 12.5 + up * 8.5, targetFoot + up * 15, 72), 1.5, 3)
		end)
		self:at(PILLAR_END - 0.15, function()
			view:go(shot(targetFoot - dir * 21 + side * 15 + up * 5.5, targetFoot + up * 5, 62), 1.6, 2)
		end)
		self:at(5.7, function()
			view:go(shot(casterFoot - dir * 9 + side * 5.5 + up * 4.4, targetFoot + up * 2.4 - dir * 6, 58), 1.5, 2)
		end)

		local grade, bloom = view.grade, view.bloom
		self:during(0, LENGTH, function(_, time)
			local dark = self.dark
			grade.Saturation = 0.1 * dark
			grade.Contrast = 0.12 * dark
			grade.Brightness = -0.02 * dark
			grade.TintColor = WHITE:Lerp(Color3.fromRGB(226, 212, 255), dark)
			bloom.Intensity = 0.3 * smooth(0, 0.3, time) * (1 - smooth(5.6, LENGTH, time))
		end)
	end

	self:during(0, LENGTH, function(_, time)
		local dark = smooth(0, 0.42, time) * 0.34 + smooth(HIT - 0.05, HIT + 0.14, time) * 0.22
		dark -= smooth(BLAST, BLAST + 0.06, time) * 0.12
		self.dark = dark * (1 - smooth(4.4, LENGTH - 0.5, time))
		self.power = smooth(0, 0.1, time) * (1 - smooth(LENGTH - 0.6, LENGTH - 0.05, time))
		-- Flames burn at a steady heat, flare up at the blast and cool slowly.
		self.heat = 2 + (if time > BLAST then 1.4 * math.exp(-(time - BLAST) * 2.2) else 0)
	end)

	-- Sky and ground light -------------------------------------------------------
	self:during(0.1, 6.6, function(_, time)
		paint:dome(
			(smooth(0.1, 0.7, time) * 0.8 + smooth(HIT, HIT + 0.16, time) * 0.18) * (1 - smooth(4.6, 6.5, time)),
			time,
			0.22 * smooth(HIT, HIT + 0.2, time) * (1 - smooth(FALL, BLAST - 0.06, time))
				+ (
					if time > BLAST
						then 0.62 * math.exp(-(time - BLAST) * 5) + 0.42 * math.exp(-(time - BLAST) * 0.55)
						else 0
				),
			dir
		)
	end)
	self:during(0, LENGTH, function(_, time)
		local radius = sunRadius(time)
		-- The veil hides most of the light on the ground, so the lamps shine harder behind it.
		local gain = 1 / math.max(0.1, 1 - self.dark * 0.9)
		sunLamp.Position = sunAt + up * 1.5
		sunLight.Brightness = if time < BLAST - 0.05
			then math.min(radius, 1.6) * 5 * gain * (0.85 + 0.3 * math.noise(time * 13, 2))
			else 0
		sunLight.Range = 22 + math.min(radius, 5) * 6
		local after = time - BLAST
		bodyPart.Position = casterFoot
			+ dir * (if after > 0 then 4.5 else 3.5)
			+ side * (if after > 0 then -4 else 3)
			+ up * (if after > 0 then 4.5 else 1.2)
		bodyLight.Brightness = gain
			* (0.8 + 0.4 * math.noise(time * 17, 5))
			* (
				if after > 0
					then 34 * math.exp(-after * 0.7)
					else 14 * smooth(0.1, 0.5, time) * (1 - smooth(CAST + 0.1, HIT, time))
			)
		groundLight.Brightness = if after > 0
			then 9 * gain * math.exp(-after * 0.8) * (0.82 + 0.36 * math.noise(time * 15, 7))
			else 0
		groundLight.Color = Color3.fromRGB(226, 120, 255):Lerp(VIOLET, smooth(0, 0.7, after))
	end)

	-- 1. Anticipation --------------------------------------------------------------
	self:at(0.02, function()
		self.sounds:play("gather", casterFoot, 1)
	end)
	-- The sun and its corona, from the hand to the end of the eclipse.
	self:during(0.16, BLAST - 0.05, function(_, time)
		if time < CAST then
			sunAt = sunAt:Lerp(caster:hand() + up * (1.1 + sunRadius(time) * 0.9), if time < 0.3 then 1 else 0.35)
			throwFrom = sunAt
		else
			sunAt = path(travel(time))
		end
		local radius = sunRadius(time)
		ball.Transparency = if radius > 0.05 then 0 else 1
		ball.Size = Vector3.one * math.max(0.05, radius * 2)
		ball.Position = sunAt

		local eye = paint.eye
		local right, over = eye.RightVector, eye.UpVector
		local size = if time < HIT then 1 else 0.62
		local flare = 1 + 0.16 * math.noise(time * 6, 4)
		local fallIn = smooth(FALL, BLAST - 0.07, time)
		local middle = sunAt - eye.LookVector * radius * 0.1
		-- Dark corona, bright corona and a thin hot rim. Each turns at its own speed.
		paint:band({
			center = middle,
			right = right,
			forward = over,
			inner = radius * 0.9,
			outer = radius * (1 + 2.1 * size * flare) * (1 - fallIn * 0.3),
			row = math.floor(time * 15),
			repeats = 1,
			shift = -time * 0.35,
			tint = SHADE,
			alpha = 0.92,
			rough = 0.22,
			seed = 1.3,
			segments = 40,
		})
		paint:band({
			center = middle,
			right = right,
			forward = over,
			inner = radius * 0.95,
			outer = radius * (1 + 1.25 * size * flare) * (1 - fallIn * 0.2),
			row = math.floor(time * 18) + 3,
			repeats = 1,
			shift = time * 0.5,
			rough = 0.16,
			seed = 4.1,
			segments = 44,
		})
		paint:band({
			center = middle,
			right = right,
			forward = over,
			inner = radius * 0.985,
			outer = radius * 1.07 + 0.05,
			from = 0.6,
			to = 0.61,
			repeats = 0.02,
			shift = 0.62,
			tint = LILAC,
			segments = 44,
		})
		-- Tilted discs of flowing fire.
		for index = (if time < HIT then 1 else 2), 2 do
			-- Fixed to the camera, so a disc always shows as an open ellipse.
			local tilt = eye.Rotation
				* CFrame.Angles(0, 0, math.rad(if index == 1 then 20 else -34) + math.sin(time * 3 + index) * 0.12)
				* CFrame.Angles(math.rad(if index == 1 then 20 else 28), 0, 0)
			if time > HIT then
				paint:band({
					center = sunAt,
					right = tilt.RightVector,
					forward = tilt.LookVector,
					inner = radius * 1.5,
					outer = radius * 1.56 + 0.05,
					from = 0.6,
					to = 0.61,
					repeats = 0.02,
					shift = 0.62,
					tint = LILAC,
					alpha = 1 - fallIn,
					segments = 64,
				})
				continue
			end
			paint:band({
				center = sunAt,
				right = tilt.RightVector,
				forward = tilt.LookVector,
				inner = radius * (if index == 1 then 1.35 else 1.75),
				outer = radius * (if index == 1 then 2.0 else 2.15),
				repeats = 2,
				shift = -time * (if index == 1 then 2.2 else 3),
				from = if index == 1 then 0.02 else 0.55,
				to = if index == 1 then 0.42 else 0.72,
				alpha = smooth(0.3, 0.7, time) * (1 - fallIn),
				alphaOuter = 0.1 * (1 - fallIn),
				segments = 36,
			})
		end
	end)

	-- Embers and dark scraps fall into the sun on spirals.
	local function inhale(center: () -> Vector3, reach: number, life: number, size: number, dark: boolean)
		local angle, height = between(0, math.pi * 2), between(-0.35, 0.8)
		local start = reach * between(0.7, 1.15)
		local turns = between(1.4, 2.8)
		local tilt = CFrame.fromOrientation(between(-0.5, 0.5), 0, between(-0.5, 0.5))
		paint:add({
			at = center() + Vector3.new(math.cos(angle), height, math.sin(angle)) * start,
			life = life,
			size = size,
			grow = size * 0.35,
			aspect = if dark then 0.55 else 0.3,
			cells = Cells.flick,
			mode = "streak",
			tint = if dark then SHADE else WHITE,
			fadeIn = 0.25,
			layer = if dark then 1 else 3,
			path = function(share)
				local left = (1 - share) ^ 1.7
				local a = angle + share * share * turns * 2.4
				return center()
					+ tilt:VectorToWorldSpace(
						Vector3.new(math.cos(a) * start, height * start * 0.8, math.sin(a) * start) * left
					)
			end,
		})
	end
	local function sun(): Vector3
		return sunAt
	end
	local debt = 0
	self:during(0.05, CAST - 0.2, function(share, _, dt)
		debt += dt * (46 + 60 * share) * quality
		while debt > 1 do
			debt -= 1
			inhale(sun, between(6, 11), between(0.35, 0.6), between(0.9, 2), random:NextNumber() < 0.4)
		end
	end)
	-- Long wisps climb from the ground to the sun.
	for index = 1, many(5) do
		local angle = index / 5 * math.pi * 2 + between(-0.3, 0.3)
		local dark = index % 3 == 0
		local start = 0.12 + index * 0.05
		self:during(start, CAST - 0.03, function(share, time)
			local points = {}
			local grown = smooth(0, 0.45, share)
			local eaten = smooth(0.6, 1, share)
			local steps = if quality < 1 then 16 else 30
			for step = 0, steps do
				local s = eaten + (grown - eaten) * step / steps
				local a = angle + s * 6.5 + time * 2.6
				local wide = (1 - s) ^ 1.3 * 4.6 + 0.1
				local floor = casterFoot + up * 0.4
				points[step + 1] = Vector3.new(sunAt.X, floor.Y + (sunAt.Y - floor.Y) * s ^ 1.5, sunAt.Z)
					+ Vector3.new(math.cos(a), 0, math.sin(a)) * wide
					+ up * math.sin(s * 9 + time * 7 + index) * 0.35 * (1 - s)
			end
			paint:ribbon(points, function(s)
				return (0.05 + 0.5 * math.sin(math.pi * s) ^ 0.8) * (if dark then 1.6 else 0.7)
			end, function(s)
				return smooth(0, 0.25, s) * (if dark then 0.9 else 1)
			end, {
				from = if dark then 0.05 else 0.56,
				to = if dark then 0.3 else 0.74,
				repeats = 1.1,
				shift = -time * 1.6 + index * 0.31,
				tint = if dark then SHADE else Color3.new(0.9, 0.5, 1),
			})
		end)
	end
	-- A crown of low fire round the feet, on a dark pool.
	paint:add({
		at = casterFoot + up * 0.06,
		life = 2.6,
		size = 3,
		grow = 17,
		ease = 3,
		cells = Cells.scorch,
		mode = "ground",
		tint = INK,
		alpha = 0.78,
		fadeIn = 0.12,
		fadeOut = 0.6,
		layer = -6,
	})
	self:during(0.1, 1.9, function(_, time)
		local grow = outCubic(smooth(0.1, 0.8, time))
		local fade = 1 - smooth(CAST + 0.1, 1.85, time)
		local wide = 1 + 1.4 * smooth(CAST - 0.02, CAST + 0.3, time)
		for index = 2, 1, -1 do -- The dark ring first, so it stays behind.
			paint:band({
				center = casterFoot + up * 0.05,
				right = Vector3.xAxis,
				forward = -Vector3.zAxis,
				inner = (2.6 + index * 0.7) * wide,
				outer = (3 + index * 1.1) * wide,
				lift = (if index == 1 then 3.1 else 2.1) * grow * fade,
				row = math.floor(time * 16) + index * 3,
				repeats = 1,
				shift = time * (if index == 1 then 0.25 else -0.18),
				tint = if index == 1 then WHITE else SHADE,
				alpha = fade,
				rough = 0.12,
				seed = index * 2,
			})
		end
	end)
	-- Thin arcs jump out of the sun.
	local function arcs(count: number, reach: () -> number, thick: number)
		local eye = paint.eye
		for index = 1, count do
			local a = index / count * math.pi * 2 + between(-0.4, 0.4)
			local out = eye.RightVector * math.cos(a) + eye.UpVector * math.sin(a)
			local bend = eye.RightVector * -math.sin(a) + eye.UpVector * math.cos(a)
			local curl, long, seed = between(-1, 1) * 1.2, between(0.7, 1.3), between(0, 90)
			local start, life = self.time, between(0.1, 0.2)
			self:during(start, start + life, function(share)
				local radius = reach()
				local points = {}
				for step = 0, 9 do
					local s = step / 9
					points[step + 1] = sunAt
						+ out * radius * (0.98 + 1.7 * long * s * outCubic(share + 0.2))
						+ bend * radius * (curl * s * s + math.noise(s * 5, seed) * 0.5 * s)
				end
				paint:ribbon(points, function(s)
					return thick * radius * (1 - s) ^ 0.7 * (1 - share)
				end, function(s)
					return 1 - s * 0.3
				end, {
					from = 0.6,
					to = 0.61,
					repeats = 0.02,
					shift = 0.62,
					tint = if index % 3 == 0 then MAGENTA else LILAC,
				})
			end)
		end
	end
	for index = 0, 6 do
		self:at(0.5 + index * 0.085, function()
			arcs(many(3), function()
				return sunRadius(self.time)
			end, 0.16)
		end)
	end

	-- 2. Cast ------------------------------------------------------------------------
	self:at(CAST, function()
		self.sounds:play("cast", casterFoot, 1)
		if view then
			view:shake(0.5)
			view:kick(12)
		end
		local eye = throwFrom
		for index, item in
			{
				{ Cells.starDark, 8, 21, 0.17, 3 },
				{ Cells.star, 7, 17, 0.13, 6 },
				{ Cells.glint, 3, 11, 0.09, 7 },
			} :: { any }
		do
			paint:add({
				at = eye,
				life = item[4],
				size = item[2],
				grow = item[3],
				cells = item[1],
				angle = index * 0.6,
				layer = item[5],
				fadeOut = 0.6,
			})
		end
		for _ = 1, many(5) do
			paint:add({
				at = eye - dir * between(0, 2) + Vector3.new(between(-1, 1), between(-1, 1), between(-1, 1)),
				velocity = -dir * between(6, 20) + up * between(2, 9) + side * between(-9, 9),
				drag = 4,
				life = between(0.35, 0.55),
				size = 3,
				grow = between(6, 9),
				cells = either(Cells.burst, Cells.burstB),
				angle = between(0, 6),
				spin = between(-2, 2),
				layer = 4,
			})
		end
		self:dust(casterFoot, 9, 13)
	end)
	self:during(CAST, CAST + 0.34, function(share, time)
		-- A ring of fire opens round the line of the throw.
		for index = 1, 2 do
			local radius = 1.5 + 9.5 * outCubic(share) * (if index == 1 then 1 else 0.72)
			paint:band({
				center = throwFrom + dir * (index * 1.6 + 5 * share),
				right = side,
				forward = up,
				inner = radius,
				outer = radius + (2.6 - 1.6 * share),
				lift = -2.2,
				row = math.floor(time * 24) + index,
				repeats = 1,
				shift = share * 0.5,
				tint = if index == 1 then WHITE else SHADE,
				alpha = 1 - smooth(0.55, 1, share),
				rough = 0.12,
				seed = index,
			})
		end
	end)

	-- 3. Travel ------------------------------------------------------------------------
	-- Three ribbons coil round the flight path. The dark one is the widest.
	for index = 1, 4 do
		local dark = index == 3
		local phase = index / 3 * math.pi * 2 + (if index == 4 then 1 else 0)
		self:during(CAST, HIT + 0.3, function(_, time)
			local head = travel(time)
			local tail = math.max(0, travel(time - 0.34) - 0.04) + smooth(HIT, HIT + 0.3, time) * 0.4
			if head - tail < 0.01 then
				return
			end
			local points = {}
			local steps = if quality < 1 then 14 else 26
			for step = 0, steps do
				local s = tail + (head - tail) * step / steps
				local behind = 1 - step / steps
				local a = s * 17 + phase - time * 10
				local wide = (0.9 + 2.5 * behind ^ 0.8) * (if dark then 1.2 else 1)
				points[step + 1] = path(s) + side * math.cos(a) * wide + up * math.sin(a) * wide * 0.85
			end
			paint:ribbon(points, function(s)
				return (if dark then 2 else 1.25) * math.sin(math.pi * math.clamp(s * 0.9 + 0.08, 0, 1)) ^ 0.7 + 0.15
			end, function(s)
				return smooth(0, 0.35, s)
			end, {
				from = if dark then 0.02 else 0.5,
				to = if dark then 0.42 else 0.78,
				repeats = 1.6,
				shift = -time * 4 + index * 0.27,
				tint = if dark then SHADE else WHITE,
			})
		end)
	end
	-- Flames that fall behind the sun, and the wake they leave on the ground.
	local steps = many(16)
	for index = 0, steps do
		local share = index / steps
		local time = CAST + (HIT - CAST) * share ^ (1 / 1.25)
		self:at(time, function()
			local at = path(share)
			paint:add({
				at = at,
				velocity = -dir * between(2, 9) + up * between(-1, 4) + side * between(-4, 4),
				drag = 3,
				rise = 6,
				life = between(0.34, 0.5),
				size = 2.2,
				grow = between(3.6, 5.6),
				cells = either(Cells.burst, Cells.burstB),
				angle = between(0, 6),
				layer = 2,
			})
			if index % 2 == 0 then
				paint:add({
					at = at,
					velocity = -dir * 5 + up * between(1, 4),
					drag = 2,
					life = between(0.7, 1.1),
					size = 3,
					grow = between(8, 11),
					cells = Cells.smoke,
					angle = between(0, 6),
					alpha = 0.7,
					fadeOut = 0.3,
				})
			end
		end)
		if share > 0.08 and share < 0.86 then
			local wake = share
			self:at(time + 0.05, function()
				local spot = ground(path(wake)) + side * between(-0.7, 0.7)
				paint:add({
					at = spot + up * 0.05,
					life = 4.4 + between(0, 0.6),
					size = 4,
					grow = between(6, 8),
					ease = 6,
					cells = Cells.scorch,
					mode = "ground",
					angle = between(0, 6),
					tint = INK,
					alpha = 0.85,
					fadeOut = 0.6,
					layer = -5,
				})
				for _ = 1, 2 do
					paint:add({
						at = spot + side * between(-1.6, 1.6) + dir * between(-1, 1),
						life = between(0.5, 1),
						size = 1,
						grow = between(4, 7.5),
						ease = 5,
						aspect = 0.72,
						cells = Cells.tongue,
						loop = 16,
						phase = between(0, 8),
						mode = "root",
						fadeOut = 0.55,
						layer = 1,
						wait = between(0, 0.06),
					})
				end
				if index % 3 == 0 then
					paint:add({
						at = spot + up * 0.09,
						life = 2.6,
						size = 7,
						cells = Cells.cracks,
						mode = "ground",
						angle = between(0, 6),
						fadeOut = 0.25,
						tintEnd = DEEP,
						layer = -4,
					})
				end
			end)
		end
	end

	-- 4a. Eclipse ------------------------------------------------------------------------
	self:at(HIT, function()
		self.sounds:play("swallow", heart, 1)
		if view then
			view:shake(0.62)
			view:kick(9)
		end
		for index = 1, 2 do
			paint:add({
				at = heart,
				life = 0.14 + index * 0.03,
				size = 8,
				grow = if index == 1 then 30 else 24,
				cells = if index == 1 then Cells.starDark else Cells.star,
				angle = between(0, 6),
				layer = if index == 1 then 2 else 5,
				fadeOut = 0.5,
			})
		end
		self:dust(targetFoot, 12, 18)
		self.rocks:lift(targetFoot, many(18), 7, 16, BLAST - HIT, side - dir)
		paint:add({
			at = targetFoot + up * 0.06,
			life = 5.6,
			size = 8,
			grow = 40,
			ease = 5,
			cells = Cells.scorch,
			mode = "ground",
			tint = INK,
			alpha = 0.9,
			fadeOut = 0.7,
			layer = -6,
		})
	end)
	self:during(HIT, BLAST, function(share, time)
		-- Fire stands in rings round the eclipse and is pulled inwards as it falls.
		local fallIn = smooth(FALL, BLAST - 0.04, time)
		local open = outCubic(math.clamp(share * 3.4, 0, 1))
		for index = 1, 3 do
			local radius = (5.2 + index * 2) * open * (1 - fallIn * 0.8)
			paint:band({
				center = targetFoot + up * 0.05,
				right = Vector3.xAxis,
				forward = -Vector3.zAxis,
				inner = radius,
				outer = radius * 0.93,
				lift = (if index == 2 then 3.4 else 2.4) * (1 + fallIn) * open,
				row = math.floor(time * 17) + index * 2,
				repeats = if index == 3 then 2 else 1,
				shift = time * (if index % 2 == 0 then 0.8 else -0.6),
				tint = if index == 2 then SHADE else WHITE,
				alpha = open * (1 - fallIn),
				rough = 0.14,
				seed = index * 1.9,
				segments = 40,
			})
		end
	end)
	local pull = 0
	self:during(HIT + 0.08, BLAST - 0.16, function(share, _, dt)
		pull += dt * (90 + 130 * share) * quality
		while pull > 1 do
			pull -= 1
			inhale(function()
				return heart
			end, between(16, 26), between(0.24, 0.42), between(1.6, 4), random:NextNumber() < 0.42)
		end
	end)
	for index = 0, 5 do
		self:at(HIT + 0.14 + index * 0.08, function()
			arcs(many(5), function()
				return sunRadius(self.time)
			end, 0.09)
		end)
	end
	-- The moment before: all light runs into one point in the dark.
	self:at(FALL + 0.02, function()
		paint:add({
			at = heart,
			life = BLAST - FALL,
			size = 34,
			grow = 2,
			ease = 1.6,
			cells = Cells.glow,
			tint = MAGENTA,
			alpha = 0.7,
			fadeIn = 0.4,
			layer = 6,
		})
		paint:add({
			at = heart,
			life = BLAST - FALL,
			size = 26,
			grow = 5,
			ease = 1.4,
			cells = Cells.star,
			fadeIn = 0.5,
			spin = 3,
			layer = 7,
		})
	end)
	self:at(BLAST - 0.1, function()
		self.sounds:play("silence", heart, 1)
		paint:add({ at = heart, life = 0.12, size = 4, grow = 24, ease = 1, cells = Cells.glint, layer = 9 })
		paint:add({
			at = heart,
			life = 0.1,
			size = 14,
			grow = 3,
			ease = 1,
			cells = Cells.glow,
			tint = MAGENTA,
			alpha = 0.8,
			layer = 8,
		})
	end)

	-- 4b. Blast -----------------------------------------------------------------------------
	self:at(BLAST, function()
		self.sounds:play("blast", heart, 1)
		ball.Transparency = 1
		if view then
			view:shake(1)
			view:kick(16)
		end
		-- Spikes: black ones reach further than white ones.
		for _, item in
			{
				{ Cells.starDark, 96, 170, 0.24, 3, 0.3 },
				{ Cells.starDark, 70, 130, 0.2, 5, 1.7 },
				{ Cells.star, 76, 128, 0.17, 7, 0.9 },
				{ Cells.star, 54, 92, 0.13, 8, 2.4 },
			} :: { any }
		do
			paint:add({
				at = heart + up * 2,
				life = item[4],
				size = item[2],
				grow = item[3],
				ease = 3,
				cells = item[1],
				angle = item[6],
				layer = item[5],
				fadeOut = 0.55,
				fadeIn = 0.04,
			})
		end
		if not setup.calm then
			paint:add({
				at = heart + up * 3,
				life = 0.12,
				size = 200,
				grow = 230,
				cells = Cells.rays,
				tint = INK,
				layer = 2,
				fadeOut = 0.4,
			})
		end
		paint:add({
			at = heart + up * 2,
			life = 0.34,
			size = 30,
			grow = 64,
			cells = Cells.glow,
			tint = MAGENTA,
			tintEnd = VIOLET,
			alpha = 0.55,
			fadeOut = 0.1,
			layer = -2,
		})
		-- Fireballs. The early ones are the largest. Dark copies behind them keep the outline.
		for index = 1, many(15) do
			local out = around()
			local speed = between(10, 34)
			local wait = (index - 1) * 0.007
			local at = targetFoot + up * between(2, 9) + out * between(0, 6)
			local velocity = out * speed + up * between(6, 34)
			local size, turnTo = between(24, 40), between(0, 6)
			local sheet = either(Cells.burst, Cells.burstB)
			local life = between(0.5, 0.85)
			paint:add({
				at = at,
				velocity = velocity,
				drag = 3.6,
				rise = 5,
				life = life * 1.15,
				size = 7,
				grow = size * 1.22,
				ease = 4,
				cells = Cells.burst,
				angle = turnTo,
				spin = 0.3,
				tint = SHADE,
				wait = wait,
				layer = 0,
			})
			paint:add({
				at = at,
				velocity = velocity,
				drag = 3.6,
				rise = 5,
				life = life,
				size = 7,
				grow = size,
				ease = 4,
				cells = sheet,
				angle = turnTo,
				spin = 0.3,
				tintEnd = Color3.new(0.75, 0.6, 0.9),
				wait = wait,
				layer = 1,
			})
		end
		-- Splinters of light and ink.
		for index = 1, many(56) do
			local out = (around() + up * between(0.1, 1.7)).Unit
			local dark = index % 5 < 2
			paint:add({
				at = heart + out * between(2, 5),
				velocity = out * between(45, 120),
				drag = 3.4,
				rise = -16,
				life = between(0.3, 0.75),
				size = between(4, 10),
				grow = 1,
				ease = 1,
				aspect = if dark then 0.3 else 0.16,
				cells = Cells.flick,
				mode = "streak",
				tint = if dark then SHADE else WHITE,
				layer = if dark then 4 else 6,
				floor = targetFoot.Y + 0.3,
			})
		end
		self.rocks:throw(targetFoot, many(26), casterFoot)
		self:dust(targetFoot, 26, 34)
		-- Smoke stands behind the fire and stays after it.
		for index = 1, many(22) do
			local out = around()
			paint:add({
				at = targetFoot + out * between(2, 9) + up * between(1, 12),
				velocity = out * between(3, 15) + up * between(5, 20),
				drag = 1.5,
				rise = 1.6,
				life = between(2.2, 4.2),
				size = 9,
				grow = between(20, 34),
				ease = 3,
				cells = Cells.smoke,
				angle = between(0, 6),
				spin = between(-0.3, 0.3),
				alpha = 0.95,
				fadeIn = 0.05,
				fadeOut = 0.5,
				wait = index * 0.016,
			})
		end
		-- The scar.
		paint:add({
			at = targetFoot + up * 0.12,
			life = LENGTH - BLAST - 0.25,
			size = 20,
			grow = 42,
			ease = 12,
			cells = Cells.cracks,
			mode = "ground",
			tint = WHITE,
			tintEnd = DEEP,
			fadeOut = 0.72,
			layer = -4,
		})
	end)
	self:at(BLAST + 0.03, function()
		self.hold = if setup.calm then 0.05 else HOLD
	end)
	-- The pillar: dark collars, bright collars, and a hot core that shows between the tongues.
	self:during(BLAST + 0.03, PILLAR_END + 0.25, function(share, time)
		local rise = outCubic(math.clamp(share * 5.5, 0, 1))
		local thin = 1 - 0.86 * smooth(0.45, 1, share)
		local pulse = 1 + 0.1 * math.sin(time * 26) * (1 - share)
		local gone = 0.5 * smooth(0.7, 1, share) -- The foot burns out first.
		local function part(width: number, flare: number, top: number): (number) -> (number, number)
			return function(s)
				local radius = width * thin * pulse * (1 + 0.55 * math.exp(-s * 7) + flare * s ^ 2)
				local alpha = (1 - smooth(top, 1, s)) * smooth(gone - 0.16, gone + 0.04, s + 0.04 * (1 - gone))
				return radius, alpha * (1 - smooth(0.74, 1, share))
			end
		end
		local sway = 5
		paint:column(targetFoot, 64 * rise, part(7.6, 0.9, 0.55), {
			scroll = time * 1.7,
			turn = time * 1.6,
			stretch = 0.9,
			wraps = 2,
			tint = SHADE,
			sway = sway,
			time = time,
		})
		paint:column(targetFoot, 62 * rise, part(4.8, 0.7, 0.6), {
			scroll = time * 2.6,
			turn = -time * 2.2,
			stretch = 0.8,
			wraps = 1,
			sway = sway,
			time = time,
		})
		paint:column(targetFoot, 58 * rise, part(2.3, 0.5, 0.5), {
			scroll = time * 3.6,
			turn = time * 3,
			stretch = 0.4,
			wraps = 1,
			tint = LILAC,
			sway = sway,
			time = time,
			sides = 10,
		})
		-- Collars of tongues tear the outline. Each one leans the same way, so the pillar turns.
		paint:pillar(targetFoot, 62 * rise, part(5.6, 0.9, 0.55), {
			collars = if quality < 1 then 4 else 6,
			climb = 4.5,
			tall = 21,
			flare = 6,
			frames = 20,
			repeats = 1,
			lean = 0.5,
			sway = sway,
			time = time,
			segments = 22,
		})
	end)
	-- Whirling walls of tongues open like a flower, one after the other. Dark ones stand between bright ones.
	for index = 1, 6 do
		local start = BLAST + 0.01 + index * 0.035
		local dark = index % 2 == 1
		local tilt = CFrame.fromOrientation(math.rad(between(-8, 8)), 0, math.rad(between(-8, 8)))
		self:during(start, start + 0.8, function(share, time)
			local radius = 2.5 + (9 + index * 3.2) * outCubic(share)
			paint:band({
				center = targetFoot + up * 0.1,
				right = tilt.RightVector,
				forward = tilt.LookVector,
				inner = radius * 0.8,
				outer = radius * 1.25 + 4,
				lift = (25 - index * 2) * math.sin(math.pi * math.clamp(share * 0.8 + 0.2, 0, 1)) ^ 0.8,
				row = math.floor(time * 20) + index * 3,
				repeats = 2 + index % 2,
				shift = -time * 0.5,
				lean = 0.55 + share * 0.5,
				tint = if dark then SHADE else WHITE,
				alpha = 1 - smooth(0.55, 1, share),
				rough = 0.24,
				seed = index * 1.1,
				segments = 36,
			})
		end)
	end
	-- Fire swirls flat over the ground, under everything else.
	for index = 1, 2 do
		self:during(BLAST + 0.02 * index, BLAST + 0.75 + index * 0.2, function(share, time)
			local radius = 3 + (20 + index * 9) * outCubic(share)
			paint:band({
				center = targetFoot + up * (0.1 + index * 0.05),
				right = Vector3.xAxis,
				forward = -Vector3.zAxis,
				inner = radius * 0.3,
				outer = radius,
				repeats = 2,
				shift = -time * (0.9 - index * 0.25),
				lean = -0.8,
				from = index * 0.31,
				to = index * 0.31 + 0.55,
				tint = if index == 1 then SHADE else WHITE:Lerp(VIOLET, smooth(0.1, 0.7, share)),
				alpha = 0.9 * (1 - smooth(0.25, 0.9, share)),
				alphaOuter = 0,
				segments = 44,
			})
		end)
	end
	-- Shock fronts: walls of tongues that run along the ground.
	for index, item in { { 0.02, 0.75, 50, 6 }, { 0.09, 0.8, 39, 8 }, { 0.42, 0.7, 34, 4.5 } } do
		self:during(BLAST + item[1], BLAST + item[1] + item[2], function(share, time)
			local radius = 4 + item[3] * outCubic(share)
			paint:band({
				center = targetFoot + up * 0.05,
				right = Vector3.xAxis,
				forward = -Vector3.zAxis,
				inner = radius,
				outer = radius * 1.06 + 1,
				lift = item[4] * (1 - share) ^ 0.7,
				row = math.floor(time * 20) + index * 3,
				repeats = 3,
				shift = time * 0.2,
				tint = if index == 2 then SHADE else WHITE,
				alpha = 1 - smooth(0.6, 1, share),
				rough = 0.09,
				seed = index * 3,
				segments = 60,
			})
		end)
	end
	-- Thin halos shoot out round the pillar at different angles.
	for index, item in { { 0.05, 14, 0.5, 30, 12 }, { 0.12, 25, 0.55, 33, -9 }, { 0.44, 9, 0.6, 26, 6 } } do
		local lean = CFrame.fromOrientation(math.rad(item[5]), index * 2, math.rad(item[5] * 0.7))
		self:during(BLAST + item[1], BLAST + item[1] + item[3], function(share)
			local radius = 3 + item[4] * outCubic(share)
			paint:band({
				center = targetFoot + up * (item[2] + share * 3),
				right = lean.RightVector,
				forward = lean.LookVector,
				inner = radius,
				outer = radius + 1.5 * (1 - share) + 0.12,
				from = 0.6,
				to = 0.61,
				repeats = 0.02,
				shift = 0.62,
				tint = LILAC:Lerp(MAGENTA, share),
				alpha = 1 - smooth(0.5, 1, share),
				alphaOuter = 0.25 * (1 - share),
				segments = 64,
			})
		end)
	end
	-- Flames peel off the pillar while it burns.
	local peel = 0
	self:during(BLAST + 0.08, PILLAR_END - 0.2, function(share, _, dt)
		peel += dt * (40 - 20 * share) * quality
		while peel > 1 do
			peel -= 1
			local out = around()
			local height = between(0, 1) ^ 1.3
			local big, dark = random:NextNumber() < 0.3, random:NextNumber() < 0.24
			paint:add({
				at = targetFoot + out * (4 + height * 3) + up * (2 + height * 36),
				velocity = out * between(3, 11) + up * between(16, 38),
				drag = 1.4,
				rise = 8,
				life = between(0.42, 0.8),
				size = 4,
				grow = (if big then between(12, 18) else between(8, 14)) * (1 - share * 0.4),
				ease = 3,
				cells = if not big then Cells.flick elseif dark then Cells.burst else either(Cells.burst, Cells.burstB),
				angle = if big then between(0, 6) else between(-0.5, 0.5),
				tint = if dark then SHADE else WHITE,
				layer = if dark then 0 else 1,
			})
		end
	end)
	-- Tall tongues grow round the foot of the pillar.
	for index = 1, many(18) do
		local angle = index / 18 * math.pi * 2 + between(-0.15, 0.15)
		local radius = between(6, 15)
		self:at(BLAST + 0.1 + radius * 0.012, function()
			paint:add({
				at = targetFoot + Vector3.new(math.cos(angle), 0, math.sin(angle)) * radius,
				life = between(1, 1.9),
				size = 2,
				grow = between(9, 17) * (1.25 - radius / 24),
				ease = 6,
				aspect = 0.72,
				cells = Cells.tongue,
				loop = between(14, 19),
				phase = between(0, 8),
				mode = "root",
				fadeOut = 0.62,
				layer = 2,
			})
		end)
	end
	-- A second, lower beat keeps the pillar alive.
	self:at(BLAST + 0.42, function()
		self.sounds:play("roar", heart, 1)
		if view then
			view:shake(0.6)
			view:kick(5)
		end
	end)

	-- 5. Aftermath ------------------------------------------------------------------------------
	local ember = 0
	self:during(BLAST + 0.3, 6.3, function(share, _, dt)
		ember += dt * 58 * (1 - share) ^ 1.2 * quality
		while ember > 1 do
			ember -= 1
			local out = around()
			paint:add({
				at = targetFoot + out * between(1, 19) + up * between(0.2, 5),
				velocity = out * between(-1, 3) + up * between(2, 8),
				drag = 0.5,
				rise = between(-0.5, 1.5),
				life = between(0.9, 2),
				size = between(0.3, 0.85),
				grow = 0.05,
				ease = 1,
				cells = Cells.glint,
				angle = between(0, 1.5),
				spin = between(-3, 3),
				tint = either(MAGENTA, LILAC),
				tintEnd = VIOLET,
				layer = 5,
			})
		end
	end)
	-- Fires burn on in the scar, tall in the middle and small at the rim, and go out one by one.
	for index = 1, many(30) do
		local away = between(0, 1) ^ 0.7
		local start = 2.9 + between(0, 0.9)
		local size = (2.4 + 10 * (1 - away) ^ 1.3) * between(0.7, 1.3)
		paint:add({
			at = targetFoot + around() * (1.5 + 18 * away),
			wait = start,
			life = between(1.4, 2.2) + 1.8 * (1 - away) * between(0.6, 1),
			size = 0.6,
			grow = size,
			ease = 4,
			aspect = between(0.55, 0.95),
			cells = Cells.tongue,
			loop = between(10, 16),
			phase = between(0, 8),
			mode = "root",
			fadeOut = 0.66,
			tint = if index % 5 == 0 then SHADE else WHITE,
			layer = if index % 5 == 0 then 0 else 1,
		})
	end
	for index = 1, many(12) do
		paint:add({
			at = targetFoot + around() * between(1, 9) + up,
			wait = 3.6 + index * 0.13,
			velocity = up * between(4, 7) + around() * 1.5,
			drag = 0.3,
			life = between(1.5, 2.4),
			size = 3,
			grow = between(9, 14),
			cells = Cells.smoke,
			angle = between(0, 6),
			spin = between(-0.3, 0.3),
			alpha = 0.5,
			fadeIn = 0.2,
			fadeOut = 0.35,
		})
	end
	self:at(3.6, function()
		self.sounds:play("burn", targetFoot, 1)
	end)
end

-- A low ring of dust that rolls outwards.
function Attack.dust(self: Attack, center: Vector3, reach: number, count: number)
	local random = self.random
	for index = 1, math.max(1, math.floor(count * self.paint.quality)) do
		local angle = index / count * math.pi * 2 + random:NextNumber(-0.2, 0.2)
		local out = Vector3.new(math.cos(angle), 0, math.sin(angle))
		self.paint:add({
			at = center + out * reach * 0.15 + Vector3.yAxis * 0.8,
			velocity = out * reach * random:NextNumber(2.2, 3.4) + Vector3.yAxis * random:NextNumber(0.5, 2.5),
			drag = 3.2,
			life = random:NextNumber(0.6, 1.15),
			size = reach * 0.12,
			grow = reach * random:NextNumber(0.3, 0.5),
			cells = Cells.smoke,
			angle = random:NextNumber(0, 6),
			alpha = 0.6,
			fadeOut = 0.25,
		})
	end
end

function Attack.new(paint: Paint.Paint, folder: Folder, setup: Setup): Attack
	local camera = Workspace.CurrentCamera
	local random = Random.new(20261224)
	local self = setmetatable(
		{
			paint = paint,
			view = if setup.ownsView and camera then View.new(camera, setup.cinematic, setup.calm) else nil,
			casterRig = Rig.new(setup.caster),
			targetRig = Rig.new(setup.target),
			rocks = Rocks.new(folder, random),
			sounds = Sounds.new(folder, setup.silent),
			events = {},
			painters = {},
			time = 0,
			hold = 0,
			power = 0,
			dark = 0,
			heat = 2,
			flashes = not setup.calm,
			done = false,
			random = random,
			folder = folder,
			parts = {},
			home = {},
		} :: Data,
		Attack
	)
	choreograph(self, setup)
	return self
end

return Attack
