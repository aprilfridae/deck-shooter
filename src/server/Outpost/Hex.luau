-- Hex: a 1v1 map in a box, from River's sketch. Two players spawn at opposite ends of a walled box. Each has
-- a slab of cover just in front of their spawn and a ramp in the corner on their right, up to a flat lookout.
-- In the middle is a ring of six walls with gaps between them and holes to shoot through.
-- The Blender district wraps this playable shell on the client. Keep the sky open.
-- The map is point-symmetric. One side is built, then the same build runs turned half round.
-- Side axes: this side's spawn is toward -X, facing +X, so its right hand is +Z.

local Kit = require(script.Parent.Kit)
local Materials = require(script.Parent.MeridianMaterials)
local Architecture = require(script.Parent.HexArchitecture)
local Relay = require(script.Parent.Relay)

local M = Enum.Material

local SEED = 61
local HALF_LONG = 92 -- inside of the end walls, from the centre (along X)
local HALF_WIDE = 52 -- inside of the side walls (along Z)
local WALL_HEIGHT = 39 -- too tall to wall jump out of
local T = 2 -- outer wall thickness

local RING = 32 -- from the centre to the middle of each ring wall
local RING_LENGTH = 29 -- each ring wall's length; the gaps between them are about 8
local RING_HEIGHT = 15
local RING_THICK = 3.5 -- was 1.2; River wanted the ring walls thicker (2026-11-11)
local HOLE_BOTTOM, HOLE_TOP = 3.8, 7.4 -- the windows, around head height (River found 3.2 to 5.6 too low)
local HOLE_WIDE = 7

local COVER_X = 52 -- the spawn cover's distance from the centre
local COVER_HALF = 14 -- half its length
local COVER_HEIGHT = 12.5

local RAMP_FOOT, RAMP_TOP = 78, 57 -- the ramp rises toward the middle. Its foot is 14 clear of the end wall, so
-- there is room to run onto it (River found it hard to get on with the foot against the wall)
local RAMP_HEIGHT = 14
local RAMP_WIDE = 25
local DECK_LENGTH = 14 -- the flat lookout at the ramp's top

local ROUTE_WIDTH = 6
local SPAWN_X = 84

-- Each side's emergency-light colour: its caps and lamps. Orange for one, teal for the other. River wants
-- every map lit in teal and orange (no green).
local SIDES = { Color3.fromRGB(255, 150, 60), Color3.fromRGB(60, 210, 200) }
-- The warm neon clips to yellow long before the painted orange does.
local function stripColor(color)
	return if color == SIDES[1] then Color3.fromRGB(232, 77, 21) else Color3.fromRGB(29, 173, 164)
end
local RUST = Color3.fromRGB(128, 66, 34)

local CASES = { Color3.fromRGB(104, 106, 104), Color3.fromRGB(84, 86, 88), Color3.fromRGB(66, 68, 70) }
local HEAVEN = Color3.fromRGB(255, 228, 192) -- the light from above: pale and warm


local function v(x: number, y: number, z: number): Vector3
	return Vector3.new(x, y, z)
end

-- Weathered concrete between two corners. how is Kit:dirty's ("wall", "block", "floor").
local function concrete(g, a: Vector3, b: Vector3, how: string, kind: string?): BasePart
	return g:dirty(g:boxOf(kind or "darkConcrete", a, b), how)
end

-- A rusted bar end poking out of a wall with a stain bled down from it. at is on the wall's face and out
-- points into the room.
local function rustBleed(g, at: Vector3, out: Vector3)
	local frame = CFrame.lookAt(at, at + out)
	Kit.decor(g:block(v(0.25, 0.25, 0.5), frame * CFrame.new(0, 0, -0.2), RUST, M.CorrodedMetal))
	local length = g:range(3, 9)
	local stain = Kit.decor(g:block(v(g:range(0.4, 0.9), length, 0.06), frame * CFrame.new(0, -length / 2, -0.08), g:vary(RUST, 0.05), M.Concrete))
	stain.Transparency = 0.45
end

