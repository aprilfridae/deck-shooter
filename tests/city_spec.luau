local fs = require("@lune/fs")
local luau = require("@lune/luau")
local r = require("@lune/roblox")
local harness = require("./harness")
local describe, it, expect = harness.describe, harness.it, harness.expect
local function loadCity(name)
	return luau.load(fs.readFile("src/client/City" .. name .. ".luau"), {
		environment = { Enum = r.Enum, Color3 = r.Color3, Instance = r.Instance, Vector3 = r.Vector3, CFrame = r.CFrame, UDim2 = r.UDim2 },
	})()
end

describe("Blender city", function()
	local kit = loadCity("Kit")
	local profiles = require("@lune/serde").decode("json", fs.readFile("default.project.json")).tree.MaterialService.MeridianFinishes
	it("keeps the two high routes clear of projected facades and rail supports", function()
		local data = loadCity("Hex")
		for line in data.geometry:gmatch("[^\n]+") do
			local part = kit.part(data.materials, line, r.CFrame.identity)
			local cf, h = part.CFrame, part.Size * 0.5
			local extent = cf.RightVector:Abs() * h.X + cf.UpVector:Abs() * h.Y + cf.LookVector:Abs() * h.Z
			local d = cf.Position:Abs()
			if d.X - extent.X < 78 and d.Z + extent.Z > 46 and d.Z - extent.Z < 51.55
				and d.Y + extent.Y > 14.1 and d.Y - extent.Y < 30 then
				error("scenery in wall route " .. line)
			end
			part:Destroy()
		end
	end)
	it("discards a cancelled batch and rebuilds on immediate return", function()
		local world = r.Instance.new("Folder")
		local hub = r.Instance.new("Folder")
		hub.Name, hub.Parent = "Outpost", world
		hub:SetAttribute("CityOrigin", r.CFrame.identity)
		local zone = "Outpost"
		local services = { LocalPlayer = {} }
		function services:WaitForChild(key)
			return if key == "Guns" then self else key
		end
		function services:GetService()
			return self
		end
		local modules = {
			CityKit = kit,
			CityOutpost = loadCity("Outpost"),
			Zones = { Outpost = "Outpost", Hex = "Hex", of = function() return zone end },
		}
		local run = luau.load(fs.readFile("src/client/District.client.luau"), {
			environment = {
				game = services, workspace = world, script = { Parent = services }, Instance = r.Instance,
				task = { wait = coroutine.yield }, require = function(key) return modules[key] end,
			},
		})
		local thread = coroutine.create(run)
		local function tick()
			local ok, reason = coroutine.resume(thread)
			assert(ok, tostring(reason))
		end
		tick()
		expect(#hub.Meridian:GetChildren()).toBe(125)
		zone = "Relay"
		tick()
		expect(#hub:GetChildren()).toBe(0)
		zone = "Outpost"
		for _ = 1, 36 do
			tick()
			if hub.Meridian:GetAttribute("Ready") then
				break
			end
		end
		expect(hub.Meridian:GetAttribute("Ready")).toBe(true)
		expect(#hub:GetChildren()).toBe(1)
		zone = "Relay"
		tick()
		expect(#hub:GetChildren()).toBe(0)
		coroutine.close(thread)
		world:Destroy()
	end)
	for _, name in { "Hex", "Outpost" } do
		it("exports " .. name .. " without sign lettering", function()
			local data = loadCity(name)
			expect(data.geometry:match("\nT[^ ]+ ")).toBeNil()
		end)
		it("builds " .. name .. " in a rotated slot without adding gameplay surfaces", function()
			local data = loadCity(name)
			local parent = r.Instance.new("Folder")
			local origin = r.CFrame.new(5100, 12, -11000) * r.CFrame.Angles(0, math.pi / 2, 0)
			local count = 0
			for line in data.geometry:gmatch("[^\n]+") do
				local p = kit.part(data.materials, line, origin)
				expect(p.Material == r.Enum.Material.Neon).toBe(false)
				if p.MaterialVariant ~= "" then
					local profile = profiles[p.MaterialVariant]["$properties"]
					expect(profile.BaseMaterial).toBe(p.Material.Name)
				end
				local fields = line:split(" ")
				local position = r.Vector3.new(tonumber(fields[3]), tonumber(fields[4]), tonumber(fields[5])) / 100
				expect((origin:PointToObjectSpace(p.CFrame.Position) - position).Magnitude < 0.01).toBe(true)
				expect(p.Anchored and not p.CanCollide and not p.CanQuery and not p.CanTouch).toBe(true)
				expect(math.min(p.Size.X, p.Size.Y, p.Size.Z) >= 0.01).toBe(true)
				expect(math.abs(p.CFrame.RightVector:Dot(p.CFrame.UpVector)) < 0.001).toBe(true)
				p.Parent = parent
				count += 1
			end
			expect(count > 400 and count < 4100).toBe(true)
			parent:Destroy()
		end)
	end
end)
