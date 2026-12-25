--!strict
-- Sounds of the attack. Each moment can stack several sounds with their own pitch and delay.
local ContentProvider = game:GetService("ContentProvider")

local Sounds = {}
Sounds.__index = Sounds

type Layer = { id: string, volume: number, speed: number, wait: number?, length: number? }
type Waiting = { sound: Sound, wait: number, length: number }
type Data = { folder: Folder, silent: boolean, waiting: { Waiting }, holders: { Instance } }
export type Sounds = typeof(setmetatable({} :: Data, Sounds))

-- Every sound is from Roblox's own library: Pro Sound Effects, APM Music and Epic Score.
-- Replace an ID here to change a sound. The attack also works when a sound does not load.
local DEEP_HIT = "rbxassetid://9125484367"
local SUB_BOOM = "rbxassetid://1837830084"
local AMBIENT_BOOM = "rbxassetid://9043340893"
local FIRE_BURST = "rbxassetid://9114431677"
local FIRE_CRASH = "rbxassetid://9114429180"
local REVERSE_LONG = "rbxassetid://1837834244"
local REVERSE_SHORT = "rbxassetid://9043343896"
local RUMBLE = "rbxassetid://1842481856"
local FIREPLACE = "rbxassetid://9112780462"

Sounds.Library = {
	gather = {
		{ id = REVERSE_LONG, volume = 0.5, speed = 1.6, length = 1.3 },
		{ id = FIRE_BURST, volume = 0.5, speed = 0.8, length = 1.6 },
	},
	cast = {
		{ id = FIRE_BURST, volume = 1.1, speed = 1.5, length = 1.2 },
		{ id = SUB_BOOM, volume = 0.9, speed = 1.6, length = 0.7 },
	},
	swallow = {
		{ id = AMBIENT_BOOM, volume = 1.1, speed = 1.25, length = 0.75 },
		{ id = REVERSE_SHORT, volume = 0.9, speed = 2, length = 0.78 },
		{ id = RUMBLE, volume = 0.6, speed = 0.8, length = 0.7 },
	},
	blast = {
		{ id = DEEP_HIT, volume = 2, speed = 1, length = 5 },
		{ id = SUB_BOOM, volume = 2, speed = 0.8, length = 4 },
		{ id = FIRE_CRASH, volume = 1.6, speed = 0.85, wait = 0.14, length = 4.5 },
	},
	roar = {
		{ id = RUMBLE, volume = 1, speed = 0.75, length = 2 },
		{ id = FIRE_BURST, volume = 0.9, speed = 0.65, length = 2.6 },
	},
	burn = {
		{ id = FIREPLACE, volume = 0.9, speed = 0.85, length = 3.4 },
	},
} :: { [string]: { Layer } }

-- Loads every sound in the background, so that the first attack is not silent.
function Sounds.preload()
	local list: { Instance } = {}
	for _, layers in Sounds.Library do
		for _, layer in layers do
			local sound = Instance.new("Sound")
			sound.SoundId = layer.id
			table.insert(list, sound)
		end
	end
	task.spawn(function()
		ContentProvider:PreloadAsync(list)
		for _, sound in list do
			sound:Destroy()
		end
	end)
end

function Sounds.new(folder: Folder, silent: boolean): Sounds
	return setmetatable({ folder = folder, silent = silent, waiting = {}, holders = {} } :: Data, Sounds)
end

function Sounds.play(self: Sounds, name: string, at: Vector3, volume: number)
	local layers = Sounds.Library[name]
	if self.silent or not layers then
		return
	end
	local holder = Instance.new("Part")
	holder.Name = "PyreSound"
	holder.Anchored, holder.CanCollide, holder.CanQuery, holder.CanTouch = true, false, false, false
	holder.Transparency, holder.Size, holder.Position = 1, Vector3.one * 0.2, at
	holder.Parent = self.folder
	table.insert(self.holders, holder)
	for _, layer in layers do
		local sound = Instance.new("Sound")
		sound.SoundId = layer.id
		sound.Volume = layer.volume * volume
		sound.PlaybackSpeed = layer.speed
		sound.RollOffMinDistance, sound.RollOffMaxDistance = 40, 400
		sound.Parent = holder
		table.insert(self.waiting, { sound = sound, wait = layer.wait or 0, length = layer.length or 20 })
	end
end

function Sounds.step(self: Sounds, dt: number)
	for index = #self.waiting, 1, -1 do
		local item = self.waiting[index]
		if item.wait > -1 then
			item.wait -= dt
			if item.wait <= 0 then
				item.sound:Play()
				item.wait = -2
			end
		else
			item.length -= dt
			if item.length <= 0.4 then
				item.sound.Volume *= math.exp(-dt * 9)
			end
			if item.length <= 0 then
				item.sound:Destroy()
				table.remove(self.waiting, index)
			end
		end
	end
end

function Sounds.destroy(self: Sounds)
	table.clear(self.waiting)
	for _, holder in self.holders do
		holder:Destroy()
	end
	table.clear(self.holders)
end

return Sounds
