local roblox = require("@lune/roblox")
local harness = require("./harness")
local map = require("./mapBuilder")
local describe, it, expect = harness.describe, harness.it, harness.expect
local CFrame, Vector3 = roblox.CFrame, roblox.Vector3
local Hex = map.load("Hex")

describe("Hex in a separate match slot", function()
	local origin = CFrame.new(18000, 100, -1200) * CFrame.Angles(0, math.pi / 2, 0)
	local before = #map.terrain:GetChildren()
	local built = Hex.build(origin)
	local parts = map.partsOf(built.folder)
	it("combines real paving, formed walls and steel with the original floor paint", function()
		local seen = {}
		for _, part in parts do
			if part:FindFirstChild("Paint") then
				expect(part.MaterialVariant).toBe("SD_Road")
			end
			if part.MaterialVariant ~= "" then
				seen[part.MaterialVariant] = true
			end
		end
		expect(seen.SD_Road and seen.SD_Form and seen.SD_Steel).toBe(true)
	end)

	it("keeps the terminals, spawns and unobstructed window apertures", function()
		expect(#built.terminals).toBe(2)
		for index, x in { -84, 84 } do
			local prompt = built.terminals[index]
			expect(prompt.ObjectText).toBe("OUTPOST")
			expect(prompt.ActionText).toBe("Travel")
			local spawn = built.spawns[index]
			expect(origin:PointToObjectSpace(spawn.CFrame.Position).X).toBeCloseTo(x, 0.01)
			expect(spawn.CFrame.LookVector:Dot(origin.Position - spawn.CFrame.Position) > 83).toBe(true)
		end
		local panes = 0
		for _, part in parts do
			if part.Name == "WindowBlock" then
				panes += 1
				expect(part.CanCollide).toBe(true)
				expect(part.CanQuery).toBe(false)
				expect(part.Transparency).toBe(1)
				expect(part.Size.X).toBeCloseTo(7)
				expect(part.Size.Y).toBeCloseTo(3.6, 0.001)
			end
		end
		expect(panes).toBe(12)
	end)

	it("closes both full side walls from floor to arch, including opposite the ramps", function()
		local walls = {}
		for _, part in parts do
			if part.CanCollide and part.Size.Y >= 39 then
				table.insert(walls, part)
			end
		end
		for _, z in { -53, 53 } do
			for x = -91, 91, 2 do
				for _, height in { 1, 38 } do
					local point = origin * Vector3.new(x, height, z)
					local covered = false
					for _, wall in walls do
						local offset = wall.CFrame:PointToObjectSpace(point)
						local half = wall.Size * 0.5
						if math.abs(offset.X) <= half.X + 0.01 and math.abs(offset.Z) <= half.Z + 0.01
							and math.abs(offset.Y) <= half.Y then
							covered = true
							break
						end
					end
					expect(covered).toBe(true)
				end
			end
		end
	end)

	it("keeps trim intangible and both ends free of signs and cast digits", function()
		expect(#parts < 2700).toBe(true)
		for _, part in parts do
			expect(part:GetAttribute("SignText") == nil).toBe(true)
			expect(part.Material == roblox.Enum.Material.Neon).toBe(false)
			if part:FindFirstAncestor("Architecture") then
				expect(part.CanQuery or part.CanTouch or part.CanCollide).toBe(false)
				if part.Material == roblox.Enum.Material.Marble then
					expect(origin:PointToObjectSpace(part.CFrame.Position).Y < 24).toBe(true)
				end
			end
		end
	end)

	it("keeps Outpost interactions without signs", function()
		local Map = map.load("Map")
		-- Lune has no terrain editing. Stub only the sea and rock fills.
		local env = getfenv(Map.build)
		local terrain, region = env.workspace.Terrain, env.Region3
		env.workspace.Terrain = { FillRegion = function() end, FillBlock = function() end }
		env.Region3 = { new = function() return { ExpandToGrid = function() end } end }
		local ok, hub = pcall(Map.build, CFrame.identity)
		env.workspace.Terrain = terrain
		env.Region3 = region
		assert(ok, hub)
		expect(hub.market.ObjectText).toBe("MARKET")
		expect(hub.matchmaking.ObjectText).toBe("MATCHMAKING")
		expect(hub.testRoomDoor.ObjectText).toBe("TEST RANGE")
		for _, part in map.partsOf(hub.folder) do
			expect(part:GetAttribute("SignText") == nil).toBe(true)
			expect(part.Material == roblox.Enum.Material.Neon).toBe(false)
			if part:FindFirstChild("Paint") and part.Material ~= roblox.Enum.Material.CeramicTiles then
				expect(part.MaterialVariant).toBe("SD_Station")
			end
		end
		hub.folder:Destroy()
	end)

	it("keeps the TestRoom travel signs", function()
		local room = roblox.Instance.new("Folder")
		local spawn = { Position = Vector3.zero, Size = Vector3.one }
		map.load("Map").buildReturnTerminal(room, spawn)
		map.load("Relay").buildTerminal(room, Vector3.zero, Vector3.xAxis)
		local signs = {}
		for _, part in map.partsOf(room) do
			local text = part:GetAttribute("SignText")
			if text then
				signs[text] = true
			end
		end
		expect(signs.OUTPOST).toBe(true)
		expect(signs["RELAY 1V1"]).toBe(true)
		room:Destroy()
	end)

	it("owns its cables and shaft endpoints so destroying the match leaves no beams", function()
		local beams = 0
		for _, item in built.folder:GetDescendants() do
			if item:IsA("Beam") then
				beams += 1
				expect(item.Attachment0:IsDescendantOf(built.folder)).toBe(true)
				expect(item.Attachment1:IsDescendantOf(built.folder)).toBe(true)
			end
		end
		built.folder:Destroy()
		expect(#map.terrain:GetChildren()).toBe(before)
		expect(beams > 0).toBe(true)
	end)
end)
