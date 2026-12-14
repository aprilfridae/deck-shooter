-- Cosmetic parts follow the finished pose. Keep them out of hit tests, rig bounds and blur clones.
local guns = game:GetService("ReplicatedStorage"):WaitForChild("Guns")
local Art = require(guns:WaitForChild("RunnerArt"))
local Shell = require(guns:WaitForChild("RunnerShell"))
local Runner = {}
local active = {}

function Runner.clear(model)
	local state = active[model]
	if not state then return end
	active[model] = nil
	if state.added then
		state.added:Disconnect()
		state.removing:Disconnect()
	end
	state.folder:Destroy()
	for p, old in state.original do
		if p.Parent then
			p.Color, p.Material, p.MaterialVariant = old.color, old.material, old.variant
			if old.size then p.Size = old.size end
			if old.alpha then p.Transparency = old.alpha end
		end
	end
end

local function create(model, kind, id)
	local folder = Instance.new("Folder")
	folder.Name = "Runner_" .. id
	folder.Archivable = false
	local state = {id=id, folder=folder, original={}, parts={}, targets={}, offsets={}, frames={}}
	local function attach(target, offset, size, color, material, shape, alpha)
		local p = Instance.new(if shape=="Wedge" then "WedgePart" else "Part")
		if p:IsA("Part") then p.Shape = Enum.PartType[shape] end
		p.Name = "Shell"
		p.Anchored = true
		p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = false, false, false, false
		p.Size, p.Color, p.Material, p.Transparency = size, color, material, alpha
		if material == Enum.Material.Metal then
			p.MaterialVariant = "SD_RunnerPaint"
		elseif material == Enum.Material.Fabric then
			p.Material = Enum.Material.Metal
			p.MaterialVariant = "SD_RunnerGrain"
		end
		p.Parent = folder
		table.insert(state.parts, p)
		table.insert(state.targets, target)
		table.insert(state.offsets, offset)
	end
	for _, p in model:GetDescendants() do
		if p:IsA("BasePart") then
			state.original[p] = {color=p.Color, material=p.Material, variant=p.MaterialVariant, size=p.Size, alpha=p.Transparency}
		end
	end
	Art.apply(model,kind,id)
	for p,old in state.original do
		if p.Transparency == old.alpha then old.alpha = nil end
		if p.Size == old.size then old.size = nil end
		if not old.size and not old.alpha and old.color == p.Color and old.material == p.Material and old.variant == p.MaterialVariant then
			state.original[p] = nil
		end
	end
	if kind ~= "Equipment" then Shell.build(model,id,attach,kind=="Arms") end
	if kind == "Body" then
		-- A remote character can arrive over several frames. Refit once after a batch.
		local function invalidate(part)
			if part:IsA("BasePart") and not part:FindFirstAncestor("JointedHands") then
				state.dirty = true
			end
		end
		state.added = model.DescendantAdded:Connect(invalidate)
		state.removing = model.DescendantRemoving:Connect(invalidate)
	end
	active[model] = state
	return state
end

function Runner.draw(model, kind, player, visible)
	local id = player and player:GetAttribute("Runner")
	local state = active[model]
	if state and (state.dirty or state.id ~= id) then
		Runner.clear(model)
		state = nil
	end
	if not id or id == "Standard" then return end
	if visible == false then
		if state then state.folder.Parent = nil end
		return
	end
	state = state or create(model,kind,id)
	if #state.parts == 0 then return end
	for i, target in state.targets do
		state.frames[i] = target.CFrame * state.offsets[i]
	end
	state.folder.Parent = if kind == "Body" then workspace else model
	workspace:BulkMoveTo(state.parts,state.frames,Enum.BulkMoveMode.FireCFrameChanged)
end

return Runner
