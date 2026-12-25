--!strict
--!native
-- Flame shapes built from quads: sprites, ribbons, rings, columns and the dark sky.
local Batch = require(script.Parent.Batch)
local Textures = require(script.Parent.Textures)

export type Mode = "face" | "root" | "streak" | "ground"

-- A sprite is one flame, spark or puff. Times are in seconds and sizes are in studs.
export type Sprite = {
	at: Vector3,
	life: number,
	size: number,
	cells: { Rect },
	grow: number?, -- Size at the end.
	ease: number?, -- Higher grows faster at the start.
	wait: number?,
	velocity: Vector3?,
	drag: number?,
	rise: number?, -- Upward acceleration.
	aspect: number?, -- Width divided by height.
	angle: number?,
	spin: number?,
	tint: Color3?,
	tintEnd: Color3?,
	alpha: number?,
	fadeIn: number?, -- Share of the life.
	fadeOut: number?, -- Share of the life at which it starts to fade.
	loop: number?, -- Frames per second. Without it the cells play once.
	phase: number?, -- First frame of a loop.
	mode: Mode?,
	layer: number?,
	floor: number?, -- The sprite never sinks below this height.
	path: ((share: number) -> Vector3)?,
	flip: boolean?,
	age: number?,
	speed: Vector3?,
}

export type Band = {
	center: Vector3,
	right: Vector3,
	forward: Vector3,
	inner: number,
	outer: number,
	lift: number?, -- How far the outer edge stands above the inner edge.
	segments: number?,
	repeats: number?,
	shift: number?,
	row: number?, -- Row of the flame front sheet. Without it the band uses the flow sheet.
	from: number?, -- Rows of the flow sheet across the band.
	to: number?,
	tint: Color3?,
	alpha: number?,
	alphaOuter: number?,
	rough: number?,
	seed: number?,
	arc: number?,
	lean: number?, -- Turns the outer edge round the ring, in radians, so the tongues sweep.
}

local WHITE = Color3.new(1, 1, 1)

-- Takes the overbright light out of a colour, for things that do not burn.
local function cool(color: Color3, heat: number): Color3
	local share = heat ^ (-1 / 2.2) -- Light adds up in linear space, but colours are stored with gamma.
	return Color3.new(color.R * share, color.G * share, color.B * share)
end
local SHEET = 1024 -- The largest texture that a running game may make.

local Paint = {}
Paint.__index = Paint

type Data = {
	-- From back to front.
	sky: Batch.Batch,
	ground: Batch.Batch,
	smoke: Batch.Batch,
	flow: Batch.Batch,
	front: Batch.Batch,
	burst: Batch.Batch,
	burstB: Batch.Batch,
	tongue: Batch.Batch,
	shapes: Batch.Batch,
	order: { Batch.Batch },
	images: { EditableImage },
	sprites: { Sprite },
	eye: CFrame,
	heat: number, -- How overbright the light is. Smoke and sky divide by it.
	quality: number,
}

export type Paint = typeof(setmetatable({} :: Data, Paint))

-- Texture cells, as left, top, right and bottom from 0 to 1.
local function cells(x: number, y: number, size: number, sheet: number, columns: number, count: number): { Rect }
	local out = {}
	local pad = 1.5
	for index = 0, count - 1 do
		local left, top = x + index % columns * size, y + index // columns * size
		table.insert(
			out,
			Rect.new((left + pad) / sheet, (top + pad) / sheet, (left + size - pad) / sheet, (top + size - pad) / sheet)
		)
	end
	return out
end

Paint.Cells = {
	burst = cells(0, 0, 256, SHEET, 4, 16),
	burstB = cells(0, 0, 256, SHEET, 4, 16),
	tongue = cells(0, 0, 256, SHEET, 4, 8),
	flick = cells(0, 512, 256, SHEET, 4, 8),
	cracks = cells(0, 0, 512, SHEET, 1, 1),
	star = cells(512, 0, 256, SHEET, 1, 1),
	starDark = cells(768, 0, 256, SHEET, 1, 1),
	glow = cells(512, 256, 256, SHEET, 1, 1),
	glint = cells(768, 256, 256, SHEET, 1, 1),
	scorch = cells(0, 512, 512, SHEET, 1, 1),
	rays = cells(512, 512, 512, SHEET, 1, 1),
	smoke = cells(0, 0, 128, 512, 4, 16),
}

