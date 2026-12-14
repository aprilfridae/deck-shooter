-- Marks where bullets hit walls. The server sends the real landing points, spread included.
local Palette = require(game:GetService("ReplicatedStorage"):WaitForChild("Guns"):WaitForChild("Palette"))
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Perf = require(script.Parent.Perf)
local textures = require(ReplicatedStorage.Guns:WaitForChild("KillFx")).TEXTURES

local remotes = ReplicatedStorage:WaitForChild("GunRemotes")
local impactRemote = remotes:WaitForChild("Impacts") :: RemoteEvent

local MAX_HOLES = 150
local LIFETIME_SECONDS = 20
local SIZE = Vector3.new(0.024, 0.21, 0.21)
local SURFACE_GAP = 0.014

local folder = Instance.new("Folder")
folder.Name = "BulletHoles"
folder.Parent = workspace

local holes: { BasePart } = {}

-- One emitter set per client. Unlocked particles stay at the contact after the source moves.
local source = Instance.new("Part")
source.Name = "Contact"
source.Size = Vector3.one * 0.1
source.Transparency = 1
source.Anchored = true
source.CanCollide, source.CanQuery, source.CanTouch, source.CastShadow = false, false, false, false
source.Parent = folder

local function layer(name, texture, duration, size, speed, start, finish, light)
	local p = Instance.new("ParticleEmitter")
	p.Name, p.Texture = name, texture
	p.Enabled, p.Rate, p.LockedToPart = false, 0, false
	p.EmissionDirection = Enum.NormalId.Right
	p.Lifetime, p.Speed, p.Size = duration, speed, size
	p.Color = ColorSequence.new(start, finish)
	p.LightEmission, p.LightInfluence = light, 1 - light
	p.SpreadAngle = Vector2.new(62, 62)
	p.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.05),
		NumberSequenceKeypoint.new(0.45, 0.23),
		NumberSequenceKeypoint.new(1, 1),
	})
	p.Parent = source
	return p
end

local hot, cold = Color3.fromRGB(255, 239, 184), Color3.fromRGB(255, 119, 45)
local flash = layer("ContactFlash", textures.flare, NumberRange.new(0.105),
	NumberSequence.new(1.35, 0), NumberRange.new(0), hot, cold, 1)
flash.ZOffset = 0.08
local sparks = layer("Sparks", textures.mote, NumberRange.new(0.14, 0.32),
	NumberSequence.new(0.31, 0.045), NumberRange.new(9, 21), hot, cold, 1)
sparks.Orientation = Enum.ParticleOrientation.VelocityParallel
sparks.Squash = NumberSequence.new(-1.5)
sparks.Acceleration, sparks.Drag = Vector3.new(0, -37, 0), 4
local grit = layer("Grit", textures.mote, NumberRange.new(0.19, 0.38),
	NumberSequence.new(0.16, 0.06), NumberRange.new(4, 12),
	Color3.fromRGB(192, 178, 156), Color3.fromRGB(83, 80, 78), 0)
grit.RotSpeed, grit.Acceleration = NumberRange.new(-410, 410), Vector3.new(0, -42, 0)

local function burst(frame)
	source.CFrame = frame * CFrame.new(0.085, 0, 0)
	flash:Emit(1)
	sparks:Emit(Perf.pick(7, 4, 2))
	grit:Emit(Perf.pick(5, 3, 1))
end

local function addHole(position: Vector3, normal: Vector3, lit: boolean)
	local hole = Instance.new("Part")
	hole.Anchored = true
	hole.CanCollide = false
	hole.CanQuery = false
	hole.CanTouch = false
	hole.CastShadow = false
	hole.Shape = Enum.PartType.Cylinder
	hole.Size = SIZE
	hole.Material = Enum.Material.SmoothPlastic
	hole.Color = Palette.DeepNavy
	local front = position + normal * SURFACE_GAP
	local axis = if math.abs(normal.Y) > 0.95 then Vector3.zAxis else Vector3.yAxis
	hole.CFrame = CFrame.fromMatrix(front, normal, axis:Cross(normal).Unit)
	hole.Parent = folder
	if lit then
		burst(hole.CFrame)
	end

	table.insert(holes, hole)
	if #holes > MAX_HOLES then
		table.remove(holes, 1):Destroy()
	end
	task.delay(LIFETIME_SECONDS, function()
		local index = table.find(holes, hole)
		if index then
			table.remove(holes, index)
			hole:Destroy()
		end
	end)
end

impactRemote.OnClientEvent:Connect(function(impacts)
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	local remaining = Perf.pick(4, 2, 1)
	for _, impact in impacts do
		local distance = (camera.CFrame.Position - impact.position).Magnitude
		if distance <= 250 and impact.normal.Magnitude > 0.001 then
			local lit = remaining > 0 and distance < 135
			addHole(impact.position, impact.normal.Unit, lit)
			if lit then
				remaining -= 1
			end
		end
	end
end)
