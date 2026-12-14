-- Run the actual arena builders and their Kit using Lune instances.
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")

local Instance, CFrame, Vector3 = roblox.Instance, roblox.CFrame, roblox.Vector3

-- Lune has no Random, so a small generator stands in.
local Random = {}
Random.__index = Random
function Random.new(seed: number)
	return setmetatable({ state = seed % 2147483647 }, Random)
end
function Random:NextNumber(): number
	self.state = (self.state * 48271) % 2147483647
	return self.state / 2147483647
end
function Random:NextInteger(low: number, high: number): number
	return low + math.floor(self:NextNumber() * (high - low + 1))
end

-- Stands in for game, script and their children; require() reads the module named last.
local function stub(name: string): any
	return setmetatable({ name = name }, {
		__index = function(_, key)
			if key == "GetService" or key == "WaitForChild" then
				return function(_, child)
					return stub(child)
				end
			elseif key == "AddTag" then
				return function() end
			end
			return stub(key)
		end,
	})
end

local terrain = Instance.new("Folder")
local world = Instance.new("Folder")
local FILES = {
	Palette = "src/shared/Guns/Palette.luau",
	OutpostAssets = "src/shared/Guns/OutpostAssets.luau",
	Kit = "src/server/Outpost/Kit.luau",
	LightShaft = "src/server/Outpost/LightShaft.luau",
	Relay = "src/server/Outpost/Relay.luau",
	Hex = "src/server/Outpost/Hex.luau",
}
local loaded: { [string]: any } = {}
local environment: any
-- The collision groups need PhysicsService, so a stand-in just records the group.
loaded.Collision = {
	setup = function() end,
	feetOnly = function(part: any)
		part.CollisionGroup = "WalkOnly"
	end,
}
local function load(name: string): any
	if loaded[name] == nil then
		-- A Lune Folder can't stand in for workspace, so the map is parented to one by name.
		local source = string.gsub(fs.readFile(FILES[name] or "src/server/Outpost/" .. name .. ".luau"), "folder.Parent = workspace", "folder.Parent = __world")
		loaded[name] = luau.load(source, { debugName = name, environment = environment })()
	end
	return loaded[name]
end
environment = {
	game = stub("game"),
	script = stub("script"),
	workspace = { Terrain = terrain },
	__world = world,
	require = function(target: any): any
		return load(rawget(target, "name"))
	end,
	Instance = Instance,
	PhysicalProperties = { new = function()
		return roblox.PhysicalProperties.new(0.7, 0.2, 0.5, 1, 1)
	end },
	Enum = roblox.Enum,
	Vector3 = Vector3,
	Vector2 = roblox.Vector2,
	CFrame = CFrame,
	Color3 = roblox.Color3,
	ColorSequence = roblox.ColorSequence,
	NumberSequence = roblox.NumberSequence,
	NumberSequenceKeypoint = roblox.NumberSequenceKeypoint,
	NumberRange = roblox.NumberRange,
	UDim2 = roblox.UDim2,
	Random = Random,
}

local function partsOf(folder: any): { any }
	local parts = {}
	for _, item in folder:GetDescendants() do
		if item:IsA("BasePart") then
			table.insert(parts, item)
		end
	end
	return parts
end

return { load = load, partsOf = partsOf, terrain = terrain }