-- This side's half of the box: the end wall and half of each side wall, cast in panels.
local function walls(g, color: Color3, index: number)
	g:panels("concrete", v(-HALF_LONG - T, -1, -HALF_WIDE - T), v(-HALF_LONG, WALL_HEIGHT, HALF_WIDE + T), 16, "wall")
	g:panels("concrete", v(-HALF_LONG, -1, HALF_WIDE), v(0, WALL_HEIGHT, HALF_WIDE + T), 16, "wall")
	-- Groups share the side RNG. Isolate the missing return so panel weathering can't
	-- change the other wall surfaces.
	local repair = Kit.new(g.parent, g.origin, SEED + 10 + index)
	repair:panels("concrete", v(-HALF_LONG, -1, -HALF_WIDE - T), v(0, WALL_HEIGHT, -HALF_WIDE), 16, "wall")
	Kit.decor(repair:boxOf("darkConcrete", v(-HALF_LONG + 0.3, WALL_HEIGHT, -HALF_WIDE - T - 0.3), v(0, WALL_HEIGHT + 1.5, -HALF_WIDE + 0.3)))
	-- A darker band along the top, like a later pour.
	Kit.decor(g:boxOf("darkConcrete", v(-HALF_LONG - T - 0.3, WALL_HEIGHT, -HALF_WIDE - T - 0.3), v(-HALF_LONG + 0.3, WALL_HEIGHT + 1.5, HALF_WIDE + T + 0.3)))
	Kit.decor(g:boxOf("darkConcrete", v(-HALF_LONG + 0.3, WALL_HEIGHT, HALF_WIDE - 0.3), v(0, WALL_HEIGHT + 1.5, HALF_WIDE + T + 0.3)))
	for _ = 1, 9 do
		rustBleed(g, v(g:range(-HALF_LONG + 4, -3), g:range(14, WALL_HEIGHT - 2), HALF_WIDE), v(0, 0, -1))
	end
	for _ = 1, 9 do
		rustBleed(g, v(-HALF_LONG, g:range(14, WALL_HEIGHT - 2), g:range(-HALF_WIDE + 4, HALF_WIDE - 4)), v(1, 0, 0))
	end
	-- Emergency lamps high on the walls, in this side's colour.
	g:lamp(v(-HALF_LONG + 0.5, 19, 0), color, 50, 1.5).Color = stripColor(color)
	g:lamp(v(-HALF_LONG / 2, 32, HALF_WIDE - 0.35), color, 50, 1.5).Color = stripColor(color)
	g:lamp(v(-HALF_LONG + 0.5, 15, -HALF_WIDE + 14), color, 30, 1.1).Color = stripColor(color)
end

-- One ring wall, its middle RING out from the centre toward angle (radians, from +X toward +Z), with two
-- windows to shoot through.
local function ringWall(g, angle: number, color: Color3, trim)
	local out = v(math.cos(angle), 0, math.sin(angle))
	local at = CFrame.lookAt(out * RING, out * (RING + 1)) -- X runs along the wall
	local function piece(x0: number, x1: number, y0: number, y1: number): BasePart
		local part = g:solid("darkConcrete", v(x1 - x0, y1 - y0, RING_THICK), at * CFrame.new((x0 + x1) / 2, (y0 + y1) / 2, 0))
		return g:dirty(part, "wall")
	end
	local half = RING_LENGTH / 2
	local hole = HOLE_WIDE / 2
	local centre = half / 2 -- each window sits in the middle of its half of the wall
	Architecture.ring(trim, at, stripColor(color), half, RING_THICK / 2, centre, hole, HOLE_BOTTOM, HOLE_TOP)
	piece(-half, half, 0, HOLE_BOTTOM)
	piece(-half, half, HOLE_TOP, RING_HEIGHT)
	piece(-half, -centre - hole, HOLE_BOTTOM, HOLE_TOP)
	piece(-centre + hole, centre - hole, HOLE_BOTTOM, HOLE_TOP)
	piece(centre + hole, half, HOLE_BOTTOM, HOLE_TOP)
	-- The windows are for bullets only. Only a body's root part collides, and it is small enough to jump into a
	-- window; once the walls got thick you could end up standing inside one, or come out the far side (River:
	-- "get stuck inside / go through"). An unseen block fills each window. Bodies hit it; bullets and every
	-- other ray pass, because it can't be queried.
	for _, x in { -centre, centre } do
		local glass = g:block(v(HOLE_WIDE, HOLE_TOP - HOLE_BOTTOM, RING_THICK), at * CFrame.new(x, (HOLE_BOTTOM + HOLE_TOP) / 2, 0), Color3.new(), M.SmoothPlastic)
		glass.Name = "WindowBlock"
		glass.Transparency = 1
		glass.CanQuery = false
		glass.CanTouch = false
		glass.CastShadow = false
	end
	-- A thin painted strip along the top, so you know whose side you're on.
	g:neon(v(RING_LENGTH - 1, 0.12, 0.3), at * CFrame.new(0, RING_HEIGHT + 0.06, 0), stripColor(color))
