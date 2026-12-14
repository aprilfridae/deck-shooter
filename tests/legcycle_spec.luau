local harness = require("./harness")
local describe, it, expect = harness.describe, harness.it, harness.expect

local LegCycle = require("../src/shared/Movement/LegCycle")

-- Where the ankle ends up for these angles, worked forward from the hip.
local function ankle(pitch: number, bend: number): (number, number)
	local ahead = LegCycle.thigh * math.sin(pitch) + LegCycle.shin * math.sin(pitch - bend)
	local down = LegCycle.thigh * math.cos(pitch) + LegCycle.shin * math.cos(pitch - bend)
	return ahead, down
end

describe("LegCycle.shape", function()
	it("takes longer strides with less time on the ground as speed rises", function()
		local slow, fast = LegCycle.shape(6), LegCycle.shape(18.5)
		expect(fast.length > slow.length).toBe(true)
		expect(fast.stance < slow.stance).toBe(true)
		expect(fast.lift > slow.lift).toBe(true)
	end)

	it("covers exactly the ground the planted foot travels", function()
		for _, speed in { 3, 6, 15, 18.5, 21.3 } do
			local shape = LegCycle.shape(speed)
			expect(shape.length * shape.stance).toBeCloseTo(2 * shape.half)
		end
	end)
end)

describe("LegCycle.lands", function()
	it("is true once for each foot in a stride", function()
		local count, phase = 0, 0.01
		for _ = 1, 100 do
			if LegCycle.lands(phase, 0.01) then
				count += 1
			end
			phase = (phase + 0.01) % 1
		end
		expect(count).toBe(2)
	end)

	it("spaces the footfalls half a stride apart", function()
		expect(LegCycle.stepStuds(18.5)).toBeCloseTo(LegCycle.shape(18.5).length / 2)
		expect(LegCycle.stepStuds(18.5)).toBeCloseTo(6.5, 0.1)
	end)
end)

describe("LegCycle.foot", function()
	local shape = LegCycle.shape(18.5)

	it("keeps a planted foot on the ground, moving back as fast as the body moves on", function()
		local first, firstLift = LegCycle.foot(0, shape)
		local later, laterLift = LegCycle.foot(shape.stance * 0.5, shape)
		expect(firstLift).toBe(0)
		expect(laterLift).toBe(0)
		expect(first).toBeCloseTo(shape.half)
		-- Half the stance is this much of the stride's ground.
		expect(first - later).toBeCloseTo(shape.length * shape.stance * 0.5)
	end)

	it("lifts the foot and brings it forward while it swings", function()
		local middle = shape.stance + (1 - shape.stance) * 0.5
		local _, lift = LegCycle.foot(middle, shape)
		expect(lift > shape.lift * 0.8).toBe(true)
		local ahead = LegCycle.foot(0.999, shape)
		expect(ahead).toBeCloseTo(shape.half, 0.05)
	end)

	it("wraps round", function()
		local a, b = LegCycle.foot(0.2, shape), LegCycle.foot(1.2, shape)
		expect(a).toBeCloseTo(b)
	end)
end)

describe("Grounded locomotion", function()
	it("settles from a stop equally at 30, 60 and 120 Hz, then releases", function()
		for _, fps in { 30, 60, 120 } do
			local weight, dip = 1, 0
			for frame = 1, fps do
				weight, dip = LegCycle.blend(weight, dip, false, true, 18.5, 10 / fps)
				if frame == fps / 10 then
					expect(weight).toBeCloseTo(math.exp(-1))
					expect(dip).toBeCloseTo(0.06)
				end
			end
			expect(dip < 0.001).toBe(true)
		end
		local _, air = LegCycle.blend(1, 0, false, false, 18.5, 1)
		expect(air).toBe(0)
		local _, start = LegCycle.blend(0, 0, true, true, 18.5, 1)
		expect(start).toBe(0)
	end)

	it("loads the planted leg a little longer without increasing bob", function()
		local shape = LegCycle.shape(15)
		local mid = shape.stance / 2
		expect(LegCycle.bob(mid + 0.125, shape) < -0.01).toBe(true)
		expect(LegCycle.bob(mid + 0.25, shape)).toBeCloseTo(shape.bob)
	end)

	it("eases into the inside limit on a sideways step", function()
		local shape = LegCycle.shape(15)
		local at = (shape.half + 0.3) / shape.length
		local function roll(t)
			return LegCycle.leg(t, shape, 0, 1, 2.9, 1).roll
		end
		local h = 1e-6
		expect((roll(at) - roll(at - h)) / h).toBeCloseTo((roll(at + h) - roll(at)) / h, 0.001)
	end)

	it("meets the ground flat and rolls off without an angular speed jump", function()
		for _, speed in { 3, 6, 15, 18.5, 48 } do
			local shape = LegCycle.shape(speed)
			local function pitch(at)
				local _, _, angle = LegCycle.foot(at, shape)
				return angle
			end
			local h = 1e-6
			expect(pitch(1 - h)).toBeCloseTo(0, 1e-6)
			for _, at in { 0, shape.stance } do
				local incoming = (pitch(at) - pitch(at - h)) / h
				local outgoing = (pitch(at + h) - pitch(at)) / h
				expect(incoming).toBeCloseTo(outgoing, 0.001)
			end
		end
	end)

	it("turns with forward reach, reversing on backsteps and staying square in a strafe", function()
		local shape = LegCycle.shape(15)
		local forward = LegCycle.hips(0, shape, 15, 1)
		expect(forward.twist).toBeCloseTo(math.rad(11))
		expect(LegCycle.hips(0, shape, 15, -1).twist).toBeCloseTo(-forward.twist)
		expect(LegCycle.hips(0, shape, 15, 0).twist).toBeCloseTo(0)
	end)

	it("repeats each leg across the cycle without exceeding the lift limit", function()
		for _, speed in { 6, 15, 18.5, 48 } do
			local shape = LegCycle.shape(speed)
			for i = 0, 127 do
				local phase = i / 128
				local _, lift = LegCycle.foot(phase, shape)
				expect(lift >= 0 and lift <= math.min(0.65, shape.lift)).toBe(true)
				local hips = LegCycle.hips(phase, shape, speed, -0.6)
				for _, side in { -1, 1 } do
					local leg = LegCycle.leg(phase, shape, -0.6, 0.8, 2.9, side, hips)
					expect(LegCycle.leg(phase + 1, shape, -0.6, 0.8, 2.9, side, hips)).toEqual(leg)
				end
			end
		end
	end)
end)

