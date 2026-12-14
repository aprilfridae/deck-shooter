-- Rojo installs the PBR variants under MaterialService before the game starts.
local M = Enum.Material
local Materials = {}

-- Process the two map shells before replication. Unrelated zones use the same
-- construction kit, so no material overrides are placed on MaterialService.
function Materials.dress(folder, station)
	for _, p in folder:GetDescendants() do
		if p:IsA("Light") then
			p.Color = p.Color:Lerp(Color3.fromRGB(255, 239, 215), 0.78)
			continue
		end
		if not p:IsA("BasePart") then
			continue
		end
		if p.Material == M.Neon then
			-- Painted lane cues keep their side identity under ordinary light.
			local color = p.Color
			p.Material = M.Metal
			if math.abs(color.R - color.B) < 0.16 or p:FindFirstChildWhichIsA("Light") then
				p.Color = Color3.fromRGB(221, 213, 192)
				p.MaterialVariant = "SD_Brushed"
			else
				p.Color = if color.R > color.B then Color3.fromRGB(175, 106, 65) else Color3.fromRGB(72, 107, 106)
				p.MaterialVariant = "SD_Steel"
			end
			continue
		end
		if p.Transparency > 0 then
			continue
		end
		local size = p.Size
		local material = p.Material
		local profile
		if material == M.SmoothPlastic and p:FindFirstChild("Paint") then
			profile = if station then "SD_Station" else "SD_Road"
			-- Maintain the original coefficient of friction on the movement surfaces.
			p.CustomPhysicalProperties = PhysicalProperties.new(material)
			p.Material = if station then M.Concrete else M.Asphalt
			p.Color = if station then Color3.fromRGB(187, 194, 192) else Color3.fromRGB(186, 192, 191)
			p.Reflectance = 0
			for _, layer in p:GetChildren() do
				if layer:IsA("Texture") and layer.ZIndex < 3 then
					local scale = if layer.ZIndex == 1 then 32 else 43
					layer.StudsPerTileU, layer.StudsPerTileV = scale, scale
					layer.Transparency = if layer.ZIndex == 1 then 0.18 else 0.32
				end
			end
		elseif material == M.Concrete then
			profile = if p:IsA("WedgePart") then "SD_Fine" elseif size.Y > 9 then "SD_Form" else "SD_Cast"
			p.Color = p.Color:Lerp(Color3.new(1,1,1), if station then 0.3 else 0.36)
		elseif material == M.Metal and math.max(size.X, size.Y, size.Z) >= 1.5 then
			profile = if size.Y > 5 then "SD_Oxide" elseif p.Color.R > 0.47 then "SD_Brushed" else "SD_Steel"
			p.Color = p.Color:Lerp(Color3.new(1,1,1), 0.13)
		end
		if profile then
			p.MaterialVariant = profile
		end
	end
end

return Materials
