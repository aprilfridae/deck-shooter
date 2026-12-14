-- The Outpost and the Relay map on this screen: each one's fog and colour while you're there, and
-- the text on their signs and screens. The server builds the places themselves.
local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Guns = ReplicatedStorage:WaitForChild("Guns")
local Hud = Guns:WaitForChild("Hud")
local GlyphData = require(Hud:WaitForChild("GlyphData"))
local Palette = require(Guns:WaitForChild("Palette"))
local TypeLayout = require(Hud:WaitForChild("TypeLayout"))
local Zones = require(Guns:WaitForChild("Zones"))
local TypeLabel = require(script.Parent.TypeLabel)

local SIGN_TAG = "OutpostSign"
local SCREEN_TAG = "OutpostScreen"
local PIXELS_PER_STUD = 40
local GLOW = 2 -- signs and screens ignore the scene's light, and this bright they bloom a little
local TEXT_SHARE = 0.55 -- of the sign's height
local FIT_SHARE = 0.88 -- of the sign's width, at most
local TRACKING_SHARE = 0.08 -- of the text size
local VERTICAL_WIDTH = 0.62
local VERTICAL_FILL = 0.86

-- While you're in the Outpost. The test room keeps the place's own lighting.
-- RELAY_LIGHTING must set the same keys, so leaving either puts every one back.
-- A dim blue evening, so the monitors' glow carries the room (River wanted it to feel wired, like a room
-- full of old screens at night). It was a grey morning at ClockTime 8.
local OUTPOST_LIGHTING = {
	Ambient = Color3.fromRGB(30, 36, 54),
	OutdoorAmbient = Color3.fromRGB(70, 84, 112),
	Brightness = 1,
	ClockTime = 18.4,
	EnvironmentDiffuseScale = 0.45,
	EnvironmentSpecularScale = 1,
	ExposureCompensation = -0.1,
	GlobalShadows = true,
	ShadowSoftness = 0.4,
}
-- The Relay map: a cold morning in thick teal fog, so the far tower is a pale shape.
local RELAY_LIGHTING = {
	Ambient = Color3.fromRGB(58, 84, 92),
	OutdoorAmbient = Color3.fromRGB(122, 164, 172),
	Brightness = 1.6,
	ClockTime = 9.5,
	EnvironmentDiffuseScale = 0.5,
	EnvironmentSpecularScale = 0.8,
	ExposureCompensation = 0,
	GlobalShadows = true,
	ShadowSoftness = 0.6,
}
-- The Hex map: the last light of a cold day in a ruined city, deep in blue-green fog. Dim, so the amber and
-- green emergency lamps carry the arena and the towers outside are only shapes.
local HEX_LIGHTING = {
	Ambient = Color3.fromRGB(86, 100, 124),
	OutdoorAmbient = Color3.fromRGB(138, 160, 173),
	Brightness = 1.6,
	ClockTime = 15.2,
	EnvironmentDiffuseScale = 0.5,
	EnvironmentSpecularScale = 0.82,
	ExposureCompensation = 0.12,
	GlobalShadows = true,
	ShadowSoftness = 0.7,
}
-- The Yard, the 2v2 and 3v3 match arena: a flat grey overcast noon, so a grey blockout reads plainly and the
-- teal and orange ends are the only colour.
local YARD_LIGHTING = {
	Ambient = Color3.fromRGB(86, 84, 82),
	OutdoorAmbient = Color3.fromRGB(146, 144, 140),
	Brightness = 2,
	ClockTime = 13,
	-- Low, or the blue sky turns the grey walls teal.
	EnvironmentDiffuseScale = 0.1,
	EnvironmentSpecularScale = 0.2,
	ExposureCompensation = 0,
	GlobalShadows = true,
	ShadowSoftness = 0.3,
}
-- Effects the Outpost and the Relay map replace while you're there.
local REPLACED = {
	Atmosphere = true,
	Sky = true,
	BloomEffect = true,
	BlurEffect = true,
	ColorCorrectionEffect = true,
	DepthOfFieldEffect = true,
	SunRaysEffect = true,
}

local player = Players.LocalPlayer

local function effect(className: string, props: { [string]: any }): Instance
	local instance = Instance.new(className)
	for key, value in props do
		(instance :: any)[key] = value
	end
	return instance
end

local outpostEffects = {
	effect("Atmosphere", {
		Density = 0.44,
		Offset = 0.12,
		Color = Color3.fromRGB(110, 130, 168),
		Decay = Color3.fromRGB(56, 68, 100),
		Glare = 0,
		Haze = 2.6,
	}),
	effect("Sky", { CelestialBodiesShown = false, StarCount = 0 }),
	effect("ColorCorrectionEffect", {
		Saturation = -0.12,
		Contrast = 0.12,
		Brightness = -0.03,
		TintColor = Color3.fromRGB(208, 222, 248),
	}),
	effect("BloomEffect", { Intensity = 0.9, Size = 28, Threshold = 1.3 }),
}

