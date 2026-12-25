--!strict
--!native
-- Draws many textured quads as one mesh. The order of the calls is the order of drawing, so a dark layer
-- can sit behind a bright one on purpose. One batch is one draw call, however many flames it holds.
local AssetService = game:GetService("AssetService")

local BLOCK = 64 -- Quads that are written together.
local REACH = 512 -- Half the size of the box in which the mesh may draw, in studs.

local Batch = {}
Batch.__index = Batch

type Block = {
	vertices: { number },
	uvs: { number },
	colors: { number },
	positions: { Vector3 },
	coords: { Vector2 },
	tints: { Color3 },
	alphas: { number },
	used: number,
}

type Data = {
	mesh: EditableMesh,
	part: MeshPart,
	blocks: { Block },
	capacity: number,
	count: number,
	last: number,
	origin: Vector3,
	peak: number,
}

export type Batch = typeof(setmetatable({} :: Data, Batch))

function Batch.new(name: string, capacity: number, image: EditableImage, parent: Instance): Batch
	local draft = AssetService:CreateEditableMesh()
	local blocks: { Block } = {}
	for _ = 1, math.ceil(capacity / BLOCK) do
		local size = BLOCK * 4
		local positions = table.create(size, Vector3.zero)
		local coords = table.create(size, Vector2.zero)
		local tints = table.create(size, Color3.new(1, 1, 1))
		local alphas = table.create(size, 0)
		local vertices = (draft :: any):BatchAdd(Enum.MeshAttribute.Vertex, positions)
		local uvs = (draft :: any):BatchAdd(Enum.MeshAttribute.UV, coords)
		local colors = (draft :: any):BatchAdd(Enum.MeshAttribute.Color, tints, alphas)
		table.insert(blocks, {
			vertices = vertices,
			uvs = uvs,
			colors = colors,
			positions = positions,
			coords = coords,
			tints = tints,
			alphas = alphas,
			used = 0,
		})
	end

	-- The engine draws the face that was added last first (tested in December 2026), so the faces go in backwards.
	local normal = draft:AddNormal(-Vector3.yAxis) -- Away from the sun, so flames keep one brightness.
	for index = #blocks, 1, -1 do
		local vertices, uvs, colors = blocks[index].vertices, blocks[index].uvs, blocks[index].colors
		for quad = BLOCK - 1, 0, -1 do
			local first = quad * 4
			for _, corner in { { 1, 2, 3 }, { 1, 3, 4 } } do
				local i, j, k = first + corner[1], first + corner[2], first + corner[3]
				local face = draft:AddTriangle(vertices[i], vertices[j], vertices[k])
				draft:SetFaceUVs(face, { uvs[i], uvs[j], uvs[k] })
				draft:SetFaceColors(face, { colors[i], colors[j], colors[k] })
				draft:SetFaceNormals(face, { normal, normal, normal })
			end
		end
	end

	-- Two far corners give the mesh its fixed box, so moving a vertex never changes the scale.
	local a = draft:AddVertex(Vector3.one * -REACH)
	local b = draft:AddVertex(Vector3.one * REACH)
	local c = draft:AddVertex(Vector3.one * REACH)
	local clear = draft:AddColor(Color3.new(), 0)
	draft:SetFaceColors(draft:AddTriangle(a, b, c), { clear, clear, clear })

	-- A running game has about 80 MB for editable meshes and images. A mesh that can still grow takes 10 MB of
	-- that, and a copy of fixed size takes almost nothing. The copy keeps the same IDs.
	local mesh = AssetService:CreateEditableMeshAsync(Content.fromObject(draft), { FixedSize = true })
	draft:Destroy()

	local part: MeshPart = (AssetService :: any):CreateMeshPartAsync(Content.fromObject(mesh), {
		CollisionFidelity = Enum.CollisionFidelity.Box,
		RenderFidelity = Enum.RenderFidelity.Precise,
	})
	part.Name = name
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.DoubleSided = true
	part.Material = Enum.Material.Neon
	part.Color = Color3.new(1, 1, 1)
	part.Transparency = 0.02
	part.TextureContent = Content.fromObject(image)
	part.Parent = parent

	return setmetatable({
		mesh = mesh,
		part = part,
		blocks = blocks,
		capacity = #blocks * BLOCK,
		count = 0,
		last = 0,
		origin = Vector3.zero,
		peak = 0,
	}, Batch)
end

-- Starts a frame. The mesh with the origin nearest to the camera is drawn last.
function Batch.begin(self: Batch, origin: Vector3)
	self.count = 0
	self.origin = origin
end

-- Adds a quad with its own texture point for each corner. The corners go round it.
-- The first two corners take `alpha`, the last two take `alphaTop`.
function Batch.quad(
	self: Batch,
	p1: Vector3,
	p2: Vector3,
	p3: Vector3,
	p4: Vector3,
	c1: Vector2,
	c2: Vector2,
	c3: Vector2,
	c4: Vector2,
	tint: Color3,
	alpha: number,
	alphaTop: number?,
	alphaRight: number?, -- For the second corner, when both sides differ.
	alphaRightTop: number? -- For the third corner.
)
	local index = self.count
	if index >= self.capacity then
		return
	end
	self.count = index + 1
	local block = self.blocks[index // BLOCK + 1]
	local slot = index % BLOCK * 4
	local origin = self.origin
	local positions, coords, tints, alphas = block.positions, block.coords, block.tints, block.alphas
	local high = alphaTop or alpha
	positions[slot + 1], coords[slot + 1], tints[slot + 1], alphas[slot + 1] = p1 - origin, c1, tint, alpha
	positions[slot + 2], coords[slot + 2], tints[slot + 2], alphas[slot + 2] =
		p2 - origin, c2, tint, alphaRight or alpha
	positions[slot + 3], coords[slot + 3], tints[slot + 3], alphas[slot + 3] =
		p3 - origin, c3, tint, alphaRightTop or high
	positions[slot + 4], coords[slot + 4], tints[slot + 4], alphas[slot + 4] = p4 - origin, c4, tint, high
end

-- Sends the frame to the mesh.
function Batch.finish(self: Batch)
	local count = self.count
	self.peak = math.max(self.peak, count)
	if count == 0 and self.last == 0 then
		self.part.LocalTransparencyModifier = 1
		return
	end
	self.part.LocalTransparencyModifier = 0
	self.part.CFrame = CFrame.new(self.origin)
	local mesh = self.mesh :: any
	for index, block in self.blocks do
		local used = math.clamp(count - (index - 1) * BLOCK, 0, BLOCK)
		if used == 0 and block.used == 0 then
			break
		end
		for slot = used * 4 + 1, block.used * 4 do
			block.positions[slot] = Vector3.zero
			block.alphas[slot] = 0
		end
		block.used = used
		mesh:BatchSetValues(block.vertices, block.positions)
		mesh:BatchSetValues(block.uvs, block.coords)
		mesh:BatchSetValues(block.colors, block.tints)
		mesh:BatchSetValues(block.colors, block.alphas)
	end
	self.last = count
end

function Batch.destroy(self: Batch)
	self.part:Destroy()
	self.mesh:Destroy()
end

return Batch
