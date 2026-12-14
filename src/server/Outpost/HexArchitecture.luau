-- Applied station finishes. Frames are local to the Kit, with +Z out of the
-- finished face and Y measured from the floor. Only the high work has deep relief.
local Kit = require(script.Parent.Kit)
local Architecture = {}
local v, cf = Vector3.new, CFrame.new
local M = Enum.Material
local IRON = Color3.fromRGB(43, 48, 53)
local RECESS = Color3.fromRGB(24, 28, 32)
local ZINC = Color3.fromRGB(105, 109, 111)
local ENAMEL = Color3.fromRGB(182, 174, 153)
local OXIDE = Color3.fromRGB(109, 65, 43)

local function plate(g, frame, size, color, material)
	return Kit.decor(g:block(size, frame, color, material or M.Metal))
end

local function ceramic(g, frame, size)
	local tile = plate(g, frame, size, g:vary(ENAMEL, 0.055), M.Marble)
	g:dirty(tile, "wall", 0.73)
end

-- Each shoe locks onto one facet of the existing 16-sided concrete collar.
-- The dark annular groove between the two lips is visible from directly below.
function Architecture.oculus(g, crown, radius)
	local pitch = math.tan(math.pi / 16) * 2
	for i = 0, 15 do
		-- Stagger the overlapped seams so adjacent undersides never share a plane.
		local drop = (i % 2) * 0.12
		local spoke = cf(0, crown - 3.7 - drop, 0) * CFrame.Angles(0, i * math.pi / 8, 0)
		local seat = spoke * cf(radius + 1.6, 0, 0)
		plate(g, seat, v(4.1, 1.5, (radius + 3.65) * pitch), IRON)
		plate(g, seat * cf(-1.05, -1.01, 0), v(1.1, 0.6, (radius + 1.1) * pitch), ZINC)
		plate(g, seat * cf(1.44, -1.33, 0), v(1.14, 1.3, (radius + 3.6) * pitch), RECESS)
		if i % 2 == 0 then
			plate(g, seat * cf(2.5, 0.45, 0), v(4.5, 5.2, 2.5), OXIDE, M.CorrodedMetal)
			plate(g, seat * cf(2.5, -2.32, 0), v(4.8, 0.4, 3), IRON)
			Kit.decor(g:post((seat * cf(2.5, -2.9, 0)).Position, 0.5, 1.25, ZINC, M.Metal))
		end
	end
end

-- Oversize cast numerals, read looking into the end wall. A single upright
-- identifies 1, the stepped return identifies 2 even through the fog.
local function endWall(g, at, color, index)
	plate(g, at * cf(0, 46, 0.7), v(34, 43, 1.5), RECESS)
	for _, s in { -1, 1 } do
		local pier = at * cf(s * 18, 37, 0)
		g:dirty(plate(g, pier * cf(0, 7, 1), v(4, 47, 2.5), ZINC, M.Concrete), "wall")
		plate(g, pier * cf(0, 11, 2.6), v(1.7, 38, 0.9), IRON)
		plate(g, pier * cf(0, -10, 2.3), v(4.6, 1.4, 2), OXIDE, M.CorrodedMetal)
		-- A bank of heavy intake blades in each haunch of the arch.
		local vent = at * cf(s * 30, 49, 0)
		plate(g, vent * cf(0, 0, 0.24), v(17, 15, 0.6), RECESS)
		for row = -2, 2 do
			plate(g, vent * cf(0, row * 2.8, 1) * CFrame.Angles(-0.55, 0, 0), v(16, 1.1, 3), IRON)
		end
	end
	plate(g, at * cf(0, 65, 2), v(35, 2.5, 5), IRON)
	plate(g, at * cf(0, 29, 1.6), v(31, 1.2, 0.5), color)
	local function stroke(x, y, w, h)
		ceramic(g, at * cf(x, 46 + y, 1.7), v(w, h, 0.6))
	end
	for _, s in { -1, 1 } do
		stroke(-7, s * 10, 11, 3)
		stroke(-7 + s * 4, 0, 3, 17)
	end
	if index == 1 then
		stroke(7, 0, 3.5, 23)
		stroke(3.6, 10, 3.3, 3)
	else
		for row = -1, 1 do
			stroke(7, row * 10, 11, 3)
		end
		stroke(11, 5, 3, 7)
		stroke(3, -5, 3, 7)
	end
