-- Builds the Relay map under Lune with the real Kit, using Lune's Roblox types, and checks its
-- shape: both sides match, spawns face each other, and nothing walkable is hidden in the fog.
local roblox = require("@lune/roblox")
local harness = require("./harness")
local map = require("./mapBuilder")
local describe, it, expect = harness.describe, harness.it, harness.expect
local CFrame, Vector3 = roblox.CFrame, roblox.Vector3
local partsOf = map.partsOf

local Relay = map.load("Relay")
local origin = CFrame.new(-4000, 300, 0)
local built = Relay.build(origin)

describe("Relay map", function()
	local side1 = partsOf(built.folder.Side1)
	local side2 = partsOf(built.folder.Side2)

	it("builds both sides the same", function()
		expect(#side1).toBe(#side2)
		expect(#side1 > 1000).toBe(true)
	end)

	it("stays under a part budget", function()
		expect(#side1 + #side2 < 9000).toBe(true)
	end)

	it("mirrors every part through the centre", function()
		local turn = origin * CFrame.Angles(0, math.pi, 0) * origin:Inverse()
		local worst = 0
		for index, part in side1 do
			local expected = turn * part.CFrame
			worst = math.max(worst, (expected.Position - side2[index].CFrame.Position).Magnitude)
		end
		expect(worst < 0.01).toBe(true)
	end)

	it("puts the spawns in opposite towers, facing each other", function()
		local a, b = built.spawns[1].CFrame, built.spawns[2].CFrame
		local offset = origin:PointToObjectSpace(a.Position)
		local other = origin:PointToObjectSpace(b.Position)
		expect(offset.X < -50).toBe(true)
		expect(Vector3.new(offset.X + other.X, offset.Y - other.Y, offset.Z + other.Z).Magnitude < 0.01).toBe(true)
		expect(a.LookVector:Dot(b.Position - a.Position) > 0).toBe(true)
	end)

	it("gives each side a terminal back to the Outpost", function()
		expect(#built.terminals).toBe(2)
		expect(built.terminals[1].ObjectText).toBe("OUTPOST")
	end)

	it("keeps every walkable surface above the fall line", function()
		local lowest = math.huge
		for _, part in side1 do
			if part.CanCollide and part.Name ~= "RelaySpawn" then
				local local_ = origin:PointToObjectSpace(part.CFrame.Position)
				-- The stem and the closed floors reach into the fog but nobody stands on them.
				local wide = part.Size.X > 4 and part.Size.Z > 4
				if wide and part.Size.Y < 2 and local_.Y < lowest then
					lowest = local_.Y
				end
			end
		end
		expect(lowest > Relay.fallDepth).toBe(true)
	end)

	it("lets bullets through every invisible railing and pane", function()
		local blocking = 0
		for _, part in side1 do
			if part.Transparency == 1 and part.CanCollide and part.CollisionGroup ~= "WalkOnly" then
				local tilted = part.CFrame.UpVector.Y < 0.99
				if not tilted then
					blocking += 1
				end
			end
		end
		expect(blocking).toBe(0)
	end)

	it("builds at its scale, with a climbable ladder from lobby past the top floor", function()
		expect(Relay.scale >= 1).toBe(true)
		local found = 0
		for _, part in side1 do
			if part:IsA("TrussPart") then
				found += 1
				local foot = origin:PointToObjectSpace(part.CFrame.Position).Y - part.Size.Y / 2
				expect(part.Size.Y % 2).toBe(0)
				expect(math.abs(foot) < 0.01).toBe(true)
				expect(foot + part.Size.Y >= 24 * Relay.scale).toBe(true)
			end
		end
		expect(found).toBe(1)
	end)

	it("keeps stairs walkable", function()
		local steepest = 0
		for _, part in side1 do
			-- Stair ramps are the invisible parts that tilt.
			if part.Transparency == 1 and part.CanCollide and part.CollisionGroup ~= "WalkOnly" then
				local up = part.CFrame.UpVector
				steepest = math.max(steepest, math.deg(math.acos(math.clamp(up.Y, -1, 1))))
			end
		end
		expect(steepest > 20).toBe(true)
		expect(steepest < 40).toBe(true)
	end)
end)