local relayEffects = {
	effect("Atmosphere", {
		Density = 0.55,
		Offset = 0.05,
		Color = Color3.fromRGB(128, 196, 204),
		Decay = Color3.fromRGB(90, 148, 158),
		Glare = 0,
		Haze = 2.4,
	}),
	effect("Sky", { CelestialBodiesShown = false, StarCount = 0 }),
	effect("ColorCorrectionEffect", {
		Saturation = -0.05,
		Contrast = 0.08,
		Brightness = 0,
		TintColor = Color3.fromRGB(214, 244, 248),
	}),
	effect("BloomEffect", { Intensity = 1, Size = 30, Threshold = 1.2 }),
}

local hexEffects = {
	effect("Atmosphere", {
		Density = 0.35,
		Offset = 0,
		Color = Color3.fromRGB(84, 116, 126),
		Decay = Color3.fromRGB(40, 62, 72),
		Glare = 0,
		Haze = 2,
	}),
	effect("Sky", { CelestialBodiesShown = false, StarCount = 0 }),
	effect("ColorCorrectionEffect", {
		Saturation = -0.09,
		Contrast = 0.04,
		Brightness = 0.005,
		TintColor = Color3.fromRGB(236, 246, 255),
	}),
	effect("BloomEffect", { Intensity = 0.42, Size = 24, Threshold = 1.25 }),
}

local yardEffects = {
	effect("Atmosphere", {
		Density = 0.35,
		Offset = 0,
		Color = Color3.fromRGB(198, 196, 192),
		Decay = Color3.fromRGB(140, 138, 134),
		Glare = 0,
		Haze = 1,
	}),
	effect("Sky", { CelestialBodiesShown = false, StarCount = 0 }),
	effect("ColorCorrectionEffect", {
		Saturation = -0.1,
		Contrast = 0.1,
		Brightness = 0,
		TintColor = Color3.fromRGB(240, 240, 244),
	}),
	effect("BloomEffect", { Intensity = 0.6, Size = 24, Threshold = 1.4 }),
}

local PROFILES = {
	[Zones.Yard] = { lighting = YARD_LIGHTING, effects = yardEffects },
	[Zones.Outpost] = { lighting = OUTPOST_LIGHTING, effects = outpostEffects },
	[Zones.Relay] = { lighting = RELAY_LIGHTING, effects = relayEffects },
	[Zones.Hex] = { lighting = HEX_LIGHTING, effects = hexEffects },
}

local original: { [string]: any } = {}
for name in OUTPOST_LIGHTING do
	original[name] = (Lighting :: any)[name]
end
local replaced: { Instance } = {}
for _, child in Lighting:GetChildren() do
	if REPLACED[child.ClassName] then
		table.insert(replaced, child)
	end
end

local shownZone: string? = nil
local function applyZone()
	local zone = Zones.of(player)
	if zone == shownZone then
		return
	end
	shownZone = zone
	local profile = PROFILES[zone]
	for name in OUTPOST_LIGHTING do
		(Lighting :: any)[name] = if profile then profile.lighting[name] else original[name]
	end
	for _, other in PROFILES do
		for _, instance in other.effects do
			instance.Parent = if other == profile then Lighting else nil
		end
	end
	for _, instance in replaced do
		instance.Parent = if profile then nil else Lighting
	end
end
player:GetAttributeChangedSignal("Zone"):Connect(applyZone)
applyZone()

-- The default camera sometimes inherits the lobby yaw or the last death angle.
-- Apply the actual spawn's heading once, after the new camera has its subject.
player.CharacterAdded:Connect(function(character)
	local root = character:WaitForChild("HumanoidRootPart", 5)
	if not root or not root:IsA("BasePart") then
		return
	end
	if player.Character ~= character or Zones.of(player) ~= Zones.Hex then
		return
	end
	-- The lobby restores its unsheared view at First. Set yaw after that restore
	-- and before the default camera reads its starting orientation.
	local key = "HexSpawnHeading"
	local deadline = os.clock() + 1
	RunService:BindToRenderStep(key, Enum.RenderPriority.Camera.Value - 1, function()
		if player.Character ~= character or Zones.of(player) ~= Zones.Hex or os.clock() > deadline then
			RunService:UnbindFromRenderStep(key)
			return
		end
		local spawnPoint = player.RespawnLocation
		local camera = workspace.CurrentCamera
		if spawnPoint and camera and camera.CameraType == Enum.CameraType.Custom
			and camera.CameraSubject and camera.CameraSubject.Parent == character
			and (root.Position - spawnPoint.Position).Magnitude < 8 then
			local eye = camera.CFrame.Position
			camera.CFrame = CFrame.lookAt(eye, eye + spawnPoint.CFrame.LookVector) * CFrame.Angles(math.rad(-6), 0, 0)
			RunService:UnbindFromRenderStep(key)
		end
	end)
end)

