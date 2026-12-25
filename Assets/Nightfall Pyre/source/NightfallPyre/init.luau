--!strict
--!native
--[[
	Nightfall Pyre: a purple flame finisher.

	The caster lights a black sun above the hand and throws it. It swallows the target, falls in on itself and
	bursts into a pillar of flame. Runs on the client only. Damage and cooldowns belong on the server.

	local Pyre = require(ReplicatedStorage.NightfallPyre)
	Pyre.preload()
	Pyre.play({ caster = character, target = enemy, cinematic = true })
]]
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Attack = require(script.Attack)
local Light = require(script.Light)
local Paint = require(script.Paint)
local Sounds = require(script.Sounds)

export type Options = {
	caster: Model,
	target: Model,
	cinematic: boolean?, -- Uses the directed camera. Off keeps the camera of the player.
	reducedMotion: boolean?, -- No shake, no flashes, no directed camera.
	silent: boolean?,
}

export type Stats = { quads: number, milliseconds: number, sprites: number }

local LOOP = "NightfallPyre"

local Pyre = {}
Pyre.Length = Attack.Length
Pyre.LowQuality = false
Pyre.Speed = 1 -- For slow motion while you look at details.

local paint: Paint.Paint?
local paintIsLow = false
local folder: Folder?
local active: { Attack.Attack } = {}
local running = false
local light: Light.Light?
local stats: Stats = { quads = 0, milliseconds = 0, sprites = 0 }

local function getFolder(): Folder
	if not folder or not folder.Parent then
		local new = Instance.new("Folder")
		new.Name = "NightfallPyreEffects"
		new.Parent = Workspace
		folder = new
	end
	return folder :: Folder
end

local function getPaint(): Paint.Paint
	if paint and paintIsLow ~= Pyre.LowQuality and #active == 0 then
		paint:destroy()
		paint = nil
	end
	if not paint then
		paintIsLow = Pyre.LowQuality
		paint = Paint.new(getFolder(), paintIsLow)
	end
	return paint :: Paint.Paint
end

-- Draws one frame of every running attack. Tests call this with a fixed step.
function Pyre.step(dt: number)
	local brush = paint
	local camera = Workspace.CurrentCamera
	if not brush or not camera then
		return
	end
	local start = os.clock()
	local rate = 1
	for _, attack in active do
		rate = math.min(rate, attack:rate())
	end
	for _, attack in active do
		attack:look(dt)
	end
	local lamp = light
	if lamp then
		local power: number, dark: number, heat: number = 0, 0, 1
		for _, attack in active do
			power = math.max(power, attack.power)
			dark = math.max(dark, attack.dark)
			heat = math.max(heat, attack.heat)
		end
		lamp:apply(power, dark, heat)
	end
	brush:begin(camera.CFrame, if lamp then lamp.heat else 1)
	if lamp then
		brush:veil(lamp.veil)
	end
	for index = #active, 1, -1 do
		local attack = active[index]
		attack:advance(dt * rate, dt)
		if attack.done then
			table.remove(active, index)
		end
	end
	if lamp and #active == 0 then
		lamp:destroy()
		light = nil
	end
	brush:step(dt * rate)
	stats.quads = brush:quads()
	stats.sprites = #brush.sprites
	brush:finish()
	stats.milliseconds = (os.clock() - start) * 1000
	if #active == 0 and #brush.sprites == 0 and running then
		running = false
		RunService:UnbindFromRenderStep(LOOP)
	end
end

-- Builds the textures and meshes, which takes a moment. Call it on a loading screen.
function Pyre.preload()
	getPaint()
	Sounds.preload()
end

function Pyre.stats(): Stats
	return stats
end

function Pyre.isPlaying(): boolean
	return #active > 0
end

-- Starts an attack without the automatic loop. Only tests need this.
function Pyre.prepare(options: Options): Attack.Attack
	local owner = #active == 0
	local attack = Attack.new(getPaint(), getFolder(), {
		caster = options.caster,
		target = options.target,
		cinematic = owner and options.cinematic == true and not options.reducedMotion,
		calm = options.reducedMotion == true,
		silent = options.silent == true,
		ownsView = owner,
	})
	table.insert(active, attack)
	light = light or Light.new()
	return attack
end

function Pyre.play(options: Options): Attack.Attack
	local attack = Pyre.prepare(options)
	if not running then
		running = true
		RunService:BindToRenderStep(LOOP, Enum.RenderPriority.Camera.Value + 5, function(dt)
			Pyre.step(math.min(dt, 0.1) * Pyre.Speed) -- Keeps true timing down to 10 frames a second.
		end)
	end
	return attack
end

-- Ends every attack at once and puts light, camera and bodies back.
function Pyre.stop()
	for _, attack in active do
		attack:finish()
	end
	table.clear(active)
	if light then
		light:destroy()
		light = nil
	end
	if running then
		running = false
		RunService:UnbindFromRenderStep(LOOP)
	end
	if paint then
		paint:clear()
	end
end

-- Frees every texture and mesh.
function Pyre.unload()
	Pyre.stop()
	if paint then
		paint:destroy()
		paint = nil
	end
	if folder then
		folder:Destroy()
		folder = nil
	end
	for _, name in { "PyreGrade", "PyreBloom" } do
		local left = Lighting:FindFirstChild(name)
		if left then
			left:Destroy()
		end
	end
end

return Pyre