end

function Architecture.bays(g, length, width, height, pitch, color, index)
	endWall(g, cf(-length, 0, 0) * CFrame.Angles(0, math.pi / 2, 0), color, index)
	for _, s in { -1, 1 } do
		local wall = cf(-length / 2, 0, s * width) * CFrame.Angles(0, s == 1 and math.pi or 0, 0)
		plate(g, wall * cf(0, height - 2, 0.7), v(length, 2, 1.6), IRON)
		plate(g, wall * cf(0, 1.4, 0.035), v(length, 2.8, 0.09), IRON)
		plate(g, wall * cf(0, 3, 0.04), v(length, 0.32, 0.1), OXIDE, M.CorrodedMetal)
		for rib = 1, 4 do
			local bay = wall * cf(s * (rib * pitch - length / 2), 0, 0)
			-- Keep the ramp lamp and the entire jump surface clear below the knee.
			local knee = bay * cf(0, height - 9, 0)
			g:dirty(plate(g, knee * cf(0, 1, 1), v(4.4, 16, 2.2), ZINC, M.Concrete), "wall")
			plate(g, knee * cf(0, 4, 2.7) * CFrame.Angles(0.31, 0, 0), v(2, 15, 2.6), IRON)
			plate(g, knee * cf(0, 9, 2), v(6, 2.1, 6), ZINC)
			plate(g, knee * cf(0, -5, 1.2), v(4.8, 1, 2.6), OXIDE, M.CorrodedMetal)
			local panel = bay * cf(-s * pitch / 2, 0, 0)
			-- Narrow maintenance chases, flush to the wall-jump plane.
			plate(g, bay * cf(0, 11.7, 0.025), v(1.3, 20, 0.07), IRON)
			plate(g, bay * cf(0, 18.8, 0.11), v(0.44, 2.8, 0.06), color, M.Neon)
			plate(g, panel * cf(0, 30, 0.25), v(pitch - 5, 10, 0.6), RECESS)
			for row = 0, 2 do
				plate(g, panel * cf(0, 27 + row * 3, 0.8) * CFrame.Angles(-0.45, 0, 0), v(pitch - 6, 1, 2.4), IRON)
			end
			ceramic(g, panel * cf(0, 5, 0.035), v(pitch - 1, 3.5, 0.09))
			plate(g, panel * cf(0, 6.45, 0.085), v(pitch - 1, 0.28, 0.04), color)
		end
	end
end

function Architecture.cover(g, x, half, height, color, index)
	for _, s in { -1, 1 } do
		local face = cf(-x + s, 0, 0) * CFrame.Angles(0, s * math.pi / 2, 0)
		plate(g, face * cf(0, 1, 0.04), v(half * 2, 2, 0.1), IRON)
		plate(g, face * cf(0, height - 1, 0.04), v(half * 2, 1, 0.1), IRON)
		plate(g, face * cf(0, 6.4, 0.04), v(14, 4.2, 0.1), ZINC)
		g:sign(face * cf(0, 6.4, 0.12) * CFrame.Angles(0, math.pi, 0), 13.6, 3.8, {
			text = "HEX   /   0" .. index, style = "Title", color = ENAMEL, back = RECESS, scale = 0.59,
		})
		for i = -3, 3 do
			plate(g, face * cf(i * 1.6, 3.3, 0.04) * CFrame.Angles(0, 0, -0.45), v(0.82, 1.1, 0.1), color)
		end
		for _, side in { -1, 1 } do
			local post = face * cf(side * (half - 1.6), 0, 0)
			plate(g, post * cf(0, height / 2, 0.07), v(2.4, height, 0.16), IRON)
			ceramic(g, post * cf(0, 6, 0.17), v(1.6, 7, 0.08))
			plate(g, post * cf(0, 10, 0.17), v(1.6, 0.6, 0.08), color)
		end
		-- Floor expansion joint with a narrow metal runner.
		plate(g, face * cf(0, -0.04, 1.3), v(half * 2, 0.12, 1.2), RECESS)
		plate(g, face * cf(0, 0, 1.3), v(half * 2, 0.07, 0.42), ZINC)
	end
end

