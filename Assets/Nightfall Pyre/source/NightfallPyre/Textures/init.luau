--!strict
--!native
-- Turns the stored heat values into coloured textures while the game runs.
-- Nothing is uploaded: every picture lives in the ModuleScripts below this one.
local AssetService = game:GetService("AssetService")
local EncodingService = game:GetService("EncodingService")

export type Stop = { heat: number, color: Color3, alpha: number }
export type Palette = { Stop }
export type Sheet = { image: EditableImage, width: number, height: number }

local LEVELS = 47

local Textures = {}

-- Heat to colour. The dark rim comes first, so every flame carries its own outline.
Textures.Flame = {
	{ heat = 0, color = Color3.fromRGB(9, 3, 20), alpha = 0 },
	{ heat = 0.04, color = Color3.fromRGB(9, 3, 20), alpha = 0 },
	{ heat = 0.1, color = Color3.fromRGB(11, 4, 24), alpha = 0.94 },
	{ heat = 0.17, color = Color3.fromRGB(32, 6, 50), alpha = 1 },
	{ heat = 0.21, color = Color3.fromRGB(68, 10, 112), alpha = 1 },
	{ heat = 0.36, color = Color3.fromRGB(112, 18, 176), alpha = 1 },
	{ heat = 0.42, color = Color3.fromRGB(152, 28, 224), alpha = 1 },
	{ heat = 0.56, color = Color3.fromRGB(188, 44, 250), alpha = 1 },
	{ heat = 0.62, color = Color3.fromRGB(228, 80, 255), alpha = 1 },
	{ heat = 0.77, color = Color3.fromRGB(240, 140, 255), alpha = 1 },
	{ heat = 0.84, color = Color3.fromRGB(252, 214, 255), alpha = 1 },
	{ heat = 1, color = Color3.fromRGB(255, 246, 255), alpha = 1 },
} :: Palette

-- White, with the heat as opacity. The tint of the sprite gives the colour.
Textures.Mask = {
	{ heat = 0, color = Color3.new(1, 1, 1), alpha = 0 },
	{ heat = 1, color = Color3.new(1, 1, 1), alpha = 1 },
} :: Palette

-- Smoke is lightest where it is thick and still warm.
Textures.Smoke = {
	{ heat = 0, color = Color3.fromRGB(16, 8, 20), alpha = 0 },
	{ heat = 0.12, color = Color3.fromRGB(17, 9, 22), alpha = 0.3 },
	{ heat = 0.3, color = Color3.fromRGB(27, 15, 34), alpha = 0.72 },
	{ heat = 0.6, color = Color3.fromRGB(47, 26, 60), alpha = 0.86 },
	{ heat = 1, color = Color3.fromRGB(80, 46, 98), alpha = 0.92 },
} :: Palette

local function lookup(palette: Palette): { number }
	local out = table.create(LEVELS + 1, 0)
	for level = 0, LEVELS do
		local heat = level / LEVELS
		local low, high = palette[1], palette[#palette]
		for index = 1, #palette - 1 do
			if heat >= palette[index].heat and heat <= palette[index + 1].heat then
				low, high = palette[index], palette[index + 1]
				break
			end
		end
		local span = high.heat - low.heat
		local mix = if span > 0 then math.clamp((heat - low.heat) / span, 0, 1) else 0
		local color = low.color:Lerp(high.color, mix)
		local alpha = low.alpha + (high.alpha - low.alpha) * mix
		out[level + 1] = math.round(color.R * 255)
			+ math.round(color.G * 255) * 256
			+ math.round(color.B * 255) * 65536
			+ math.round(alpha * 255) * 16777216
	end
	return out
end

type Region = { x: number, y: number, size: number, palette: Palette }

-- Loads one sheet. `regions` use another palette than the rest of the sheet.
-- `shrink` 2 halves the resolution, for phones.
function Textures.load(name: string, palette: Palette, regions: { Region }?, shrink: number?): Sheet
	local folder = script:FindFirstChild(name) :: ModuleScript
	local info = (require :: any)(folder)
	local text = table.create(info.pieces, "")
	for index = 1, info.pieces do
		text[index] = (require :: any)(folder:FindFirstChild("Piece" .. index))
	end
	local packed = EncodingService:Base64Decode(buffer.fromstring(table.concat(text)))
	local heat = EncodingService:DecompressBuffer(packed, Enum.CompressionAlgorithm.Zstd)

	local step = shrink or 1
	local sourceWidth = info.width
	local width, height = sourceWidth // step, info.height // step
	local pixels = buffer.create(width * height * 4)
	local readu8, writeu32 = buffer.readu8, buffer.writeu32

	local function fill(x0: number, y0: number, x1: number, y1: number, colors: { number })
		for y = y0, y1 - 1 do
			local from = y * step * sourceWidth
			local to = y * width
			for x = x0, x1 - 1 do
				writeu32(pixels, (to + x) * 4, colors[readu8(heat, from + x * step) + 1])
			end
			if y % 256 == 255 then
				task.wait()
			end
		end
	end

	fill(0, 0, width, height, lookup(palette))
	for _, region in regions or {} do
		local x, y, size = region.x // step, region.y // step, region.size // step
		fill(x, y, x + size, y + size, lookup(region.palette))
	end

	local size = Vector2.new(width, height)
	local image = AssetService:CreateEditableImage({ Size = size })
	image:WritePixelsBuffer(Vector2.zero, size, pixels)
	return { image = image, width = width, height = height }
end

return Textures
