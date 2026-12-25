--!strict
-- The light of the attack, shared by all attacks that run at the same time.
-- Textured meshes take the light of the scene, so they cannot glow by themselves. The trick: the ambient light goes
-- far above 1, which makes flames overbright, and a dark veil in front of the camera keeps the world itself dark.
-- The veil is drawn first and flames after it, so it never covers a flame.
local Lighting = game:GetService("Lighting")

local Light = {}
Light.__index = Light

type Data = { saved: { [string]: any }, veil: number, heat: number }
export type Light = typeof(setmetatable({} :: Data, Light))

local KEYS = { "Ambient", "OutdoorAmbient", "Brightness", "EnvironmentDiffuseScale", "EnvironmentSpecularScale" }

function Light.new(): Light
	local saved: { [string]: any } = {}
	for _, key in KEYS do
		saved[key] = (Lighting :: any)[key]
	end
	return setmetatable({ saved = saved, veil = 0, heat = 1 } :: Data, Light)
end

-- `power` 0 is the normal light of the place. `dark` is how far the world goes dark, `heat` how bright flames burn.
function Light.apply(self: Light, power: number, dark: number, heat: number)
	local saved = self.saved
	local glow = Color3.new(heat, heat, heat)
	local base: Color3 = saved.OutdoorAmbient
	Lighting.Ambient = saved.Ambient:Lerp(glow, power)
	Lighting.OutdoorAmbient = base:Lerp(glow, power)
	Lighting.Brightness = saved.Brightness * (1 - 0.6 * power * dark)
	Lighting.EnvironmentDiffuseScale = saved.EnvironmentDiffuseScale * (1 - power)
	Lighting.EnvironmentSpecularScale = saved.EnvironmentSpecularScale * (1 - power)
	-- The veil takes back what the ambient light adds to the world.
	local world = (base.R + base.G + base.B) / 3 * 1.25 * (1 - dark)
	self.veil = power * (1 - math.min(1, world / math.max(heat, 0.1)))
	self.heat = 1 + (heat - 1) * power
end

function Light.destroy(self: Light)
	for key, value in self.saved do
		(Lighting :: any)[key] = value
	end
end

return Light