function Architecture.ring(g, at, color, half, depth, centre, hole, bottom, top)
	for _, s in { -1, 1 } do
		local face = at * cf(0, 0, s * depth) * CFrame.Angles(0, s == 1 and 0 or math.pi, 0)
		plate(g, face * cf(0, 0.76, 0.04), v(half * 2, 1.52, 0.1), IRON)
		plate(g, face * cf(0, top + 2.6, 0.03), v(half * 2, 0.38, 0.08), RECESS)
		plate(g, face * cf(0, 12.3, 0.045), v(4.8, 3.2, 0.11), IRON)
		for row = -1, 1, 2 do
			plate(g, face * cf(0, 12.3 + row * 0.75, 0.12), v(4, 0.39, 0.09), RECESS)
		end
		for _, side in { -1, 1 } do
			plate(g, face * cf(side * 8, 12.3, 0.04), v(10.6, 0.78, 0.1), IRON)
			plate(g, face * cf(side * 8, 12.3, 0.1), v(9.7, 0.19, 0.08), color, M.Neon)
		end
		ceramic(g, face * cf(0, 5.7, 0.04), v(2.6, 7, 0.1))
		plate(g, face * cf(0, 8.65, 0.1), v(2.6, 0.45, 0.05), color)
		for _, side in { -1, 1 } do
			local window = face * cf(side * centre, 0, 0)
			-- Flanges stop short of the aperture on all four sides.
			plate(g, window * cf(0, bottom - 0.36, 0.08), v(hole * 2 + 1.2, 0.6, 0.18), ZINC)
			plate(g, window * cf(0, top + 0.54, 0.08), v(hole * 2 + 1.2, 0.96, 0.18), IRON)
			for _, edge in { -1, 1 } do
				plate(g, window * cf(edge * (hole + 0.33), (top + bottom) / 2, 0.04), v(0.54, top - bottom + 0.12, 0.1), RECESS)
			end
			plate(g, face * cf(side * (half - 0.66), 6, 0.05), v(0.8, 12, 0.12), IRON)
		end
	end
	-- Six inlaid segments echo the opening overhead, leaving the gaps unmarked.
	plate(g, at * cf(0, -0.04, depth + 2), v(half * 2, 0.12, 1.3), RECESS)
	plate(g, at * cf(0, 0, depth + 2), v(half * 2 - 1, 0.07, 0.24), color)
end

-- Flush edge paint follows the actual slope and ends at the lip of the landing.
function Architecture.ramp(g, foot, top, height, near, far, deck, color)
	local length = foot - top
	local slope = cf(-(foot + top) / 2, height / 2, 0) * CFrame.Angles(0, 0, math.atan2(height, length))
	local run = math.sqrt(length ^ 2 + height ^ 2)
	for _, z in { near + 0.8, far - 0.8 } do
		plate(g, slope * cf(0, 0, z), v(run, 0.06, 0.42), ENAMEL, M.Concrete)
		plate(g, cf(-top + deck / 2, height, z), v(deck, 0.06, 0.42), ENAMEL, M.Concrete)
		for step = 0, 4 do
			local inset = if z < (near + far) / 2 then 1.1 else -1.1
			plate(g, slope * cf(-run / 2 + 1 + step * 1.2, 0, z + inset), v(0.55, 0.06, 1.6), color)
		end
	end
end

-- A worn survey dial beneath the oculus, with breaks aligned to the six lanes.
function Architecture.layout(paint, sides)
	for i = 0, 35 do
		local angle = i * math.pi / 18
		local x, z = 14 * math.cos(angle), 14 * math.sin(angle)
		local major = i % 6 == 0
		local half = if major then 1.7 else 0.22
		local tick = paint:mark(x - half, z - 0.16, x + half, z + 0.16, ENAMEL, 0.32)
		tick.Rotation = i * 10
		if not major then
			local arc = paint:mark(x - 0.1, z - 1.18, x + 0.1, z + 1.18, ENAMEL, 0.52)
			arc.Rotation = i * 10
		end
	end
	for i, color in sides do
		local s = if i == 1 then -1 else 1
		for _, edge in { -1, 1 } do
			local z = edge * 16
			paint:mark(s * 79, z, s * 43, z + 0.24, ENAMEL, 0.48)
			for j = 0, 4 do
				local x = s * (45 + j * 1.6)
				paint:mark(x, z - edge * 0.2, x + 0.74, z - edge * 2, color, 0.3).Rotation = s * edge * 25
			end
		end
	end
end

return Architecture