-- Text on parts, drawn with the HUD's fonts.
local function capShare(style: string): number
	local font = GlyphData[style]
	local glyph = font.glyphs["0"] or font.glyphs["A"]
	return -glyph.oy / font.source
end

local function textLayer(part: BasePart, name: string, fill: Color3?): (Frame, number, number)
	local gui = Instance.new("SurfaceGui")
	gui.Name = name
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = PIXELS_PER_STUD
	gui.LightInfluence = 0
	gui.Brightness = GLOW
	gui.ClipsDescendants = true
	gui.Parent = part
	local frame = Instance.new("Frame")
	frame.Size = UDim2.fromScale(1, 1)
	frame.BorderSizePixel = 0
	frame.BackgroundTransparency = if fill then 0 else 1
	frame.BackgroundColor3 = fill or Color3.new()
	frame.Parent = gui
	return frame, part.Size.X * PIXELS_PER_STUD, part.Size.Y * PIXELS_PER_STUD
end

-- Text centred on (x, y), shrunk if it would be wider than fit.
local function centred(frame: Frame, style: string, text: string, color: Color3, size: number, x: number, y: number, fit: number): any
	local width = TypeLayout.lay(text, style, size, size * TRACKING_SHARE)
	if width > fit then
		size *= fit / width
		width = fit
	end
	local label = TypeLabel.new(frame, {
		style = style,
		size = size,
		tracking = size * TRACKING_SHARE,
		color = color,
		position = UDim2.fromOffset(math.round(x - width / 2), math.round(y + size * capShare(style) / 2)),
	})
	label:set(text)
	return label
end

-- Text that starts at x, its baseline at y.
local function line(frame: Frame, style: string, text: string, color: Color3, size: number, x: number, y: number): any
	local label = TypeLabel.new(frame, {
		style = style,
		size = size,
		tracking = size * TRACKING_SHARE,
		color = color,
		position = UDim2.fromOffset(math.round(x), math.round(y)),
	})
	label:set(text)
	return label
end

local function decorateSign(part: Instance)
	if not part:IsA("BasePart") or part:FindFirstChild("SignText") then
		return
	end
	local text = part:GetAttribute("SignText")
	if type(text) ~= "string" then
		return
	end
	local style = part:GetAttribute("SignStyle") or "LabelBold"
	local color = part:GetAttribute("SignColor") or Palette.Bone
	local fill = part:GetAttribute("SignFill")
	local frame, width, height = textLayer(part, "SignText", if typeof(fill) == "Color3" then fill else nil)
	if part:GetAttribute("SignVertical") then
		local count = #text
		local size = math.min(width * VERTICAL_WIDTH, height * VERTICAL_FILL / count)
		local step = height / count
		for index = 1, count do
			centred(frame, style, text:sub(index, index), color, size, width / 2, (index - 0.5) * step, width)
		end
	else
		local share = part:GetAttribute("SignScale") or TEXT_SHARE
		centred(frame, style, text, color, height * share, width / 2, height / 2, width * FIT_SHARE)
	end
end

-- The latest numbers from the server (currently unused but may be needed for future screens).
local snapshot: any = nil

-- A readout whose label is rebuilt when its text changes length, so it always fits (currently unused).
local function readout(frame: Frame, style: string, color: Color3, size: number, x: number, y: number, fit: number)
	local shown: string? = nil
	local label: any = nil
	return function(text: string)
		if text == shown then
			return
		end
		if label and shown and #shown == #text then
			label:set(text)
		else
			if label then
				label.frame:Destroy()
			end
			label = centred(frame, style, text, color, size, x, y, fit)
		end
		shown = text
	end
end

local updaters: { () -> () } = {}

local screens = {
	Name = function(frame: Frame, width: number, height: number)
		centred(frame, "Title", "SPLIT", Palette.Bone, height * 0.32, width / 2, height * 0.32, width * FIT_SHARE)
		centred(frame, "Title", "DECK", Palette.Bone, height * 0.32, width / 2, height * 0.7, width * FIT_SHARE)
	end,
}

local function decorateScreen(part: Instance)
	if not part:IsA("BasePart") or part:FindFirstChild("ScreenText") then
		return
	end
	local build = screens[part:GetAttribute("ScreenKind")]
	if build then
		local frame, width, height = textLayer(part, "ScreenText", Palette.DeepNavy)
		build(frame, width, height)
	end
end

CollectionService:GetInstanceAddedSignal(SIGN_TAG):Connect(decorateSign)
for _, part in CollectionService:GetTagged(SIGN_TAG) do
	decorateSign(part)
end
CollectionService:GetInstanceAddedSignal(SCREEN_TAG):Connect(decorateScreen)
for _, part in CollectionService:GetTagged(SCREEN_TAG) do
	decorateScreen(part)
end