end

-- The slab of cover in front of the spawn.
local function cover(g, color: Color3)
	concrete(g, v(-COVER_X - 1, 0, -COVER_HALF), v(-COVER_X + 1, COVER_HEIGHT, COVER_HALF), "wall")
	g:neon(v(0.3, 0.12, COVER_HALF * 2 - 1), CFrame.new(-COVER_X, COVER_HEIGHT + 0.06, 0), stripColor(color))
	rustBleed(g, v(-COVER_X - 1, COVER_HEIGHT - 1, g:range(-8, 8)), v(-1, 0, 0))
	rustBleed(g, v(-COVER_X + 1, COVER_HEIGHT - 1.5, g:range(-8, 8)), v(1, 0, 0))
end

-- Both approaches meet the same level without a lip.
local function ramp(g, z0: number, z1: number)
	local length = RAMP_FOOT - RAMP_TOP
	local middle = v(-(RAMP_FOOT + RAMP_TOP) / 2, RAMP_HEIGHT / 2, (z0 + z1) / 2)
	local color, material = g:surface("darkConcrete")
	-- A wedge is low at its front (-Z) and full height at its back, so it faces away from where it rises to.
	g:dirty(g:wedge(v(z1 - z0, RAMP_HEIGHT, length), CFrame.lookAt(middle, middle - Vector3.xAxis), color, material), "wedgeShell")
	local front = -RAMP_TOP + DECK_LENGTH
	concrete(g, v(-RAMP_TOP, 0, z0), v(front, RAMP_HEIGHT, z1), "block")
	if z1 - z0 > ROUTE_WIDTH then
		rustBleed(g, v(front, RAMP_HEIGHT - 1, g:range(z0 + 3, z1 - ROUTE_WIDTH - 3)), v(1, 0, 0))
	end
	local inward = if z0 < 0 then 1 else -1
	rustBleed(g, v(g:range(-RAMP_TOP + 2, front - 2), RAMP_HEIGHT - 1, if inward == 1 then z1 else z0), v(0, 0, inward))
end

-- One uninterrupted face below the running surface lets players kick off from the street.
local function routes(g, trim, color)
	local inner = HALF_WIDE - ROUTE_WIDTH
	local span = RAMP_TOP - DECK_LENGTH
	ramp(g, HALF_WIDE - RAMP_WIDE, HALF_WIDE)
	ramp(g, -HALF_WIDE, -inner)
	concrete(g, v(-span, 0, inner), v(span, RAMP_HEIGHT, HALF_WIDE), "wall")
	Architecture.ramp(trim, RAMP_FOOT, RAMP_TOP, RAMP_HEIGHT, HALF_WIDE - RAMP_WIDE, HALF_WIDE, DECK_LENGTH, color)
	Architecture.ramp(trim, RAMP_FOOT, RAMP_TOP, RAMP_HEIGHT, -HALF_WIDE, -inner, DECK_LENGTH, color)
	Architecture.route(trim, span, RAMP_HEIGHT, inner, HALF_WIDE)
end