describe("LegCycle.solve", function()
	it("puts the ankle where it was asked", function()
		for _, target in { { 0, 3 }, { 1.2, 2.8 }, { -1.3, 2.9 }, { 0.4, 1.9 } } do
			local pitch, bend = LegCycle.solve(target[1], 0, target[2])
			local ahead, down = ankle(pitch, bend)
			expect(ahead).toBeCloseTo(target[1], 0.001)
			expect(down).toBeCloseTo(target[2], 0.001)
			expect(bend >= 0).toBe(true)
		end
	end)

	it("reaches as far as it can toward a spot that's too far", function()
		local pitch, bend = LegCycle.solve(3, 0, 3)
		local ahead, down = ankle(pitch, bend)
		expect(ahead / down).toBeCloseTo(1, 0.01)
		expect(bend >= 0).toBe(true)
	end)

	it("swings the leg out to the side for a sideways step", function()
		local _, _, roll = LegCycle.solve(0, 1, 3)
		expect(roll > 0).toBe(true)
		local _, _, other = LegCycle.solve(0, -1, 3)
		expect(other).toBeCloseTo(-roll)
	end)
end)

describe("LegCycle.leg", function()
	it("steps backward when the body is going backward", function()
		local shape = LegCycle.shape(15)
		local ahead = LegCycle.leg(0, shape, 1, 0, 2.9, 1)
		local behind = LegCycle.leg(0, shape, -1, 0, 2.9, 1)
		local aheadAt = ankle(ahead.pitch, ahead.bend)
		local behindAt = ankle(behind.pitch, behind.bend)
		expect(aheadAt > 0).toBe(true)
		expect(behindAt).toBeCloseTo(-aheadAt, 0.01)
	end)

	it("keeps each leg on its own side, even stepping sideways", function()
		local shape = LegCycle.shape(15)
		for phase = 0, 0.95, 0.05 do
			-- Going right: the right leg never rolls in past its hip by much, nor the left.
			expect(LegCycle.leg(phase, shape, 0, 1, 2.9, 1).roll > -0.06).toBe(true)
			expect(LegCycle.leg(phase, shape, 0, 1, 2.9, -1).roll < 0.06).toBe(true)
			-- Running straight, both legs sit a little outside their hips.
			expect(LegCycle.leg(phase, shape, 1, 0, 2.9, 1).roll > 0).toBe(true)
			expect(LegCycle.leg(phase, shape, 1, 0, 2.9, -1).roll < 0).toBe(true)
		end
	end)

	it("moves smoothly from planted into the swing and back", function()
		local shape = LegCycle.shape(18.5)
		local step = 0.002
		for _, at in { shape.stance, 0 } do
			local before = LegCycle.foot(at - step, shape) - LegCycle.foot(at - 2 * step, shape)
			local after = LegCycle.foot(at + 2 * step, shape) - LegCycle.foot(at + step, shape)
			-- Still going back on both sides of the join, not stopping dead.
			expect(before < 0).toBe(true)
			expect(after < 0).toBe(true)
		end
	end)

	it("sways the hips over the planted foot and keeps that foot where it was", function()
		local shape = LegCycle.shape(18.5)
		local phase = shape.stance / 2
		local hips = LegCycle.hips(phase, shape, 18.5)
		expect(hips.sway > 0).toBe(true)
		expect(LegCycle.hips(phase + 0.5, shape, 18.5).sway).toBeCloseTo(-hips.sway)
		expect(LegCycle.hips(phase, shape, 0).sway).toBe(0)
		-- With the hips moved right, the right leg reaches further in to stand on the same spot.
		local plain = LegCycle.leg(phase, shape, 1, 0, 2.9, 1)
		local swayed = LegCycle.leg(phase, shape, 1, 0, 2.9, 1, { sway = hips.sway, twist = 0, roll = 0 })
		expect(swayed.roll < plain.roll).toBe(true)
	end)

	it("keeps the hips' bob lowest over a planted foot", function()
		local shape = LegCycle.shape(18.5)
		expect(LegCycle.bob(shape.stance / 2, shape)).toBeCloseTo(-shape.bob)
		expect(LegCycle.bob(0.5 + shape.stance / 2, shape)).toBeCloseTo(-shape.bob)
	end)
end)
