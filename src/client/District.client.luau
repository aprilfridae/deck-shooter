-- Only dress the current destination, even with several simultaneous matches.
local player = game:GetService("Players").LocalPlayer
local Zones = require(game:GetService("ReplicatedStorage"):WaitForChild("Guns"):WaitForChild("Zones"))
local kit = require(script.Parent:WaitForChild("CityKit"))
local current, layer

local function destination()
	local zone = Zones.of(player)
	if zone == Zones.Outpost then
		return workspace:FindFirstChild("Outpost"), "Outpost"
	elseif zone == Zones.Hex then
		local at = player.RespawnLocation
		while at and at ~= workspace do
			if at:GetAttribute("HexArena") and at:IsDescendantOf(workspace) then
				return at, "Hex"
			end
			at = at.Parent
		end
	end
	return nil, nil
end

local function refresh()
	local arena, name = destination()
	if arena == current and (not arena or (layer and layer.Parent == arena)) then
		return
	end
	if layer then
		layer:Destroy()
		layer = nil
	end
	current = nil
	local origin = arena and arena:GetAttribute("CityOrigin")
	if not origin then
		return
	end
	current = arena
	local folder = Instance.new("Folder")
	folder.Name = "Meridian"
	folder.Parent = arena
	layer = folder
	local data = require(script.Parent:WaitForChild("City" .. name))
	local count = 0
	for line in data.geometry:gmatch("[^\n]+") do
		if count % 125 == 0 then
			if count > 0 then
				task.wait()
			end
			if folder.Parent ~= arena or destination() ~= arena then
				folder:Destroy()
				current, layer = nil, nil
				return
			end
		end
		kit.part(data.materials, line, origin).Parent = folder
		count += 1
	end
	folder:SetAttribute("Ready", true)
end

while true do
	refresh()
	task.wait(0.15)
end
