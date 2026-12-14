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

-- Original edition marks. Fixed canvases keep the type crisp when the view model is scaled.
-- Coordinates are fractions of the selected face. One small print per model.
local F = Enum.NormalId
local editions = {
	Soldier = { "leftupperarm_armordark", F.Right, "08", 0.08, 0.24, 0.84 },
	SoldierArms = { "leftlowerarm_steel", F.Left, "08", 0.22, 0.41, 0.58 },
	M57 = { "static_gunmetal", F.Left, "57", 0.39, 0.15, 0.103 },
	Longscope = { "static_gunmetal", F.Left, "12", 0.43, 0.18, 0.075 },
	["Energy Pistol"] = { "slide_gunmetal", F.Left, "04", 0.37, 0.20, 0.104 },
	SMG = { "b_block_low", F.Left, "09", 0.20, 0.24, 0.32 },
	B33 = { "frame_low", F.Left, "33", 0.38, 0.21, 0.11 },
	Shotgun = { "base_low", F.Left, "06", 0.18, 0.21, 0.52 },
}

local function printEdition(part, spec)
	if part:FindFirstChild("Edition") then return end
	local gui = Instance.new("SurfaceGui")
	gui.Name = "Edition"
	gui.Face = spec[2]
	gui.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	local aspect = part.Size.Z / part.Size.Y
	local width = if aspect > 2 then 2048 else 768
	gui.CanvasSize = Vector2.new(width, math.clamp(math.round(width / aspect), 192, 2048))
	gui.LightInfluence = 1
	gui.AlwaysOnTop = false
	gui.MaxDistance = 38
	gui.Active = false

	local ink = rgb(216, 215, 202)
	local function block(parent, name, x, y, w, h, color, text)
		local item = Instance.new(if text then "TextLabel" else "Frame")
		item.Name = name
		item.Position = UDim2.fromScale(x, y)
		item.Size = UDim2.fromScale(w, h)
		item.BorderSizePixel = 0
		if text then
			item.BackgroundTransparency = 1
			item.TextColor3 = color
			item.Font = Enum.Font.ArialBold
			item.TextScaled = true
			item.Text = text
		else
			item.BackgroundColor3 = color
		end
		item.Parent = parent
		return item
	end
	local mark = block(gui, "Print", spec[4], spec[5], spec[6], spec[6] * aspect * 0.59, ink)
	mark.BackgroundTransparency = 1
	if spec == editions.SoldierArms then mark.Rotation = 90 end
	block(mark, "Number", 0.01, 0, 0.58, 1, ink, spec[3])
	block(mark, "Rule", 0.6, 0.09, 0.012, 0.82, ink)
	block(mark, "Series", 0.65, 0.08, 0.3, 0.24, ink, "SD / A")
	block(mark, "Register", 0.66, 0.42, 0.28, 0.47, rgb(228, 77, 28))
	gui.Parent = part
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

	local spec = editions[kind]
	if spec and name:gsub("%.%d+$", "") == spec[1] then
		printEdition(part, spec)
	end
	local surface = part:FindFirstChildOfClass("SurfaceAppearance")
	if base then
		-- Signal Acid sight paint can share the surrounding panel's name.
		local color = part.Color
		if surface or (color.G > 0.85 and color.G > color.R and color.B < 0.25) then
			return
		end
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
