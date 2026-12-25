--!strict
-- Broken ground: stones that float while the sun hangs over them, and stones that the blast throws.
local Workspace = game:GetService("Workspace")

local Rocks = {}
Rocks.__index = Rocks

type Rock = {
	part: Part,
	at: Vector3,
	speed: Vector3,
	turn: Vector3,
	angle: CFrame,
	floor: number,
	float: number,
	age: number,
	life: number,
	size: Vector3,
}

type Data = { list: { Rock }, folder: Folder, random: Random }
export type Rocks = typeof(setmetatable({} :: Data, Rocks))

function Rocks.new(folder: Folder, random: Random): Rocks
	return setmetatable({ list = {}, folder = folder, random = random } :: Data, Rocks)
end

local function add(self: Rocks, at: Vector3, speed: Vector3, size: number, life: number, float: number)
	local random = self.random
	local part = Instance.new("Part")
	part.Name = "PyreRock"
	part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = true, false, false, false, false
	part.Material = Enum.Material.Slate
	part.Color = Color3.fromRGB(96, 86, 108)
	part.Size = Vector3.new(size, size * random:NextNumber(0.5, 0.9), size * random:NextNumber(0.6, 1.1))
	part.CFrame = CFrame.new(at)
	part.Parent = self.folder
	table.insert(self.list, {
		part = part,
		at = at,
		speed = speed,
		turn = Vector3.new(random:NextNumber(-7, 7), random:NextNumber(-7, 7), random:NextNumber(-7, 7)),
		angle = CFrame.fromOrientation(random:NextNumber(0, 6), random:NextNumber(0, 6), 0),
		floor = at.Y,
		float = float,
		age = 0,
		life = life,
		size = part.Size,
	})
end

-- Stones break loose and hang in the air for `float` seconds.
-- The side of the camera, in the direction `free`, stays empty.
function Rocks.lift(
	self: Rocks,
	center: Vector3,
	count: number,
	near: number,
	far: number,
	float: number,
	free: Vector3
)
	local random = self.random
	for index = 1, count do
		local angle = index / count * math.pi * 2 + random:NextNumber(-0.2, 0.2)
		local out = Vector3.new(math.cos(angle), 0, math.sin(angle)) * random:NextNumber(near, far)
		if out.Unit:Dot(free.Unit) > 0.2 then
			continue
		end
		add(self, center + out, Vector3.yAxis * random:NextNumber(5, 15), random:NextNumber(0.5, 1.7), 2.2, float)
	end
end

-- Stones that would fly at `spare`, where the camera stands as well, stay short.
function Rocks.throw(self: Rocks, center: Vector3, count: number, spare: Vector3)
	local random = self.random
	local toSpare = ((spare - center) * Vector3.new(1, 0, 1)).Unit
	local function reach(out: Vector3): number
		return if out:Dot(toSpare) > 0.35 then 0.3 else 1
	end
	for _, rock in self.list do
		local out = (rock.at - center) * Vector3.new(1, 0, 1)
		rock.float = 0
		local way = if out.Magnitude > 0.1 then out.Unit else Vector3.xAxis
		rock.speed = way * random:NextNumber(30, 70) * reach(way) + Vector3.yAxis * random:NextNumber(10, 40)
	end
	for index = 1, count do
		local angle = index / count * math.pi * 2 + random:NextNumber(-0.2, 0.2)
		local out = Vector3.new(math.cos(angle), 0, math.sin(angle))
		add(
			self,
			center + out * random:NextNumber(2, 7),
			out * random:NextNumber(14, 52) * reach(out) + Vector3.yAxis * random:NextNumber(24, 70),
			random:NextNumber(0.5, 2.6),
			random:NextNumber(1.6, 2.6),
			0
		)
	end
end

function Rocks.step(self: Rocks, dt: number)
	local parts: { BasePart }, frames: { CFrame } = {}, {}
	for index = #self.list, 1, -1 do
		local rock = self.list[index]
		rock.age += dt
		if rock.age > rock.life then
			rock.part:Destroy()
			table.remove(self.list, index)
			continue
		end
		if rock.float > 0 then
			rock.float -= dt
			rock.speed *= math.exp(-3.5 * dt)
		else
			rock.speed -= Vector3.yAxis * 95 * dt
		end
		rock.at += rock.speed * dt
		if rock.at.Y < rock.floor and rock.speed.Y < 0 then
			rock.at = Vector3.new(rock.at.X, rock.floor, rock.at.Z)
			rock.speed *= Vector3.new(0.5, -0.32, 0.5)
			rock.turn *= 0.5
		end
		rock.angle *= CFrame.Angles(rock.turn.X * dt, rock.turn.Y * dt, rock.turn.Z * dt)
		local left = math.clamp((rock.life - rock.age) / 0.35, 0.02, 1)
		if left < 1 then
			rock.part.Size = rock.size * left
		end
		table.insert(parts, rock.part)
		table.insert(frames, CFrame.new(rock.at) * rock.angle)
	end
	if #parts > 0 then
		Workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

function Rocks.destroy(self: Rocks)
	for _, rock in self.list do
		rock.part:Destroy()
	end
	table.clear(self.list)
end

return Rocks
