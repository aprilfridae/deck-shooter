-- Local scenery compiled from Blender. No instances enter the server's collision model.
local CityKit = {}

local function lettering(part, text, color)
	part.Transparency = 1
	part.CastShadow = false
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Back
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 24
	gui.LightInfluence = 0.25
	gui.MaxDistance = 215
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.Font = Enum.Font.GothamBold
	label.BackgroundTransparency = 1
	label.TextScaled = true
	label.TextColor3 = color
	label.Text = text:gsub("_", " ")
	label.Parent = gui
	gui.Parent = part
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
	if material == "glass" or material == "water" then
		p.Reflectance = 0.16
	end
	if shape == "C" then
		p.Shape = Enum.PartType.Cylinder
	elseif shape:sub(1, 1) == "T" then
		lettering(p, shape:sub(2), style[1])
	end
	return p
end

return CityKit
