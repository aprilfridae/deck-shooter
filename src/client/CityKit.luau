-- Local scenery compiled from Blender. No instances enter the server's collision model.
local CityKit = {}

local profiles = {
	teal = "SD_Steel", amber = "SD_Steel",
	concrete = "SD_Form", soot = "SD_Form", metal = "SD_Steel", blue = "SD_Steel",
	chrome = "SD_Brushed", white = "SD_Brushed", ceramic = "SD_Brushed",
	ochre = "SD_Oxide", dark = "SD_Steel", tar = "SD_Road",
}

-- Variance follows the authored coordinates, so rotated match copies keep their wear.
local function finish(p, material, position)
	local seed = math.abs(position.X * 1.23 + position.Z * 5.79 + position.Y * 4.61) % 1
	local profile = profiles[material]
	if profile then
		if position.Magnitude < 155 then
			p.MaterialVariant = profile
			local lift = if material == "concrete" or material == "soot" then 0.31 else 0.12
			p.Color = p.Color:Lerp(Color3.new(1, 1, 1), lift * (0.56 + seed * 0.65))
		end
	elseif material == "glass" then
		p.Reflectance = 0.085 + seed * 0.12
		p.Color = p.Color:Lerp(Color3.fromRGB(137, 164, 172), seed * 0.29)
	elseif material == "water" then
		p.Reflectance = 0.16
	end
end

function CityKit.part(materials, line, origin)
	local t = line:split(" ")
	local shape, material = t[1], t[2]
	local style = materials[material]
	local position = Vector3.new(tonumber(t[3]), tonumber(t[4]), tonumber(t[5])) / 100
	local frame = CFrame.new(position)
	if t[9] then
		local right = Vector3.new(tonumber(t[9]), tonumber(t[10]), tonumber(t[11])).Unit
		local up = Vector3.new(tonumber(t[12]), tonumber(t[13]), tonumber(t[14])).Unit
		frame = CFrame.fromMatrix(position, right, right:Cross(up).Unit:Cross(right))
	end
	local p = Instance.new("Part")
	p.Name = material
	p.Anchored = true
	p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
	p.Size = Vector3.new(tonumber(t[6]), tonumber(t[7]), tonumber(t[8])) / 100
	p.CFrame = origin * frame
	p.Color, p.Material = style[1], style[2]
	p.CastShadow = math.min(p.Size.X, p.Size.Y, p.Size.Z) > 0.33 and position.Magnitude < 160
	finish(p, material, position)
	if shape == "C" then
		p.Shape = Enum.PartType.Cylinder
	end
	return p
end

return CityKit