function Paint.new(parent: Instance, low: boolean): Paint
	local shrink = if low then 2 else 1
	local burst = Textures.load("burst", Textures.Flame, nil, shrink)
	local burstB = Textures.load("burstb", Textures.Flame, nil, shrink)
	local tongue = Textures.load("tongue", Textures.Flame, nil, shrink)
	local shapes = Textures.load("shapes", Textures.Flame, {
		{ x = 512, y = 256, size = 256, palette = Textures.Mask },
		{ x = 0, y = 512, size = 512, palette = Textures.Mask },
		{ x = 512, y = 512, size = 512, palette = Textures.Mask },
	}, shrink)
	local smoke = Textures.load("smoke", Textures.Smoke)
	local front = Textures.load("front", Textures.Flame, nil, shrink)
	local flow = Textures.load("flow", Textures.Flame)
	local scale = if low then 0.6 else 1
	local function batch(name: string, capacity: number, sheet: Textures.Sheet): Batch.Batch
		return Batch.new(name, math.floor(capacity * scale), sheet.image, parent)
	end
	local self = {
		sky = Batch.new("PyreSky", 448, flow.image, parent),
		ground = batch("PyreGround", 128, shapes),
		smoke = batch("PyreSmoke", 192, smoke),
		flow = batch("PyreFlow", 1024, flow),
		front = batch("PyreFronts", 768, front),
		burst = batch("PyreBurstA", 256, burst),
		burstB = batch("PyreBurstB", 128, burstB),
		tongue = batch("PyreTongues", 384, tongue),
		shapes = batch("PyreShapes", 128, shapes),
		images = {
			burst.image,
			burstB.image,
			tongue.image,
			shapes.image,
			smoke.image,
			front.image,
			flow.image,
		},
		order = {},
		sprites = {},
		eye = CFrame.identity,
		heat = 1,
		quality = if low then 0.5 else 1,
	} :: Data
	self.order = {
		self.sky,
		self.ground,
		self.smoke,
		self.flow,
		self.front,
		self.burst,
		self.burstB,
		self.tongue,
		self.shapes,
	}
	return setmetatable(self, Paint)
end