-- A heavy analog control desk against the end wall: a sloped panel of faded switches and a few lamps
-- still lit. wall is a frame on the wall's face at floor height, looking into the room.
local function controlDesk(g, wall: CFrame, width: number, color: Color3)
	local body = g:vary(CASES[g.random:NextInteger(1, #CASES)], 0.03)
	g:block(v(width, 3.2, 2.6), wall * CFrame.new(0, 1.6, -1.3), body, M.Metal)
	-- The sloped panel: a wedge whose slope faces the room.
	g:wedge(v(width, 1.6, 2.6), wall * CFrame.new(0, 4, -1.3), body, M.Metal)
	local slope = wall * CFrame.new(0, 4, -1.3) * CFrame.Angles(-math.atan2(1.6, 2.6), 0, 0)
	for row = 0, 1 do
		for column = 0, math.floor(width / 0.7) - 2 do
			local spot = slope * CFrame.new(-width / 2 + 0.9 + column * 0.7, 0.08, -0.6 + row * 0.9)
			if g:chance(0.12) then
				g:neon(v(0.22, 0.1, 0.22), spot, if g:chance(0.7) then color else Color3.fromRGB(255, 70, 50))
			elseif g:chance(0.8) then
				Kit.decor(g:block(v(0.16, 0.3, 0.16), spot * CFrame.Angles(g:range(-0.4, 0.4), 0, 0), Color3.fromRGB(168, 160, 140), M.SmoothPlastic))
			end
		end
	end
	-- A dead gauge panel standing on the back of it.
	g:block(v(width * 0.8, 2.2, 0.4), wall * CFrame.new(0, 5.4, -0.25), g:vary(body, 0.04), M.Metal)
	for dial = 0, 2 do
		Kit.decor(g:cylinder(wall * CFrame.new(-width * 0.25 + dial * width * 0.25, 5.5, -0.48) * CFrame.Angles(0, math.pi / 2, 0), 0.08, 1.1, Color3.fromRGB(196, 188, 164), M.SmoothPlastic))
	end
end

-- Fixed equipment stays against the end wall, clear of both run-ups.
local function dressing(g, color: Color3)
	local endWall = CFrame.lookAt(v(-HALF_LONG, 0, 0), v(-HALF_LONG + 1, 0, 0))
	controlDesk(g, endWall * CFrame.new(-(HALF_WIDE - 18), 0, 0), 9, color) -- toward -Z, the spawn's left
end

-- Keep the central pool of light without any hanging geometry.
local function heavenLight(g)
	local source = Kit.decor(g:block(v(1, 1, 1), CFrame.new(0, 39, 0), HEAVEN, M.SmoothPlastic))
	source.Transparency = 1
	local light = g:light(source, "SpotLight", { Face = Enum.NormalId.Bottom, Angle = 46, Range = 60, Brightness = 3.6, Shadows = true, Color = HEAVEN })
	light:SetAttribute("FlickerDepth", 0)
	-- Keep the warm patch on the paving. The plaza now opens directly to the sky.
end

local function makeSpawn(g): SpawnLocation
	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "HexSpawn"
	spawn.Anchored = true
	spawn.Size = Vector3.new(6, 1, 6)
	local look = CFrame.lookAt(v(-SPAWN_X, 0, 0), v(0, 0, 0))
	spawn.CFrame = g:frame(look) * CFrame.new(0, -spawn.Size.Y / 2, 0)
	spawn.Transparency = 1
	spawn.CanCollide = false
	spawn.CanQuery = false
	spawn.CanTouch = false
	spawn.Neutral = true
	spawn.Duration = 0
	spawn.Parent = g.parent
	return spawn
end

local Hex = {}

-- Builds the map with its centre at origin. Returns its two spawns and a return terminal by each.
function Hex.build(origin: CFrame)
	local folder = Instance.new("Folder")
	folder.Name = "Hex"
	folder:SetAttribute("HexArena", true)
	folder:SetAttribute("CityOrigin", origin)
	local base = Kit.new(folder, origin, SEED)
	local _, paint = base:floor("floor", v(-HALF_LONG - T, -2, -HALF_WIDE - T), v(HALF_LONG + T, 0, HALF_WIDE + T), true)
	heavenLight(base:group("HeavenLight"))
	local spawns, terminals = {}, {}
	for index, color in SIDES do
		local sideFolder = Instance.new("Folder")
		sideFolder.Name = "Side" .. index
		sideFolder.Parent = folder
		local kit = Kit.new(sideFolder, origin * CFrame.Angles(0, (index - 1) * math.pi, 0), SEED + index)
		walls(kit:group("Walls"), color, index)
		local trim = Kit.new(sideFolder, kit.origin, SEED + 20 + index):group("Architecture")
		Architecture.endWall(trim, HALF_LONG, stripColor(color))
		Architecture.cover(trim, COVER_X, COVER_HALF, COVER_HEIGHT, color)
		local ring = kit:group("Ring")
		-- Three of the six: the one facing this spawn's side wall and the two angled toward this spawn.
		for _, degrees in { 90, 150, 210 } do
			ringWall(ring, math.rad(degrees), color, trim)
		end
		cover(kit:group("Cover"), color)
		routes(kit:group("Ramp"), trim, color)
		dressing(kit:group("Dressing"), color)
		table.insert(spawns, makeSpawn(kit))
		local console = kit:point(v(-HALF_LONG + 1.5, 0, -12))
		table.insert(terminals, Relay.buildTerminal(sideFolder, console, kit:frame(CFrame.new()).RightVector, "OUTPOST", false))
	end
	Architecture.layout(paint, SIDES)
	Materials.dress(folder, false)
	folder.Parent = workspace
	return { folder = folder, spawns = spawns, terminals = terminals }
end

return Hex
