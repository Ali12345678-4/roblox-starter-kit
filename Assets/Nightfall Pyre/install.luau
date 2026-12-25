-- Run once in Studio's command bar, in edit mode, after you import NightfallPyre.rbxm into ServerStorage.
-- It moves each part to its place and builds the test arena. The arena builder removes the Baseplate and changes Lighting,
-- so use a blank test place.
local pack = game.ServerStorage:FindFirstChild("NightfallPyre")
assert(pack, "Import NightfallPyre.rbxm into ServerStorage first.")
for _, part in
	{
		{ game.ReplicatedStorage, "NightfallPyre" },
		{ game.ServerStorage, "PyreStageBuilder" },
		{ game.StarterPlayer.StarterPlayerScripts, "PyreDemo" },
	}
do
	local old = part[1]:FindFirstChild(part[2])
	if old and old ~= pack then
		old:Destroy()
	end
	pack:FindFirstChild(part[2]).Parent = part[1]
end
pack:Destroy()
require(game.ServerStorage.PyreStageBuilder:Clone())()