function Paint.begin(self: Paint, eye: CFrame, heat: number?)
	self.eye = eye
	self.heat = heat or 1
	-- Transparent meshes are drawn from far to near, so the distance of each origin sets the order.
	-- The origins stay close: a mesh that jumps far on a camera cut is missing for one frame.
	for index, batch in self.order do
		local away = if index == 1 then 26 else 1 + (#self.order - index) * 1.8
		batch:begin(eye.Position + eye.LookVector * away)
	end
end

-- The first quad of a frame: a dark sheet right in front of the camera. See Light.luau.
function Paint.veil(self: Paint, amount: number)
	if amount <= 0.004 then
		return
	end
	local eye, solid = self.eye, Paint.Solid
	local center = eye.Position + eye.LookVector * 0.6
	local right, up = eye.RightVector * 3, eye.UpVector * 1.6
	local tint = cool(Color3.new(0.05, 0.018, 0.085), self.heat)
	self.sky:quad(
		center - right - up,
		center + right - up,
		center + right + up,
		center - right + up,
		solid,
		solid,
		solid,
		solid,
		tint,
		amount
	)
end

function Paint.finish(self: Paint)
	for _, batch in self.order do
		batch:finish()
	end
end

function Paint.quads(self: Paint): number
	local total = 0
	for _, batch in self.order do
		total += batch.count
	end
	return total
end

function Paint.clear(self: Paint)
	table.clear(self.sprites)
	self:begin(self.eye)
	self:finish()
end

function Paint.destroy(self: Paint)
	for _, batch in self.order do
		batch:destroy()
	end
	for _, image in self.images do
		image:Destroy()
	end
end

-- Which mesh draws a sprite. Flat marks and backdrops go behind everything else.
local function pick(self: Paint, sprite: Sprite): Batch.Batch
	local list = sprite.cells
	local Cells = Paint.Cells
	if list == Cells.smoke then
		return self.smoke
	elseif list == Cells.burst then
		return self.burst
	elseif list == Cells.burstB then
		return self.burstB
	elseif list == Cells.tongue or list == Cells.flick then
		return self.tongue
	end
	return if (sprite.layer or 0) < 0 then self.ground else self.shapes
end

function Paint.add(self: Paint, sprite: Sprite)
	sprite.age = -(sprite.wait or 0)
	sprite.speed = sprite.velocity or Vector3.zero
	if sprite.flip == nil then
		sprite.flip = math.random() < 0.5
	end
	table.insert(self.sprites, sprite)
end

local function drawSprite(self: Paint, sprite: Sprite, share: number)
	local eye = self.eye
	local list = sprite.cells
	local frame = if sprite.loop
		then math.floor((sprite.age :: number) * sprite.loop + (sprite.phase or 0)) % #list
		else math.min(math.floor(share * #list), #list - 1)
	local cell = list[frame + 1]
	local eased = 1 - (1 - share) ^ (sprite.ease or 2)
	local height = sprite.size + ((sprite.grow or sprite.size) - sprite.size) * eased
	local width = height * (sprite.aspect or 1)
	local fadeIn, fadeOut = sprite.fadeIn or 0, sprite.fadeOut or 1
	local alpha = sprite.alpha or 1
	if share < fadeIn then
		alpha *= share / fadeIn
	elseif share > fadeOut then
		alpha *= (1 - share) / (1 - fadeOut)
	end
	if alpha <= 0.004 or height <= 0.01 then
		return
	end

	local at = sprite.at
	local right, up
	local mode = sprite.mode or "face"
	if mode == "face" then
		right, up = eye.RightVector, eye.UpVector
	elseif mode == "root" then
		-- Stands on its lower edge and turns to the camera round the vertical axis.
		local toEye = (eye.Position - at) * Vector3.new(1, 0, 1)
		right = if toEye.Magnitude > 0.01 then toEye.Unit:Cross(-Vector3.yAxis) else Vector3.xAxis
		up = Vector3.yAxis
		at += up * height * 0.46
	elseif mode == "streak" then
		local speed = sprite.speed :: Vector3
		up = if speed.Magnitude > 0.01 then speed.Unit else Vector3.yAxis
		local side = up:Cross(at - eye.Position)
		right = if side.Magnitude > 0.01 then side.Unit else eye.RightVector
	else
		right, up = Vector3.xAxis, -Vector3.zAxis
	end
	local angle = (sprite.angle or 0) + (sprite.spin or 0) * (sprite.age :: number)
	if angle ~= 0 then
		local c, s = math.cos(angle), math.sin(angle)
		right, up = right * c + up * s, up * c - right * s
	end
	if sprite.flip then
		width = -width
	end
	local x, y = right * width * 0.5, up * height * 0.5
	local tint = sprite.tint or WHITE
	if sprite.tintEnd then
		tint = tint:Lerp(sprite.tintEnd, share)
	end
	if list == Paint.Cells.smoke then
		tint = cool(tint, self.heat)
	end
	pick(self, sprite):quad(
		at - x - y,
		at + x - y,
		at + x + y,
		at - x + y,
		Vector2.new(cell.Min.X, cell.Max.Y),
		Vector2.new(cell.Max.X, cell.Max.Y),
		Vector2.new(cell.Max.X, cell.Min.Y),
		Vector2.new(cell.Min.X, cell.Min.Y),
		tint,
		alpha
	)
end

-- Moves every sprite and draws it. Lower layers are drawn first, and far sprites before near ones.
function Paint.step(self: Paint, dt: number)
	local alive: { Sprite } = {}
	local eye, look = self.eye.Position, self.eye.LookVector
	for _, sprite in self.sprites do
		local age = (sprite.age :: number) + dt
		sprite.age = age
		if age < sprite.life then
			if age > 0 then
				if sprite.path then
					local before = sprite.at
					sprite.at = sprite.path(age / sprite.life)
					sprite.speed = sprite.at - before
				else
					local speed = (sprite.speed :: Vector3) * math.exp(-(sprite.drag or 0) * dt)
					speed += Vector3.yAxis * (sprite.rise or 0) * dt
					sprite.speed = speed
					sprite.at += speed * dt
					if sprite.floor and sprite.at.Y < sprite.floor then
						sprite.at = Vector3.new(sprite.at.X, sprite.floor, sprite.at.Z)
						sprite.speed = speed * Vector3.new(0.4, -0.3, 0.4)
					end
				end
			end
			table.insert(alive, sprite)
		end
	end
	local order: { Sprite } = {}
	local keys: { [Sprite]: number } = {}
	for index, sprite in alive do
		order[index] = sprite
		keys[sprite] = (sprite.layer or 0) * 4096 - math.clamp((sprite.at - eye):Dot(look), 0, 4000)
	end
	table.sort(order, function(a, b)
		return keys[a] < keys[b]
	end)
	for _, sprite in order do
		if (sprite.age :: number) >= 0 then
			drawSprite(self, sprite, math.clamp((sprite.age :: number) / sprite.life, 0, 1))
		end
	end
	self.sprites = alive
end

-- A flat, standing or tilted ring of flame. The inner edge is the root of the tongues.
function Paint.band(self: Paint, band: Band)
	local alpha = band.alpha or 1
	if math.max(alpha, band.alphaOuter or 0) <= 0.004 or band.outer <= 0.01 then
		return
	end
	local segments = math.max(8, math.floor((band.segments or 32) * (0.5 + self.quality * 0.5)))
	local repeats, shift = band.repeats or 2, band.shift or 0
	local up = band.right:Cross(band.forward)
	local arc = band.arc or 1
	local rough, seed, lean = band.rough or 0, band.seed or 0, band.lean or 0
	local bottom, top
	local batch
	if band.row then
		local row = band.row % 8
		bottom, top = (row + 0.985) / 8, (row + 0.02) / 8
		batch = self.front
	else
		bottom, top = band.from or 0, band.to or 0.5
		batch = self.flow
	end
	local tint, outerAlpha = band.tint or WHITE, band.alphaOuter or alpha
	local lift = up * (band.lift or 0)
	local lastInner, lastOuter, lastU = Vector3.zero, Vector3.zero, 0
	for index = 0, segments do
		local share = index / segments
		local angle = share * math.pi * 2 * arc + seed
		local direction = band.right * math.cos(angle) + band.forward * math.sin(angle)
		local wave = if rough > 0
			then math.noise(math.cos(angle) * 1.7 + seed, math.sin(angle) * 1.7, shift * 2) * rough
			else 0
		local inner = band.center + direction * (band.inner * (1 + wave * 0.4))
		if lean ~= 0 then
			direction = band.right * math.cos(angle + lean) + band.forward * math.sin(angle + lean)
		end
		local outer = band.center + direction * (band.outer * (1 + wave)) + lift * (1 + wave * 1.6)
		local u = share * repeats + shift
		if index > 0 then
			batch:quad(
				lastInner,
				inner,
				outer,
				lastOuter,
				Vector2.new(lastU, bottom),
				Vector2.new(u, bottom),
				Vector2.new(u, top),
				Vector2.new(lastU, top),
				tint,
				alpha,
				outerAlpha
			)
		end
		lastInner, lastOuter, lastU = inner, outer, u
	end
end

-- A tube of flowing fire. `shape` gives the radius and the opacity for a height share from 0 to 1.
function Paint.column(
	self: Paint,
	base: Vector3,
	height: number,
	shape: (share: number) -> (number, number),
	options: {
		rows: number?,
		sides: number?,
		scroll: number,
		turn: number,
		stretch: number?,
		wraps: number?,
		tint: Color3?,
		sway: number?,
		time: number,
	}
)
	local rows, sides = options.rows or 10, math.floor((options.sides or 14) * (0.55 + self.quality * 0.45))
	local tint, stretch, wraps = options.tint or WHITE, options.stretch or 1, options.wraps or 1
	local sway = options.sway or 0
	local before = {} :: { Vector3 }
	local beforeAlpha, beforeShare = 0, 0
	for row = 0, rows do
		local share = row / rows
		local radius, alpha = shape(share)
		local drift = Vector3.new(
			math.noise(share * 2.2, options.time * 1.7, 3.1),
			0,
			math.noise(share * 2.2, options.time * 1.7, 9.7)
		) * sway * share
		local now = {} :: { Vector3 }
		for side = 0, sides do
			local angle = side / sides * math.pi * 2 + options.turn + share * 1.5
			local bump = 1
				+ math.noise(math.cos(angle) * 1.4, math.sin(angle) * 1.4 + share * 3, options.time * 2.4) * 0.45
			now[side + 1] = base
				+ drift
				+ Vector3.new(math.cos(angle) * radius * bump, share * height, math.sin(angle) * radius * bump)
		end
		if row > 0 and (alpha > 0.004 or beforeAlpha > 0.004) then
			local u0, u1 = beforeShare * stretch - options.scroll, share * stretch - options.scroll
			for side = 1, sides do
				local v0, v1 = (side - 1) / sides * wraps, side / sides * wraps
				self.flow:quad(
					before[side],
					before[side + 1],
					now[side + 1],
					now[side],
					Vector2.new(u0, v0),
					Vector2.new(u0, v1),
					Vector2.new(u1, v1),
					Vector2.new(u1, v0),
					tint,
					beforeAlpha,
					alpha
				)
			end
		end
		before, beforeAlpha, beforeShare = now, alpha, share
	end
end

-- A pillar of flame: collars of tongues that climb without a break. A lower collar covers the roots of the one above.
function Paint.pillar(
	self: Paint,
	base: Vector3,
	height: number,
	shape: (share: number) -> (number, number), -- Radius and opacity.
	options: {
		collars: number,
		climb: number, -- Collars per second.
		tall: number, -- Length of a tongue.
		flare: number, -- How far the tips stand out.
		frames: number, -- Pictures per second.
		repeats: number?,
		lean: number?,
		sway: number,
		time: number,
		tint: Color3?,
		segments: number?,
		seed: number?,
	}
)
	local count, climbed = options.collars, options.time * options.climb
	local whole, part = math.floor(climbed), climbed % 1
	for index = count - 1, 0, -1 do
		local share = (index + part) / count
		local id = index - whole -- Stays with the collar while it climbs.
		local radius, alpha = shape(share)
		local drift = Vector3.new(
			math.noise(share * 2.2, options.time * 1.7, 3.1),
			0,
			math.noise(share * 2.2, options.time * 1.7, 9.7)
		) * options.sway * share
		self:band({
			center = base + drift + Vector3.yAxis * share * height,
			right = Vector3.xAxis,
			forward = -Vector3.zAxis,
			inner = radius,
			outer = radius + options.flare * (0.8 + 0.4 * math.noise(id * 1.37, 5)),
			lift = options.tall * (1 + 0.5 * math.noise(id * 2.11, 9)),
			row = math.floor(options.time * options.frames) + id * 3,
			repeats = options.repeats or 2,
			shift = (id * 0.37) % 1,
			lean = options.lean,
			rough = 0.2,
			seed = id * 1.7 + (options.seed or 0),
			tint = options.tint,
			alpha = 0, -- The roots melt into the core.
			alphaOuter = alpha * math.min(1, share * count * 0.8 + 0.25),
			segments = options.segments or 18,
		})
	end
end

-- A strip that follows points and turns its flat side to the camera.
function Paint.ribbon(
	self: Paint,
	points: { Vector3 },
	width: (share: number) -> number,
	opacity: (share: number) -> number,
	options: { row: number?, from: number?, to: number?, repeats: number?, shift: number?, tint: Color3? }
)
	local count = #points
	if count < 2 then
		return
	end
	local eye = self.eye.Position
	local batch = if options.row then self.front else self.flow
	local bottom, top = options.from or 0, options.to or 0.4
	if options.row then
		bottom, top = (options.row % 8 + 0.985) / 8, (options.row % 8 + 0.02) / 8
	end
	local repeats, shift, tint = options.repeats or 1, options.shift or 0, options.tint or WHITE
	local lastLeft, lastRight, lastU, lastAlpha = Vector3.zero, Vector3.zero, 0, 0
	for index, point in points do
		local share = (index - 1) / (count - 1)
		local along = points[math.min(index + 1, count)] - points[math.max(index - 1, 1)]
		local side = along:Cross(point - eye)
		side = if side.Magnitude > 1e-4 then side.Unit else Vector3.yAxis
		local half = side * width(share) * 0.5
		local left, right = point - half, point + half
		local u, alpha = share * repeats + shift, opacity(share)
		if index > 1 then
			-- The strip is turned, so the opacity can change along its length.
			batch:quad(
				lastLeft,
				lastRight,
				right,
				left,
				Vector2.new(lastU, bottom),
				Vector2.new(lastU, top),
				Vector2.new(u, top),
				Vector2.new(u, bottom),
				tint,
				lastAlpha,
				alpha
			)
		end
		lastLeft, lastRight, lastU, lastAlpha = left, right, u, alpha
	end
end

-- Covers the sky with slow, dark clouds. The ground stays visible.
-- `heat` lights the sky from the horizon at `toward`, so that dark smoke and spikes show against it.
function Paint.dome(self: Paint, amount: number, time: number, heat: number, toward: Vector3)
	if amount <= 0.01 then
		return
	end
	local center = self.eye.Position
	local columns, rows = 20, 6
	local solid = Paint.Solid
	local function spot(column: number, row: number, radius: number): Vector3
		local a = column / columns * math.pi * 2
		local e = (row / rows) ^ 1.35 * 1.67 - 0.1
		return center + Vector3.new(math.cos(a) * math.cos(e), math.sin(e), math.sin(a) * math.cos(e)) * radius
	end
	for column = 0, columns - 1 do
		local function shine(at: number): number
			local angle = at / columns * math.pi * 2
			local facing = math.max(0, math.cos(angle) * toward.X + math.sin(angle) * toward.Z) ^ 1.5
			return amount * (0.24 + heat * (0.2 + 0.6 * facing))
		end
		local left, right = shine(column), shine(column + 1)
		for row = 0, rows - 1 do
			self.sky:quad(
				spot(column, row, 250),
				spot(column + 1, row, 250),
				spot(column + 1, row + 1, 250),
				spot(column, row + 1, 250),
				solid,
				solid,
				solid,
				solid,
				cool(Color3.new(0.035, 0.014, 0.07), self.heat),
				amount
			)
		end
		-- A glow that is strongest low in the sky, behind the blast.
		for row = 0, rows - 2 do
			local low = (1 - row / (rows - 1)) ^ 1.6
			local high = (1 - (row + 1) / (rows - 1)) ^ 1.6
			self.sky:quad(
				spot(column, row, 247),
				spot(column + 1, row, 247),
				spot(column + 1, row + 1, 247),
				spot(column, row + 1, 247),
				solid,
				solid,
				solid,
				solid,
				cool(Color3.new(0.26 + heat * 0.5, 0.06 + heat * 0.16, 0.38 + heat * 0.5), self.heat),
				math.min(left * low, 0.9),
				math.min(left * high, 0.9),
				math.min(right * low, 0.9),
				math.min(right * high, 0.9)
			)
		end
		for row = 1, rows - 1 do
			local u0, u1 = column / columns * 2 + time * 0.012, (column + 1) / columns * 2 + time * 0.012
			local v0, v1 = row * 0.21 - time * 0.02, (row + 1) * 0.21 - time * 0.02
			local cloud = amount * (0.16 + 0.16 * heat)
			self.sky:quad(
				spot(column, row, 244),
				spot(column + 1, row, 244),
				spot(column + 1, row + 1, 244),
				spot(column, row + 1, 244),
				Vector2.new(u0, v0),
				Vector2.new(u1, v0),
				Vector2.new(u1, v1),
				Vector2.new(u0, v1),
				cool(Color3.new(0.5, 0.2, 0.62), self.heat),
				if row == 1 then 0 else cloud,
				if row == rows - 1 then 0 else cloud
			)
		end
	end
end

Paint.Solid = Vector2.new(0.6299, 0.6084)

return Paint
