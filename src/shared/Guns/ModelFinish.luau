-- Apply once when dressing a clone. SurfaceAppearance.Color multiplies the baked
-- atlas, so keep a full channel and stay close to white on dark fabrics and paint.
local ModelFinish = {}
local rgb = Color3.fromRGB
local M = Enum.Material

-- Shared between both views, including the articulated finger meshes.
local suit = {
	armor = rgb(220, 249, 255),
	armordark = rgb(244, 253, 255),
	joint = rgb(236, 242, 255),
	steel = rgb(230, 241, 255),
	metal = rgb(219, 239, 255),
	metallight = rgb(255, 246, 225),
}

-- Cold brushed steel, champagne ceramic, and pale ice over blue-black housings.
local equipment = {
	M57 = { steel = rgb(224, 239, 255), gunmetal = rgb(227, 240, 255), polymer = rgb(239, 245, 255) },
	Longscope = { steel = rgb(255, 242, 219), gunmetal = rgb(240, 244, 255), polymer = rgb(255, 247, 233) },
	["Energy Pistol"] = { steel = rgb(220, 254, 255), gunmetal = rgb(221, 248, 255), polymer = rgb(228, 247, 255) },
}
local details = {
	darksteel = rgb(239, 246, 255),
	barreldark = rgb(255, 246, 235),
	griptexture = rgb(237, 243, 255),
	rubber = rgb(248, 250, 255),
	accentred = rgb(255, 244, 215),
	copper = rgb(255, 239, 214),
}

-- The older models have no atlas. Use absolute colours so clones of a
-- finished template get exactly the same result as the original.
local reserve = {
	B33 = rgb(83, 97, 119),
	SMG = rgb(76, 100, 111),
	Shotgun = rgb(98, 101, 111),
}
local plain = {
	frame = "housing", base = "housing", topcase = "housing", front = "housing",
	handle = "rubber", foregrip = "rubber", frontgrip = "rubber", innergrip = "rubber",
	toprail = "steel", hammer = "steel", hammerstrike = "steel", charginghandle = "steel",
	uppergriptab = "steel", griptab = "steel", topred = "accent", internal = "dark",
	body = "housing", receiver = "housing", gunmetal = "housing",
	steel = "steel", bolt = "steel", slide = "steel",
	darksteel = "dark", barrel = "dark", mag = "dark", magazine = "dark",
	grip = "rubber", rubber = "rubber", griptexture = "rubber",
	stock = "polymer", polymer = "polymer", handguard = "polymer",
	trigger = "accent", accentred = "accent",
}
local finishes = {
	steel = { rgb(169, 183, 198), M.Metal },
	dark = { rgb(59, 68, 83), M.Metal },
	rubber = { rgb(44, 50, 62), M.Rubber },
	polymer = { rgb(62, 74, 95), M.SmoothPlastic },
	accent = { rgb(213, 93, 65), M.Metal },
}

local protected = { "lens", "glass", "neon", "cellcore", "eye", "visor", "sight", "marking", "decal", "glow" }

-- Reuse the group's print masks. Keep the baked normal, roughness and metal maps underneath.
local F = Enum.NormalId
local stripe, wear, gauge = "126017007753657", "111879291087978", "80655224744358"
local bone, ochre = rgb(226, 235, 228), rgb(255, 166, 72)
local function printFaces(part, faces, mask, ink, opacity)
	if part:FindFirstChild("FieldPrint") then
		return
	end
	for _, face in faces do
		local layer = Instance.new("Decal")
		layer.Name = "FieldPrint"
		layer.Texture = "rbxassetid://" .. mask
		layer.Face = face
		layer.Color3 = ink
		layer.Transparency = 1 - opacity
		layer.Parent = part
	end
end

local function markings(part, name, kind)
	local key = string.gsub(name, "%.%d+$", "")
	if kind == "Soldier" or kind == "SoldierArms" then
		if key == "leftupperarm_armor" then
			local faces = if kind == "Soldier" then { F.Right, F.Front } else { F.Back, F.Left }
			printFaces(part, faces, stripe, ochre, 0.84)
		elseif key == "uppertorso_armor" then
			printFaces(part, { F.Front, F.Back }, wear, bone, 0.5)
		elseif key == "rightupperleg_armor" then
			printFaces(part, { F.Front, F.Back }, gauge, bone, 0.27)
		elseif key == "leftlowerarm_steel" then
			printFaces(part, { F.Left, F.Top }, gauge, rgb(173, 201, 224), 0.31)
		elseif key == "rightupperarm_armor" or key == "leftupperleg_armor" or key == "rightlowerarm_steel" then
			printFaces(part, { F.Back, F.Top }, wear, bone, 0.24)
		end
	elseif key == "static_gunmetal" or key == "slide_gunmetal" or key == "frame_low"
		or key == "frame_mesh" or key == "topcase_low" then
		printFaces(part, { F.Left, F.Right, F.Top }, wear, bone, 0.49)
	elseif key == "static_polymer" then
		local ink = if kind == "Longscope" then rgb(230, 194, 133) else rgb(160, 194, 222)
		printFaces(part, { F.Left, F.Right }, stripe, ink, 0.29)
	end
end

local function dress(part, kind, palette, base)
	if part.Transparency > 0 or part.Material == M.Glass or part.Material == M.Neon then
		return
	end
	local name = string.lower(part.Name)
	for _, word in protected do
		if string.find(name, word, 1, true) then
			return
		end
	end

	local surface = part:FindFirstChildOfClass("SurfaceAppearance")
	if base then
		-- Signal Acid sight paint can share the surrounding panel's name.
		local color = part.Color
		if surface or (color.G > 0.85 and color.G > color.R and color.B < 0.25) then
			return
		end
		markings(part, name, kind)
		local role
		for token in string.gmatch(name, "%a+") do
			role = plain[token] or role
		end
		if role == "housing" then
			part.Color, part.Material = base, M.Metal
		elseif finishes[role] then
			part.Color, part.Material = table.unpack(finishes[role])
		end
	elseif surface then
		markings(part, name, kind)
		-- Match complete material words, including Blender's numbered suffixes.
		for token in string.gmatch(name, "%a+") do
			local tint = palette[token] or (equipment[kind] and details[token])
			if tint then
				surface.Color = tint
				return
			end
		end
	end
end

function ModelFinish.apply(model: Model, kind: string)
	local palette = if kind == "Soldier" or kind == "SoldierArms" then suit else equipment[kind]
	local base = reserve[kind]
	if not palette and not base then
		return
	end
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			dress(part, kind, palette, base)
		end
	end
end

return ModelFinish
